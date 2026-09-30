"""Validate generated mobile branding and render local safe-zone previews."""

import argparse
import json
import plistlib
import xml.etree.ElementTree as ET
from hashlib import sha256

import numpy as np
from PIL import Image, ImageDraw, ImageFont

from generate_branding import BLUE, OUTPUT, ROOT, SOURCE, SOURCE_HASH, check_safe_circle


def finalize_generator_output():
    project = ROOT / "ios/Runner.xcodeproj/project.pbxproj"
    text = project.read_text(encoding="utf-8")
    text = text.replace(
        "ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS = AppIcon;",
        "ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS = YES;",
    )
    project.write_text(text, encoding="utf-8", newline="\n")
    for path in (ROOT / "android/app/src/main/res").glob("values*/styles.xml"):
        text = path.read_text(encoding="utf-8")
        path.write_text("\n".join(line.rstrip() for line in text.splitlines()) + "\n",
                        encoding="utf-8", newline="\n")


def verify():
    assert sha256(SOURCE.read_bytes()).hexdigest() == SOURCE_HASH
    master = Image.open(OUTPUT / "nexlingo_app_icon.png")
    assert master.size == (1024, 1024) and master.mode == "RGB"
    assert master.getpixel((0, 0)) == BLUE
    assert master.getpixel((1023, 1023)) == BLUE
    for name in ("adaptive_foreground", "monochrome"):
        image = Image.open(OUTPUT / f"nexlingo_{name}.png")
        assert image.mode == "RGBA" and image.getpixel((0, 0))[3] == 0
        check_safe_circle(image, 1024 * 66 / 108 / 2)
    mono = np.array(Image.open(OUTPUT / "nexlingo_monochrome.png"))
    assert np.all(mono[mono[:, :, 3] > 0, :3] == 255)
    res = ROOT / "android/app/src/main/res"
    for density, scale in [("mdpi", 1), ("hdpi", 1.5), ("xhdpi", 2),
                           ("xxhdpi", 3), ("xxxhdpi", 4)]:
        icon = Image.open(res / f"mipmap-{density}/ic_launcher.png")
        assert icon.size == (int(48 * scale),) * 2
        for name in ("foreground", "monochrome"):
            image = Image.open(res / f"drawable-{density}/ic_launcher_{name}.png")
            assert image.size == (int(108 * scale),) * 2
        for prefix in ("drawable", "drawable-night"):
            image = Image.open(res / f"{prefix}-{density}/splash.png")
            assert image.size == (int(96 * scale),) * 2
            image = Image.open(res / f"{prefix}-{density}/android12splash.png")
            assert image.size == (int(288 * scale),) * 2
    adaptive = ET.parse(res / "mipmap-anydpi-v26/ic_launcher.xml").getroot()
    assert all(adaptive.find(name) is not None for name in ("background", "foreground", "monochrome"))
    for folder in ("values-v31", "values-night-v31"):
        theme = ET.parse(res / folder / "styles.xml").find("style[@name='LaunchTheme']")
        values = {item.attrib["name"]: item.text for item in theme}
        assert values["android:windowSplashScreenBackground"] == "#FFFFFF"
        assert values["android:windowSplashScreenAnimatedIcon"] == "@drawable/android12splash"
        assert "android:windowSplashScreenIconBackgroundColor" not in values
    for path in res.glob("drawable*/background.png"):
        assert Image.open(path).convert("RGB").getextrema() == ((255, 255),) * 3
    for path in res.rglob("*.xml"):
        ET.parse(path)

    catalog = ROOT / "ios/Runner/Assets.xcassets"
    slots = json.loads((catalog / "AppIcon.appiconset/Contents.json").read_text())["images"]
    assert len(slots) == 25
    for slot in slots:
        image = Image.open(catalog / "AppIcon.appiconset" / slot["filename"])
        size = int(float(slot["size"].split("x")[0]) * float(slot["scale"][:-1]))
        assert image.size == (size, size)
        assert "A" not in image.getbands(), slot["filename"]
    for slot in json.loads((catalog / "LaunchImage.imageset/Contents.json").read_text())["images"]:
        size = int(96 * float(slot["scale"][:-1]))
        assert Image.open(catalog / "LaunchImage.imageset" / slot["filename"]).size == (size, size)
    plist = plistlib.loads((ROOT / "ios/Runner/Info.plist").read_bytes())
    assert plist["UILaunchStoryboardName"] == "LaunchScreen"
    assert plist["CFBundleURLTypes"][0]["CFBundleURLSchemes"] == ["englishapp"]
    ET.parse(ROOT / "ios/Runner/Base.lproj/LaunchScreen.storyboard")
    project = (ROOT / "ios/Runner.xcodeproj/project.pbxproj").read_text()
    assert "ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS = AppIcon;" not in project
    assert project.count("ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;") == 3
    print("PASS: source hash, alpha, safe zones, 5 Android densities, 25 iOS icon slots, splash resources.")


def previews():
    output = ROOT / "artifacts/ui-review/native-branding"
    output.mkdir(parents=True, exist_ok=True)
    sheet = Image.new("RGB", (1280, 760), "#F1F3F7")
    draw = ImageDraw.Draw(sheet)
    font = ImageFont.load_default(size=18)
    foreground = Image.open(OUTPUT / "nexlingo_adaptive_foreground.png")
    scaled = foreground.resize((360, 360), Image.Resampling.LANCZOS).crop((60, 60, 300, 300))
    android = Image.new("RGBA", (240, 240), (*BLUE, 255))
    android.alpha_composite(scaled)
    for index, name in enumerate(("Circle", "Squircle", "Rounded", "Teardrop", "iOS")):
        mask = Image.new("L", (240, 240))
        md = ImageDraw.Draw(mask)
        if name == "Circle":
            md.ellipse((0, 0, 239, 239), fill=255)
        elif name == "Squircle":
            y, x = np.mgrid[:240, :240] / 119.5 - 1
            mask = Image.fromarray(((x ** 4 + y ** 4 <= 1) * 255).astype(np.uint8))
        elif name == "Teardrop":
            md.ellipse((0, 0, 239, 239), fill=255)
            md.rectangle((120, 0, 239, 120), fill=255)
        else:
            md.rounded_rectangle((0, 0, 239, 239), radius=54, fill=255)
        icon = android if name != "iOS" else Image.open(OUTPUT / "nexlingo_app_icon.png").resize((240, 240))
        x = 8 + index * 256
        sheet.paste(icon, (x, 44), mask)
        draw.text((x, 12), name, fill="black", font=font)
        thumb = icon.copy().convert("RGBA")
        thumb.putalpha(mask)
        sheet.paste(thumb.resize((48, 48), Image.Resampling.LANCZOS), (x + 96, 310),
                    thumb.resize((48, 48), Image.Resampling.LANCZOS))
    for index, width in enumerate((320, 390, 430)):
        phone = Image.new("RGBA", (width, 320), "white")
        splash = Image.open(OUTPUT / "nexlingo_splash_logo.png").resize((96, 96), Image.Resampling.LANCZOS)
        phone.alpha_composite(splash, ((width - 96) // 2, 112))
        x = (0, 350, 760)[index]
        sheet.paste(phone, (x, 410))
        draw.text((x + 8, 380), f"Splash footprint: {width}px phone", fill="black", font=font)
    sheet.save(output / "mask-and-splash-preview.png")
    print(f"Preview: {output / 'mask-and-splash-preview.png'}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--fix-generator-output", action="store_true")
    args = parser.parse_args()
    if args.fix_generator_output:
        finalize_generator_output()
    verify()
    previews()
