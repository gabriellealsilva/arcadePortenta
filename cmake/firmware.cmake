# ---------------------------------------------------------------------------
# CM7 firmware sources
# ---------------------------------------------------------------------------
set(FIRMWARE_SRC
    ${CMAKE_SOURCE_DIR}/Firmware/Loop/mainFirmware.cpp
    ${CMAKE_SOURCE_DIR}/Firmware/Loop/HardwareLog.cpp
)

set(FIRMWARE_INCLUDES
    ${CMAKE_SOURCE_DIR}/Firmware
)

set(FIRMWARE_DEFINES
    USE_HAL_DRIVER
)

set(FIRMWARE_LINK_LIBS_CM7
    hal::stm32h747::cm7
)

set(FIRMWARE_LINK_LIBS_CM4
    hal::stm32h747::cm4
)


# ---------------------------------------------------------------------------
# PC emulator (SDL3) sources
# ---------------------------------------------------------------------------
set(EMULATION_SRC
    ${CMAKE_SOURCE_DIR}/Firmware/Emulation/main.cpp
    ${CMAKE_SOURCE_DIR}/Firmware/Emulation/FilesystemRomSource.cpp
    ${CMAKE_SOURCE_DIR}/Firmware/Emulation/RomAssembler.cpp
    ${CMAKE_SOURCE_DIR}/Firmware/Emulation/CommandLine.cpp
    ${CMAKE_SOURCE_DIR}/Firmware/Emulation/GameSession.cpp
    ${CMAKE_SOURCE_DIR}/Firmware/Emulation/SdlDisplay.cpp
    ${CMAKE_SOURCE_DIR}/Firmware/Emulation/Snapshot.cpp
    ${CMAKE_SOURCE_DIR}/Firmware/Emulation/EmulatorLog.cpp
    ${CMAKE_SOURCE_DIR}/Videogame/CPS-1/core/Cps1System.cpp
    ${CMAKE_SOURCE_DIR}/Videogame/CPS-1/core/GameLayouts.cpp
    ${CMAKE_SOURCE_DIR}/Videogame/CPS-1/core/CpsBConfig.cpp
)

set(EMULATION_INCLUDES
    ${CMAKE_SOURCE_DIR}/Firmware/Emulation
    ${CMAKE_SOURCE_DIR}/Videogame/CPS-1
)

set(EMULATOR_DEFINES
    EMULATION
)

set(EMULATOR_MAIN_DEFINES
    ${EMULATOR_DEFINES}
    USE_SDL
)

set(EMULATOR_MAIN_LINK_LIBS
    SDL3::SDL3
)
