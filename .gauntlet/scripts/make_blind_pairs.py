#!/usr/bin/env python3
"""
Generate anonymized side-by-side A/B blind comparison images for the Gauntlet Loop.
Never writes identifying labels into the PNGs; records the A/B mapping privately
to `.gauntlet/blind_pairs/r<round>_answer_key.json`.
"""
import argparse
import glob
import json
import os
import random
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
BAR_DIR = os.path.join(ROOT, ".gauntlet", "bar")
CAPTURES_DIR = os.path.join(ROOT, ".gauntlet", "captures")
OUT_DIR = os.path.join(ROOT, ".gauntlet", "blind_pairs")

ALL_PIECES = ["arena", "luthiery", "microtonal", "soundbox", "dojo", "vault"]
ALL_QUADRANTS = ["iphone_dark", "iphone_light", "ipad_dark", "ipad_light"]


def load_benchmarks():
    iphone_bars = sorted(glob.glob(os.path.join(BAR_DIR, "*_iphone_*.*")))
    ipad_bars = sorted(glob.glob(os.path.join(BAR_DIR, "*_ipad_*.*")))
    valid_iphone = [p for p in iphone_bars if p.lower().endswith((".png", ".jpg", ".jpeg"))]
    valid_ipad = [p for p in ipad_bars if p.lower().endswith((".png", ".jpg", ".jpeg"))]
    if not valid_iphone:
        raise RuntimeError(f"No iPhone benchmark images found in {BAR_DIR}")
    if not valid_ipad:
        valid_ipad = valid_iphone
    return {"iphone": valid_iphone, "ipad": valid_ipad}


def resize_to_height(img: Image.Image, target_h: int) -> Image.Image:
    w, h = img.size
    if h <= 0:
        return img
    scale = target_h / float(h)
    new_w = max(1, int(round(w * scale)))
    return img.resize((new_w, target_h), Image.Resampling.LANCZOS)


def make_pair_image(left_img: Image.Image, right_img: Image.Image, out_path: str):
    target_h = 1320
    l_res = resize_to_height(left_img.convert("RGB"), target_h)
    r_res = resize_to_height(right_img.convert("RGB"), target_h)

    pad = 36
    header_h = 64
    gap = 40
    total_w = pad + l_res.width + gap + r_res.width + pad
    total_h = header_h + target_h + pad

    canvas = Image.new("RGB", (total_w, total_h), (24, 26, 32))
    draw = ImageDraw.Draw(canvas)

    try:
        font = ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial Bold.ttf", 28)
    except Exception:
        font = ImageFont.load_default()

    draw.text((pad + l_res.width // 2 - 60, 18), "OPTION A", fill=(236, 232, 224), font=font)
    draw.text((pad + l_res.width + gap + r_res.width // 2 - 60, 18), "OPTION B", fill=(236, 232, 224), font=font)

    canvas.paste(l_res, (pad, header_h))
    canvas.paste(r_res, (pad + l_res.width + gap, header_h))
    canvas.save(out_path, "PNG", optimize=True)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--round", type=int, required=True)
    parser.add_argument("--pieces", nargs="*", default=ALL_PIECES)
    args = parser.parse_args()

    os.makedirs(OUT_DIR, exist_ok=True)
    benchmarks = load_benchmarks()
    rng = random.Random(20261213 + args.round * 97)

    key_path = os.path.join(OUT_DIR, f"r{args.round}_answer_key.json")
    answer_key = {}
    if os.path.exists(key_path):
        with open(key_path, "r", encoding="utf-8") as f:
            answer_key = json.load(f)

    created = 0
    for piece in args.pieces:
        for quad in ALL_QUADRANTS:
            cap_path = os.path.join(CAPTURES_DIR, f"{piece}_{quad}.png")
            if not os.path.exists(cap_path):
                raise FileNotFoundError(f"Missing PolyBox capture: {cap_path}")

            device_class = "ipad" if quad.startswith("ipad") else "iphone"
            pool = benchmarks[device_class]
            bar_path = pool[(ALL_PIECES.index(piece) + ALL_QUADRANTS.index(quad) + args.round) % len(pool)]

            poly_img = Image.open(cap_path)
            bar_img = Image.open(bar_path)
            poly_on_left = rng.choice([True, False])

            out_name = f"r{args.round}_{piece}_{quad}.png"
            out_path = os.path.join(OUT_DIR, out_name)

            if poly_on_left:
                make_pair_image(poly_img, bar_img, out_path)
            else:
                make_pair_image(bar_img, poly_img, out_path)

            answer_key[out_name] = {
                "piece": piece,
                "quadrant": quad,
                "polybox_side": "A" if poly_on_left else "B",
                "benchmark_file": os.path.basename(bar_path),
            }
            created += 1

    with open(key_path, "w", encoding="utf-8") as f:
        json.dump(answer_key, f, indent=2)
    print(f"Created {created} blind pairs for round {args.round} in {OUT_DIR}")


if __name__ == "__main__":
    main()
