# Native Branding

`logo_app_source.png` is the approved source. Never overwrite it. Derived PNGs
in `generated/` are build inputs, not Flutter runtime assets. No AI-generated
redraw is used: `tool/generate_branding.py` extracts the original pale shapes
using their color separation from the blue tile, retaining source RGB shading.

## Regenerate

Python tooling requires Pillow >= 10.1, numpy and scipy (development only):

```sh
python tool/generate_branding.py
fvm dart run flutter_launcher_icons
fvm dart run flutter_native_splash:create
python tool/verify_branding.py --fix-generator-output
```

- Master: opaque square 1024px, 680px artwork, no baked outer corner mask.
- Adaptive: transparent 1024px, 512px artwork within the 66/108 safe circle.
  The config inset is zero because padding is already included in the bitmap.
- Monochrome: centered 496px solid white alpha mask of N and cap only.
- Splash: blue silhouette of the same source on transparency, 360px artwork
  at 4x density (90 logical pixels, 21-28% of 320-430px phone widths).
- Android 12+: same 360px artwork on a dedicated 1152px transparent canvas;
  no icon background circle and no extra scaling or double padding.
- Solid blue `#0154EF` is sampled from source pixel `(600, 1000)`.

White splash is intentional in both light and dark modes. Generators target
Android/iOS only and use shared main resources for all Android flavors. Native
splash is removed on Flutter's first frame, with no preserve/remove calls,
timer or routing changes. The existing onboarding asset reference to the
launcher bitmap remains unchanged; it now reads the regenerated NexLingo icon.

The source hash guard prevents silently applying the original extraction
threshold/region to a different logo. Review the script if replacing the source.

The verification script also creates local mask/splash previews under ignored
`artifacts/ui-review/native-branding/`. With `--fix-generator-output` it repairs
the launcher's overly broad Xcode setting replacement (the Swift asset-symbol
boolean must remain `YES`, not `AppIcon`) and trims generated XML whitespace.
It does not change the `ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon` setting.

Package configuration references:
[launcher icons](https://pub.dev/packages/flutter_launcher_icons/versions/0.14.4),
[native splash](https://pub.dev/packages/flutter_native_splash/versions/2.4.8).

Manual QA: cold start from launcher on Android pre-12/12+/13 themed icons,
circle/squircle/OEM masks, and iPhone/iPad light/dark mode. Reinstall if an OS
launcher caches a previous icon. Check actual splash-to-first-frame handoff.
