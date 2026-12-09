# Scenic Personal Information

User-approved reference: pale mountain background, elevated circular avatar with
camera overlay, one rounded account-information frame and three icon/label/value
rows. This supersedes the outlined fields in read mode only. No product changes.

Journey remains Settings -> Personal information -> AppBar Edit / camera -> draft
-> explicit Save. Back, cancellation, validation and account ownership stay intact.
Existing AppBar stays centered with Edit on the right. No personal fixture data
from the mockup is hardcoded. Short phone label in view, optional label in edit.

States: initial loading waits for profile/avatar; read mode uses summary rows;
edit uses the existing white editable inputs and gray read-only email; saving and
picking block duplicates; errors use existing banner; absent phone uses localized
fallback; missing avatar uses a blue person silhouette. No lock icon.

Presentation: bundle a generated text-free landscape, decorative semantics
excluded and interactions unaffected. Use semantic colors in dark mode, softened
artwork, single frame shadow and no animation. Long values wrap, icons keep stable
dimensions, narrow/large-text screens scroll. Preserve keyboard dismissal and
48dp camera/edit targets. UI review uses light/dark and 320px large text.

No applicable installed Superpowers/UI specialist skill; use repository design
contracts. Explicit reference approves this visual scope; no blocking unknowns.

## Verification

- `flutter analyze --no-pub lib/features/profile test/features/profile`: clean.
- Profile suite: 87 passed; profile information router checks: 3 passed.
- Updated old title assertions and asserted summary has no input decorators.
- Reviewed `personal-view-false.png`, `personal-edit-true.png` and
  `profile-details-320-1.6-true.png` under
  `artifacts/ui-review/profile-scenic-2026-11-04/`. Long values wrap without overflow;
  edit mode retains disabled email and keyboard-aware scroll.
- Decorative image lives in `assets/images/profile_information_landscape.png`;
  no live identity text is baked into it. No backend/native behavior changed.
- No device installation, live upload or new APK build for this visual-only change.
