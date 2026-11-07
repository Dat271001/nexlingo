# Speaking Release 1.0

## Approval and Scope

The user's Release 1.0 attachment authorizes implementation on the existing
`chore/nexlingo-safe-app-size-optimization` branch. Preserve dirty size and
Speaking work. No commit, push, dependency, endpoint or scoring changes.
This spec refines the approved speaking-experience and transcript-recovery specs.
No applicable installed Superpowers/UI specialist skill is available; use the
repository product, journey, component, architecture and responsive rules.

## Journey and Screen Contract

Scenario discovery -> detail -> one locked Continue request -> confirmed chat.
Custom creation reuses its confirmed scenario. Conversation is voice-only;
backend snapshots own text, feedback and report completion. Back retains the
existing leave/end choices. Reports are reachable from chat and history.

| State | Presentation / action | Contract |
| --- | --- | --- |
| Start | Button spinner; stay on detail on error | Same idempotency key |
| Greeting/response pending | One AI three-dot bubble | No fabricated turn/text |
| Audio upload | Spinner only in mic control | Retain recording until acknowledged |
| Transcript pending | Static recording symbol on learner side | No competing loading |
| Text/audio arriving | Update same keyed bubble | Text does not wait for TTS |
| Recording | Compact level/duration and stop/cancel | One capture owner |
| Invalid/too-short file | Clear capture, actionable MaterialBanner | No upload |
| Quiet/unknown activity | Let backend validate speech | No amplitude-only rejection |
| Recovery | Preserve scrollable history, disable unsafe actions | Read/reconcile before mutation |
| Recoverable error | One dismissible MaterialBanner | Contextual guarded action |
| Evaluating report | Bounded reads; existing result not invented | HTTP 200 is not completion |
| Poll budget exhausted | Static delayed state, manual check, Back | No endless spinner/poll |
| Completion | Real report | Only server-generated evaluation |
| Covered/background/disposed | Stop animation/network as appropriate | Ignore stale callbacks |

## Design and Boundaries

Preserve AppBar, theme roles, message widths, stable keys and improvement sheet.
Use existing three-dot CustomPainter/controller and reduced motion. No broad UI
redesign. Full-page restore overlay is removed when history is available.
The explicit requirement for contextual Speaking banner actions overrides the
older global no-Retry rule only within Speaking; other modules are unchanged.
Local microphone amplitude is visualization, not VAD. Real silence in a valid
audio file can only be authoritatively rejected by backend STT in this release.
Do not infer transcript from correction fragments or introduce local STT.

## Audit: VERIFIED_NO_CHANGE

- Direct detail/start ownership, duplicate locks, confirmed custom data reuse.
- Multipart file and stable Idempotency-Key; private retained audio journal.
- SSE full-snapshot upsert, target correlation, stale-generation protection.
- Backend transcript preservation and completed student-reply reconciliation.
- Three-dot painter lifecycle, repaint isolation, reduced-motion support.
- Scoped bubble rebuilds, stable keys, near-bottom-only auto-scroll.
- Improvement action only for completed actionable backend feedback.

## Verification

Focused tests cover new behavior plus prior transport/navigation/recovery tests.
Inspect rendered compact/large-text UI. Run formatter, full analyze, full tests,
then clean production AAB and verify fresh native AOT. Record actual evidence and
device/backend limitations in SPEAKING_RELEASE_1_0_REPORT.md.
