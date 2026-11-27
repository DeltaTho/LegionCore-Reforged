/*
 * This file is part of the TrinityCore Project. See AUTHORS file for Copyright information
 *
 * This program is free software; you can redistribute it and/or modify it
 * under the terms of the GNU General Public License as published by the
 * Free Software Foundation; either version 2 of the License, or (at your
 * option) any later version.
 *
 * This program is distributed in the hope that it will be useful, but WITHOUT
 * ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
 * FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for
 * more details.
 *
 * You should have received a copy of the GNU General Public License along
 * with this program. If not, see <http://www.gnu.org/licenses/>.
 */

#include "UpdateFetcher.h"
#include "DBUpdater.h"
#include "Field.h"
#include "Log.h"
#include "QueryResult.h"
#include "Util.h"
#include "SHA1.h"
#include <boost/filesystem/directory.hpp>
#include <boost/filesystem/operations.hpp>
#include <algorithm>
#include <fstream>
#include <sstream>

using namespace boost::filesystem;

struct UpdateFetcher::DirectoryEntry
{
    DirectoryEntry(Path const& path_, State state_, std::string const& module_ = "") : path(path_), state(state_), module(module_) { }

    Path const path;
    State const state;
    std::string const module; // empty: core directory (updates_include)
};

namespace
{
    // Applied module files are recorded in `updates` as "modules/<module>/<file name>". Core names are bare file names
    // and never contain '/', so the prefix tells them apart.
    std::string const ModuleUpdatePrefix = "modules/";

    std::string GetModuleUpdateName(std::string const& module, std::string const& fileName)
    {
        return ModuleUpdatePrefix + module + "/" + fileName;
    }

    bool IsModuleUpdateName(std::string const& name)
    {
        return name.compare(0, ModuleUpdatePrefix.size(), ModuleUpdatePrefix) == 0;
    }
}

UpdateFetcher::UpdateFetcher(Path const& sourceDirectory,
    std::function<void(std::string const&)> const& apply,
    std::function<void(Path const& path)> const& applyFile,
    std::function<QueryResult(std::string const&)> const& retrieve,
    std::string const& moduleSqlDirName) :
        _sourceDirectory(std::make_unique<Path>(sourceDirectory)), _apply(apply), _applyFile(applyFile),
        _retrieve(retrieve), _moduleSqlDirName(moduleSqlDirName)
{
}

UpdateFetcher::~UpdateFetcher()
{
}

UpdateFetcher::LocaleFileStorage UpdateFetcher::GetFileList(ModuleFileStorage& moduleFiles) const
{
    LocaleFileStorage files;
    DirectoryStorage directories = ReceiveIncludedDirectories();
    for (auto const& entry : directories)
        FillFileListRecursively(entry.path, files, entry.state, 1);

    // A module directory that cannot be read is skipped as a whole (logged); a duplicate file name still aborts
    for (auto const& entry : ReceiveModuleDirectories())
    {
        LocaleFileStorage moduleStorage = files;
        ModuleFileStorage moduleStorageFiles = moduleFiles;
        try
        {
            FillFileListRecursively(entry.path, moduleStorage, entry.state, 1, entry.module, &moduleStorageFiles);
        }
        catch (boost::system::system_error const& e)
        {
            TC_LOG_ERROR("sql.updates", "DBUpdater: Module SQL directory \"%s\" could not be read, skipped: %s",
                entry.path.generic_string().c_str(), e.what());
            continue;
        }

        files.swap(moduleStorage);
        moduleFiles.swap(moduleStorageFiles);
    }

    return files;
}

void UpdateFetcher::FillFileListRecursively(Path const& path, LocaleFileStorage& storage, State const state, uint32 const depth,
    std::string const& module, ModuleFileStorage* moduleFiles) const
{
    static uint32 const MAX_DEPTH = 10;
    static directory_iterator const end;

    for (directory_iterator itr(path); itr != end; ++itr)
    {
        if (is_directory(itr->path()))
        {
            if (depth < MAX_DEPTH)
                FillFileListRecursively(itr->path(), storage, state, depth + 1, module, moduleFiles);
        }
        else if (itr->path().extension() == ".sql")
        {
            TC_LOG_TRACE("sql.updates", "Added locale file \"%s\".", itr->path().filename().generic_string().c_str());

            LocaleFileEntry const entry = { itr->path(), state };

            // Check for doubled filenames
            // Because elements are only compared by their filenames, this is ok
            if (storage.find(entry) != storage.end())
            {
                TC_LOG_FATAL("sql.updates", "Duplicate filename \"%s\" occurred. Because updates are ordered " \
                    "by their filenames, every name needs to be unique!", itr->path().generic_string().c_str());

                throw UpdateException("Updating failed, see the log for details.");
            }

            if (moduleFiles)
            {
                std::string const updateName = GetModuleUpdateName(module, itr->path().filename().string());
                if (updateName.size() > 200) // `updates`.`name` is varchar(200)
                {
                    TC_LOG_FATAL("sql.updates", "Module update name \"%s\" is longer than 200 characters, shorten the file name!",
                        updateName.c_str());

                    throw UpdateException("Updating failed, see the log for details.");
                }

                moduleFiles->emplace(itr->path().filename().string(), module);
            }

            storage.insert(entry);
        }
    }
}

UpdateFetcher::DirectoryStorage UpdateFetcher::ReceiveIncludedDirectories() const
{
    DirectoryStorage directories;

    QueryResult const result = _retrieve("SELECT `path`, `state` FROM `updates_include`");
    if (!result)
        return directories;

    do
    {
        Field* fields = result->Fetch();

        std::string path = fields[0].GetString();
        if (path.substr(0, 1) == "$")
            path = _sourceDirectory->generic_string() + path.substr(1);

        Path const p(path);

        if (!is_directory(p))
        {
            TC_LOG_WARN("sql.updates", "DBUpdater: Given update include directory \"%s\" does not exist, skipped!", p.generic_string().c_str());
            continue;
        }

        DirectoryEntry const entry = { p, AppliedFileEntry::StateConvert(fields[1].GetString()) };
        directories.push_back(entry);

        TC_LOG_TRACE("sql.updates", "Added applied file \"%s\" from remote.", p.filename().generic_string().c_str());

    } while (result->NextRow());

    return directories;
}

// Module SQL (modules/<module>/sql/<db>), applied like a RELEASED updates_include directory, without updates_include rows.
// Applied files are recorded as "modules/<module>/<file>" and are never treated as orphans (see Update), so a module that
// is absent (removed, disabled, or another process with a different modules/ set) keeps its rows and does not run again
// when it comes back. Module directories starting with '_' or '.' are skipped, as in modules/CMakeLists.txt. A missing
// modules/ or sql/<db> directory is silent; one that cannot be read is logged and skipped.
UpdateFetcher::DirectoryStorage UpdateFetcher::ReceiveModuleDirectories() const
{
    DirectoryStorage directories;
    if (_moduleSqlDirName.empty())
        return directories;

    boost::system::error_code ec;
    Path const modulesDir = *_sourceDirectory / "modules";
    if (!is_directory(modulesDir, ec))
        return directories;

    std::vector<std::pair<std::string, Path>> moduleDirs;
    for (directory_iterator itr(modulesDir, ec), end; !ec && itr != end; itr.increment(ec))
    {
        try
        {
            std::string const name = itr->path().filename().string();
            if (name.empty() || name[0] == '_' || name[0] == '.')
                continue;

            Path const sqlDir = itr->path() / "sql" / _moduleSqlDirName;
            boost::system::error_code dirEc;
            if (is_directory(sqlDir, dirEc))
                moduleDirs.emplace_back(name, sqlDir);
        }
        catch (boost::system::system_error const& e)
        {
            TC_LOG_ERROR("sql.updates", "DBUpdater: A module directory in \"%s\" could not be read, skipped: %s",
                modulesDir.generic_string().c_str(), e.what());
        }
    }

    std::sort(moduleDirs.begin(), moduleDirs.end());
    for (auto const& [module, dir] : moduleDirs)
    {
        TC_LOG_INFO("sql.updates", ">> Including module SQL directory \"%s\".", dir.generic_string().c_str());
        directories.push_back(DirectoryEntry(dir, RELEASED, module));
    }

    return directories;
}

UpdateFetcher::AppliedFileStorage UpdateFetcher::ReceiveAppliedFiles() const
{
    AppliedFileStorage map;

    QueryResult result = _retrieve("SELECT `name`, `hash`, `state`, UNIX_TIMESTAMP(`timestamp`) FROM `updates` ORDER BY `name` ASC");
    if (!result)
        return map;

    do
    {
        Field* fields = result->Fetch();

        AppliedFileEntry const entry = { fields[0].GetString(), fields[1].GetString(),
            AppliedFileEntry::StateConvert(fields[2].GetString()), fields[3].GetUInt64() };

        map.insert(std::make_pair(entry.name, entry));
    }
    while (result->NextRow());

    return map;
}

std::string UpdateFetcher::ReadSQLUpdate(boost::filesystem::path const& file) const
{
    std::ifstream in(file.c_str());
    if (!in.is_open())
    {
        TC_LOG_FATAL("sql.updates", "Failed to open the sql update \"%s\" for reading! "
                     "Stopping the server to keep the database integrity, "
                     "try to identify and solve the issue or disable the database updater.",
                     file.generic_string().c_str());

        throw UpdateException("Opening the sql update failed!");
    }

    auto update = [&in]  {
        std::ostringstream ss;
        ss << in.rdbuf();
        return ss.str();
    }();

    in.close();
    return update;
}

UpdateResult UpdateFetcher::Update(bool const redundancyChecks,
                                   bool const allowRehash,
                                   bool const archivedRedundancy,
                                   int32 const cleanDeadReferencesMaxCount) const
{
    ModuleFileStorage moduleFiles;
    LocaleFileStorage const available = GetFileList(moduleFiles);
    AppliedFileStorage applied = ReceiveAppliedFiles();

    // The name a file is recorded under in `updates`: the file name, or "modules/<module>/<file name>" for module files
    auto const getUpdateName = [&moduleFiles](Path const& file) -> std::string
    {
        std::string const fileName = file.filename().string();
        auto const itr = moduleFiles.find(fileName);
        return itr == moduleFiles.end() ? fileName : GetModuleUpdateName(itr->second, fileName);
    };

    size_t countRecentUpdates = 0;
    size_t countArchivedUpdates = 0;

    // Count updates
    for (auto const& entry : applied)
        if (entry.second.state == RELEASED)
            ++countRecentUpdates;
        else
            ++countArchivedUpdates;

    // Fill hash to name cache
    HashToFileNameStorage hashToName;
    for (auto entry : applied)
        hashToName.insert(std::make_pair(entry.second.hash, entry.first));

    size_t importedUpdates = 0;

    for (auto const& availableQuery : available)
    {
        TC_LOG_DEBUG("sql.updates", "Checking update \"%s\"...", availableQuery.first.filename().generic_string().c_str());

        std::string const updateName = getUpdateName(availableQuery.first);
        AppliedFileStorage::const_iterator iter = applied.find(updateName);
        if (iter != applied.end())
        {
            // If redundancy is disabled, skip it, because the update is already applied.
            if (!redundancyChecks)
            {
                TC_LOG_DEBUG("sql.updates", ">> Update is already applied, skipping redundancy checks.");
                applied.erase(iter);
                continue;
            }

            // If the update is in an archived directory and is marked as archived in our database, skip redundancy checks (archived updates never change).
            if (!archivedRedundancy && (iter->second.state == ARCHIVED) && (availableQuery.second == ARCHIVED))
            {
                TC_LOG_DEBUG("sql.updates", ">> Update is archived and marked as archived in database, skipping redundancy checks.");
                applied.erase(iter);
                continue;
            }
        }

        // Calculate a Sha1 hash based on query content.
        std::string const hash = CalculateSHA1Hash(ReadSQLUpdate(availableQuery.first));

        UpdateMode mode = MODE_APPLY;

        // Update is not in our applied list
        if (iter == applied.end())
        {
            // Catch renames (different filename, but same hash)
            HashToFileNameStorage::const_iterator const hashIter = hashToName.find(hash);
            // Renames are only caught within the core or within modules, never across
            if (hashIter != hashToName.end() && IsModuleUpdateName(hashIter->second) == IsModuleUpdateName(updateName))
            {
                // Check if the original file was removed. If not, we've got a problem.
                LocaleFileStorage::const_iterator localeIter;
                // Push localeIter forward
                for (localeIter = available.begin(); (localeIter != available.end()) &&
                    (getUpdateName(localeIter->first) != hashIter->second); ++localeIter);

                // Conflict!
                if (localeIter != available.end())
                {
                    TC_LOG_WARN("sql.updates", ">> It seems like the update \"%s\" \'%s\' was renamed, but the old file is still there! " \
                        "Treating it as a new file! (It is probably an unmodified copy of the file \"%s\")",
                            availableQuery.first.filename().string().c_str(), hash.substr(0, 7).c_str(),
                                localeIter->first.filename().string().c_str());
                }
                // It is safe to treat the file as renamed here
                else
                {
                    TC_LOG_INFO("sql.updates", ">> Renaming update \"%s\" to \"%s\" \'%s\'.",
                        hashIter->second.c_str(), updateName.c_str(), hash.substr(0, 7).c_str());

                    RenameEntry(hashIter->second, updateName);
                    applied.erase(hashIter->second);
                    continue;
                }
            }
            // Apply the update if it was never seen before.
            else
            {
                TC_LOG_INFO("sql.updates", ">> Applying update \"%s\" \'%s\'...",
                    availableQuery.first.filename().string().c_str(), hash.substr(0, 7).c_str());
            }
        }
        // Rehash the update entry if it exists in our database with an empty hash.
        else if (allowRehash && iter->second.hash.empty())
        {
            mode = MODE_REHASH;

            TC_LOG_INFO("sql.updates", ">> Re-hashing update \"%s\" \'%s\'...", availableQuery.first.filename().string().c_str(),
                hash.substr(0, 7).c_str());
        }
        else
        {
            // If the hash of the files differs from the one stored in our database, reapply the update (because it changed).
            if (iter->second.hash != hash)
            {
                TC_LOG_INFO("sql.updates", ">> Reapplying update \"%s\" \'%s\' -> \'%s\' (it changed)...", availableQuery.first.filename().string().c_str(),
                    iter->second.hash.substr(0, 7).c_str(), hash.substr(0, 7).c_str());
            }
            else
            {
                // If the file wasn't changed and just moved, update its state (if necessary).
                if (iter->second.state != availableQuery.second)
                {
                    TC_LOG_DEBUG("sql.updates", ">> Updating the state of \"%s\" to \'%s\'...",
                        availableQuery.first.filename().string().c_str(), AppliedFileEntry::StateConvert(availableQuery.second).c_str());

                    UpdateState(updateName, availableQuery.second);
                }

                TC_LOG_DEBUG("sql.updates", ">> Update is already applied and matches the hash \'%s\'.", hash.substr(0, 7).c_str());

                applied.erase(iter);
                continue;
            }
        }

        uint32 speed = 0;
        AppliedFileEntry const file = { updateName, hash, availableQuery.second, 0 };

        switch (mode)
        {
            case MODE_APPLY:
                speed = Apply(availableQuery.first);
                [[fallthrough]];
            case MODE_REHASH:
                UpdateEntry(file, speed);
                break;
        }

        if (iter != applied.end())
            applied.erase(iter);

        if (mode == MODE_APPLY)
            ++importedUpdates;
    }

    // Applied module files are never orphans: their module may only be absent here (removed, disabled, or another process
    // with a different modules/ set). Keeping the rows means it does not run again when it comes back.
    for (auto itr = applied.begin(); itr != applied.end();)
    {
        if (IsModuleUpdateName(itr->first))
        {
            TC_LOG_DEBUG("sql.updates", ">> Module update '%s' is applied but not present now, kept.", itr->first.c_str());
            itr = applied.erase(itr);
        }
        else
            ++itr;
    }

    // Cleanup up orphaned entries (if enabled)
    if (!applied.empty())
    {
        bool const doCleanup = (cleanDeadReferencesMaxCount < 0) || (applied.size() <= static_cast<size_t>(cleanDeadReferencesMaxCount));

        for (auto const& entry : applied)
        {
            TC_LOG_WARN("sql.updates", ">> The file \'%s\' was applied to the database, but is missing in" \
                " your update directory now!", entry.first.c_str());

            if (doCleanup)
                TC_LOG_INFO("sql.updates", "Deleting orphaned entry \'%s\'...", entry.first.c_str());
        }

        if (doCleanup)
            CleanUp(applied);
        else
        {
            TC_LOG_ERROR("sql.updates", "Cleanup is disabled! There were %zu dirty files applied to your database, " \
                "but they are now missing in your source directory!", applied.size());
        }
    }

    return UpdateResult(importedUpdates, countRecentUpdates, countArchivedUpdates);
}

uint32 UpdateFetcher::Apply(Path const& path) const
{
    using Time = std::chrono::high_resolution_clock;

    // Benchmark query speed
    auto const begin = Time::now();

    // Update database
    _applyFile(path);

    // Return the time it took the query to apply
    return uint32(std::chrono::duration_cast<std::chrono::milliseconds>(Time::now() - begin).count());
}

void UpdateFetcher::UpdateEntry(AppliedFileEntry const& entry, uint32 const speed) const
{
    std::string const update = "REPLACE INTO `updates` (`name`, `hash`, `state`, `speed`) VALUES (\"" +
        entry.name + "\", \"" + entry.hash + "\", \'" + entry.GetStateAsString() + "\', " + std::to_string(speed) + ")";

    // Update database
    _apply(update);
}

void UpdateFetcher::RenameEntry(std::string const& from, std::string const& to) const
{
    // Delete the target if it exists
    {
        std::string const update = "DELETE FROM `updates` WHERE `name`=\"" + to + "\"";

        // Update database
        _apply(update);
    }

    // Rename
    {
        std::string const update = "UPDATE `updates` SET `name`=\"" + to + "\" WHERE `name`=\"" + from + "\"";

        // Update database
        _apply(update);
    }
}

void UpdateFetcher::CleanUp(AppliedFileStorage const& storage) const
{
    if (storage.empty())
        return;

    std::stringstream update;
    size_t remaining = storage.size();

    update << "DELETE FROM `updates` WHERE `name` IN(";

    for (auto const& entry : storage)
    {
        update << "\"" << entry.first << "\"";
        if ((--remaining) > 0)
            update << ", ";
    }

    update << ")";

    // Update database
    _apply(update.str());
}

void UpdateFetcher::UpdateState(std::string const& name, State const state) const
{
    std::string const update = Trinity::StringFormat(R"(UPDATE `updates` SET `state`='%s' WHERE `name`="%s")", AppliedFileEntry::StateConvert(state), name);

    // Update database
    _apply(update);
}

bool UpdateFetcher::PathCompare::operator()(LocaleFileEntry const& left, LocaleFileEntry const& right) const
{
    return left.first.filename().string() < right.first.filename().string();
}
