# This file is part of the TrinityCore Project. See AUTHORS file for Copyright information
#
# This file is free software; as a special exception the author gives
# unlimited permission to copy and/or distribute it, with or without
# modifications, as long as this notice is preserved.
#
# This program is distributed in the hope that it will be useful, but
# WITHOUT ANY WARRANTY, to the extent permitted by law; without even the
# implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

# Modules: every directory modules/<name>/ (its own repository, ignored by the core)
# is built statically into the "modules" library, which is linked into the worldserver.
#
#   modules/<name>/src/**            *.cpp/*.h, collected recursively
#   modules/<name>/src/..._loader.cpp exports void Add<name>Scripts(), dashes in <name>
#                                    become underscores: mod-foo-bar -> Addmod_foo_barScripts()
#   modules/<name>/<name>.cmake      optional, included after the target exists (AzerothCore style)
#   modules/<name>/CMakeLists.txt    optional, included the same way
#   modules/<name>/conf/*.conf.dist  copied to <worldserver dir>/modules/ with each worldserver build, and installed
#
# Directories whose name starts with "_" or "." are skipped (e.g. _disabled).
# The generated ModulesLoader.cpp defines AddModulesScripts() and lives in the build directory.

message("")

# CONFIGURE_DEPENDS: the build re-runs CMake when a module (or a module source file) is added or removed.
file(GLOB MODULES_CANDIDATES LIST_DIRECTORIES true CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/*")
list(SORT MODULES_CANDIDATES)

set(MODULES_LIST "")
set(MODULES_SOURCES "")
set(MODULES_INCLUDES "")
set(MODULES_CONFIGS "")
set(TRINITY_MODULES_FORWARD_DECL "")
set(TRINITY_MODULES_INVOKE "")

foreach(MODULE_PATH ${MODULES_CANDIDATES})
  if(NOT IS_DIRECTORY "${MODULE_PATH}")
    continue()
  endif()
  get_filename_component(MODULE_NAME "${MODULE_PATH}" NAME)
  if(MODULE_NAME MATCHES "^[_.]")
    continue()
  endif()

  unset(MODULE_SOURCES)
  if(IS_DIRECTORY "${MODULE_PATH}/src")
    file(GLOB_RECURSE MODULE_SOURCES_WATCH CONFIGURE_DEPENDS "${MODULE_PATH}/src/*")
    CollectSourceFiles("${MODULE_PATH}/src" MODULE_SOURCES)
    CollectIncludeDirectories("${MODULE_PATH}/src" MODULES_INCLUDES)
  endif()
  if(NOT MODULE_SOURCES)
    message(STATUS "Module ${MODULE_NAME}: no sources in src/, skipped")
    continue()
  endif()

  list(APPEND MODULES_LIST ${MODULE_NAME})
  file(GLOB MODULE_CONFIGS CONFIGURE_DEPENDS "${MODULE_PATH}/conf/*.conf.dist")
  list(APPEND MODULES_CONFIGS ${MODULE_CONFIGS})
  list(APPEND MODULES_SOURCES ${MODULE_SOURCES})

  string(REPLACE "-" "_" MODULE_LOADER_NAME "${MODULE_NAME}")
  set(TRINITY_MODULES_FORWARD_DECL "${TRINITY_MODULES_FORWARD_DECL}void Add${MODULE_LOADER_NAME}Scripts();\n")
  set(TRINITY_MODULES_INVOKE "${TRINITY_MODULES_INVOKE}    Add${MODULE_LOADER_NAME}Scripts();\n")
endforeach()

message("* Modules configuration (static):")
if(MODULES_LIST)
  foreach(MODULE_NAME ${MODULES_LIST})
    message("    +- ${MODULE_NAME}")
  endforeach()
else()
  message("    (none)")
endif()

set(MODULES_LOADER "${CMAKE_CURRENT_BINARY_DIR}/gen_modulesloader/ModulesLoader.cpp")
configure_file("${CMAKE_CURRENT_SOURCE_DIR}/ModulesLoader.cpp.in.cmake" "${MODULES_LOADER}" @ONLY)

GroupSources(${CMAKE_CURRENT_SOURCE_DIR})
source_group("Generated" FILES "${MODULES_LOADER}")

add_library(modules STATIC
  ModulesLoader.h
  "${MODULES_LOADER}"
  ${MODULES_SOURCES})

target_link_libraries(modules
  PRIVATE
    trinity-core-interface
  PUBLIC
    game)

target_include_directories(modules
  PUBLIC
    ${CMAKE_CURRENT_SOURCE_DIR}
  PRIVATE
    ${MODULES_INCLUDES})

set_target_properties(modules
  PROPERTIES
    FOLDER "server")

# Same precompiled header as the scripts library: module sources then see the core headers
# exactly as scripts do (some core headers rely on what the PCH pulls in first).
if(USE_SCRIPTPCH)
  add_cxx_pch(modules "${CMAKE_SOURCE_DIR}/src/server/scripts/ScriptPCH.h")
endif()

# Optional per-module CMake hooks, run with the "modules" target in scope.
foreach(MODULE_NAME ${MODULES_LIST})
  include("${CMAKE_CURRENT_SOURCE_DIR}/${MODULE_NAME}/${MODULE_NAME}.cmake" OPTIONAL)
  include("${CMAKE_CURRENT_SOURCE_DIR}/${MODULE_NAME}/CMakeLists.txt" OPTIONAL)
endforeach()

# Hook into the worldserver: link the library and enable the AddModulesScripts() call.
if(TARGET worldserver)
  target_link_libraries(worldserver PRIVATE modules)
  target_compile_definitions(worldserver PRIVATE TRINITY_WITH_MODULES)

  # Module config defaults go to modules/ next to the worldserver (and worldserver.conf.dist); a .conf is never written.
  if(MODULES_CONFIGS)
    # A custom target: add_custom_command(TARGET worldserver) only works in the directory that created worldserver, and
    # $<TARGET_FILE_DIR:worldserver> here would make a dependency cycle. Windows: bin/<config> (platform/win/settings.cmake).
    set(MODULES_CONFIGS_DIR "${CMAKE_RUNTIME_OUTPUT_DIRECTORY}")
    if(NOT MODULES_CONFIGS_DIR)
      set(MODULES_CONFIGS_DIR "${CMAKE_BINARY_DIR}/bin")
    endif()
    add_custom_target(modules_configs
      COMMAND ${CMAKE_COMMAND} -E make_directory "${MODULES_CONFIGS_DIR}/modules"
      COMMAND ${CMAKE_COMMAND} -E copy_if_different ${MODULES_CONFIGS} "${MODULES_CONFIGS_DIR}/modules/"
      COMMENT "Copying module config defaults (*.conf.dist)")
    set_target_properties(modules_configs PROPERTIES FOLDER "server")
    add_dependencies(worldserver modules_configs)
    if(UNIX)
      install(FILES ${MODULES_CONFIGS} DESTINATION "${CONF_DIR}/modules")
    elseif(WIN32)
      install(FILES ${MODULES_CONFIGS} DESTINATION "${CMAKE_INSTALL_PREFIX}/modules")
    endif()
  endif()
endif()

message("")
