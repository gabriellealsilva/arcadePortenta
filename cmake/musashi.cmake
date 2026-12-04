# ---------------------------------------------------------------------------
# Musashi 68000 core
#
# Exposed as an INTERFACE library: every target that links it compiles the
# Musashi sources with its own flags (CM7, host emulator, any future core).
# Link it with target_link_musashi(<target>), not target_link_libraries.
#
# The opcode tables (m68kops.c/h) are generated once by m68kmake and shared by
# every consumer.
# ---------------------------------------------------------------------------

# Upstream has no tags: pin a commit for reproducible builds.
CPMAddPackage(
    NAME m68000
    GIT_REPOSITORY "https://github.com/kstenerud/Musashi.git"
    GIT_TAG 313ebf1bd9f4d0d93341eb5ce21fd8a119e9dbdd
)

set(MUSASHI_SRC "${m68000_SOURCE_DIR}")
set(MUSASHI_GEN "${CMAKE_BINARY_DIR}/musashi-gen")
file(MAKE_DIRECTORY "${MUSASHI_GEN}")

set(MUSASHI_SOURCES
    "${MUSASHI_SRC}/m68kcpu.c"
    "${MUSASHI_SRC}/softfloat/softfloat.c"
    "${MUSASHI_GEN}/m68kops.c"
)

if(CMAKE_CROSSCOMPILING)
    # m68kmake must run on the BUILD HOST: compile and run it at configure time
    # with the host C compiler (HOST_C_COMPILER, host.cmake), before the ARM
    # build starts.
    if(NOT HOST_C_COMPILER)
        message(FATAL_ERROR "No host C compiler found: set HOST_C_COMPILER in the preset")
    endif()

    set(M68KMAKE_EXE "${MUSASHI_GEN}/m68kmake${HOST_EXE_SUFFIX}")

    # Prepend the compiler's own bin dir so its runtime DLLs are found
    # even when the cross-compile preset doesn't add it to PATH.
    get_filename_component(HOST_COMPILER_DIR "${HOST_C_COMPILER}" DIRECTORY)
    set(HOST_TOOL_PATH "${HOST_COMPILER_DIR}${HOST_PATH_SEPARATOR}$ENV{PATH}")

    execute_process(
        COMMAND "${CMAKE_COMMAND}" -E env "PATH=${HOST_TOOL_PATH}"
            "${HOST_C_COMPILER}" -w "${MUSASHI_SRC}/m68kmake.c" -o "${M68KMAKE_EXE}"
        RESULT_VARIABLE compile_result
    )
    if(compile_result)
        message(FATAL_ERROR "Failed to compile m68kmake with ${HOST_C_COMPILER}")
    endif()

    execute_process(
        COMMAND "${CMAKE_COMMAND}" -E env "PATH=${HOST_TOOL_PATH}"
            "${M68KMAKE_EXE}" "${MUSASHI_GEN}" "${MUSASHI_SRC}/m68k_in.c"
        RESULT_VARIABLE gen_result
    )
    if(gen_result)
        message(FATAL_ERROR "m68kmake failed to generate opcode tables")
    endif()

    add_custom_target(musashi_gen)
else()
    # Host build: m68kmake is built with the same toolchain as everything else.
    add_executable(m68kmake EXCLUDE_FROM_ALL "${MUSASHI_SRC}/m68kmake.c")
    target_compile_options(m68kmake PRIVATE -w)

    add_custom_command(
        OUTPUT  "${MUSASHI_GEN}/m68kops.h" "${MUSASHI_GEN}/m68kops.c"
        COMMAND m68kmake "${MUSASHI_GEN}" "${MUSASHI_SRC}/m68k_in.c"
        DEPENDS m68kmake "${MUSASHI_SRC}/m68k_in.c"
        COMMENT "Generating Musashi 68k opcode tables"
    )

    add_custom_target(musashi_gen DEPENDS "${MUSASHI_GEN}/m68kops.h" "${MUSASHI_GEN}/m68kops.c")
endif()

add_library(musashi INTERFACE)
target_sources(musashi INTERFACE ${MUSASHI_SOURCES})
target_include_directories(musashi SYSTEM INTERFACE "${MUSASHI_SRC}" "${MUSASHI_GEN}")

# Link Musashi into <target>. Source-file properties are scoped to a
# directory, so -w (no warnings in third-party code) is set in the directory
# of the consuming target, and the opcode tables are generated before it builds.
function(target_link_musashi target)
    target_link_libraries(${target} PRIVATE musashi)
    add_dependencies(${target} musashi_gen)
    set_source_files_properties(${MUSASHI_SOURCES}
        TARGET_DIRECTORY ${target}
        PROPERTIES COMPILE_OPTIONS -w
    )
endfunction()
