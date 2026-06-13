#!/usr/bin/env python3
"""TABERU? アプリアイコン生成。
オレンジ背景に白い皿、フォーク＆ナイフ、虫めがね(スキャン)＋"?" を描く。
出力: assets/icon/icon.png (1024x1024)
"""
import math
import os

from PIL import Image, ImageDraw, ImageFont

S = 1024
BRAND = (232, 84, 43)       # オレンジ
BRAND_DARK = (200, 64, 28)
WHITE = (255, 255, 255)
PLATE = (255, 248, 240)
GREEN = (46, 158, 91)

img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
d = ImageDraw.Draw(img)

# 背景（角丸の塗り。launcher側でマスクされるので全面塗り）
d.rounded_rectangle([0, 0, S, S], radius=220, fill=BRAND)

# 皿（白い円）
cx, cy, r = 512, 540, 300
d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=PLATE)
d.ellipse([cx - r + 46, cy - r + 46, cx + r - 46, cy + r - 46],
          outline=(230, 215, 200), width=10)

# フォーク（左）
fx = cx - 120
d.rounded_rectangle([fx - 16, cy - 150, fx + 16, cy + 150], radius=16, fill=BRAND)
for i, ox in enumerate((-34, 0, 34)):
    d.rounded_rectangle([fx + ox - 9, cy - 210, fx + ox + 9, cy - 120],
                        radius=9, fill=BRAND)
d.rounded_rectangle([fx - 30, cy - 130, fx + 30, cy - 95], radius=16, fill=BRAND)

# ナイフ（右）
kx = cx + 120
d.polygon([(kx - 26, cy - 210), (kx + 6, cy - 210), (kx + 6, cy - 40),
           (kx - 26, cy - 10)], fill=BRAND)
d.rounded_rectangle([kx - 18, cy - 40, kx + 14, cy + 150], radius=16, fill=BRAND)

# 虫めがね（右下、スキャンの象徴）
gx, gy, gr = 720, 730, 132
# 取っ手
d.line([(gx + gr * 0.7, gy + gr * 0.7), (gx + gr * 1.5, gy + gr * 1.5)],
       fill=WHITE, width=58)
d.line([(gx + gr * 0.7, gy + gr * 0.7), (gx + gr * 1.5, gy + gr * 1.5)],
       fill=BRAND_DARK, width=30)
# レンズ枠
d.ellipse([gx - gr, gy - gr, gx + gr, gy + gr], fill=WHITE)
d.ellipse([gx - gr + 26, gy - gr + 26, gx + gr - 26, gy + gr - 26], fill=BRAND)

# レンズの中の "?"
font = None
for path in [
    "/System/Library/Fonts/SFNS.ttf",
    "/System/Library/Fonts/Helvetica.ttc",
    "/Library/Fonts/Arial.ttf",
]:
    if os.path.exists(path):
        try:
            font = ImageFont.truetype(path, 150)
            break
        except Exception:
            pass
if font is None:
    font = ImageFont.load_default()

d.text((gx, gy - 6), "?", font=font, fill=WHITE, anchor="mm")

os.makedirs("assets/icon", exist_ok=True)
img.save("assets/icon/icon.png")
print("wrote assets/icon/icon.png", img.size)
