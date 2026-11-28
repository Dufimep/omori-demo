#!/usr/bin/env python3
"""Dress the generated rooms with small hand-placed pixel props.

The AI-generated rooms have a nice base layout but read as "generated" because
every surface is clean and evenly detailed. This script flattens the shading a
little (posterize) and adds deliberately placed clutter: posters, clocks, mugs,
books, slippers, toys. The props use a tight palette and hard outlines so they
look drawn by hand next to the background.

Run after replacing the raw rooms:
    python3 tools/dress_rooms.py
"""
import os

from PIL import Image, ImageDraw, ImageOps

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "assets/rooms/source")
DST = os.path.join(ROOT, "assets/rooms")

# Shared palette
OUT = (38, 28, 40, 255)
CREAM = (250, 240, 210, 255)
PAPER = (238, 226, 194, 255)
BROWN = (150, 95, 60, 255)
DARKBROWN = (95, 55, 40, 255)
RED = (210, 70, 70, 255)
BLUE = (80, 140, 200, 255)
GREEN = (90, 160, 80, 255)
WHITE = (245, 245, 245, 255)
GREY = (170, 170, 185, 255)
YELLOW = (240, 200, 90, 255)
PURPLE = (110, 90, 150, 255)
PINK = (220, 140, 160, 255)


def rect(d, x0, y0, x1, y1, fill, outline=OUT):
    d.rectangle([x0, y0, x1, y1], fill=fill, outline=outline)


def poly(d, points, fill, outline=OUT):
    d.polygon(points, fill=fill, outline=outline)


# ---------------------------------------------------------------- headspace

def poster(d, x, y):
    rect(d, x, y, x + 19, y + 25, PAPER, DARKBROWN)
    # simple sunset over hills
    d.ellipse([x + 11, y + 4, x + 16, y + 9], fill=YELLOW, outline=OUT)
    poly(d, [(x + 2, y + 19), (x + 8, y + 10), (x + 14, y + 19)], (120, 160, 120, 255))
    poly(d, [(x + 9, y + 19), (x + 14, y + 12), (x + 18, y + 19)], (90, 130, 105, 255))
    d.line([(x + 2, y + 20), (x + 17, y + 20)], fill=DARKBROWN)
    # tape corners
    rect(d, x + 2, y - 2, x + 7, y + 1, (228, 216, 178, 255), None)
    rect(d, x + 13, y - 2, x + 18, y + 1, (228, 216, 178, 255), None)


def clock(d, x, y):
    d.ellipse([x, y, x + 11, y + 11], fill=(244, 232, 200, 255), outline=OUT)
    d.line([(x + 6, y + 6), (x + 6, y + 2)], fill=OUT)
    d.line([(x + 6, y + 6), (x + 9, y + 7)], fill=OUT)
    d.point((x + 6, y + 6), fill=RED)


def books(d, x, y, w=11):
    for i, c in enumerate((RED, BLUE, GREEN)):
        rect(d, x, y + i * 3, x + w - 1, y + i * 3 + 2, c)
        d.line([(x + 2, y + i * 3 + 1), (x + w - 2, y + i * 3 + 1)], fill=(255, 255, 255, 90))


def mug(d, x, y):
    rect(d, x, y, x + 5, y + 6, WHITE)
    rect(d, x + 1, y + 1, x + 4, y + 1, BROWN, None)
    d.rectangle([x + 6, y + 2, x + 7, y + 4], outline=OUT)
    d.point((x + 7, y + 3), fill=WHITE)


def slippers(d, x, y):
    d.ellipse([x, y, x + 9, y + 5], fill=BROWN, outline=OUT)
    d.ellipse([x + 1, y + 1, x + 7, y + 3], fill=(200, 150, 110, 255), outline=None)
    d.ellipse([x + 7, y + 3, x + 15, y + 8], fill=BROWN, outline=OUT)
    d.ellipse([x + 8, y + 4, x + 13, y + 6], fill=(200, 150, 110, 255), outline=None)


def cat_plush(d, x, y):
    d.ellipse([x, y + 2, x + 13, y + 11], fill=(150, 150, 165, 255), outline=OUT)
    poly(d, [(x + 2, y + 3), (x + 3, y - 2), (x + 6, y + 2)], (150, 150, 165, 255))
    poly(d, [(x + 8, y + 2), (x + 11, y - 2), (x + 12, y + 3)], (150, 150, 165, 255))
    d.point((x + 4, y + 5), fill=OUT)
    d.point((x + 9, y + 5), fill=OUT)
    d.line([(x + 5, y + 7), (x + 8, y + 7)], fill=OUT)


def toy_ball(d, x, y):
    d.ellipse([x, y, x + 8, y + 8], fill=RED, outline=OUT)
    d.arc([x + 1, y + 1, x + 7, y + 7], 200, 340, fill=WHITE)
    d.point((x + 2, y + 2), fill=WHITE)


def open_book(d, x, y):
    poly(d, [(x, y + 3), (x + 7, y), (x + 7, y + 7), (x, y + 9)], WHITE)
    poly(d, [(x + 7, y), (x + 14, y + 3), (x + 14, y + 9), (x + 7, y + 7)], PAPER)
    d.line([(x + 3, y + 4), (x + 6, y + 3)], fill=(150, 140, 130, 255))
    d.line([(x + 3, y + 6), (x + 6, y + 5)], fill=(150, 140, 130, 255))
    d.line([(x + 8, y + 3), (x + 11, y + 4)], fill=(150, 140, 130, 255))
    d.line([(x + 8, y + 5), (x + 11, y + 6)], fill=(150, 140, 130, 255))


def dress_headspace(im):
    d = ImageDraw.Draw(im, "RGBA")
    poster(d, 106, 26)
    clock(d, 196, 30)
    mug(d, 62, 148)
    books(d, 64, 210, 10)
    slippers(d, 210, 206)
    toy_ball(d, 182, 188)
    cat_plush(d, 282, 128)
    open_book(d, 274, 168)
    return im


# --------------------------------------------------------------- real room

def taped_photo(d, x, y):
    rect(d, x, y, x + 13, y + 16, (105, 104, 118, 255), (16, 16, 28, 255))
    rect(d, x + 2, y + 2, x + 11, y + 11, (72, 74, 92, 255), None)
    # two tiny figures
    d.rectangle([x + 4, y + 7, x + 5, y + 10], fill=(50, 50, 66, 255))
    d.rectangle([x + 7, y + 6, x + 8, y + 10], fill=(50, 50, 66, 255))
    # tape
    rect(d, x + 1, y - 1, x + 5, y + 1, (130, 128, 120, 255), None)
    rect(d, x + 9, y - 1, x + 13, y + 1, (130, 128, 120, 255), None)


def cup_dark(d, x, y):
    rect(d, x, y, x + 5, y + 6, (86, 90, 108, 255), (14, 14, 26, 255))
    d.rectangle([x + 6, y + 2, x + 7, y + 4], outline=(14, 14, 26, 255))
    rect(d, x + 1, y + 1, x + 4, y + 1, (60, 58, 72, 255), None)


def book_stack_dark(d, x, y):
    for i, c in enumerate(((80, 62, 72, 255), (62, 76, 94, 255), (78, 72, 54, 255))):
        rect(d, x, y + i * 3, x + 13, y + i * 3 + 2, c, (14, 14, 26, 255))


def hoodie(d, x, y):
    rect(d, x, y + 2, x + 19, y + 13, (64, 62, 90, 255), (14, 14, 26, 255))
    d.ellipse([x + 5, y, x + 14, y + 8], fill=(58, 56, 84, 255), outline=(14, 14, 26, 255))
    d.line([(x + 4, y + 6), (x + 4, y + 12)], fill=(40, 38, 62, 255))
    d.line([(x + 15, y + 6), (x + 15, y + 12)], fill=(40, 38, 62, 255))


def phone(d, x, y):
    rect(d, x, y, x + 7, y + 12, (52, 54, 70, 255), (12, 12, 22, 255))
    rect(d, x + 1, y + 1, x + 6, y + 9, (70, 90, 120, 255), None)
    d.point((x + 4, y + 11), fill=(120, 120, 140, 255))


def slippers_dark(d, x, y):
    d.ellipse([x, y, x + 9, y + 5], fill=(60, 54, 66, 255), outline=(12, 12, 22, 255))
    d.ellipse([x + 7, y + 3, x + 15, y + 8], fill=(60, 54, 66, 255), outline=(12, 12, 22, 255))


def dress_real(im):
    d = ImageDraw.Draw(im, "RGBA")
    taped_photo(d, 108, 38)
    cup_dark(d, 214, 86)
    book_stack_dark(d, 148, 198)
    hoodie(d, 34, 148)
    phone(d, 246, 156)
    slippers_dark(d, 178, 204)
    return im


def main():
    for key, fn in (("headspace_room", dress_headspace), ("real_room", dress_real)):
        src = os.path.join(SRC, key + "_raw.png")
        im = Image.open(src).convert("RGBA")
        # flatten the smooth AI gradients a touch (keeps hues, loses banding)
        im = ImageOps.posterize(im.convert("RGB"), 4).convert("RGBA")
        fn(im)
        im.save(os.path.join(DST, key + ".png"))
        print("dressed", os.path.join(DST, key + ".png"))


if __name__ == "__main__":
    main()
