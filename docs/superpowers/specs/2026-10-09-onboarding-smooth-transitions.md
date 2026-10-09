# Onboarding Presentation Stability

## Approved Follow-up

The Oct 9 follow-up explicitly requests three placement overview cards, the same
roadmap page during generation/fetch/success with only its content shimmering,
smaller next-step copy, and immediate Login from public intro Finish/Skip.
This supersedes the September intro-completion restoration design: finishing the
public introduction opens Login without restoring credentials or resolving setup.
Do not clear saved credentials. Normal subsequent app startup still restores the
session. Persist the intro flag without gating Login; a late write must never
redirect, overwrite a new login, or surface an unhandled exception.

| Follow-up state | Contract |
| --- | --- |
| Placement intro | Three shared overview cards, wrapping labels, existing actions |
| Roadmap generation/fetch | Same step/header/footer as review; body-shaped shimmer; disabled Continue |
| Roadmap ready | Replace lower placeholder with real metrics/modules; small next-step copy |
| Roadmap failed | Preserve existing retry/banner and polling ownership |
| Intro Finish/Skip | Immediate root Login, no Splash or background auth redirect |
| Pending/failed intro persistence | Login remains usable; report write errors through existing BLoC observer |

Verify card count/layout in EN/VI, roadmap header geometry before/after loading,
generation-to-ready handoff, delayed intro persistence and duplicate completion,
unchanged stored credentials and startup restoration. No new backend contracts.

## Scope And Approval

User requested a dedicated branch from main-dev, compact horizontal mascot
headers, four welcome cards, distinct survey progress, and stable screens while
saving or resolving the next onboarding step. These are presentation changes;
SessionBloc/AccountSetupResolver remain the routing authority. No new backend
contracts, persistence, learning rules, or navigation destinations are introduced.
No applicable installed Superpowers/UI specialist skill is available; follow the
repository product, screen, responsive, and design-system contracts.

## Journey And Screen Contract

| Screen/state | Presentation | Action/exit |
| --- | --- | --- |
| Survey welcome | Mascot beside compact title/subtitle; four overview cards | Start without a request |
| Survey questions | Global step header plus question-count badge, not a second progress bar | Local Back preserves answers |
| Survey POST/status pending | Last question and choices stay mounted; CTA spinner | Disable duplicate submission/editing/Back |
| Survey accepted/status failure | Last question remains read-only; transient banner | CTA retries status only, never accepted POST |
| Placement start/skip pending | Keep intro; spinner in the selected action | Disable other actions |
| Placement answer/recovery pending | Retain question/answer, spinner in CTA | No intro or saved interstitial |
| Placement skipped/flow-sync | Retain previous content during status read | Retry status only if resolution fails |
| Placement result | Stable existing result view | Explicit Continue reads status, with button loading |
| Roadmap generating | Same roadmap review frame with lower-content shimmer | Keep polling semantics and error recovery |
| Settings save/status pending | Preserve form and selected goal; CTA spinner | No repeated settings POST after acceptance |
| Final confirmation | Existing confirmation and button loading | Home only after authoritative completion |

Use existing tokens, assets, icons and EN/VI strings. Wrapping text and natural
card height must support narrow/landscape screens and large text. No clipping or
fixed text heights. Keep real result content visible until its existing Continue
action; remove automatic navigation that previously flashed it briefly.

## Verification

Deterministic delayed POST/status tests, accepted-mutation retry guards, stable
element/scroll identity, placement skip/sync/resume/result coverage, and responsive
widget captures. Run formatter, analyzer and relevant tests; no APK/device build.

## Implemented Findings

- Survey accepted-state rendering used the same welcome branch as question -1;
  retain the final form and make accepted selections read-only instead.
- Central status reads only absorbed taps; propagate their busy state into
  the current action button rather than replacing screen content.
- Placement sync/skip rendered a separate saved notice; recovery with a retained
  question rendered the intro. Both now retain the previous content.
- Automatic status refresh on placement result immediately dismissed the result;
  the existing Continue CTA now owns that refresh.
- Placement kind-specific keys recreated the test on intro-to-resume resolution;
  preserve its identity and anchor the content when error feedback is inserted.
- Roadmap review and daily settings shared a scroll identity; use separate
  identities so the daily form opens at its top while retaining selections.
- Block Back while flow synchronization is unresolved to prevent reopening an
  already processed test. Status-only retries remain available on its CTA.
