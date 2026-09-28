# Resilient Onboarding Recovery

Approved scope: September 26 user brief. Mobile only, preserve existing feature
mutations and backend authority. Current branch/WIP remain intact.

## Evidence And Journey

SessionBloc owns status requests; AccountSetupResolver interprets status. Router
guards keep incomplete setup on /onboarding. The resolver currently rejects
ROADMAP_GENERATING; retries redirect through splash; both setup and legacy
unsupported views expose raw diagnostics. No existing read-only setup hub exists.
Reopening Placement/Goal/Settings could repeat a mutation or lose the current
flow. A read-only progress hub as Back destination is proposed to the user;
The user continued after this proposal without selecting an alternative. Proceed
with this presentation-only safe hub: no step replay, no mutations, no Home access.
It displays only confirmed backend flags, manual GET and existing logout. System
Back from the hub itself follows the platform root behavior; it is not trapped.

## Screen Contract

| State | Feedback/action | Exit and authority |
| --- | --- | --- |
| Authenticated initial status read | Protected setup resolution with a loading action | Safe Back; no Home flash |
| ROADMAP_GENERATING, not generated | Calm neutral/blue waiting, no error | Back/exit always available; no mutation |
| Pending refresh | Same mounted content, no splash or repeated banners | One GET in flight; existing exits remain available |
| Pending for 30 seconds elapsed | Longer-than-expected copy, Check again | Stop automatic polling; manual GET only |
| Status request failure | Friendly connection/recovery copy, Retry | Preserve last backend status for truthful reassurance |
| Unknown/null/contradictory status | Friendly sync copy, one quiet recheck then manual Retry | No raw enum, no guessed completion |
| Valid known next step | Existing resolver destination | Preserve Placement/Goal/Settings rules |
| Backend completed | Existing completion/Home flow | No local completion inference |

## Ownership And Lifecycle

Extend only the optional status DTO/entity fields roadmapStatus and
roadmapRetryAfterMs. Recognize the exact ROADMAP_GENERATING value. Generated=true
while still generating is inconsistent. Existing confirmed completion ordering
and login policy remain documented exceptions: startup already allows Home after
completed Placement for known later steps and the existing legacy ROADMAP case;
transient/unknown/contradictory states and in-flow recovery do not use that shortcut.

Session refresh keeps setup visible and retains prior status on failure. Reject
overlapping refreshes and ignore results after session invalidation. Recovery UI
owns one cancellable timer, scheduled after each response, with a 2-second default
and minimum to avoid hot loops. Respect longer server delays; a single timer also
ends the 30-second waiting budget without issuing an early automatic GET.
Background cancels scheduled work; resume requests one fresh status; rebuilds do
not reset the budget or add timers. Dispose cancels polling. No new persistence,
network endpoint, auth policy, POST retry or server progress rule.

## UI And Verification

Reuse existing themes, compact typography, buttons, icons, SafeArea and scroll
constraints. Feature-specific recovery lives with app setup, not a speculative
global component. No animated mascot, blur, shadow stack, raw diagnostics or
new dependency. EN/VI copy, 320-430 widths, large text, dark mode, status-only
reassurance and accessible controls are required. Debug logs retain sanitized
status fields only. Focused DTO/resolver/session/setup/router/placement tests,
rendered fixtures, formatter, analyzer, diff check. No full suite/APK/profile/device.
The elapsed waiting clock is injectable for deterministic tests. The same timer
marks long waits during an in-flight read without starting another request.
Logout pauses scheduled polling while the existing confirmation is open.
