#!/usr/bin/env python3
"""Generate PixelLab assets for the OMORI-like demo.

Usage:
  python3 tools/pixellab_gen.py character
  python3 tools/pixellab_gen.py walk <character_id>
  python3 tools/pixellab_gen.py balance
  python3 tools/pixellab_gen.py download <character_id>

Token is read from ~/.pixellab_token.
"""
import base64
import json
import os
import sys
import time
import urllib.request
import urllib.error

BASE = "https://api.pixellab.ai/v2"
TOKEN = open(os.path.expanduser("~/.pixellab_token")).read().strip()
OUT = "/tmp/opencode/pixellab_out"
os.makedirs(OUT, exist_ok=True)


def api(path, data=None, method=None):
    body = json.dumps(data).encode() if data is not None else None
    req = urllib.request.Request(BASE + path, data=body, method=method or ("POST" if body else "GET"))
    req.add_header("Authorization", "Bearer " + TOKEN)
    if body:
        req.add_header("Content-Type", "application/json")
    try:
        with urllib.request.urlopen(req, timeout=180) as resp:
            raw = resp.read()
    except urllib.error.HTTPError as e:
        print("HTTP", e.code, e.reason)
        print(e.read().decode(errors="replace"))
        raise
    try:
        return json.loads(raw.decode())
    except Exception:
        return raw


def poll(job_id, label, timeout_s=900):
    start = time.time()
    while time.time() - start < timeout_s:
        j = api("/background-jobs/" + job_id)
        lr = j.get("last_response") or {}
        print(f"[{label}] {j.get('status')} queue={lr.get('queue_position')} eta={lr.get('estimated_wait_seconds')}", flush=True)
        if j.get("status") in ("completed", "failed"):
            return j
        time.sleep(5)
    raise SystemExit("poll timeout")


def balance():
    b = api("/balance")
    print(json.dumps(b, indent=1))
    return b


def character():
    balance()
    payload = {
        "description": (
            "cute chibi boy with messy dark purple-black hair, pale skin, big dark eyes, "
            "white collared shirt, black vest, black shorts, small green bow tie, "
            "16-bit RPG pixel art, thick single color black outline, flat shading, "
            "standing idle, transparent background"
        ),
        "image_size": {"width": 32, "height": 32},
        "view": "low top-down",
        "outline": "single color black outline",
        "shading": "flat shading",
        "detail": "medium detail",
        "text_guidance_scale": 9.0,
        "seed": 424242,
    }
    res = api("/create-character-with-4-directions", payload)
    print(json.dumps(res, indent=1))
    with open(os.path.join(OUT, "character_job.json"), "w") as f:
        json.dump(res, f, indent=1)
    job = poll(res["background_job_id"], "character")
    print(json.dumps(job, indent=1)[:3000])
    with open(os.path.join(OUT, "character_done.json"), "w") as f:
        json.dump(job, f, indent=1)
    balance()


def walk(character_id, direction=None, group_id=None):
    """Trial plans allow one parallel generation, so animate one direction per call."""
    balance()
    dirs = [direction] if direction else ["south", "east", "north", "west"]
    for d in dirs:
        payload = {
            "character_id": character_id,
            "animation_name": "walk",
            "mode": "template",
            "template_animation_id": "walking",
            "directions": [d],
            "async_mode": True,
        }
        if group_id:
            payload["animation_group_id"] = group_id
        res = api("/characters/animations", payload)
        print(json.dumps(res, indent=1))
        job_ids = res.get("background_job_ids") or []
        job = poll(job_ids[0], "walk-" + d) if job_ids else res
        lr = job.get("last_response") or {}
        print(json.dumps({k: v for k, v in lr.items() if k not in ("images", "frames")}, indent=1)[:2500])
        group_id = group_id or lr.get("animation_group_id") or res.get("animation_group_id")
        with open(os.path.join(OUT, f"walk_{d}_done.json"), "w") as f:
            json.dump(job, f, indent=1)
        balance()


def save_data_uri(data_uri, path):
    b = data_uri.split(",", 1)[-1]
    with open(path, "wb") as f:
        f.write(base64.b64decode(b))
    print("saved", path)


def room(key, prompt, seed=None):
    balance()
    payload = {
        "description": prompt,
        "image_size": {"width": 320, "height": 240},
        "view": "low top-down",
        "outline": "single color black outline",
        "shading": "detailed shading",
        "detail": "highly detailed",
        "text_guidance_scale": 9.0,
        "seed": seed if seed is not None else (777001 if key == "headspace" else 777002),
    }
    res = api("/create-image-pixflux", payload)
    print(json.dumps({k: v for k, v in res.items() if k != "image"}, indent=1))
    save_data_uri(res["image"]["base64"], os.path.join(OUT, f"room_{key}.png"))
    balance()


def sprite(key, prompt, size=(64, 64), seed=None):
    balance()
    payload = {
        "description": prompt,
        "image_size": {"width": size[0], "height": size[1]},
        "view": "low top-down",
        "outline": "single color black outline",
        "shading": "detailed shading",
        "detail": "highly detailed",
        "text_guidance_scale": 9.0,
        "no_background": True,
        "seed": seed if seed is not None else 333001,
    }
    res = api("/create-image-pixflux", payload)
    print(json.dumps({k: v for k, v in res.items() if k != "image"}, indent=1))
    save_data_uri(res["image"]["base64"], os.path.join(OUT, f"{key}.png"))
    balance()


def ui(key, prompt, size=(512, 192), seed=555001):
    balance()
    payload = {
        "description": prompt,
        "image_size": {"width": size[0], "height": size[1]},
        "no_background": False,
        "seed": seed,
    }
    res = api("/generate-ui-v2", payload)
    print(json.dumps(res, indent=1))
    jid = res.get("background_job_id", "")
    job = poll(jid, "ui-" + key)
    lr = job.get("last_response") or {}
    print(json.dumps({k: v for k, v in lr.items() if k not in ("image", "images")}, indent=1)[:2000])
    imgs = lr.get("images") or ([lr["image"]] if lr.get("image") else [])
    for i, im in enumerate(imgs):
        save_data_uri(im["base64"], os.path.join(OUT, f"ui_{key}_{i}.png"))
    with open(os.path.join(OUT, f"ui_{key}_job.json"), "w") as f:
        json.dump(job, f, indent=1)
    balance()


def download(character_id):
    raw = api(f"/characters/{character_id}/zip")
    path = os.path.join(OUT, f"character_{character_id}.zip")
    with open(path, "wb") as f:
        f.write(raw)
    print("saved", path, len(raw), "bytes")


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else "balance"
    if cmd == "character":
        character()
    elif cmd == "walk":
        walk(sys.argv[2], sys.argv[3] if len(sys.argv) > 3 else None,
             sys.argv[4] if len(sys.argv) > 4 else None)
    elif cmd == "download":
        download(sys.argv[2])
    elif cmd == "room":
        room(sys.argv[2], sys.argv[3], int(sys.argv[4]) if len(sys.argv) > 4 else None)
    elif cmd == "ui":
        size = (int(sys.argv[4]), int(sys.argv[5])) if len(sys.argv) > 5 else (512, 192)
        ui(sys.argv[2], sys.argv[3], size)
    elif cmd == "sprite":
        sprite(sys.argv[2], sys.argv[3])
    else:
        balance()
