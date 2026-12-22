#!/usr/bin/env python3
"""Concatenate src modules in manifest order into build/ByteHub.lua."""
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "src"
OUT = ROOT / "build" / "ByteHub.lua"


def main():
    manifest = (SRC / "manifest.txt").read_text(encoding="utf-8").splitlines()
    parts = []
    for raw in manifest:
        line = raw.strip()
        if not line or line.startswith("#"):
            continue
        path = SRC / line
        if not path.is_file():
            sys.exit(f"missing module: {path}")
        parts.append(path.read_text(encoding="utf-8"))

    OUT.parent.mkdir(exist_ok=True)
    OUT.write_text("".join(parts), encoding="utf-8")
    print(f"built {OUT} ({OUT.stat().st_size} bytes, {len(parts)} modules)")


if __name__ == "__main__":
    main()
