# Weekly league and global rankings
Home and Profile open the existing league URL without fetching standings. Course notifications select the existing authorized course tab. Back returns to the originating screen.

| Surface | Data and states |
| --- | --- |
| League | First view loads league standings, not global standings. Show returned tier, cohort rules and personal position; hidden and not participating are distinct. When unavailable, keep both tabs and show the unavailable message inside League; do not select or fetch Global automatically. Only PROMOTED with a week and authenticated account can trigger a once-per-result celebration. |
| Global | Open or change metric/period to request that selection. Preserve server order including ties. Top remains readable when the viewer is hidden or unranked. |
| Settings | Prefetch the summary on leaderboard entry, independently of standings. Opening settings reuses the pending request or its result. Notifications have no GET field: when unknown, use the documented empty PATCH (omitted fields stay unchanged) to read both settings. Show compact loading/retry until authoritative values arrive, then matching visibility and notification switches without a redundant heading. Mutations PATCH changed fields only; disable duplicate submission and retain confirmed values on failure. Reopening reuses confirmed settings for this page lifetime. |
| Recovery | Retain content for a failed same-filter refresh. A different filter must not reuse it. Visibility mutations invalidate both tabs. No standings stored on disk, no polling. |

Implementation order: authenticated adapter, route-scoped state, lazy tab views, shortcuts and typed targets, regression tests, host rendering and Android compilation. Source: OpenAPI 17 and leaderboard_logic.md.

## Compact Settings And AI Shortcut Follow-Up
User-approved scope: matching switches, no sheet heading, existing static mascot
for the Home AI shortcut. Keep teacher chat, routing, ranking rules and Home
request counts unchanged. Preserve the icon tooltip and accessible tap target;
decode the tiny mascot at bounded resolution without a Rive controller.
Implementation order: settings presentation/read, Home icon, focused FVM tests
and analysis. No screenshots or device installation for this follow-up.
