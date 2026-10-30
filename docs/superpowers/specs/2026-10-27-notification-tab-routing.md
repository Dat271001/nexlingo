# Notification Tab Routing Fix

## Scope And Contract

Fix the reported Roadmap notification showing under the Home tab. Existing
validated notification targets and authentication guards remain unchanged.

| Entry / destination | Expected journey |
| --- | --- |
| Inbox / tab root | Close the pushed inbox, select the destination branch, show its matching bottom-bar selection. Returning to Home must not show a duplicate Roadmap. |
| System push / tab root | Select the destination branch using the same policy. |
| Inbox or push / detail | Continue pushing details; Back returns to the previous screen. |
| Unknown target or mark-read error | Preserve existing fallback and background mark-read handling. |

No visual redesign or backend changes. No material product unknowns. Use the
existing GoRouter stateful shell; no suitable Superpowers skill is installed.

## Implementation And Verification Plan

1. Share the root-versus-detail routing policy between inbox and FCM taps.
2. Regress structured and legacy Roadmap targets with the real router, verify
   selected tab, Home return, and absence of duplicate Roadmap instances.
3. Keep assignment/detail Back tests; run formatter, scoped analyzer and tests.
