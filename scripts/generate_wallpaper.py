#!/usr/bin/env python3
"""
QiuOS Lite 1.0 (Violet Edition) - Procedural 1920x1080 Purple Wallpaper Generator
Generates a lush Deep Amethyst / Royal Violet / Neon Orchid aurora PNG wallpaper
using only Python's standard library (zero external dependencies).
"""

import math
import os
import struct
import zlib


def write_png(path: str, width: int, height: int, rgb_rows: list[bytes]) -> None:
    def chunk(chunk_type: bytes, data: bytes) -> bytes:
        body = chunk_type + data
        return struct.pack(">I", len(data)) + body + struct.pack(">I", zlib.crc32(body) & 0xFFFFFFFF)

    raw = b"".join(b"\x00" + row for row in rgb_rows)
    ihdr = struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0)
    png = (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", ihdr)
        + chunk(b"IDAT", zlib.compress(raw, level=6))
        + chunk(b"IEND", b"")
    )
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(png)


def generate_wallpaper(output_path: str, width: int = 1920, height: int = 1080) -> None:
    cx, cy = width * 0.5, height * 0.5
    p1_x, p1_y = width * 0.25, height * 0.28   # Royal Violet glow
    p2_x, p2_y = width * 0.76, height * 0.70   # Neon Orchid/Magenta glow
    p3_x, p3_y = width * 0.50, height * 0.48   # Subtle Amethyst core

    inv_w = 1.0 / width
    inv_h = 1.0 / height

    rows: list[bytes] = []
    for y in range(height):
        row = bytearray(width * 3)
        yn = y * inv_h
        dy1 = (y - p1_y) * inv_h
        dy2 = (y - p2_y) * inv_h
        dy3 = (y - p3_y) * inv_h
        dy_m = y - cy
        y_grid = (y % 72) == 0

        for x in range(width):
            xn = x * inv_w
            dx1 = (x - p1_x) * inv_w
            dx2 = (x - p2_x) * inv_w
            dx3 = (x - p3_x) * inv_w

            # Deep void purple base (#0B0614 -> #1B0D33)
            t = xn * 0.4 + yn * 0.6
            r = 12.0 + t * 18.0
            g = 6.0 + t * 8.0
            b = 24.0 + t * 34.0

            # Smooth flowing purple aurora wave across the screen
            wave = math.sin(xn * 5.2 + yn * 2.4) * 0.5 + 0.5
            aurora = math.exp(-((yn - (0.48 + 0.12 * math.sin(xn * 4.0))) ** 2) * 28.0)
            r += aurora * (44.0 + wave * 34.0)
            g += aurora * (10.0 + wave * 14.0)
            b += aurora * (84.0 + wave * 42.0)

            # Royal Violet nebula (top-left)
            g1 = math.exp(-(dx1 * dx1 * 1.3 + dy1 * dy1 * 1.7) * 4.4)
            r += g1 * 92.0
            g += g1 * 28.0
            b += g1 * 165.0

            # Neon Orchid glow (bottom-right)
            g2 = math.exp(-(dx2 * dx2 * 1.3 + dy2 * dy2 * 1.7) * 4.6)
            r += g2 * 138.0
            g += g2 * 30.0
            b += g2 * 155.0

            # Soft central amethyst halo
            g3 = math.exp(-(dx3 * dx3 * 2.2 + dy3 * dy3 * 2.2) * 5.0)
            r += g3 * 36.0
            g += g3 * 12.0
            b += g3 * 64.0

            # Ultra-subtle violet cyber grid
            if y_grid or (x % 72) == 0:
                r += 9.0
                g += 4.0
                b += 16.0

            # Minimalist QiuOS geometric diamond emblem in center
            dx_m = x - cx
            manhattan = abs(dx_m) + abs(dy_m)
            if 168.0 <= manhattan <= 174.0:
                blend = (dx_m + 174.0) / 348.0
                blend = 0.0 if blend < 0.0 else (1.0 if blend > 1.0 else blend)
                r = r * 0.25 + (168.0 * (1.0 - blend) + 232.0 * blend) * 0.75
                g = g * 0.25 + (85.0 * (1.0 - blend) + 121.0 * blend) * 0.75
                b = b * 0.25 + (247.0 * (1.0 - blend) + 249.0 * blend) * 0.75
            elif 196.0 <= manhattan <= 198.5:
                r += 54.0
                g += 20.0
                b += 86.0

            idx = x * 3
            row[idx] = 255 if r > 255 else (0 if r < 0 else int(r))
            row[idx + 1] = 255 if g > 255 else (0 if g < 0 else int(g))
            row[idx + 2] = 255 if b > 255 else (0 if b < 0 else int(b))

        rows.append(bytes(row))

    write_png(output_path, width, height, rows)
    print(f"Generated purple QiuOS Lite wallpaper: {output_path} ({width}x{height})")


if __name__ == "__main__":
    script_dir = os.path.dirname(os.path.abspath(__file__))
    repo_root = os.path.dirname(script_dir)
    out = os.path.join(repo_root, "overlay", "usr", "share", "backgrounds", "qiuos", "qiuos-cyber.png")
    generate_wallpaper(out)
