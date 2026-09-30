"""Derive native branding from the approved source without redrawing its mark.

Requires Pillow, numpy and scipy. Run from any directory with Python 3.
"""

from hashlib import sha256
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "assets/logo/logo_app_source.png"
OUTPUT = ROOT / "assets/logo/generated"
SOURCE_HASH = "b68d380877527920946df3348f7df0899a81f99988091a187c5dbd307efda6eb"
BLUE = (1, 84, 239)  # Original tile pixel at (600, 1000), not a new brand color.


def extract_mark():
    source_bytes = SOURCE.read_bytes()
    if sha256(source_bytes).hexdigest() != SOURCE_HASH:
        raise ValueError("Source changed; review the extraction region before regenerating.")
    source = Image.open(SOURCE).convert("RGB")
    # This inner region excludes the white surround and the rounded blue tile.
    crop = np.array(source.crop((280, 240, 1000, 958)))
    # The tile is cyan on the left and deeper blue on the right. Separate those
    # backgrounds without trimming the cap's original darker blue folded edge.
    threshold = np.where(np.arange(280, 1000) < 600, 60, 24)
    labels, _ = ndimage.label(crop[:, :, 0] > threshold)
    sizes = np.bincount(labels.ravel())
    components = np.flatnonzero(sizes > 100)
    components = components[components != 0]
    if len(components) != 7:
        raise ValueError("Expected N, left stroke, cap, cap base, tassel and two sparkles.")
    mask = np.isin(labels, components)
    ys, xs = np.where(mask)
    bounds = (xs.min(), ys.min(), xs.max() + 1, ys.max() + 1)
    rgba = np.dstack((crop, mask.astype(np.uint8) * 255))
    mark = Image.fromarray(rgba).crop(bounds)

    # The themed icon keeps N + cap, omitting only the two existing sparkles.
    mono_mask = mask.copy()
    for component in components:
        cy, cx = ndimage.center_of_mass(mask, labels, int(component))
        if cy + 240 < 400 and 600 < cx + 280 < 810:
            mono_mask[labels == component] = False
    mono = Image.new("RGBA", (crop.shape[1], crop.shape[0]), (255, 255, 255, 0))
    mono.putalpha(Image.fromarray(mono_mask.astype(np.uint8) * 255))
    return mark, mono.crop(mono.getbbox())


def on_canvas(mark, size, artwork_size, background=(0, 0, 0, 0)):
    scaled = mark.copy()
    scaled.thumbnail((artwork_size, artwork_size), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (size, size), background)
    canvas.alpha_composite(scaled, ((size - scaled.width) // 2, (size - scaled.height) // 2))
    return canvas


def check_safe_circle(image, radius):
    alpha = np.array(image.getchannel("A"))
    ys, xs = np.where(alpha > 8)
    center = (image.width - 1) / 2
    actual = np.hypot(xs - center, ys - center).max()
    if actual > radius:
        raise ValueError(f"Artwork radius {actual:.1f} exceeds safe circle {radius:.1f}")
    print(f"Safe circle: artwork radius {actual:.1f}px <= {radius:.1f}px")


def main():
    mark, mono = extract_mark()
    OUTPUT.mkdir(parents=True, exist_ok=True)
    master = on_canvas(mark, 1024, 680, (*BLUE, 255)).convert("RGB")
    foreground = on_canvas(mark, 1024, 512)
    monochrome = on_canvas(mono, 1024, 496)
    splash_mark = Image.new("RGBA", mark.size, (*BLUE, 0))
    splash_mark.putalpha(mark.getchannel("A"))
    splash = on_canvas(splash_mark, 384, 360)
    android12 = on_canvas(splash_mark, 1152, 360)
    check_safe_circle(foreground, 1024 * 66 / 108 / 2)
    check_safe_circle(monochrome, 1024 * 66 / 108 / 2)
    check_safe_circle(android12, 768 / 2)
    variants = {
        "nexlingo_app_icon.png": master,
        "nexlingo_adaptive_foreground.png": foreground,
        "nexlingo_monochrome.png": monochrome,
        "nexlingo_splash_logo.png": splash,
        "nexlingo_splash_android12.png": android12,
    }
    for filename, image in variants.items():
        image.save(OUTPUT / filename, optimize=True)
        print(f"{filename}: {image.size}, {image.mode}")
    assert sha256(SOURCE.read_bytes()).hexdigest() == SOURCE_HASH


if __name__ == "__main__":
    main()
