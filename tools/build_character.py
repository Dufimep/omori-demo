#!/usr/bin/env python3
"""Assemble the PixelLab character into a Godot spritesheet.

Layout: 7 columns x 4 rows, 48x48 per frame.
  col 0      = idle (static rotation)
  col 1..6   = walk frames
  row 0=south, 1=north, 2=east, 3=west
"""
import io
import json
import os
import urllib.request

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = "/tmp/opencode/pixellab_out/character_full.json"
OUT = os.path.join(ROOT, "assets/characters/sunny.png")
PREVIEW = "/tmp/opencode/pixellab_out/sunny_preview.png"
DIRS = ["south", "north", "east", "west"]
COLS = 7
CELL = 48


def fetch(url):
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(req, timeout=120) as r:
        return Image.open(io.BytesIO(r.read())).convert("RGBA")


def main():
    d = json.load(open(SRC))
    walk = {}
    for a in d.get("animations", []):
        if a.get("animation_type") != "walking":
            continue
        for dr in a["directions"]:
            walk[dr["direction"]] = [fetch(u) for u in dr["frames"]]

    sheet = Image.new("RGBA", (COLS * CELL, len(DIRS) * CELL), (0, 0, 0, 0))
    for row, name in enumerate(DIRS):
        idle = fetch(d["rotation_urls"][name])
        sheet.alpha_composite(idle, (0, row * CELL))
        frames = walk.get(name, [])
        # PixelLab returned the west walk cycle facing right; mirror it so it
        # matches the static west rotation.
        if name == "west":
            frames = [im.transpose(Image.FLIP_LEFT_RIGHT) for im in frames]
        for col, im in enumerate(frames[: COLS - 1], start=1):
            if im.size != (CELL, CELL):
                im = im.resize((CELL, CELL), Image.NEAREST)
            sheet.alpha_composite(im, (col * CELL, row * CELL))
        print(name, "frames:", len(frames))

    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    sheet.save(OUT)
    print("saved", OUT, sheet.size)

    # preview on dark background, 4x
    bg = Image.new("RGBA", sheet.size, (34, 32, 44, 255))
    bg.alpha_composite(sheet)
    bg.resize((bg.width * 3, bg.height * 3), Image.NEAREST).save(PREVIEW)
    print("preview", PREVIEW)


if __name__ == "__main__":
    main()
