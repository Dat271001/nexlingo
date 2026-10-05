# Unified Primary App Bars

Approved by the user's request to make all AppBars primary blue. Supersedes the
Back-only color rule in `2026-09-30-primary-back-app-bars.md`.

All existing Material AppBars, including tab roots, setup waiting/recovery and
detail screens, use primary/onPrimary via AppBarTheme. Titles are centered,
18px semibold. Status-bar icon contrast follows primary in both themes, and
scrolling does not add a tint/elevation. Remove feature-specific white overrides.
Games measure long/localized titles with the same shared title style.

Keep routes, Back/close callbacks, actions, SafeArea and all loading/error/data
states unchanged. Do not add AppBars to Home/auth or other custom headers.
Use existing theme tokens; no backend or product changes.

Quick verification: format, scoped diff check and source review. Update theme
expectations; no test/analyzer/build/device or rendered UI run in this pass.

## October 3 Tab Root Exception

Approved by the user's latest request: existing bottom-tab AppBars now use a
white surface, dark title aligned left (leading edge), without shadow or tint
when scrolling. This supersedes only the tab-root portion of the original rule.
Practice, Progress and Profile share `nexLingoTabAppBar`; Home and Roadmap retain
their existing custom headers. Detail screens with Back remain primary blue.
Dark mode uses surface/onSurface and matching status-bar contrast.

All data/loading/empty/error states, routes and bottom navigation stay unchanged.
Implementation: add the shared root variant, migrate the three callers, verify
theme contrast, title alignment and scrolling with focused widget tests plus
format/analyzer/diff checks. No build or device run.
