cmake_minimum_required(VERSION 4.3)
project(Tome
        VERSION 0.1.0
        LANGUAGES C CXX
)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

option(TOME_DEV_TOOLS          "Build developer tools (ImGui panels, DebugDraw, hot reload)" ON)
option(TOME_PROFILING          "Enable the Tracy profiler"                                   OFF)
option(TOME_WARNINGS_AS_ERRORS "Treat compiler warnings as errors"                           OFF)
option(TOME_ODR_CHECK          "Fail the LTO link on ODR violations (GCC)"                   OFF)
option(BUILD_TESTING           "Build the unit tests"                                        ON)

set(TOME_SANITIZER "" CACHE STRING "Sanitizers for -fsanitize= (e.g. address,undefined or thread), empty = none")

list(APPEND CMAKE_MODULE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/cmake")
include(Warnings)
include(TomeModule)
include(Dependencies)

if(BUILD_TESTING)
    enable_testing()
endif()

add_subdirectory(engine)
add_subdirectory(gameplay)
add_subdirectory(games/TempleOfMadness)