#!/usr/bin/env bash
set -euo pipefail

project_dir="$(cd "$(dirname "$0")/.." && pwd)"
if [[ $# -ne 1 ]]; then
  echo "Usage: tests/build_rom_boot_smoke.sh /path/to/output"
  exit 2
fi

output="$1"
mkdir -p "$(dirname "$output")"
common_sources=(
  "$project_dir/tests/host_stubs.c"
  "$project_dir/src/core/actions.c"
  "$project_dir/src/core/core_runtime.c"
  "$project_dir/src/core/device.c"
  "$project_dir/src/core/display.c"
  "$project_dir/src/core/emulate.c"
  "$project_dir/src/core/memory.c"
  "$project_dir/src/core/register.c"
  "$project_dir/src/core/rpl_object.c"
  "$project_dir/src/core/timer.c"
)

"${CC:-cc}" -std=c11 -O2 -DBUILD_UNIX_TIME=1700000000 \
  -I"$project_dir/src/core" -I"$project_dir/src/platform" \
  "$project_dir/tests/rom_boot_smoke.c" "${common_sources[@]}" \
  -o "$output"

echo "Built exact-ROM host harness: $output"
