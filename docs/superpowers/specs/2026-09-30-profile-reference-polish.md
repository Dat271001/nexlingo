# Profile Reference Polish

Approved by the user's screenshot and quick-change request. Visual scope only;
no tests, analyzer or builds. Existing product context and shared component rules
were inspected; no suitable specialist skill is available.

## Contract And Plan

- Profile keeps the real name/email, refresh/error states and details sheet.
- Use a left-aligned title, blue identity card, white outlined options group and
  tonal icons. Reuse the existing layered layout, card and navigation rows.
- Keep existing settings/password routes. Logout remains red outlined; delete
  account becomes red filled below it, with existing confirmation, disabled and
  loading behavior. Do not add the sample's employee/department data.
- Shared confirmation secondary actions use neutral black in light mode and
  readable light text in dark mode, not primary blue.
- Maintain natural card height, small-screen/large-text stacking and scrolling.
- The blue identity card is an explicit user-approved exception to the normal
  neutral card palette. Use existing brand tokens, no shadow/blur additions.

Implement in ProfilePage/shared dialog; update the existing delete-button test
finder to its new control type without running tests. Format and inspect diff.
Rendered/device verification is not performed in this quick change.

## October 2 Compact Follow-up

Approved by the user's request for slightly smaller Profile elements. Keep the
shared primary AppBar unchanged. Reduce identity avatar 64 to 48, glyph 32 to 24,
padding 20 to 16 and radius 24 to 20; name uses titleSmall, email bodySmall.
Enable an opt-in compact NexLingoNavigationRow only on Profile: 40px tonal icon
container, 20px glyph, 14px title and 12px supporting copy. Use tighter group
padding/dividers and 48px action buttons with 12px radius. Keep natural row
growth, large-text stacking, 48px touch targets and all existing callbacks.
Other navigation-row consumers and destructive confirmation semantics stay
unchanged. Format/diff review only; no rendered/test/analyzer/build verification.
