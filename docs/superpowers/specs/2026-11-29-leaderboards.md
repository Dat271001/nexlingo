# Weekly league and global rankings
Home and Profile open the existing league URL without fetching standings. Course notifications select the existing authorized course tab. Back returns to the originating screen.

| Surface | Data and states |
| --- | --- |
| League | First view reads only leagues/me. Show returned tier, cohort rules and personal position; hidden and not participating are distinct. When unavailable, keep both tabs and show the unavailable message inside League; do not select or fetch Global automatically. Only PROMOTED with a week and authenticated account can trigger a once-per-result celebration. |
| Global | Open or change metric/period to request that selection. Preserve server order including ties. Top remains readable when the viewer is hidden or unranked. |
| Settings | Read visible from the summary on opening. Notifications have no GET field: offer an explicit choice, never an assumed switch value. PATCH changed fields only. |
| Recovery | Retain content for a failed same-filter refresh. A different filter must not reuse it. Visibility mutations invalidate both tabs. No standings stored on disk, no polling. |

Implementation order: authenticated adapter, route-scoped state, lazy tab views, shortcuts and typed targets, regression tests, host rendering and Android compilation. Source: OpenAPI 17 and leaderboard_logic.md.
