cmake_minimum_required(VERSION 3.22)

# Configure and build with the presets in CMakePresets.json (see AGENTS.md section 4).

# Define cross compile compiler (gcc), need to be defined before project
if (TOOLCHAIN)
    set(CMAKE_TOOLCHAIN_FILE ${CMAKE_SOURCE_DIR}/cmake/toolchain.cmake)
endif ()

# builds with toolchain (CMAKE_CROSSCOMPILING), don´t set CMAKE_BUILD_TYPE
if (NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE "Debug")
endif ()

project(Arcade-Portenta LANGUAGES C CXX ASM)

set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

option(ASAN "compile and link with address sanitizer" OFF )

# Language standards: C++23, GNU/C 23
set(CMAKE_C_STANDARD 23)
set(CMAKE_CXX_STANDARD 23)

message("Cross Compiling is " ${CMAKE_CROSSCOMPILING})
message("CMAKE_BUILD_TYPE is " ${CMAKE_BUILD_TYPE})
message("ASAN is " ${ASAN})

include(cmake/host.cmake)
include(cmake/get_cpm.cmake)
include(cmake/consoles.cmake)
include(cmake/cubeMx.cmake)
include(cmake/firmware.cmake)
include(cmake/HAL.cmake)
include(cmake/stm32.cmake)

if (NOT CMAKE_CROSSCOMPILING)
    find_package(SDL3 REQUIRED CONFIG)

    set(ROMS_BASE_PATH "${CMAKE_SOURCE_DIR}/ROMS")
endif ()

# Strict warnings apply to our own code and to Musashi, but not to SDL3 above.
include(cmake/cpp.cmake)

# Musashi 68000 core (CPM package, INTERFACE library)
include(cmake/musashi.cmake)

# IOC / hardware pin config (STM32CubeMX generated)
add_subdirectory(Hardware/Portenta/CPS1)
add_subdirectory(Videogame/CPS-1)

# Smoke test: verify core targets build cleanly
if (CMAKE_CROSSCOMPILING)
    add_custom_target(
        smoke_builds
        DEPENDS Portenta_CM7_CPS1 Portenta_CM4_CPS1
    )
else()
    add_custom_target(
        smoke_builds
        DEPENDS Emulator-CPS-1
    )
endif()
