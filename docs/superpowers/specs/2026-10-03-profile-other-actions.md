# Profile Other Actions

Approved by the user's request. This supersedes the separate red Profile action
buttons and Settings logout in the September 30 / October 2 presentation specs.
No applicable installed Superpowers or UI specialist skill is available; use the
repository product context, existing components and confirmed account behavior.

## Contract And States

| Surface | Behavior |
| --- | --- |
| Profile header | Use the existing Profile navigation label (Ho so in Vietnamese). |
| Personal group | Keep identity, personal information, Settings and password routes. |
| Other group | Terms, privacy, support, logout and delete use compact tonal navigation rows inside one shared card. No red account rows. |
| Web links | Open the three supplied public HTTPS URLs externally, without auth data. Disable duplicate launch while pending; localize launch failure and allow retry. |
| Account actions | Preserve confirmation, logout/session cleanup, delete loading/disable, failure and retry behavior. Destructive confirmation stays explicit. |
| Settings | Remove logout only; theme, language and password behavior stay unchanged. |

Keep scrolling, SafeArea, natural row height and theme tokens for narrow screens,
large text and dark mode. Do not invent account data or change backend contracts.

## Implementation And Verification

1. Add localized labels and fixed public link destinations; use url_launcher for
   ordinary browser navigation, separate from the existing OAuth-only bridge.
2. Reuse NexLingoNavigationRow with optional disabled/trailing state. Replace the
   Profile action buttons with the Other group and remove Settings logout wiring.
3. Update focused Profile/Settings tests for links, busy/failure and confirmations;
   format, regenerate localization, check diff, inspect widget-rendered fixtures.
   No build, analyzer or physical-device run in this quick UI pass.

## Verification Results

- Locale generation, formatter and scoped diff check passed.
- 55 focused Profile, Settings, shared surface and AppBar tests passed, including
  link destinations, launch failure/retry, duplicate launch, disposal, account
  confirmations and deletion in-flight/error handling.
- Inspected widget captures at 390px/light, 430px/dark and 320px/1.6 text scale in
  `artifacts/ui-review/profile-other-2026-10-03/rendered/`. The tab AppBar now
  inherits the theme font while preserving its 18px title token; this also fixes
  missing glyphs in captures that use an explicit fixture font.
- GET requests for all three supplied URLs returned HTTP 200. HEAD returned 404
  for privacy, so GET was used to verify the actual page request.
- url_launcher and its generated platform registrations were added; native
  browser launch still needs an app restart/build, not just hot reload.
- No backend/auth contracts changed. No build, analyzer or device run performed.

## Press Feedback And Browser Recovery Follow-up

User requested no gray press/hold overlay on Profile and reported that links do
not open. Scope the no-splash/transparent pressed highlight theme to Profile;
keep keyboard focus styling and shared rows elsewhere unchanged. The identity
icon also suppresses only its pressed overlay.

Native plugin registration is present in generated Android/iOS registrants.
The device failure is not yet confirmed: ask for the visible failure or runtime
log and whether a fresh native run was performed. Preserve the supplied URLs.
If external launch returns false or raises a platform error, try the package's
in-app browser (with its built-in WebView fallback). Missing native plugin cannot
be repaired by a Dart retry: log a debug-only restart/build instruction and keep
the existing recoverable notification, without falsely claiming launch success.
Do not change OAuth, native platform code, auth state or account confirmations.

Follow-up verification: 39 focused Profile/launcher tests passed, including
pixel equality before/after a 700ms press, launch fallback on false/platform
failure, missing-plugin handling and preserved account actions. Inspected
`profile-held-row.png`; formatter and scoped diff check passed. No native build,
analyzer or device run. User confirmed the browser never opens, but has not
provided a runtime exception or confirmed a fresh native run; the device-specific
root cause remains unverified.
