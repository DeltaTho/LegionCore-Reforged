# Modules

Each directory here is a module: its own git repository, ignored by the core repository (`/modules/*` in
`.gitignore`; only this README, `CMakeLists.txt`, `ModulesLoader.cpp.in.cmake` and `ModulesLoader.h` belong to the core).
CMake option `MODULES` (default `ON`) builds them statically into the worldserver. Custom features go here; zone-port SQL
that fixes blizzlike content stays in `sql/updates/`.

```
modules/
  mod-<name>/
    src/                    *.cpp/*.h, collected recursively
      ..._loader.cpp        defines void Addmod_<name>Scripts()
    sql/world/ sql/characters/ sql/auth/ sql/hotfixes/
    conf/mod_<name>.conf.dist
    <name>.cmake            optional, included after the "modules" target exists (see Build)
    CMakeLists.txt          optional, included the same way
    README.md
```

## Loader naming
The directory name made a C identifier (CMake `string(MAKE_C_IDENTIFIER)`: every character other than a letter, digit
or `_` becomes `_`, and a name starting with a digit gets a leading `_`), wrapped in `Add...Scripts()`:
`mod-individual-progression` -> `void Addmod_individual_progressionScripts();`
Two modules that map to the same loader name (`mod-foo` and `mod_foo`) stop the CMake configure with an error.
The generated `ModulesLoader.cpp` (build directory, `build/modules/gen_modulesloader/`) calls every loader from
`AddModulesScripts()`, which the worldserver runs right after the core's `AddScripts()`, in the same static script context.
The loader registers the module's scripts (`new MyWorldScript();` ...), as a script folder's loader does.

## Adding a module
1. Clone or create it as `modules/mod-<name>/` (its own repository).
2. Put the loader in `src/` (see Loader naming). A module without `.c`/`.cc`/`.cpp` files in `src/` is skipped by the
   build (headers alone do not count).
3. Build (below). CMake re-runs by itself when a module or a source file in one is added or removed.
4. Install the worldserver, copy `conf/*.conf.dist` to the server's `modules\` folder (see Config) and restart.

To disable a module, rename its directory to start with `_` (e.g. `_mod-foo`) and rebuild. Directories starting with
`_` or `.` are skipped by the build and by the SQL updater.

## Config
- Files: `conf/<file>.conf.dist` in the module. File names must be unique across modules (two modules with the same
  `.conf.dist` name stop the configure). Each worldserver build first removes every `*.conf.dist` from
  `build/bin/<config>/modules/` and then copies the current ones there, so a removed module's defaults do not stay; a
  `.conf` there is left alone. On the server they go in `modules\` next to `worldserver.conf` (the worldserver looks in
  `<directory of worldserver.conf>/modules/`). The install script only adds and updates `.dist` files: delete the
  `.dist` of a removed module from the server's `modules\` by hand.
- Load order, after `worldserver.conf`: for every `<file>.conf.dist`, ordered by file name, the `.dist` (defaults) and then
  `<file>.conf` if it exists (overrides). A `.conf` without `.dist` loads too. So a `.conf` only needs the keys it changes.
- Log lines (`server.loading`, right after the banner): `Loaded module config <path>` for each file;
  `Module config <file>.conf not found in <dir>, using the defaults from <file>.conf.dist` when there is no `.conf`;
  `Error in module config file: <error>` for a file that does not parse (that file is skipped, startup goes on).
  A file name that cannot be read is logged and skipped. No `modules\` folder: nothing is logged.
- Format: the same ini format as `worldserver.conf`. The section name does not matter (`[worldserver]` is the convention)
  and keys before a section are read too. All files share the one key space of `worldserver.conf`: a later file wins
  for the same key, and a module key with the name of a core key overrides it. Prefix every key with the module's name
  (`IndividualProgression.Enable`). A key written twice in one file is a parse error, as in `worldserver.conf`.
- Read values with `sConfigMgr->GetBoolDefault("MyModule.Key", default)` etc.
- `.reload config` re-reads `worldserver.conf`, then scans `modules\` again (a newly added `.conf` is picked up). A module
  file that does not parse is logged and skipped, as at startup (its keys fall back to the `.dist`, or to the code's
  default), and the rest is reloaded. If `worldserver.conf` itself does not parse, the reload fails ("World settings
  reload fail") and all old values stay, as before. Values a module caches at startup only change if the module reads
  them again.
- Install: `Install-RelWithDebInfo.ps1` copies only the `.conf.dist` files (proposed version:
  `internal notes Install-RelWithDebInfo.ps1.proposed`); a `.conf` is never written by the build or install.

## SQL
- Directories: `sql/world`, `sql/characters`, `sql/auth`, `sql/hotfixes` (the folder names of `sql/updates/`). Files in
  them (`*.sql`, subfolders included) are applied by the normal updater pass of that database, as if the directory were
  a RELEASED `updates_include` entry. Nothing is written to `updates_include`; do not add rows for module directories
  there (the files would then be found twice and the updater stops on the duplicate names).
- The updater finds them under `<SourceDirectory>/modules/`. `SourceDirectory` in `worldserver.conf` (and
  `bnetserver.conf`, for `sql/auth` if the bnetserver updates the auth database) must be the core checkout the server
  was built from, e.g. `C:/LegionCore-Reforged`; when it is empty, the source path compiled in at build time
  is used. A module must sit in that checkout's `modules/` for its SQL to apply.
- Each directory found logs `>> Including module SQL directory "<path>".` under `Updating <db> database...`. A missing
  `modules/` or `sql/<db>` is silent. A module SQL directory that cannot be read is logged and skipped as a whole.
- Recorded name: an applied module file is stored in `updates`.`name` as `modules/<module directory>/<file name>`
  (e.g. `modules/mod-individual-progression/2026_11_27_00_individual_progression.sql`); core files keep their bare file
  name. The whole name must fit `varchar(200)`; a longer one stops the update.
- Naming: file names must be unique across the core (`sql/updates/`, `sql/old/`) and all modules; a duplicate name stops
  the update ("Duplicate filename ...") and the worldserver does not start. Use the core's date prefix and put the module
  name in the file name: `YYYY_MM_DD_NN_<module>[_<what>].sql`, e.g. `2026_11_27_00_individual_progression.sql`.
- Order: core and module files of one database are applied in one pass, sorted by file name, so the date prefix decides
  where a module file runs among core files. On an existing database every file not yet in `updates` runs on the next
  start, whatever its date.
- Applied once: each file is recorded in `updates` (state RELEASED) and not run again. If its content changes, it is
  applied again (`Updates.Redundancy = 1`), as core updates are. Keeping module SQL re-runnable (`CREATE TABLE IF NOT
  EXISTS`, `DELETE` before `INSERT`, `REPLACE`) is still recommended for that case and for manual re-runs.
- Module SQL must not change rows that zone-port or core SQL owns (same tables and keys as `sql/updates/world`). Keep to
  the module's own tables and its own id ranges; check overlaps the way the upstream merge does before adding SQL that
  touches shared tables. It must not be a byte-for-byte copy of a core update either.
- Removal: rows named `modules/...` are never treated as orphans. When a module is removed or disabled (`_mod-...`), or
  another process updates the same database with a different `modules/` set, its rows stay in `updates`, are not
  counted against `Updates.CleanDeadRefMaxCount`, and are not deleted, so the dead-reference cleanup of core files works
  exactly as without modules. When the module comes back, its applied files do not run again. Renaming a module
  directory is caught as a rename (same content): the rows are renamed, nothing re-runs. Renames are never matched
  between core and module files. The flip side: a file that a module drops for good keeps its row until it is deleted by
  hand (`DELETE FROM updates WHERE name = 'modules/<module>/<file>'`). Tables or rows a module created are never removed
  by the core.

## Build
- Option `MODULES` (default `ON`). `-DMODULES=OFF` skips this folder; the worldserver is then built as before, without
  module scripts or module configs. Module SQL is still found by the updater (it does not depend on the option) as long
  as the module directory is there.
- Build command (VS 2022, from the core checkout; plain `-m` runs out of memory on the precompiled headers, and in Git Bash
  `/m` gets mangled, so use the dash form):
  `cmake --build build --config RelWithDebInfo --target worldserver -- -m:2 -p:CL_MPCount=16`
- Module sources link the `game` library and use the scripts' precompiled header (`ScriptPCH.h`) when `USE_SCRIPTPCH`
  is on, so they include core headers the way scripts do.
- A module's optional `<name>.cmake` / `CMakeLists.txt` is `include()`d in the scope of `modules/`: there
  `CMAKE_CURRENT_SOURCE_DIR` is `modules/`, so use `CMAKE_CURRENT_LIST_DIR` for the module's own directory. It can add to
  the `modules` target (`target_sources`, `target_link_libraries`, ...). Do not call `cmake_minimum_required()` or
  `project()` in it; that would change policies for the whole folder.

## Hook policy
Module code reaches the core only through ScriptMgr hooks (`WorldScript`, `PlayerScript`, `ConditionScript`, ...).
When a module needs a hook that does not exist:
- Add one generic hook per need: the virtual in `src/server/game/Scripting/ScriptMgr.h`, the dispatcher in
  `ScriptMgr.cpp`, and one call site in the core. No module-specific code in the core.
- Use AzerothCore's name and signature where AzerothCore has the same hook, so module logic ports over easily.
- Record each hook (script class, call site, which module needs it, state) in the hook ledger in
  `internal notes plan.md`.
- Keep modules static; dynamic script reload (`ScriptReloadMgr`) is not tested with modules.
