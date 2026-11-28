#!/usr/bin/env python3
"""Build OMORI-like demo assets from the CC0 NinjaAdventure pack.

Pixel-art rooms are drawn at native 320x240 with hard-edged 16px tiles.
SFX are procedurally synthesized (original, CC0).
"""
import os, shutil, math, wave
import numpy as np
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PACK = "/tmp/opencode/ninja-adventure"
SR = 44100

for sub in ["assets/rooms", "assets/characters", "assets/audio/music", "assets/audio/sfx", "assets/fonts"]:
    os.makedirs(os.path.join(ROOT, sub), exist_ok=True)

# ---------------------------------------------------------------- tiles
tileset = Image.open(os.path.join(PACK, "content/map/tileset_interior_floor.png")).convert("RGBA")
TW = TH = 16

def tile(tx, ty):
    return tileset.crop((tx*TW, ty*TH, tx*TW+TW, ty*TH+TH))

def fill_tiles(dst, t, x0, y0, w, h):
    for y in range(y0, y0+h, TW):
        for x in range(x0, x0+w, TW):
            dst.alpha_composite(t, (x, y))

def rect(d, x0, y0, x1, y1, fill, outline=None):
    d.rectangle([x0, y0, x1-1, y1-1], fill=fill)
    if outline is not None:
        d.rectangle([x0, y0, x1-1, y1-1], outline=outline)

def dither(d, x0, y0, x1, y1, c1, c2, step=2):
    d.rectangle([x0, y0, x1-1, y1-1], fill=c1)
    for y in range(y0, y1, step):
        for x in range(x0 + ((y // step) % 2) * step, x1, step * 2):
            d.point((x, y), fill=c2)

# ---------------------------------------------------------------- props (blocky pixel)
def draw_door(d, x, y, w, h, wood, dark, knob):
    rect(d, x, y, x+w, y+h, wood, dark)
    rect(d, x+4, y+4, x+w-4, y+h//2-2, dark)
    rect(d, x+4, y+h//2+2, x+w-4, y+h-4, dark)
    d.rectangle([x+w-9, y+h//2-1, x+w-7, y+h//2+1], fill=knob)

def draw_window(d, x, y, w, h, sky, frame, curtain, night=False):
    rect(d, x, y, x+w, y+h, sky, frame)
    d.line([x+w//2, y, x+w//2, y+h-1], fill=frame)
    d.line([x, y+h//2, x+w-1, y+h//2], fill=frame)
    if night:
        import random
        random.seed(7)
        for _ in range(14):
            sx = random.randint(x+1, x+w-2); sy = random.randint(y+1, y+h-2)
            d.point((sx, sy), fill=(230, 230, 210))
        d.ellipse([x+w-14, y+3, x+w-6, y+11], fill=(226, 222, 186))
    # curtains
    rect(d, x-5, y-2, x+2, y+h+2, curtain)
    rect(d, x+w-2, y-2, x+w+5, y+h+2, curtain)

def draw_plant(d, x, y):
    # pot
    rect(d, x, y+12, x+20, y+24, (176, 104, 72), (120, 66, 44))
    rect(d, x-2, y+10, x+22, y+14, (196, 120, 84))
    d.line([x+4, y+16, x+4, y+22], fill=(150, 86, 58))
    # blocky leaves
    for (lx, ly, c) in [(2,2,(72,148,90)), (10,0,(88,168,104)), (6,6,(64,132,80)),
                        (-2,6,(80,156,96)), (14,6,(96,178,110))]:
        rect(d, x+lx, y+ly, x+lx+10, y+ly+8, c, (44,100,60))

def draw_bookshelf(d, x, y, w, h):
    rect(d, x, y, x+w, y+h, (104, 68, 46), (62, 38, 26))
    rect(d, x+3, y+3, x+w-3, y+h-3, (78, 50, 34))
    shelf_y = [y+3, y+h//3, y+2*h//3]
    for sy in shelf_y:
        d.rectangle([x+3, sy+ (h//3)-3, x+w-4, sy+(h//3)-1], fill=(58, 36, 24))
    books = [(200,90,90),(90,130,200),(220,190,90),(120,190,120),(180,120,200),(230,150,90)]
    import random
    random.seed(3)
    for row in range(3):
        by = shelf_y[row] + 2
        bx = x + 5
        while bx < x + w - 8:
            bw = random.choice([3, 4, 4, 5])
            col = random.choice(books)
            bh = random.randint(8, h//3 - 6)
            rect(d, bx, by + (h//3 - 6 - bh), bx+bw, by + (h//3 - 6), col, (30,20,16))
            bx += bw + 1

def draw_table_lamp(d, x, y, top=(150, 100, 66), leg=(96, 62, 40)):
    rect(d, x, y, x+56, y+8, top, (86, 56, 36))
    d.rectangle([x+4, y+8, x+8, y+22], fill=leg)
    d.rectangle([x+48, y+8, x+52, y+22], fill=leg)
    # lamp
    rect(d, x+22, y-14, x+34, y-2, (250, 226, 150), (200, 170, 90))
    d.rectangle([x+27, y-2, x+29, y+0], fill=(120, 110, 90))

def draw_poster(d, x, y, w, h, bg, accent):
    rect(d, x, y, x+w, y+h, bg, (50, 40, 34))
    d.rectangle([x+3, y+3, x+w-4, y+h-4], outline=accent)
    d.line([x+3, y+h-4, x+w-4, y+3], fill=accent)
    d.line([x+3, y+3, x+w-4, y+h-4], fill=accent)

def draw_rug(d, x, y, w, h, base, border, accent):
    rect(d, x, y, x+w, y+h, base, border)
    d.rectangle([x+3, y+3, x+w-4, y+h-4], outline=border)
    # pixel diamond
    cx, cy = x+w//2, y+h//2
    for i in range(0, min(w, h)//2 - 3, 2):
        d.rectangle([cx-i, cy-i//2, cx+i, cy+i//2], outline=accent)

def draw_bed(d, x, y, w, h, frame, sheet, blanket, pillow):
    rect(d, x, y, x+w, y+h, frame, (24, 24, 32))
    rect(d, x+3, y+3, x+w-3, y+h-3, sheet)
    rect(d, x+3, y+h//2, x+w-3, y+h-3, blanket)
    # blanket pixel pattern
    for yy in range(y+h//2, y+h-3, 3):
        for xx in range(x+4, x+w-4, 3):
            d.point((xx, yy), fill=(70, 74, 96))
    rect(d, x+6, y+6, x+w-6, y+h//2-4, pillow, (120,120,132))

def draw_desk(d, x, y, w, h, wood, dark, screen):
    rect(d, x, y, x+w, y+6, wood, dark)
    d.rectangle([x+3, y+6, x+7, y+h], fill=dark)
    d.rectangle([x+w-7, y+6, x+w-3, y+h], fill=dark)
    # monitor
    rect(d, x+w//2-16, y-22, x+w//2+16, y-2, (40,44,54), (20,22,28))
    rect(d, x+w//2-13, y-19, x+w//2+13, y-5, screen)
    d.rectangle([x+w//2-2, y-2, x+w//2+2, y+0], fill=(30,32,40))

# ---------------------------------------------------------------- headspace room
W, H = 320, 240
hs = Image.new("RGBA", (W, H), (0, 0, 0, 0))
fill_tiles(hs, tile(5, 1), 0, 0, W, H)            # warm brick floor

# top wall band (3 tiles) with wallpaper + baseboard
fill_tiles(hs, tile(13, 7), 0, 0, W, 40)          # green striped wallpaper
d = ImageDraw.Draw(hs)
d.rectangle([0, 40, W-1, 47], fill=(58, 78, 60))  # baseboard
d.rectangle([0, 47, W-1, 49], fill=(74, 96, 74))  # baseboard highlight
# side + bottom frame
d.rectangle([0, 0, W-1, H-1], outline=(50, 70, 54), width=2)
d.rectangle([0, 48, 7, H-1], fill=(70, 90, 72))
d.rectangle([W-8, 48, W-1, H-1], fill=(70, 90, 72))
d.rectangle([0, H-8, W-1, H-1], fill=(70, 90, 72))

draw_door(d, 140, 4, 40, 44, (112, 74, 46), (70, 44, 28), (232, 202, 120))
draw_window(d, 44, 8, 56, 30, (150, 200, 230), (90, 70, 55), (230, 180, 170))
draw_poster(d, 236, 10, 46, 28, (238, 224, 196), (200, 120, 110))
draw_bookshelf(d, 10, 56, 58, 56)
draw_table_lamp(d, 232, 104)
draw_rug(d, 104, 132, 112, 56, (240, 224, 196), (196, 150, 120), (220, 120, 110))
draw_plant(d, 20, 196)
draw_plant(d, 280, 196)
hs.save(os.path.join(ROOT, "assets/rooms/headspace_room.png"))

# ---------------------------------------------------------------- real world room
rw = Image.new("RGBA", (W, H), (0, 0, 0, 0))
fill_tiles(rw, tile(12, 14), 0, 0, W, H)          # dark floor
fill_tiles(rw, tile(13, 14), 0, 0, W, 40)         # dark wallpaper
d = ImageDraw.Draw(rw)
d.rectangle([0, 40, W-1, 47], fill=(22, 22, 30))
d.rectangle([0, 47, W-1, 49], fill=(34, 34, 44))
d.rectangle([0, 0, W-1, H-1], outline=(14, 14, 20), width=2)
d.rectangle([0, 48, 7, H-1], fill=(24, 24, 32))
d.rectangle([W-8, 48, W-1, H-1], fill=(24, 24, 32))
d.rectangle([0, H-8, W-1, H-1], fill=(24, 24, 32))

draw_door(d, 140, 4, 40, 44, (58, 44, 36), (34, 26, 22), (150, 140, 100))
draw_window(d, 40, 8, 60, 30, (28, 38, 66), (36, 40, 52), (44, 46, 60), night=True)
draw_poster(d, 232, 10, 44, 26, (40, 40, 52), (70, 60, 80))
draw_bed(d, 206, 56, 100, 66, (40, 42, 54), (72, 76, 94), (52, 56, 74), (162, 164, 174))
draw_desk(d, 16, 132, 84, 34, (74, 56, 42), (44, 34, 26), (60, 84, 116))
# chair
rect(d, 104, 140, 124, 166, (56, 44, 34), (34, 26, 20))
rect(d, 106, 142, 122, 150, (70, 56, 42))
draw_rug(d, 128, 156, 84, 48, (38, 38, 50), (26, 26, 36), (52, 52, 68))
rw.save(os.path.join(ROOT, "assets/rooms/real_room.png"))

# Prefer the PixelLab-generated rooms when they are available (see
# tools/pixellab_gen.py). Keep them as raw sources; tools/dress_rooms.py adds
# the hand-placed props and writes the final assets/rooms/*.png.
for key, dst in [("headspace2", "headspace_room"), ("real", "real_room")]:
    src = f"/tmp/opencode/pixellab_out/room_{key}.png"
    if os.path.exists(src):
        raw = os.path.join(ROOT, "assets/rooms/source", dst + "_raw.png")
        shutil.copy(src, raw)
        print("raw room ->", raw, "(run tools/dress_rooms.py)")

# ---------------------------------------------------------------- characters
for src, dst in [("ninja_blue/sprite.png", "ninja.png"),
                 ("samurai_blue/sprite.png", "samurai.png")]:
    shutil.copy(os.path.join(PACK, "content/character", src),
                os.path.join(ROOT, "assets/characters", dst))

# ---------------------------------------------------------------- music
for m in ["theme_dream.ogg", "theme_plain.ogg", "theme_lost_village.ogg", "theme_swamp.ogg"]:
    shutil.copy(os.path.join(PACK, "audio/music", m),
                os.path.join(ROOT, "assets/audio/music", m))

# ---------------------------------------------------------------- sfx
def env(n, a=0.01, d=0.15):
    t = np.linspace(0, n/SR, n, endpoint=False)
    atk = int(a*SR) or 1
    dec = int(d*SR) or 1
    e = np.ones(n)
    e[:atk] = np.linspace(0, 1, atk)
    tail = np.linspace(1, 0, dec)
    e[-dec:] = np.minimum(e[-dec:], tail)
    return t, e

def tone(freq, dur, kind="sine", vol=0.5, a=0.005, d=0.12, slide_to=None):
    n = int(dur*SR)
    t, e = env(n, a, d)
    f = np.full(n, float(freq)) if slide_to is None else np.linspace(freq, slide_to, n)
    ph = 2*np.pi*np.cumsum(f)/SR
    if kind == "sine": w = np.sin(ph)
    elif kind == "square": w = np.sign(np.sin(ph))
    elif kind == "tri": w = 2/np.pi*np.arcsin(np.sin(ph))
    else: w = 2*(ph/(2*np.pi) % 1.0) - 1
    return w*e*vol

def noise(dur, vol=0.4, a=0.002, d=0.1, lp=0.5):
    n = int(dur*SR)
    _, e = env(n, a, d)
    w = np.random.uniform(-1, 1, n)
    out = np.empty(n); acc = 0.0
    for i in range(n):
        acc += lp*(w[i]-acc); out[i] = acc
    return out*e*vol

def save(name, samples):
    x = np.clip(samples, -1, 1)
    data = (x*32767).astype("<i2").tobytes()
    with wave.open(os.path.join(ROOT, "assets/audio/sfx", name), "wb") as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(SR)
        f.writeframes(data)

def mix(*parts):
    n = max(len(p) for p in parts)
    out = np.zeros(n)
    for p in parts:
        out[:len(p)] += p
    return out

save("ui_move.wav", tone(880, 0.05, "square", 0.25, d=0.04))
save("ui_confirm.wav", mix(tone(660, 0.07, "square", 0.3, d=0.06),
                           np.concatenate([np.zeros(int(0.06*SR)), tone(990, 0.09, "square", 0.3, d=0.08)])))
save("step.wav", mix(noise(0.06, 0.25, d=0.05, lp=0.25), tone(120, 0.05, "sine", 0.2, d=0.04)))
save("hit.wav", mix(noise(0.18, 0.55, d=0.16, lp=0.6), tone(220, 0.18, "saw", 0.35, d=0.16, slide_to=70)))
save("heal.wav", np.concatenate([tone(f, 0.09, "sine", 0.35, d=0.08) for f in (523, 659, 784, 1046)]))
save("emotion.wav", mix(tone(1046, 0.35, "sine", 0.3, d=0.33),
                        np.concatenate([np.zeros(int(0.02*SR)), tone(1318, 0.33, "sine", 0.25, d=0.31)])))
save("door.wav", mix(noise(0.35, 0.35, a=0.02, d=0.33, lp=0.15), tone(90, 0.3, "sine", 0.3, d=0.28)))
save("battle_start.wav", np.concatenate([
    tone(392, 0.12, "square", 0.3, d=0.11), tone(523, 0.12, "square", 0.3, d=0.11),
    tone(659, 0.12, "square", 0.3, d=0.11),
    mix(tone(784, 0.3, "square", 0.32, d=0.28), noise(0.3, 0.2, d=0.28, lp=0.5))]))
save("victory.wav", np.concatenate([tone(f, 0.13, "square", 0.3, d=0.12) for f in (523, 659, 784, 1046, 1318)]))
save("defeat.wav", np.concatenate([tone(f, 0.2, "saw", 0.3, d=0.19) for f in (400, 300, 200, 120)]))

print("done: rooms + sprites + music + sfx")
