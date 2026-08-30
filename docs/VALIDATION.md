# Validation contract

This port keeps the HP48GX PicoCalc 2.0.0 validation discipline for **both**
Pimoroni targets. Passing one board never substitutes for the other.

## 2.0.0 Pimoroni-port validation status

The project owner physically validated a Pimoroni Pico Plus 2 with an HP 48GX
revision-P ROM on 2026-08-30. Both board targets and both supported ROM
revisions passed the deterministic host/cross-build gates. A separate physical
Pico Plus 2 W pass, and any additional physical revision-R pass, remain to be
recorded; those combinations are not claimed as hardware-validated.

## Public, ROM-free checks

```sh
git submodule update --init --recursive
./tests/run_host_tests.sh
PICO_SDK_PATH=/full/path/to/pico-sdk-2.3.0 \
  tools/validate_cross_builds.sh
```

The first command covers the emulator core, input contexts and chords, object
transfer, Port 1/2 persistence, realtime pacing, display queue, sound timing,
power sequencing, battery protocol, Python tools, and tracked-file ROM
hygiene. The cross-build command builds each board twice with a fixed build
time and requires byte-for-byte deterministic ROM-free UF2 output.
`validate_cross_builds.sh` also exports the same value as `SOURCE_DATE_EPOCH`
so Pico SDK binary-info metadata is reproducible across calendar dates.

## Private exact-ROM checks

Keep the HP ROM and every ROM-bearing output outside Git. Then run:

```sh
PICO_SDK_PATH=/full/path/to/pico-sdk-2.3.0 \
  HP48_BUILD_UNIX_TIME=1700000000 \
  tools/validate_cross_builds.sh \
    /private/path/to/gxrom-p.zip /private/path/to/gxrom-r.zip
```

For each board and supplied supported revision, this builds the private image
twice, compares those builds, inserts the same ROM into the fresh ROM-free
template, and requires the injected UF2 to equal the direct ROM-bearing build
byte for byte. Supplying one ROM is supported for focused development, but a
release validates both P and R. All private outputs stay under the ignored
`build-validation/` tree.

Build the exact-ROM harness with
`tests/build_rom_boot_smoke.sh build-validation/exact-rom/rom_boot_smoke`, then
validate each exact unpacked revision-P and revision-R ROM with:

- the base boot and RPL round-trip smoke profiles;
- CAS, matrix, multi-function 2D plotting, and parametric 3D plotting through
  `--calculator-profile`;
- Android 2.01 through `--library-profile android` and the documented Port 1
  setup;
- 1st Demo for graphics and calculator-generated audio;
- the Pac Man GX, Frog48, WarioLandHP 2.0/3.1, Phoenix, Tetris, AstroNUT, and
  other success/known-failure profiles recorded in `docs/GAME_TESTS.md`.

Every capture directory must start empty and be selected with
`HP48_CAPTURE_DIR`. Preserve `frames.csv`, `audio-edges.csv`, and
profile-specific `markers.csv`. Build and inspect both labeled videos:

```sh
python3 tools/make_validation_video.py \
  --android-capture /private/captures/android \
  --demo-capture /private/captures/first-demo \
  --output /private/HP48GX-graphics-audio-validation.mp4 \
  --version 2.0.0 --rom-revision P

python3 tools/make_calculator_validation_video.py \
  --capture /private/captures/calculator \
  --output /private/HP48GX-calculator-validation.mp4 \
  --version 2.0.0 --rom-revision P
```

Use `--rom-revision R` for revision-R captures. Verify private UF2 and video
checksums after transfer. These host captures are
pre-flash gates, not hardware certification.

## Required physical matrix

On a real ClockworkPi PicoCalc, test Pico Plus 2 and Pico Plus 2 W separately:

1. Cold boot, complete 320×320 panel, temporal grayscale, incremental row
   updates, and both validation workloads.
2. Every physical key path, on-screen navigation, prefixes, Alpha lock,
   direct shortcuts, simultaneous Enter-plus-arrow game chords, and BRK.
3. Startup beep and calculator/game audio on both speakers.
4. SD detection, inbox import/export, Port 1/2 persistence, save/restore, warm
   OFF/ON, physical short-power shutdown, battery/charging display, and PMU
   timeout recovery.
5. BOOT/USB access and mechanical/thermal clearance with the PicoCalc closed.

Record the board model, PicoCalc mainboard revision, keyboard BIOS version,
template/private SHA-256, ROM fingerprint (never the ROM), tester, date, and
pass/fail notes. A release remains hardware-unverified until both rows of this
matrix have been completed.

## Release hygiene

Before commit or upload, run `tools/check_rom_hygiene.py`. Only board-labeled
ROM-free templates and their checksums may be committed or attached publicly.
Never commit or upload an HP ROM, unpacked ROM, saved state, ROM-bearing UF2,
private capture containing sensitive material, or private hardware handoff.
