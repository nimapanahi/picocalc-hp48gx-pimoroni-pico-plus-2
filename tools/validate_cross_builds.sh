#!/usr/bin/env bash
set -euo pipefail

project_dir="$(cd "$(dirname "$0")/.." && pwd)"
if [[ -z "${PICO_SDK_PATH:-}" ]]; then
  echo "Set PICO_SDK_PATH to Pico SDK 2.3.0 or newer."
  exit 2
fi
if [[ $# -gt 2 ]]; then
  echo "Usage: tools/validate_cross_builds.sh [/path/to/gxrom-p-or-zip] [/path/to/gxrom-r-or-zip]"
  exit 2
fi

build_time="${HP48_BUILD_UNIX_TIME:-1700000000}"
export SOURCE_DATE_EPOCH="${SOURCE_DATE_EPOCH:-$build_time}"
validation_root="$project_dir/build-validation"
rom_paths=()
for supplied_rom in "$@"; do
  rom_paths+=("$(cd "$(dirname "$supplied_rom")" && pwd)/$(basename "$supplied_rom")")
done

boards=(
  "pimoroni_pico_plus2_rp2350:pico_plus_2"
  "pimoroni_pico_plus2_w_rp2350:pico_plus_2_w"
)

configure_and_build() {
  local board="$1"
  local build_dir="$2"
  shift 2
  cmake -S "$project_dir" -B "$build_dir" -G Ninja \
    -DPICO_SDK_PATH="$PICO_SDK_PATH" -DPICO_BOARD="$board" \
    -DPICOTOOL_FETCH_FROM_GIT_PATH="$validation_root/.tools" \
    -DHP48_BUILD_UNIX_TIME="$build_time" "$@"
  cmake --build "$build_dir" --clean-first
}

for item in "${boards[@]}"; do
  board="${item%%:*}"
  slug="${item##*:}"
  output="hp48gx_picocalc_${slug}.uf2"

  template_a="$validation_root/${slug}-template-a"
  template_b="$validation_root/${slug}-template-b"
  configure_and_build "$board" "$template_a" -DROM_TEMPLATE_BUILD=ON
  configure_and_build "$board" "$template_b" -DROM_TEMPLATE_BUILD=ON
  cmp "$template_a/$output" "$template_b/$output"
  echo "Deterministic ROM-free build passed: $slug"

  for rom_path in "${rom_paths[@]}"; do
    rom_version="$(python3 -c \
      'import sys; from pathlib import Path; sys.path.insert(0, sys.argv[1]); import prepare_rom as p; print(p.validate_gx_rom(p.load_rom(Path(sys.argv[2]))))' \
      "$project_dir/tools" "$rom_path")"
    revision="${rom_version#HP48-}"
    revision="${revision,,}"
    private_a="$validation_root/${slug}-private-rev-${revision}-a"
    private_b="$validation_root/${slug}-private-rev-${revision}-b"
    configure_and_build "$board" "$private_a" -DHP48_ROM="$rom_path"
    configure_and_build "$board" "$private_b" -DHP48_ROM="$rom_path"
    cmp "$private_a/$output" "$private_b/$output"

    injected="$validation_root/${slug}-rev-${revision}-injected.uf2"
    python3 "$project_dir/tools/make_uf2.py" \
      "$template_a/$output" "$rom_path" "$injected"
    cmp "$private_a/$output" "$injected"
    echo "Deterministic $rom_version private build and template-injection equivalence passed: $slug"
  done
done

echo "Cross-build validation passed for both Pimoroni boards."
