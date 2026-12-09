# Compact Profile Identity

User requests a compact root Profile header without greeting. Keep the existing
toolbar/settings route, portfolio, roadmap and subscription sections unchanged.
Avatar on the left, name/email on the right in one content-sized row. Remove left
accent rule, reduce bottom spacing and retain a shallow scenic transition.

Missing image uses existing AppAvatar fallback; missing name falls back to email
then localized Profile. Long names/emails and large text wrap in Expanded without
ellipsis or fixed header height. API/loading/error/session behavior is unchanged.
No new actions, permissions or product semantics. User request approves this scope.
No installed applicable specialist skill; follow existing design tokens and UX.

Plan: inspect existing header/callers -> update row -> assert layout/absence of
greeting -> profile tests, scoped analyzer and light/dark small-screen renders.

Verification: formatter and scoped analyzer clean. Profile suite 87 passed;
after bounding scenery height, reran all 58 profile page tests successfully.
Assertions cover no greeting, side-by-side avatar/name, aligned name/email and
compact identity height at normal scale across widths/locales. Reviewed
`learner-profile-390.0-1.0-vi-false.png` and `profile-long-320-1.6-true.png` in
`artifacts/ui-review/profile-compact-2026-11-04/`. Capped scenery height after
large-text review so artwork does not expand behind long identity text.
