#!/usr/bin/env python3
"""Reject tracked HP ROM material and require every tracked UF2 to be ROM-free."""

from __future__ import annotations

import argparse
import subprocess
from pathlib import Path

from make_uf2 import find_marker, parse_blocks


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parent.parent)
    args = parser.parse_args()
    root = args.root.resolve()
    raw = subprocess.check_output(
        ["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard"],
        cwd=root,
    )
    tracked = [
        Path(name.decode())
        for name in raw.split(b"\0")
        if name and (root / Path(name.decode())).is_file()
    ]

    forbidden: list[Path] = []
    for path in tracked:
        lower = path.name.lower()
        if lower.startswith("gxrom") or path.suffix.lower() in {".rom", ".state"}:
            forbidden.append(path)
        if lower.endswith("-ready_to_flash.uf2"):
            forbidden.append(path)
    if forbidden:
        names = ", ".join(str(path) for path in sorted(set(forbidden)))
        raise SystemExit(f"Version-control candidate contains private ROM/state material: {names}")

    uf2s = [path for path in tracked if path.suffix.lower() == ".uf2"]
    if not uf2s:
        raise SystemExit("No version-control candidate ROM-free template UF2 files were found.")
    for path in uf2s:
        blocks, locations = parse_blocks((root / path).read_bytes())
        find_marker(blocks, locations)
        if "template" not in path.name.lower():
            raise SystemExit(f"Tracked UF2 is not labeled as a template: {path}")
        print(f"ROM-free template marker verified: {path}")


if __name__ == "__main__":
    main()
