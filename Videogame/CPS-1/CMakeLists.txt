# Platform-independent CPS-1 core, compiled by the emulator and the CM7.
# CM4 (sound, planned) has no Musashi and needs none of the core yet.
set(CORE_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/core/Cps1System.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/core/GameLayouts.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/core/CpsBConfig.cpp
)

set(COMMON_INCLUDES
    ${CMAKE_CURRENT_SOURCE_DIR}
    ${CMAKE_SOURCE_DIR}/Firmware
    ${CMAKE_SOURCE_DIR}/Drivers
)

if (CMAKE_CROSSCOMPILING)

    # Portenta firmware, one ELF per core
    set(FIRMWARE_SOURCES
        ${CMAKE_SOURCE_DIR}/Firmware/Loop/mainFirmware.cpp
        ${CMAKE_SOURCE_DIR}/Firmware/Loop/HardwareLog.cpp
    )

    set(CM7_LINKER_SCRIPTS
        ${CMAKE_SOURCE_DIR}/Hardware/Portenta/CPS1/Memory/stm32h747xx_flash_CM7.ld
        ${CMAKE_SOURCE_DIR}/Hardware/Portenta/CPS1/Memory/stm32h747xx_sram1_CM7.ld)

    set(CM4_LINKER_SCRIPTS
        ${CMAKE_SOURCE_DIR}/Hardware/Portenta/CPS1/Memory/stm32h747xx_flash_CM4.ld
        ${CMAKE_SOURCE_DIR}/Hardware/Portenta/CPS1/Memory/stm32h747xx_sram2_CM4.ld)

    set(EXE_NAME Portenta_CM7_CPS1)
    add_mcu_executable(${EXE_NAME} "${CORE_SOURCES};${FIRMWARE_SOURCES}" "${HAL_CM7_SRC}" ${CM7_LINKER_SCRIPTS} "cps1-cm7")
    target_link_libraries(${EXE_NAME} PRIVATE hal::stm32h747::cm7 lib::portenta::cps1::cm7)
    target_link_musashi(${EXE_NAME})
    target_link_options(${EXE_NAME} PRIVATE -Wl,--defsym=FLASHSIZE=2048K,--defsym=BOOTLOADERBLOCKSIZE=256K)
    target_compile_definitions(${EXE_NAME} PRIVATE USE_HAL_DRIVER CORE_CM7 USE_BOOTLOADER) # Debug and Release use a bootloader
    target_include_directories(${EXE_NAME} PRIVATE ${COMMON_INCLUDES})
    target_include_directories(${EXE_NAME} SYSTEM PRIVATE ${HAL_DRIVERS_INCLUDES})

    set(EXE_NAME Portenta_CM4_CPS1)
    add_mcu_executable(${EXE_NAME} "${FIRMWARE_SOURCES}" "${HAL_CM4_SRC}" ${CM4_LINKER_SCRIPTS} "cps1-cm4")
    target_link_libraries(${EXE_NAME} PRIVATE hal::stm32h747::cm4 lib::portenta::cps1::cm4)
    target_link_options(${EXE_NAME} PRIVATE -Wl,--defsym=FLASHSIZE=2048K,--defsym=BOOTLOADERBLOCKSIZE=256K)
    target_compile_definitions(${EXE_NAME} PRIVATE USE_HAL_DRIVER CORE_CM4 USE_BOOTLOADER) # Debug and Release use a bootloader
    target_include_directories(${EXE_NAME} PRIVATE ${COMMON_INCLUDES})
    target_include_directories(${EXE_NAME} SYSTEM PRIVATE ${HAL_DRIVERS_INCLUDES})

else ()

    # PC emulator (SDL3)
    set(EMULATION_SOURCES
        ${CMAKE_SOURCE_DIR}/Firmware/Emulation/main.cpp
        ${CMAKE_SOURCE_DIR}/Firmware/Emulation/FilesystemRomSource.cpp
        ${CMAKE_SOURCE_DIR}/Firmware/Emulation/RomAssembler.cpp
        ${CMAKE_SOURCE_DIR}/Firmware/Emulation/CommandLine.cpp
        ${CMAKE_SOURCE_DIR}/Firmware/Emulation/GameSession.cpp
        ${CMAKE_SOURCE_DIR}/Firmware/Emulation/SdlDisplay.cpp
        ${CMAKE_SOURCE_DIR}/Firmware/Emulation/Snapshot.cpp
        ${CMAKE_SOURCE_DIR}/Firmware/Emulation/EmulatorLog.cpp
    )

    set(EXE_NAME Emulator-CPS-1)
    add_executable(${EXE_NAME} ${CORE_SOURCES} ${EMULATION_SOURCES})
    target_link_libraries(${EXE_NAME} PRIVATE SDL3::SDL3)
    target_link_musashi(${EXE_NAME})
    target_compile_definitions(${EXE_NAME} PRIVATE
        EMULATION
        USE_SDL
        STM32H747xx
        "ROMS_PATH=\"${CMAKE_SOURCE_DIR}/ROMS/cps1\"")
    target_include_directories(${EXE_NAME} PRIVATE
        ${COMMON_INCLUDES}
        ${CMAKE_SOURCE_DIR}/Firmware/Emulation)
    # Suppress warnings from third-party headers (SDL3).
    target_include_directories(${EXE_NAME} SYSTEM PRIVATE
        $<TARGET_PROPERTY:SDL3::SDL3,INTERFACE_INCLUDE_DIRECTORIES>)

    add_custom_command(TARGET ${EXE_NAME} POST_BUILD
        COMMAND ${CMAKE_COMMAND} -E copy_if_different
            $<TARGET_RUNTIME_DLLS:${EXE_NAME}>
            $<TARGET_FILE_DIR:${EXE_NAME}>
        COMMAND_EXPAND_LISTS
        COMMENT "Copying runtime DLLs"
    )

    install(
       TARGETS ${EXE_NAME}
       DESTINATION bin/cps1
    )

endif ()
