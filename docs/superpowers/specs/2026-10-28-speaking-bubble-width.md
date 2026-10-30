# Speaking Bubble Width and Hint Surface

User requests messenger-style width limits and a softer distinct hint color.
Use one 76% maximum of the available timeline width for AI/student messages,
pending messages, typing and hints, capped at 480dp on wide screens. Reserve
avatar/gap space independently so the row cannot overflow. Short text sizes
naturally; long content wraps and grows vertically. Existing inline audio and
left/right ownership remain intact.

Hint uses the semantic warning surface and a subtle warning border in both
themes; text retains normal surface contrast. No new hint action, automatic
submission, request, route, translation or conversation-state change.

Implement through the existing shared message shell and design metrics, update
the existing messenger interaction checks for both roles/hints, verify long
content at phone/large-text/tablet widths, format/analyze and inspect captures.
User direction authorizes this presentation refinement; repository UX/design
guidance applies and no applicable specialist skill is available.

## Verification

- Formatter, scoped analyzer and diff whitespace checks pass.
- All 46 Speaking page tests pass. Corrected the legacy assignment-completion
  fixture to enter its selected scenario explicitly, matching the existing
  assignment ownership guard; production assignment behavior was untouched.
- Reviewed long AI messages and multi-paragraph hints at 390dp and 320dp/1.6x;
  720dp capture and width-bound assertions pass, including both roles and hints.
- Captures: `artifacts/ui-review/speaking-2026-09-13/bubble-width-2026-10-28`.
- No physical-device or remote CI run was performed.

## Messenger Reference Follow-up

The user finds the first pass too wide and rejects the warm hint color. Limit
the entire message group (bubble + 36dp avatar + 8dp gap) to 78% of available
timeline width; keep the 480dp cap for the bubble itself. This leaves an actual
opposite-side gutter instead of adding avatars outside the percentage limit.
Use 24dp bubble corners with a 6dp lower sender-side corner and bottom-aligned
avatars. Hints use the existing pale-blue primary surface and a subtle blue
border. Retain original text contrast, wrapping, audio and hint interactions.

Follow-up verified: 46 Speaking page tests pass; scoped analyzer and formatter
are clean. Reviewed new 390dp, 320dp/1.6x and 720dp renders in
`artifacts/ui-review/speaking-2026-09-13/messenger-bubbles-2026-10-28`.
