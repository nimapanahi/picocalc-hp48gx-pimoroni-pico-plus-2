#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: ./make_firmware.sh <pico-plus-2|pico-plus-2-w> /path/to/gxrom-p-or-r-or-zip"
  exit 2
fi

project_dir="$(cd "$(dirname "$0")" && pwd)"
case "$1" in
  pico-plus-2) board_slug="pico_plus_2" ;;
  pico-plus-2-w) board_slug="pico_plus_2_w" ;;
  *)
    echo "Unknown board '$1'; choose pico-plus-2 or pico-plus-2-w."
    exit 2
    ;;
esac
template="$project_dir/hp48gx_picocalc_${board_slug}_template.uf2"
output="$project_dir/hp48gx_picocalc_${board_slug}.uf2"
python3 "$project_dir/tools/make_uf2.py" \
  "$template" "$2" "$output"
echo "Ready to flash: $output"
