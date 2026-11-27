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
    <name>.cmake            optional, included after the "modules" target exists
    CMakeLists.txt          optional, included the same way
    README.md
```

## Loader naming
The directory name with dashes turned into underscores, wrapped in `Add...Scripts()`:
`mod-individual-progression` -> `void Addmod_individual_progressionScripts();`
The generated `ModulesLoader.cpp` (build directory, `build/modules/gen_modulesloader/`) calls every loader from
`AddModulesScripts()`, which the worldserver runs right after the core's `AddScripts()`, in the same static script context.
The loader registers the module's scripts (`new MyWorldScript();` ...), as a script folder's loader does.

## Adding a module
1. Clone or create it as `modules/mod-<name>/` (its own repository).
2. Put the loader in `src/` (see Loader naming). A module without files in `src/` is skipped by the build.
3. Build (below). CMake re-runs by itself when a module or a source file in one is added or removed.
4. Install the worldserver, copy `conf/*.conf.dist` to the server's `modules\` folder (see Config) and restart.

To disable a module, rename its directory to start with `_` (e.g. `_mod-foo`) and rebuild. Directories starting with
`_` or `.` are skipped by the build and by the SQL updater.

## Config
- Files: `conf/<file>.conf.dist` in the module. The build copies them to `build/bin/<config>/modules/`; on the server they
  go in `modules\` next to `worldserver.conf` (the worldserver looks in `<directory of worldserver.conf>/modules/`).
- Load order, after `worldserver.conf`: for every `<file>.conf.dist`, ordered by file name, the `.dist` (defaults) and then
  `<file>.conf` if it exists (overrides). A `.conf` without `.dist` loads too. So a `.conf` only needs the keys it changes.
- Log lines (`server.loading`, right after the banner): `Loaded module config <path>` for each file;
  `Module config <file>.conf not found in <dir>, using the defaults from <file>.conf.dist` when there is no `.conf`;
  `Error in module config file: <error>` for a file that does not parse (startup goes on without that file's keys).
  No `modules\` folder: nothing is logged.
- Format: the same ini format as `worldserver.conf`. The section name does not matter (`[worldserver]` is the convention)
  and keys before a section are read too. All files share the one key space of `worldserver.conf`: a later file wins
  for the same key, and a module key with the name of a core key overrides it. Prefix every key with the module's name
  (`IndividualProgression.Enable`). A key written twice in one file is a parse error, as in `worldserver.conf`.
- Read values with `sConfigMgr->GetBoolDefault("MyModule.Key", default)` etc.
- `.reload config` re-reads `worldserver.conf`, then scans `modules\` again (a newly added `.conf` is picked up). The new
  values replace the old ones only when every file parses; if one fails, the reload fails ("World settings reload fail")
  and all old values stay. Values a module caches at startup only change if the module reads them again.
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
  `modules/` or `sql/<db>` is silent.
- Naming: file names must be unique across the core (`sql/updates/`, `sql/old/`) and all modules; a duplicate name stops
  the update ("Duplicate filename ...") and the worldserver does not start. Use the core's date prefix and put the module
  name in the file name: `YYYY_MM_DD_NN_<module>[_<what>].sql`, e.g. `2026_11_27_00_individual_progression.sql`.
- Order: core and module files of one database are applied in one pass, sorted by file name, so the date prefix decides
  where a module file runs among core files. On an existing database every file not yet in `updates` runs on the next
  start, whatever its date.
- Applied once: each file is recorded in `updates` (name, hash, state RELEASED) and not run again. If its content
  changes, it is applied again (`Updates.Redundancy = 1`), as core updates are.
- Write module SQL so it can run again without harm (`CREATE TABLE IF NOT EXISTS`, `DELETE` before `INSERT`, or
  `REPLACE`); see Removal.
- Module SQL must not change rows that zone-port or core SQL owns (same tables and keys as `sql/updates/world`). Keep to
  the module's own tables and its own id ranges; check overlaps the way the upstream merge does before adding SQL that
  touches shared tables.
- Removal: when a module is removed or disabled, its files stop being found. Its rows in `updates` then count as
  orphans: the updater logs `The file '<name>' was applied to the database, but is missing in your update directory
  now!` for each. With `Updates.CleanDeadRefMaxCount` (default 3) it deletes those rows only when the total number of
  orphans (core and modules together) is at most that value; otherwise it logs `Cleanup is disabled! ...` and keeps
  them. Neither case stops startup. If the rows were deleted and the module comes back, its files run again as new
  files, which is harmless only for re-runnable SQL. Tables or rows the module created are never removed by the core.

## Build
- Option `MODULES` (default `ON`). `-DMODULES=OFF` skips this folder; the worldserver is then built as before, without
  module scripts or module configs. Module SQL is still found by the updater (it does not depend on the option) as long
  as the module directory is there.
- Build command (VS 2022, from the core checkout; plain `-m` runs out of memory on the precompiled headers, and in Git Bash
  `/m` gets mangled, so use the dash form):
  `cmake --build build --config RelWithDebInfo --target worldserver -- -m:2 -p:CL_MPCount=16`
- Module sources link the `game` library and use the scripts' precompiled header (`ScriptPCH.h`) when `USE_SCRIPTPCH`
  is on, so they include core headers the way scripts do.

## Hook policy
Module code reaches the core only through ScriptMgr hooks (`WorldScript`, `PlayerScript`, `ConditionScript`, ...).
When a module needs a hook that does not exist:
- Add one generic hook per need: the virtual in `src/server/game/Scripting/ScriptMgr.h`, the dispatcher in
  `ScriptMgr.cpp`, and one call site in the core. No module-specific code in the core.
- Use AzerothCore's name and signature where AzerothCore has the same hook, so module logic ports over easily.
- Record each hook (script class, call site, which module needs it, state) in the hook ledger in
  `internal notes plan.md`.
- Keep modules static; dynamic script reload (`ScriptReloadMgr`) is not tested with modules.
