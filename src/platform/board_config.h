#pragma once

/*
 * Hardware boundary for the dedicated Pimoroni Pico Plus 2 port.
 *
 * The PicoCalc signals below use the standard 40-pin Pico footprint shared by
 * both supported Pimoroni boards. Board-integrated flash, PSRAM, and wireless
 * pins remain owned by the Pico SDK board definition and are not repurposed.
 */

#include "pico.h"

#if defined(PIMORONI_PICO_PLUS2_RP2350)
#define HP48_BOARD_NAME "Pimoroni Pico Plus 2"
#elif defined(PIMORONI_PICO_PLUS2_W_RP2350)
#define HP48_BOARD_NAME "Pimoroni Pico Plus 2 W"
#else
#error "Select pimoroni_pico_plus2_rp2350 or pimoroni_pico_plus2_w_rp2350"
#endif

#if !defined(PICO_RP2350A) || PICO_RP2350A
#error "This port requires the RP2350B-based Pimoroni Pico Plus 2 family"
#endif

#if !defined(PICO_FLASH_SIZE_BYTES) || PICO_FLASH_SIZE_BYTES != (16 * 1024 * 1024)
#error "The supported Pimoroni board definition must provide 16 MiB flash"
#endif

#if !defined(PICO_PSRAM_SIZE_BYTES) || PICO_PSRAM_SIZE_BYTES != (8 * 1024 * 1024)
#error "The supported Pimoroni board definition must describe 8 MiB PSRAM"
#endif

/* ClockworkPi PicoCalc mainboard connections. */
#define PICOCALC_KBD_I2C i2c1
#define PICOCALC_KBD_SDA_GPIO 6u
#define PICOCALC_KBD_SCL_GPIO 7u

#define PICOCALC_LCD_PIO pio0
#define PICOCALC_LCD_SCK_GPIO 10u
#define PICOCALC_LCD_MOSI_GPIO 11u
#define PICOCALC_LCD_CS_GPIO 13u
#define PICOCALC_LCD_DC_GPIO 14u
#define PICOCALC_LCD_RST_GPIO 15u

#define PICOCALC_SD_SPI spi0
#define PICOCALC_SD_MISO_GPIO 16u
#define PICOCALC_SD_CS_GPIO 17u
#define PICOCALC_SD_SCK_GPIO 18u
#define PICOCALC_SD_MOSI_GPIO 19u
#define PICOCALC_SD_DETECT_GPIO 22u

#define PICOCALC_AUDIO_LEFT_GPIO 26u
#define PICOCALC_AUDIO_RIGHT_GPIO 27u

/*
 * The emulator currently fits in internal SRAM and deliberately leaves the
 * board's PSRAM unused. The SDK still owns QMI chip select GPIO 47.
 */
