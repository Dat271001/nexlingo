# Small app polish

## Scope

This slice covers the authenticated Premium, Speaking discovery/task, Today
Plan, Progress, Roadmap and course/account leaderboard surfaces. It keeps store
ownership, ranking data, scenario filtering and learning destinations unchanged.

## Screen contract and state matrix

| Surface | Ready state | Loading/error/empty behavior |
| --- | --- | --- |
| Premium comparison | All supported plan features appear as rows with a check for each plan that includes them. | Compact screens use stacked plan cards. A store restore ownership conflict from the background activation restore is retained for recovery without a global banner. A user-initiated recovery still uses the existing shared billing feedback. |
| Speaking discovery | Status and CEFR filters sit in one responsive control row and open native dropdown menus. | Narrow or large-text layouts stack the controls. Existing catalog, active-session, search, loading and empty states remain unchanged. |
| View task | Situation and goals remain in the existing sheet. | Semicolon-separated goals render as separate rows. Empty goals remain hidden. |
| Today Plan | Communication opens the existing Speaking entry with its scenario id. | Unfinished cards use the primary blue treatment, completed cards use the success green treatment, and returning from an activity clears the button loading state before the background refresh. |
| Progress | The existing leaderboard action stays in the header. | The studied badge is removed. |
| Roadmap | Stage sheets show backend module content without module navigation. | A pinned Today Plan action remains available for unlocked stages. Day labels are omitted from the stage summary and sheet. |
| Course/account leaderboard | Existing period selector and server ordering remain unchanged. | Empty data uses a trophy-focused card with explanatory copy. Loading and refresh behavior remain unchanged. |

## Product boundaries

- Plan inclusion is the current Basic/Premium/Pro Max capability contract
  represented by the existing localized benefit strings.
- No purchase, entitlement, store account, ranking or backend behavior is
  inferred or changed by the presentation updates.
- The ownership conflict remains typed and recoverable. Background restore is
  quiet because it can run during app startup while the user is on another
  screen.

## Verification plan

Run formatter and whitespace checks for this fast fix. Analyzer, automated tests
and rendered captures are intentionally left for the user's CI/CD run.
