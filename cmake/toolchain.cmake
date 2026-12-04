set(CMAKE_SYSTEM_NAME Generic)
set(CMAKE_SYSTEM_PROCESSOR ARM)

set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)

set(CMAKE_ARM_COMPILATION 1)

# TOOLCHAIN (the ARM GCC install folder) comes from the preset.
include(${CMAKE_CURRENT_LIST_DIR}/host.cmake)

set(TOOLCHAIN_PREFIX "arm-none-eabi-")

# Set the toolchain tools
set(CMAKE_C_COMPILER   "${TOOLCHAIN}/bin/${TOOLCHAIN_PREFIX}gcc${HOST_EXE_SUFFIX}")
set(CMAKE_CXX_COMPILER "${TOOLCHAIN}/bin/${TOOLCHAIN_PREFIX}g++${HOST_EXE_SUFFIX}")
set(CMAKE_ASM_COMPILER "${TOOLCHAIN}/bin/${TOOLCHAIN_PREFIX}gcc${HOST_EXE_SUFFIX}")

set(CMAKE_OBJCOPY      "${TOOLCHAIN}/bin/${TOOLCHAIN_PREFIX}objcopy${HOST_EXE_SUFFIX}")
set(CMAKE_SIZE         "${TOOLCHAIN}/bin/${TOOLCHAIN_PREFIX}size${HOST_EXE_SUFFIX}")
set(CMAKE_OBJDUMP      "${TOOLCHAIN}/bin/${TOOLCHAIN_PREFIX}objdump${HOST_EXE_SUFFIX}")
set(CMAKE_NM           "${TOOLCHAIN}/bin/${TOOLCHAIN_PREFIX}nm${HOST_EXE_SUFFIX}")

set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)

# General c
add_compile_options(-Wno-psabi) # fix note: parameter passing for argument of type 'std::pair<float, float>' when C++17 is enabled changed to match C++14 in GCC 10.1
add_compile_options(-fmessage-length=0 -fsigned-char -ffunction-sections -fdata-sections -fno-common)
add_compile_options(-fabi-version=0)

# Linker options
add_link_options(-Xlinker --gc-sections --specs=nano.specs --specs=nosys.specs)
add_link_options(-Wl,--print-memory-usage)