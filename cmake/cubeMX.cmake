# STM32CubeMX runs headless from its own bundled Java. CUBEMX_DIR and
# HOST_EXE_SUFFIX come from host.cmake.
set(CubeMXCommand "${CUBEMX_DIR}/jre/bin/java${HOST_EXE_SUFFIX}")
set(CubeMXParam "${CUBEMX_DIR}/STM32CubeMX${HOST_EXE_SUFFIX}")

if(CI_CUBEMX)
    # CI has no display: run CubeMX inside a virtual X server.
    set(CubeMXCommand xvfb-run --server-args=/"-screen 0 1280x800x24/" ${CubeMXCommand})
endif()
