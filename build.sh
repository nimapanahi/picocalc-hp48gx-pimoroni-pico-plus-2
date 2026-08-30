#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: ./build.sh <pico-plus-2|pico-plus-2-w> /full/path/to/gxrom-r"
  exit 2
fi
if [[ -z "${PICO_SDK_PATH:-}" ]]; then
  echo "Set PICO_SDK_PATH to your Raspberry Pi Pico SDK folder first."
  exit 2
fi

project_dir="$(cd "$(dirname "$0")" && pwd)"
case "$1" in
  pico-plus-2)
    pico_board="pimoroni_pico_plus2_rp2350"
    board_slug="pico_plus_2"
    ;;
  pico-plus-2-w)
    pico_board="pimoroni_pico_plus2_w_rp2350"
    board_slug="pico_plus_2_w"
    ;;
  *)
    echo "Unknown board '$1'; choose pico-plus-2 or pico-plus-2-w."
    exit 2
    ;;
esac
rom_path="$(cd "$(dirname "$2")" && pwd)/$(basename "$2")"
build_dir="$project_dir/build-$1"
cmake -S "$project_dir" -B "$build_dir" -G Ninja \
  -DPICO_SDK_PATH="$PICO_SDK_PATH" -DPICO_BOARD="$pico_board" \
  -DROM_TEMPLATE_BUILD=OFF -DHP48_ROM="$rom_path"
cmake --build "$build_dir"

echo
echo "Built: $build_dir/hp48gx_picocalc_${board_slug}.uf2"
