# Pimoroni Pico Plus 2 hardware port

This repository supports exactly two Pico SDK boards:

| Installed module | `PICO_BOARD` | Firmware label |
|---|---|---|
| Pimoroni Pico Plus 2 | `pimoroni_pico_plus2_rp2350` | `pico_plus_2` |
| Pimoroni Pico Plus 2 W | `pimoroni_pico_plus2_w_rp2350` | `pico_plus_2_w` |

The non-W board is the CMake default, but release and validation builds must
always pass `-DPICO_BOARD=...` explicitly. Other Pico and RP2350 boards are
rejected at configure time so a plausible-looking UF2 cannot silently use the
wrong flash geometry.

## Official hardware facts

Pimoroni documents both boards as RP2350B Pico-form-factor modules with 16 MiB
QSPI flash and 8 MiB PSRAM. Pico SDK 2.3.0 describes that flash and PSRAM,
selects GPIO 47 for PSRAM chip select, and identifies the boards as RP2350B.
The W definition additionally owns GPIO 23, 24, 25, and 29 for the CYW43 radio.
The non-W definition routes its optional SP/CE connector through GPIO 32–36.
Neither internal group overlaps a PicoCalc signal.

Primary references:

- [Pimoroni Pico Plus 2 product and schematic](https://shop.pimoroni.com/products/pimoroni-pico-plus-2)
- [Pimoroni Pico Plus 2 W product and schematic](https://shop.pimoroni.com/products/pimoroni-pico-plus-2-w)
- [Pico SDK 2.3.0 Pico Plus 2 board definition](https://github.com/raspberrypi/pico-sdk/blob/2.3.0/src/boards/include/boards/pimoroni_pico_plus2_rp2350.h)
- [Pico SDK 2.3.0 Pico Plus 2 W board definition](https://github.com/raspberrypi/pico-sdk/blob/2.3.0/src/boards/include/boards/pimoroni_pico_plus2_w_rp2350.h)
- [ClockworkPi PicoCalc mainboard schematic](https://github.com/clockworkpi/PicoCalc/blob/master/clockwork_Mainboard_V2.0_Schematic.pdf)

## PicoCalc signal map

Both boards retain the normal GPIO 0–29 positions on their 40-pin Pico
footprint. `src/platform/board_config.h` is the single firmware source of truth
for these connections:

| Peripheral | Interface | GPIOs |
|---|---|---|
| Keyboard/PMU controller | I2C1 | SDA 6, SCL 7 |
| 320×320 LCD | PIO0 SPI | SCK 10, MOSI 11, CS 13, DC 14, reset 15 |
| SD card | SPI0 | MISO 16, CS 17, SCK 18, MOSI 19, detect 22 |
| Stereo speaker | PWM | left 26, right 27 |

The PicoCalc keyboard controller owns LCD backlight and system shutdown. The W
radio is not initialized or linked by this firmware. The non-W board's SP/CE
interface is not used.

## Flash and PSRAM

The build consumes the SDK board definition's `PICO_FLASH_SIZE_BYTES`; it does
not override it. Calculator state is stored in the final 256 KiB, beginning at
flash offset `0x00fc0000` on these 16 MiB boards. A firmware image that grows
into that region refuses state operations. State from the old 4 MiB Pico 2 W
build lived at a different offset and is not migrated.

The 8 MiB PSRAM is present and reserved correctly by the SDK, but is not used.
HP48GX PicoCalc 2.0.0 already fits in the RP2350's internal SRAM, and avoiding
a new allocator/cache dependency keeps this hardware port behaviorally aligned
with the validated upstream emulator.

## Build commands

```sh
export PICO_SDK_PATH=/full/path/to/pico-sdk-2.3.0
git submodule update --init --recursive

./build.sh pico-plus-2 /full/path/to/gxrom-p.zip
./build.sh pico-plus-2-w /full/path/to/gxrom-r.zip
```

For ROM-free or release validation builds, use
`tools/validate_cross_builds.sh` as described in `docs/VALIDATION.md`.

## Compatibility risks and physical checks

- Board-labeled UF2 files are intentionally separate. Flash only the file that
  matches the installed module, even if two builds happen to compare equal.
- Pimoroni uses USB-C and adds connectors/components that differ mechanically
  from a Raspberry Pi Pico 2 W. Inspect case, header, and connector clearance
  before applying power; do not force the module into the PicoCalc.
- The untested failure modes are physical: LCD signaling at 25 MHz, keyboard
  startup and PMU shutdown, SD-card signal integrity, PWM speaker levels, USB
  access, and module clearance. Host and cross-build tests cannot certify them.
- Wi-Fi/Bluetooth on Pico Plus 2 W and SP/CE wireless accessories on Pico Plus
  2 are outside the 2.0.0 feature set and remain disabled.
- A future Pico SDK board-definition flash-size change is treated as a build
  error until this layout is reviewed again.
