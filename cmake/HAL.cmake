# ---------------------------------------------------------------------------
# ST HAL + CMSIS for the STM32H747 firmware
#
# Fetched as pinned CPM packages (sources only, no CMake targets). The tags
# below match the files the firmware was built with before (issue #61).
# Host builds do not need them, so nothing is downloaded there.
# ---------------------------------------------------------------------------
if (NOT CMAKE_CROSSCOMPILING)
    return()
endif ()

CPMAddPackage(
    NAME stm32h7_hal
    GIT_REPOSITORY "https://github.com/STMicroelectronics/stm32h7xx-hal-driver.git"
    GIT_TAG v1.11.6
    GIT_SHALLOW TRUE
    DOWNLOAD_ONLY YES
)

CPMAddPackage(
    NAME stm32h7_cmsis_device
    GIT_REPOSITORY "https://github.com/STMicroelectronics/cmsis-device-h7.git"
    GIT_TAG v1.10.7
    GIT_SHALLOW TRUE
    DOWNLOAD_ONLY YES
)

CPMAddPackage(
    NAME cmsis_core
    GIT_REPOSITORY "https://github.com/STMicroelectronics/cmsis-core.git"
    GIT_TAG v5.9.0_20250520
    GIT_SHALLOW TRUE
    DOWNLOAD_ONLY YES
)

set(HAL_SRC_DIR ${stm32h7_hal_SOURCE_DIR}/Src)

set (STARTUP_STM32H747XX_CM4  ${CMAKE_SOURCE_DIR}/Hardware/Portenta/CPS1/CM4/startup_stm32h747xx_CM4.s)
set (STARTUP_STM32H747XX_CM7  ${CMAKE_SOURCE_DIR}/Hardware/Portenta/CPS1/CM7/startup_stm32h747xx_CM7.s)

set(HAL_DRIVERS_COMMON_SRC
    ${HAL_SRC_DIR}/stm32h7xx_hal_cortex.c
    ${HAL_SRC_DIR}/stm32h7xx_hal_tim.c
    ${HAL_SRC_DIR}/stm32h7xx_hal_tim_ex.c
    ${HAL_SRC_DIR}/stm32h7xx_hal_pwr.c
    ${HAL_SRC_DIR}/stm32h7xx_hal_pwr_ex.c
    ${HAL_SRC_DIR}/stm32h7xx_hal_rcc.c
    ${HAL_SRC_DIR}/stm32h7xx_hal_rcc_ex.c
    ${HAL_SRC_DIR}/stm32h7xx_hal_flash.c
    ${HAL_SRC_DIR}/stm32h7xx_hal_flash_ex.c
    ${HAL_SRC_DIR}/stm32h7xx_hal_gpio.c
    ${HAL_SRC_DIR}/stm32h7xx_hal_hsem.c
    ${HAL_SRC_DIR}/stm32h7xx_hal_dma.c
    ${HAL_SRC_DIR}/stm32h7xx_hal_dma_ex.c
    ${HAL_SRC_DIR}/stm32h7xx_hal_mdma.c
    ${HAL_SRC_DIR}/stm32h7xx_hal.c
    ${HAL_SRC_DIR}/stm32h7xx_hal_i2c.c
    ${HAL_SRC_DIR}/stm32h7xx_hal_i2c_ex.c
    ${HAL_SRC_DIR}/stm32h7xx_hal_exti.c
)

set(HAL_DRIVERS_INCLUDES
    ${stm32h7_hal_SOURCE_DIR}/Inc
    ${stm32h7_hal_SOURCE_DIR}/Inc/Legacy
    ${stm32h7_cmsis_device_SOURCE_DIR}/Include
    ${cmsis_core_SOURCE_DIR}/Include
)

set(HAL_CM7_SRC
${HAL_DRIVERS_COMMON_SRC}
${HAL_SRC_DIR}/stm32h7xx_hal_uart.c
${HAL_SRC_DIR}/stm32h7xx_hal_uart_ex.c
${HAL_SRC_DIR}/stm32h7xx_hal_sd.c
${HAL_SRC_DIR}/stm32h7xx_hal_sd_ex.c
${HAL_SRC_DIR}/stm32h7xx_ll_sdmmc.c
${HAL_SRC_DIR}/stm32h7xx_hal_qspi.c
${HAL_SRC_DIR}/stm32h7xx_hal_dma2d.c
${STARTUP_STM32H747XX_CM7}
)

set(HAL_CM4_SRC
${HAL_DRIVERS_COMMON_SRC}
${HAL_SRC_DIR}/stm32h7xx_hal_i2s.c
${STARTUP_STM32H747XX_CM4}
)
