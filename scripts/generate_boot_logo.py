#!/usr/bin/env python3
"""
Generates a crisp 320x320 glowing QiuX Project boot splash logo PNG (RGBA)
for the Plymouth boot screen.
"""

import math
import os
import struct
import zlib


def write_rgba_png(path: str, width: int, height: int, rgba_rows: list[bytes]) -> None:
    def chunk(chunk_type: bytes, data: bytes) -> bytes:
        body = chunk_type + data
        return struct.pack(">I", len(data)) + body + struct.pack(">I", zlib.crc32(body) & 0xFFFFFFFF)

    raw = b"".join(b"\x00" + row for row in rgba_rows)
    ihdr = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    png = (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", ihdr)
        + chunk(b"IDAT", zlib.compress(raw, level=6))
        + chunk(b"IEND", b"")
    )
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(png)


def generate_boot_logo(output_path: str, size: int = 320) -> None:
    cx = cy = size * 0.5
    rows: list[bytes] = []

    for y in range(size):
        row = bytearray(size * 4)
        dy = y - cy
        for x in range(size):
            dx = x - cx
            manhattan = abs(dx) + abs(dy)
            radial = math.sqrt(dx * dx + dy * dy)

            r, g, b, a = 0, 0, 0, 0

            # Outer soft purple aura
            aura = math.exp(-(radial / 92.0) ** 2)
            if aura > 0.02:
                r = 140
                g = 40
                b = 220
                a = int(min(255, aura * 110))

            # Glowing diamond frame
            if 82.0 <= manhattan <= 92.0:
                blend = (dx + 92.0) / 184.0
                blend = max(0.0, min(1.0, blend))
                r = int(168 * (1.0 - blend) + 232 * blend)
                g = int(85 * (1.0 - blend) + 121 * blend)
                b = int(247 * (1.0 - blend) + 249 * blend)
                a = 255
            # Inner glowing 'X'
            elif abs(dx) <= 46.0 and abs(dy) <= 46.0 and abs(abs(dx) - abs(dy)) <= 5.5:
                r, g, b, a = 245, 208, 254, 255

            idx = x * 4
            row[idx] = r
            row[idx + 1] = g
            row[idx + 2] = b
            row[idx + 3] = a
        rows.append(bytes(row))

    write_rgba_png(output_path, size, size, rows)
    print(f"Generated Plymouth boot logo: {output_path} ({size}x{size})")


if __name__ == "__main__":
    script_dir = os.path.dirname(os.path.abspath(__file__))
    repo_root = os.path.dirname(script_dir)
    out = os.path.join(repo_root, "overlay", "usr", "share", "plymouth", "themes", "qiuos", "qiuos-logo.png")
    generate_boot_logo(out)
