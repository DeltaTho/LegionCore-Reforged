# Modules

Each directory here is a module: its own git repository, ignored by the core repository.
CMake option `MODULES` (default `ON`) builds them statically into the worldserver.

```
modules/
  mod-<name>/
    src/                    *.cpp/*.h, collected recursively
      ..._loader.cpp        defines void Addmod_<name>Scripts()
    sql/world/ sql/characters/ sql/auth/ sql/hotfixes/
    conf/mod_<name>.conf.dist
    <name>.cmake            optional, included after the "modules" target exists
    README.md
```

## Loader naming
The directory name with dashes turned into underscores, wrapped in `Add...Scripts()`:
`mod-individual-progression` -> `void Addmod_individual_progressionScripts();`
The generated `ModulesLoader.cpp` (build directory) calls every loader from `AddModulesScripts()`,
which the worldserver runs right after the core's `AddScripts()`, in the same static script context.

## Rules
- Directories starting with `_` or `.` are skipped (rename to `_mod-foo` to disable a module).
- Adding or removing a module, or a source file in one, re-runs CMake automatically on the next build.
- Module SQL and config loading come with later milestones (M2, M3).
