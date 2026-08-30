# Release process

This project follows Semantic Versioning. Prereleases use lowercase dotted
identifiers, for example `1.1.0-rc.1`; Git tags add the conventional `v`
prefix: `v1.1.0-rc.1`. Alpha development builds use identifiers such as
`1.1.0-alpha.dev.3` and are normally distributed for device testing without a
stable release tag. Stable releases use tags such as `v1.0.0`.

1. Update `HP48GX_VERSION` and `HP48GX_VERSION_DISPLAY` in
   `src/platform/version.h`.
2. Move the pending changelog entries under a dated version heading.
3. Run `tests/run_host_tests.sh` and `tools/check_rom_hygiene.py`.
   Ensure all Git submodules are initialized first.
4. Run deterministic ROM-free and private local ROM-bearing cross-builds with
   both supported ROM revisions for
   **both** `pimoroni_pico_plus2_rp2350` and
   `pimoroni_pico_plus2_w_rp2350` with `tools/validate_cross_builds.sh`.
   Confirm that each board's duplicate builds match and that locally inserting
   the ROM into its template produces a byte-for-byte identical direct UF2.
5. Run the exact-ROM host graphics/audio profiles and `--calculator-profile`
   for revisions P and R with `HP48_CAPTURE_DIR` set to separate empty capture
   directories. Build the
   labeled MP4s with `tools/make_validation_video.py` and
   `tools/make_calculator_validation_video.py`, inspect both complete videos,
   and retain them with the private test UF2 and checksums as non-public
   validation records. The first video
   must show the current graphics/control regression and a sound-producing
   graphics demo. The calculator video must show CAS, matrix, multi-function
   2D plotting, and 3D parametric plotting. A private hardware handoff is not
   ready without both. These pre-flash checks can reject a broken build, but
   they do not replace final PicoCalc panel, keyboard, speaker, storage, PMU,
   USB, and mechanical-clearance checks on each supported board. Follow the
   complete matrix in `docs/VALIDATION.md`.
6. Confirm that Git contains no ROM, unpacked ROM, saved state, or
   ROM-containing UF2.
7. Commit, create an annotated tag, and push both commit and tag.
8. Create a GitHub release from the tag; mark it as a prerelease only for an
   `rc` tag. Attach both board-labeled ROM-free templates and SHA-256 checksums.
   Never attach an HP ROM, ROM-containing UF2, private capture, or saved state.

`v2.0.0` marks the feature-complete main emulator feature set. Later compatible
features increment the minor version and fixes increment the patch version.
The inherited `v2.0.0` tag identifies the unmodified upstream baseline; do not
move or overwrite it when releasing this derived hardware port.

`HP48_CAPTURE_DIR` enables optional changed-frame PGM capture plus
`frames.csv`, `audio-edges.csv`, and profile-specific `markers.csv` metadata in
`tests/host_stubs.c`. Create the directory before running `rom_boot_smoke`;
normal host tests do not write captures when the variable is unset. Both video
builders intentionally label the selected ROM revision and the footage as a
host capture, and reconstruct captured calculator-level square waves at the
firmware's 60% volume setting.
