# Registration Legal Notice

User-approved scope: remove the required terms checkbox and all related local
fields, validation and copy. Replace it with a localized notice below Register
and Login actions; Terms and Privacy open the same public URLs as Profile.

Journey: valid registration still calls the same backend payload, then returns
to Login without authenticating. Name/email/password/confirmation validation and
droppable submission remain. The removed consent flag was local-only.

States: idle notice is readable and its two links are tappable; registration or
browser-launch pending disables duplicate link launches; launch failure uses the
existing transient error banner and leaves inputs intact; completion after route
disposal is ignored. No new backend fields, legal claims or consent persistence.

Reuse AuthCard/buttons, localization, notification and the existing browser
fallback. Move that launcher to core/navigation for both features. Inline linked
text wraps at small widths and large text scales. No relevant installed design
specialist/Superpowers skill; apply repository conventions directly.

Plan: remove local flag through presentation/domain; share launcher; add notice;
update focused registration/router/layout/launcher tests and localized strings;
format, scoped analyze, widget captures and diff check. No build/device tests.

## Verification

- 56 focused tests pass: 23 registration/domain/BLoC/launcher, 29 auth layout,
  three Profile link checks and one actual-router registration-to-Login check.
- The router test now uses its existing AuthenticationFlow test wrapper; its old
  SessionBloc-only wrapper could no longer build Login. Production routing is
  unchanged. Launcher test arguments are typed instead of dynamically indexed.
- Scoped analyzer reports no issues. Localization regenerated; formatter and
  scoped diff check pass. No acceptedTerms/termsLabel/termsRequired references
  remain in lib or tests.
- Inspected Vietnamese registration notice at 390px/default scale and
  320px/1.6 scale in `.dart_tool/registration-legal-ui/`. Notice uses the actual
  localized submit label; links wrap inline beneath both buttons. Test fixtures
  cover English/Vietnamese, dark mode, keyboard and 320-1024px widths.
- No native build, device run or live registration request performed.

Follow-up: shorten notice to "Đăng ký là đồng ý với Điều khoản và Chính sách
bảo mật." Use 11px base text with 1.4 line height (still respects text scaling).
The shorter Terms label applies only to registration; Profile labels, link URLs
and submission behavior remain unchanged.

Latest approved copy: "Bằng cách tiếp tục, bạn đồng ý với Điều khoản và Chính
sách." Retain 11px text and the existing Terms/Privacy URLs. Use a registration-
specific Privacy label so Profile's label remains unchanged.
