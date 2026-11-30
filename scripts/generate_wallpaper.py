#!/usr/bin/env python3
"""
QiuOS Lite 1.0 (Violet Edition) - 1920x1080 Low-Poly Purple Cyber Wallpaper
Generates a crisp, smooth anti-aliased 3D low-poly violet/magenta mountain
landscape with glowing neon horizon (zero pixelated bitmap text).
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


def _edge(ax: float, ay: float, bx: float, by: float, px: float, py: float) -> float:
    return (px - ax) * (by - ay) - (py - ay) * (bx - ax)


def _rasterize_triangle(
    buf: bytearray,
    width: int,
    height: int,
    p0: tuple[float, float],
    p1: tuple[float, float],
    p2: tuple[float, float],
    color: tuple[int, int, int],
) -> None:
    x0, y0 = p0
    x1, y1 = p1
    x2, y2 = p2
    area = _edge(x0, y0, x1, y1, x2, y2)
    if abs(area) < 1e-3:
        return
    if area < 0:
        x1, y1, x2, y2 = x2, y2, x1, y1
        area = -area

    min_x = max(0, int(math.floor(min(x0, x1, x2))))
    max_x = min(width - 1, int(math.ceil(max(x0, x1, x2))))
    min_y = max(0, int(math.floor(min(y0, y1, y2))))
    max_y = min(height - 1, int(math.ceil(max(y0, y1, y2))))

    r, g, b = color
    for y in range(min_y, max_y + 1):
        py = y + 0.5
        row_off = y * width * 3
        for x in range(min_x, max_x + 1):
            px = x + 0.5
            w0 = _edge(x1, y1, x2, y2, px, py)
            w1 = _edge(x2, y2, x0, y0, px, py)
            w2 = _edge(x0, y0, x1, y1, px, py)
            if w0 >= -0.5 and w1 >= -0.5 and w2 >= -0.5:
                idx = row_off + x * 3
                buf[idx] = r
                buf[idx + 1] = g
                buf[idx + 2] = b


def generate_wallpaper(output_path: str, width: int = 1920, height: int = 1080) -> None:
    buf = bytearray(width * height * 3)

    # 1. Smooth deep violet -> magenta horizon sky gradient + subtle stars
    inv_w = 1.0 / width
    inv_h = 1.0 / height
    for y in range(height):
        yn = y * inv_h
        row_off = y * width * 3
        # Horizon glow peaks around y = 0.62
        h_glow = math.exp(-((yn - 0.62) ** 2) * 14.0)
        for x in range(width):
            xn = x * inv_w
            # Left/right slight cyan-indigo & magenta tint
            r = 12.0 + yn * 26.0 + h_glow * 128.0 + (xn * 18.0)
            g = 8.0 + yn * 10.0 + h_glow * 42.0 + ((1.0 - xn) * 16.0)
            b = 32.0 + yn * 48.0 + h_glow * 168.0

            # Subtle deterministic stars in upper sky
            if yn < 0.58:
                h = ((x * 73856093) ^ (y * 19349663)) & 0xFFFF
                if h < 14:
                    spark = (14 - h) * 14.0
                    r += spark * 0.85
                    g += spark * 0.75
                    b += spark

            idx = row_off + x * 3
            buf[idx] = 255 if r > 255 else int(r)
            buf[idx + 1] = 255 if g > 255 else int(g)
            buf[idx + 2] = 255 if b > 255 else int(b)

    # 2. Low-Poly 3D Crystal Mountains (back ridge + front ridge)
    # Back ridge (violet-indigo silhouettes)
    back_peaks = [
        (0, 740), (140, 560), (290, 670), (470, 480), (650, 630),
        (860, 520), (1050, 650), (1280, 460), (1490, 610), (1710, 490), (1920, 680),
    ]
    for i in range(len(back_peaks) - 1):
        ax, ay = back_peaks[i]
        bx, by = back_peaks[i + 1]
        mx = (ax + bx) * 0.5
        my = max(ay, by) + 170
        _rasterize_triangle(buf, width, height, (ax, ay), (bx, by), (mx, my), (48, 22, 92))
        _rasterize_triangle(buf, width, height, (ax, ay), (mx, my), (ax, 1080), (36, 16, 72))
        _rasterize_triangle(buf, width, height, (bx, by), (bx, 1080), (mx, my), (62, 26, 114))

    # Front crystal low-poly mesh (faceted neon purple, magenta & deep obsidian facets)
    cols = 13
    rows_m = 5
    pts: list[list[tuple[float, float]]] = []
    for r_i in range(rows_m):
        row_pts: list[tuple[float, float]] = []
        base_y = 610 + r_i * 120
        for c_i in range(cols):
            x = (c_i / (cols - 1)) * width
            # Deterministic organic jitter for interior points
            if 0 < c_i < cols - 1:
                x += math.sin(c_i * 2.1 + r_i * 1.7) * 52.0
            if r_i == 0:
                y = base_y + math.sin(c_i * 1.35) * 95.0 - abs(math.cos(c_i * 0.8)) * 55.0
            elif r_i == rows_m - 1:
                y = float(height)
            else:
                y = base_y + math.cos(c_i * 1.9 + r_i * 2.3) * 45.0
            row_pts.append((x, y))
        pts.append(row_pts)

    for r_i in range(rows_m - 1):
        for c_i in range(cols - 1):
            p00 = pts[r_i][c_i]
            p10 = pts[r_i][c_i + 1]
            p01 = pts[r_i + 1][c_i]
            p11 = pts[r_i + 1][c_i + 1]

            # Compute facet lighting from top-center-right light source
            for tri, flip in [((p00, p10, p11), 0), ((p00, p11, p01), 1)]:
                cx_t = (tri[0][0] + tri[1][0] + tri[2][0]) / 3.0
                cy_t = (tri[0][1] + tri[1][1] + tri[2][1]) / 3.0
                slope = (tri[1][1] - tri[0][1]) / max(20.0, abs(tri[1][0] - tri[0][0]))
                light = 0.5 + 0.35 * math.sin(cx_t * 0.004 + flip * 1.4) - slope * 0.25
                light = max(0.08, min(1.0, light))
                depth_fade = max(0.25, 1.0 - (cy_t - 580.0) / 620.0)

                # Rich cyber purple-orchid-indigo palette
                cr = int(18 + light * 125 * depth_fade + (28 if flip == 0 else 6))
                cg = int(10 + light * 38 * depth_fade + (12 if cx_t < width * 0.35 else 0))
                cb = int(34 + light * 185 * depth_fade + (24 if cx_t > width * 0.55 else 10))
                _rasterize_triangle(
                    buf,
                    width,
                    height,
                    tri[0],
                    tri[1],
                    tri[2],
                    (min(255, cr), min(255, cg), min(255, cb)),
                )

    rgb_rows = [bytes(buf[y * width * 3 : (y + 1) * width * 3]) for y in range(height)]
    write_png(output_path, width, height, rgb_rows)
    print(f"Generated low-poly purple cyber wallpaper: {output_path} ({width}x{height})")


if __name__ == "__main__":
    script_dir = os.path.dirname(os.path.abspath(__file__))
    repo_root = os.path.dirname(script_dir)
    out = os.path.join(repo_root, "overlay", "usr", "share", "backgrounds", "qiuos", "qiuos-cyber.png")
    generate_wallpaper(out)
