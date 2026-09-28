# Profile Reference Polish

## Approved Scope

The user's reference and explicit request authorize a presentation-only Profile
redesign using existing components. No applicable installed Superpowers or UI/UX
specialist skill is available; repository product/design rules govern this pass.

## Journey And Contract

Profile remains the existing fifth root tab. Show the current session's name and
email in a blue identity card, then one grouped set of navigation rows and a
separate outlined logout action. Use `profileTab` for the page title. Do not copy
employee ID, department, HR navigation, or any sample identity from the reference.

| Surface/state | Behavior |
| --- | --- |
| Identity | Existing name/email only; generic person icon, email fallback for missing name |
| Personal information | Read-only name/email in shared bottom sheet; ID icon and first row open the same view; dismiss returns to Profile |
| Settings / Change password | Existing push routes; Back returns to Profile |
| Logout | Existing confirmation, cancel, duplicate-dialog prevention and session dispatch |
| Refresh / stale / failure | Preserve ProfileCubit, session updates and route/resume refresh; retained identity and existing retry notice |
| Small screen / large text | Natural text height, scrollable page and sheet; identity layout stacks when constrained |
| Locale / dark theme | EN/VI localized title; ColorScheme pairs, no fixed light-only background |

The read-only sheet only reorganizes fields already visible in the account header.
It does not introduce editing, new routes, fields, API calls or persistence. There
are no materially blocking product unknowns in this scoped change.

## Component And Visual Plan

Reuse NexLingoNavigationRow with an opt-in tonal icon treatment (default unchanged),
NexLingoBottomSheet, NexLingoDialog, native Material/OutlinedButton and design
tokens. One account card and one grouped menu panel; rows are unframed, with subtle
inset separators. No nested cards, image downloads, gradients, blur or shadows.
Keep the existing bottom navigation and all other feature work intact.

## Verification

Format, analyzer, focused Profile and existing router/shared control tests, plus
rendered EN/VI/light/dark and small/large-text samples. No full suite, APK, physical
device, payment or authenticated backend journey. No commit/push/merge.
