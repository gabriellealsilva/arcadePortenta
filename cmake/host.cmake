# ---------------------------------------------------------------------------
# Host (build machine) specific values, in one place.
#
# Install paths come from CMakePresets.json as cache variables; the defaults
# below are only fallbacks. Included by toolchain.cmake (before project())
# and by the root CMakeLists.txt, so it must only set variables.
# ---------------------------------------------------------------------------
include_guard(GLOBAL)

if(CMAKE_HOST_WIN32)
    set(HOST_EXE_SUFFIX ".exe")
    set(HOST_PATH_SEPARATOR ";")
else()
    set(HOST_EXE_SUFFIX "")
    set(HOST_PATH_SEPARATOR ":")
endif()

# C compiler that builds tools which run on the build machine during the
# build (m68kmake). In the cross build CMake's own compiler is the ARM one.
find_program(HOST_C_COMPILER
    NAMES gcc cc
    DOC "Host C compiler for build-time tools (set it in the preset)"
)

# STM32CubeMX install folder: holds its bundled Java (jre/) and the launcher.
if(CI_CUBEMX)
    set(CUBEMX_DEFAULT_DIR "/usr/local/STMicroelectronics/STM32Cube/STM32CubeMX")
elseif(CMAKE_HOST_WIN32)
    file(TO_CMAKE_PATH "$ENV{LOCALAPPDATA}/Programs/STM32CubeMX" CUBEMX_DEFAULT_DIR)
else()
    set(CUBEMX_DEFAULT_DIR "$ENV{HOME}/STM32CubeMX")
endif()

set(CUBEMX_DIR "${CUBEMX_DEFAULT_DIR}" CACHE PATH "STM32CubeMX install folder")

# CPM download cache: one copy of each CPM package (and of CPM itself),
# shared by all build folders and presets and kept when build/ is deleted.
# The repo-local .cpm-cache/ (git-ignored) is the default; a CPM_SOURCE_CACHE
# environment variable or -DCPM_SOURCE_CACHE=<dir> overrides it.
if(NOT DEFINED CPM_SOURCE_CACHE AND NOT DEFINED ENV{CPM_SOURCE_CACHE})
    set(CPM_SOURCE_CACHE "${CMAKE_SOURCE_DIR}/.cpm-cache" CACHE PATH "CPM package download cache")
endif()
