# Personal Information Polish

Explicit user request: remove the avatar from Personal information, use the
shared centered detail AppBar typography/colors, clarify the content and remove
the email subtitle from its Settings entry.

Keep this a read-only, live SessionBloc-backed page with name/email only. No new
fields, editing, verification badges or network calls. Remove the decorative
identity band and duplicated name. Use clear field labels, plain blue icons,
selectable values and quiet separators on the theme surface. Missing values keep
the localized placeholder. Natural heights and scrolling handle long identity,
320px and large text. AppBar wraps only when needed without shrinking its font.
Back preserves Settings caller; direct-entry fallback remains Profile.

Verify account actions remain unchanged, avatar is absent, each value appears
once, Settings hides email, AppBar is centered with shared style, and VI/EN,
light/dark, long values and session updates work. Format, scoped analyzer/tests
and rendered UI review are required; no commit/push.
