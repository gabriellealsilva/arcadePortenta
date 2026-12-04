
set(ST_DRIVERS_STM32H7XX_SRC_CM7 ${HAL_CM7_SRC})
set(ST_DRIVERS_STM32H7XX_SRC_CM4 ${HAL_CM4_SRC})
set(ST_DRIVERS_STM32H7XX_INCLUDES ${HAL_DRIVERS_INCLUDES})

# Platform-independent CPS-1 core, compiled by both the emulator and the
# firmware. FIRMWARE_SRC / EMULATION_SRC hold the target-only files.
set(SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/core/Cps1System.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/core/GameLayouts.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/core/CpsBConfig.cpp
)

# CM7 runs the 68k emulation, so it gets the core. CM4 (sound, planned) has
# no Musashi and needs none of the core yet.
set(VIDEOGAME_SOURCES_CM7
    ${SOURCES}
    ${FIRMWARE_SRC}
)

set(VIDEOGAME_SOURCES_CM4
    ${FIRMWARE_SRC}
)

set(SYSTEM_SOURCES_CM7
    ${ST_DRIVERS_STM32H7XX_SRC_CM7}
)

set(SYSTEM_SOURCES_CM4
    ${ST_DRIVERS_STM32H7XX_SRC_CM4}
)

set(EMULATOR_SOURCES
    ${SOURCES}
    ${EMULATION_SRC}
)

set(VIDEOGAME_DEFINES
    ${FIRMWARE_DEFINES}
)

set(VIDEOGAME_DEFINES_CM7
    ${VIDEOGAME_DEFINES}
    CORE_CM7
)

set(VIDEOGAME_DEFINES_CM4
    ${VIDEOGAME_DEFINES}
    CORE_CM4
)

set(INCLUDE_DIRECTORIES
    ${FIRMWARE_INCLUDES}
    ${CMAKE_SOURCE_DIR}/Drivers
)

set(VIDEOGAME_INCLUDE_DIRECTORIES
    ${INCLUDE_DIRECTORIES}
)

set(EMULATOR_INCLUDE_DIRECTORIES
    ${INCLUDE_DIRECTORIES}
    ${EMULATION_INCLUDES}
)

set(EMULATOR_DEFINES
    ${EMULATOR_MAIN_DEFINES}
)

set(VIDEOGAME_SYSTEM_INCLUDE_DIRECTORIES
    ${ST_DRIVERS_STM32H7XX_INCLUDES}
)

set(CM7_LINKER_SCRIPTS
    ${CMAKE_SOURCE_DIR}/Hardware/Portenta/CPS1/Memory/stm32h747xx_flash_CM7.ld
    ${CMAKE_SOURCE_DIR}/Hardware/Portenta/CPS1/Memory/stm32h747xx_sram1_CM7.ld)

set(CM4_LINKER_SCRIPTS 
    ${CMAKE_SOURCE_DIR}/Hardware/Portenta/CPS1/Memory/stm32h747xx_flash_CM4.ld
    ${CMAKE_SOURCE_DIR}/Hardware/Portenta/CPS1/Memory/stm32h747xx_sram2_CM4.ld)

set(VIDEOGAME_NAME Portenta_CM7_CPS1)

if (CMAKE_CROSSCOMPILING)


    add_console(${VIDEOGAME_NAME} "${VIDEOGAME_SOURCES_CM7}" "${SYSTEM_SOURCES_CM7}" ${CM7_LINKER_SCRIPTS} "cps1-cm7")
    target_link_libraries(${VIDEOGAME_NAME} PRIVATE ${FIRMWARE_LINK_LIBS_CM7} lib::portenta::cps1::cm7 musashi)
    target_link_options(${VIDEOGAME_NAME} PRIVATE -Wl,--defsym=FLASHSIZE=2048K,--defsym=BOOTLOADERBLOCKSIZE=256K)
    target_compile_definitions(${VIDEOGAME_NAME} PRIVATE ${VIDEOGAME_DEFINES_CM7} USE_BOOTLOADER) # Debug and Release uses a bootloader
    target_include_directories(${VIDEOGAME_NAME} PRIVATE .)
    target_include_directories(${VIDEOGAME_NAME} PRIVATE ${VIDEOGAME_INCLUDE_DIRECTORIES})
    target_include_directories(${VIDEOGAME_NAME} SYSTEM PRIVATE
        ${VIDEOGAME_SYSTEM_INCLUDE_DIRECTORIES}
        $<TARGET_PROPERTY:musashi,INTERFACE_INCLUDE_DIRECTORIES>)




    set(VIDEOGAME_NAME Portenta_CM4_CPS1)

    add_console(${VIDEOGAME_NAME} "${VIDEOGAME_SOURCES_CM4}" "${SYSTEM_SOURCES_CM4}" ${CM4_LINKER_SCRIPTS} "cps1-cm4")
    target_link_libraries(${VIDEOGAME_NAME} PRIVATE ${FIRMWARE_LINK_LIBS_CM4} lib::portenta::cps1::cm4)
    target_link_options(${VIDEOGAME_NAME} PRIVATE -Wl,--defsym=FLASHSIZE=2048K,--defsym=BOOTLOADERBLOCKSIZE=256K)
    target_compile_definitions(${VIDEOGAME_NAME} PRIVATE ${VIDEOGAME_DEFINES_CM4} USE_BOOTLOADER) # Debug and Release uses a bootloader
    target_include_directories(${VIDEOGAME_NAME} PRIVATE .)
    target_include_directories(${VIDEOGAME_NAME} PRIVATE ${VIDEOGAME_INCLUDE_DIRECTORIES})
    target_include_directories(${VIDEOGAME_NAME} SYSTEM PRIVATE ${VIDEOGAME_SYSTEM_INCLUDE_DIRECTORIES})

else ()

    set(VIDEOGAME_NAME CPS-1)

    add_executable(Emulator-${VIDEOGAME_NAME} ${EMULATOR_SOURCES})
    target_link_libraries(Emulator-${VIDEOGAME_NAME} PRIVATE
        ${EMULATOR_MAIN_LINK_LIBS}
        ${EMULATOR_DISPLAY_LINK_LIBS}
        musashi)
    target_compile_definitions(Emulator-${VIDEOGAME_NAME} PRIVATE
        ${EMULATOR_DEFINES}
        STM32H747xx
        "ROMS_PATH=\"${ROMS_BASE_PATH}/cps1\"")
    target_include_directories(Emulator-${VIDEOGAME_NAME} PRIVATE .)
    target_include_directories(Emulator-${VIDEOGAME_NAME} PRIVATE ${EMULATOR_INCLUDE_DIRECTORIES})
    # Suppress warnings from third-party headers (SDL3, Musashi).
    target_include_directories(Emulator-${VIDEOGAME_NAME} SYSTEM PRIVATE
        $<TARGET_PROPERTY:SDL3::SDL3,INTERFACE_INCLUDE_DIRECTORIES>
        $<TARGET_PROPERTY:musashi,INTERFACE_INCLUDE_DIRECTORIES>)

    add_custom_command(TARGET Emulator-${VIDEOGAME_NAME} POST_BUILD
        COMMAND ${CMAKE_COMMAND} -E copy_if_different
            $<TARGET_RUNTIME_DLLS:Emulator-${VIDEOGAME_NAME}>
            $<TARGET_FILE_DIR:Emulator-${VIDEOGAME_NAME}>
        COMMAND_EXPAND_LISTS
        COMMENT "Copying runtime DLLs"
    )

    install(
       TARGETS Emulator-${VIDEOGAME_NAME}
       DESTINATION bin/cps1
    )

endif ()
