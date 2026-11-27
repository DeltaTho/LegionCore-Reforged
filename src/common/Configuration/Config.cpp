/*
 * Copyright (C) 2008-2012 TrinityCore <http://www.trinitycore.org/>
 * Copyright (C) 2005-2009 MaNGOS <http://getmangos.com/>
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

#include <algorithm>
#include <filesystem>
#include <map>
#include <mutex>
#include <boost/property_tree/ptree.hpp>
#include <boost/property_tree/ini_parser.hpp>
#include "Config.h"
#include "Log.h"

namespace bpt = boost::property_tree;

namespace
{
    std::string _filename;
    std::vector<std::string> _args;
    std::vector<std::string> _additionalFiles;
    std::vector<std::string> _moduleConfigDirs;
    boost::property_tree::ptree _config;
    std::mutex _configLock;

    bool LoadFile(std::string const& file, bpt::ptree& fullTree, std::string& error)
    {
        try
        {
            read_ini(file, fullTree);
        }
        catch (bpt::ini_parser::ini_parser_error const& e)
        {
            if (e.line() == 0)
                error = e.message() + " (" + e.filename() + ")";
            else
                error = e.message() + " (" + e.filename() + ":" + std::to_string(e.line()) + ")";
            return false;
        }

        return true;
    }

    // Additional files: the keys of every [section] (the section name does not matter) and keys written before any section
    void MergeFile(bpt::ptree& config, bpt::ptree const& fullTree)
    {
        for (bpt::ptree::value_type const& entry : fullTree)
        {
            if (entry.second.empty())
            {
                if (!entry.second.data().empty())
                    config.put_child(bpt::ptree::path_type(entry.first, '/'), entry.second);
                continue;
            }

            for (bpt::ptree::value_type const& child : entry.second)
                config.put_child(bpt::ptree::path_type(child.first, '/'), child.second);
        }
    }

    // <name>.conf.dist first (defaults), then <name>.conf (overrides), ordered by name. dist without conf -> defaultsOnly.
    // An entry that cannot be read (e.g. a file name the code page cannot represent) is logged and skipped.
    std::vector<std::string> CollectModuleConfigFiles(std::string const& dir, std::vector<std::string>* defaultsOnly)
    {
        namespace fs = std::filesystem;
        std::vector<std::string> files;

        std::error_code ec;
        if (!fs::is_directory(dir, ec))
            return files;

        std::map<std::string, std::pair<bool, bool>> configs; // <name>.conf -> (has .dist, has .conf)
        for (fs::directory_iterator itr(dir, ec), end; !ec && itr != end; itr.increment(ec))
        {
            try
            {
                std::error_code fileEc;
                if (!itr->is_regular_file(fileEc))
                    continue;

                std::string name = itr->path().filename().string();
                std::string const dist = ".conf.dist";
                std::string const conf = ".conf";
                if (name.size() > dist.size() && name.compare(name.size() - dist.size(), dist.size(), dist) == 0)
                    configs[name.substr(0, name.size() - 5)].first = true;
                else if (name.size() > conf.size() && name.compare(name.size() - conf.size(), conf.size(), conf) == 0)
                    configs[name].second = true;
            }
            catch (std::exception const& e)
            {
                TC_LOG_ERROR("server.loading", "A file in module config directory %s could not be read, skipped: %s", dir.c_str(), e.what());
            }
        }

        fs::path const base(dir);
        for (auto const& [name, has] : configs)
        {
            if (has.first)
                files.push_back((base / (name + ".dist")).generic_string());
            if (has.second)
                files.push_back((base / name).generic_string());
            else if (defaultsOnly)
                defaultsOnly->push_back(name);
        }

        return files;
    }
}

bool ConfigMgr::LoadInitial(std::string file, std::vector<std::string> args, std::string& error)
{
    std::lock_guard<std::mutex> lock(_configLock);

    _filename = std::move(file);
    _args = std::move(args);
    _additionalFiles.clear();
    _moduleConfigDirs.clear();

    bpt::ptree fullTree;
    if (!LoadFile(_filename, fullTree, error))
        return false;

    if (fullTree.empty())
    {
        error = "empty file (" + _filename + ")";
        return false;
    }

    // Since we're using only one section per config file, we skip the section and have direct property access
    _config = fullTree.begin()->second;

    return true;
}

bool ConfigMgr::LoadAdditionalFile(std::string file, bool keepOnReload, std::string& error)
{
    bpt::ptree fullTree;
    if (!LoadFile(file, fullTree, error))
        return false;

    std::lock_guard<std::mutex> lock(_configLock);

    MergeFile(_config, fullTree);

    if (keepOnReload)
        _additionalFiles.push_back(std::move(file));

    return true;
}

void ConfigMgr::LoadModuleConfigDir(std::string const& dir)
{
    std::vector<std::string> defaultsOnly;
    std::vector<std::string> files = CollectModuleConfigFiles(dir, &defaultsOnly);

    {
        std::lock_guard<std::mutex> lock(_configLock);
        _moduleConfigDirs.push_back(dir);
    }

    for (std::string const& file : files)
    {
        std::string error;
        if (LoadAdditionalFile(file, false, error))
            TC_LOG_INFO("server.loading", "Loaded module config %s", file.c_str());
        else
            TC_LOG_ERROR("server.loading", "Error in module config file: %s", error.c_str());
    }

    for (std::string const& name : defaultsOnly)
        TC_LOG_INFO("server.loading", "Module config %s not found in %s, using the defaults from %s.dist", name.c_str(), dir.c_str(), name.c_str());
}

ConfigMgr* ConfigMgr::instance()
{
    static ConfigMgr instance;
    return &instance;
}

// Builds the whole tree first (main file, additional files, module config dirs) and swaps it in at the end. A broken main
// or additional file fails the reload and leaves the running configuration untouched; a broken module config file is
// logged and skipped, as at startup.
bool ConfigMgr::Reload(std::string& error)
{
    std::string filename;
    std::vector<std::string> additionalFiles;
    std::vector<std::string> moduleConfigDirs;
    {
        std::lock_guard<std::mutex> lock(_configLock);
        filename = _filename;
        additionalFiles = _additionalFiles;
        moduleConfigDirs = _moduleConfigDirs;
    }

    bpt::ptree fullTree;
    if (!LoadFile(filename, fullTree, error))
        return false;

    if (fullTree.empty())
    {
        error = "empty file (" + filename + ")";
        return false;
    }

    bpt::ptree config = fullTree.begin()->second;

    for (std::string const& file : additionalFiles)
    {
        bpt::ptree additionalTree;
        if (!LoadFile(file, additionalTree, error))
            return false;

        MergeFile(config, additionalTree);
    }

    // Module configs: a broken file is logged and skipped, as at startup, so it cannot block reloading everything else
    for (std::string const& dir : moduleConfigDirs)
    {
        for (std::string const& file : CollectModuleConfigFiles(dir, nullptr))
        {
            bpt::ptree additionalTree;
            std::string fileError;
            if (!LoadFile(file, additionalTree, fileError))
            {
                TC_LOG_ERROR("server.loading", "Error in module config file: %s", fileError.c_str());
                continue;
            }

            MergeFile(config, additionalTree);
        }
    }

    std::lock_guard<std::mutex> lock(_configLock);
    _config = std::move(config);
    return true;
}

std::string ConfigMgr::GetStringDefault(std::string const& name, const std::string& def)
{
    auto value = _config.get<std::string>(bpt::ptree::path_type(name, '/'), def);
    value.erase(std::remove(value.begin(), value.end(), '"'), value.end());
    return value;
}

bool ConfigMgr::GetBoolDefault(std::string const& name, bool def)
{
    try
    {
        auto val = _config.get<std::string>(bpt::ptree::path_type(name, '/'));
        val.erase(std::remove(val.begin(), val.end(), '"'), val.end());
        return (val == "true" || val == "TRUE" || val == "yes" || val == "YES" || val == "1");
    }
    catch (std::exception const& /*ex*/)
    {
        return def;
    }
}

int ConfigMgr::GetIntDefault(std::string const& name, int def)
{
    return _config.get<int>(bpt::ptree::path_type(name, '/'), def);
}

float ConfigMgr::GetFloatDefault(std::string const& name, float def)
{
    return _config.get<float>(bpt::ptree::path_type(name, '/'), def);
}

std::string const& ConfigMgr::GetFilename()
{
    std::lock_guard<std::mutex> lock(_configLock);
    return _filename;
}

std::vector<std::string> const& ConfigMgr::GetArguments() const
{
    return _args;
}

std::vector<std::string> ConfigMgr::GetKeysByString(std::string const& name)
{
    std::lock_guard<std::mutex> lock(_configLock);

    std::vector<std::string> keys;
    for (const auto& child : _config)
        if (child.first.compare(0, name.length(), name) == 0)
            keys.push_back(child.first);

    return keys;
}

