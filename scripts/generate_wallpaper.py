#!/usr/bin/env python3
"""
QiuX Project / QiuOS Lite 1.0 (Violet Edition) - 1920x1080 Wallpaper
Features stylish QiuX Project branding, glowing neon purple emblem & typography.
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


# Simple 5x7 bitmap font for "QIUX PROJECT" & "QIUOS LITE"
FONT_5X7 = {
    'Q': [0b01110, 0b10001, 0b10001, 0b10001, 0b10101, 0b01110, 0b00001],
    'I': [0b11111, 0b00100, 0b00100, 0b00100, 0b00100, 0b00100, 0b11111],
    'U': [0b10001, 0b10001, 0b10001, 0b10001, 0b10001, 0b10001, 0b01110],
    'X': [0b10001, 0b10001, 0b01010, 0b00100, 0b01010, 0b10001, 0b10001],
    'P': [0b11110, 0b10001, 0b10001, 0b11110, 0b10000, 0b10000, 0b10000],
    'R': [0b11110, 0b10001, 0b10001, 0b11110, 0b10100, 0b10010, 0b10001],
    'O': [0b01110, 0b10001, 0b10001, 0b10001, 0b10001, 0b10001, 0b01110],
    'J': [0b00111, 0b00010, 0b00010, 0b00010, 0b00010, 0b10010, 0b01100],
    'E': [0b11111, 0b10000, 0b10000, 0b11110, 0b10000, 0b10000, 0b11111],
    'C': [0b01110, 0b10001, 0b10000, 0b10000, 0b10000, 0b10001, 0b01110],
    'T': [0b11111, 0b00100, 0b00100, 0b00100, 0b00100, 0b00100, 0b00100],
    'S': [0b01111, 0b10000, 0b10000, 0b01110, 0b00001, 0b00001, 0b11110],
    'L': [0b10000, 0b10000, 0b10000, 0b10000, 0b10000, 0b10000, 0b11111],
    ' ': [0b00000, 0b00000, 0b00000, 0b00000, 0b00000, 0b00000, 0b00000],
}


def draw_text_grid(text: str, scale: int):
    grid = {}
    cursor_x = 0
    total_w = len(text) * (5 * scale + 2 * scale)
    total_h = 7 * scale
    for ch in text.upper():
        rows = FONT_5X7.get(ch, FONT_5X7[' '])
        for r_idx, r_val in enumerate(rows):
            for c_idx in range(5):
                if (r_val >> (4 - c_idx)) & 1:
                    for sy in range(scale):
                        for sx in range(scale):
                            grid[(cursor_x + c_idx * scale + sx, r_idx * scale + sy)] = True
        cursor_x += 5 * scale + 2 * scale
    return grid, total_w, total_h


def generate_wallpaper(output_path: str, width: int = 1920, height: int = 1080) -> None:
    cx, cy = width * 0.5, height * 0.44

    # Pre-render text
    text_main = "QIUX PROJECT"
    text_sub = "QIUOS LITE"
    grid_main, w_main, h_main = draw_text_grid(text_main, scale=6)
    grid_sub, w_sub, h_sub = draw_text_grid(text_sub, scale=3)

    offset_main_x = int(cx - w_main / 2)
    offset_main_y = int(cy + 130)

    offset_sub_x = int(cx - w_sub / 2)
    offset_sub_y = int(cy + 195)

    inv_w = 1.0 / width
    inv_h = 1.0 / height

    rows: list[bytes] = []
    for y in range(height):
        row = bytearray(width * 3)
        yn = y * inv_h
        dy_m = y - cy
        y_grid = (y % 60) == 0

        for x in range(width):
            xn = x * inv_w
            dx_m = x - cx

            # Rich deep violet / obsidian background
            t = xn * 0.4 + yn * 0.6
            r = 14.0 + t * 14.0
            g = 8.0 + t * 6.0
            b = 28.0 + t * 30.0

            # Central intense purple nebula glow
            dist_sq = (dx_m * inv_w * 2.2) ** 2 + (dy_m * inv_h * 2.8) ** 2
            glow = math.exp(-dist_sq * 3.8)
            r += glow * 110.0
            g += glow * 35.0
            b += glow * 175.0

            # Subtle grid
            if y_grid or (x % 60) == 0:
                r += 7.0
                g += 3.0
                b += 14.0

            # --- BIG GLOWING QIU-X EMBLEM ---
            # Diamond ring
            manhattan = abs(dx_m) + abs(dy_m)
            if 95.0 <= manhattan <= 104.0:
                r = 230.0
                g = 120.0
                b = 255.0
            elif 88.0 <= manhattan <= 111.0:
                r += 45.0
                g += 15.0
                b += 70.0

            # Glowing 'X' inside diamond
            if abs(dy_m) <= 55 and abs(dx_m) <= 55:
                if abs(abs(dx_m) - abs(dy_m)) <= 5.5:
                    r = 245.0
                    g = 180.0
                    b = 255.0
                elif abs(abs(dx_m) - abs(dy_m)) <= 12.0:
                    r += 60.0
                    g += 20.0
                    b += 90.0

            # Draw "QIUX PROJECT" text
            tx = x - offset_main_x
            ty = y - offset_main_y
            if 0 <= tx < w_main and 0 <= ty < h_main:
                if (tx, ty) in grid_main:
                    r = 255.0
                    g = 230.0
                    b = 255.0

            # Draw "QIUOS LITE" text
            sx = x - offset_sub_x
            sy = y - offset_sub_y
            if 0 <= sx < w_sub and 0 <= sy < h_sub:
                if (sx, sy) in grid_sub:
                    r = 220.0
                    g = 140.0
                    b = 255.0

            idx = x * 3
            row[idx] = 255 if r > 255 else (0 if r < 0 else int(r))
            row[idx + 1] = 255 if g > 255 else (0 if g < 0 else int(g))
            row[idx + 2] = 255 if b > 255 else (0 if b < 0 else int(b))

        rows.append(bytes(row))

    write_png(output_path, width, height, rows)
    print(f"Generated QiuX logo wallpaper: {output_path} ({width}x{height})")


if __name__ == "__main__":
    script_dir = os.path.dirname(os.path.abspath(__file__))
    repo_root = os.path.dirname(script_dir)
    out = os.path.join(repo_root, "overlay", "usr", "share", "backgrounds", "qiuos", "qiuos-cyber.png")
    generate_wallpaper(out)
