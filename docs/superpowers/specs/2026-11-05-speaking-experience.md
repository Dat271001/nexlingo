# Speaking Experience Optimization

## Authority and Scope

The user's Complete Speaking Experience Optimization task approves the journey
and implementation constraints below. Keep the existing size-optimization branch
and changes; no commit or push. No new backend contract, STT engine or cache TTL.
Existing product/UX/component contracts and the canonical-session, smooth-UX and
speaking-entry-check specs remain authoritative. No specialist skill is available.

## Journey and Screen Contract

| Surface | Ready/loading | Error/exit |
| --- | --- | --- |
| Discovery | Keep loaded scenarios; lock selection during preflight | Existing banner; remain on list |
| Scenario editor | Preserve inputs; operation-specific busy action | Existing banner; retry same action |
| Scenario detail | Keep metadata; Continue owns preparation spinner | Stay on detail on failure; no Retry in banner |
| Chat opening | Transfer the same Cubit/session; show confirmed turns immediately | Compact conversation recovery, not a second owner |
| Recording | One recorder; bounded start/stop; disable duplicate send | Localized error; cleanup independent of error rendering |
| Upload/AI | Preserve history and pending input; reconcile by ID | Existing journal/idempotency recovery, no automatic mutation replay |
| Report | Backend-confirmed completion only | Existing bounded read/recovery and Back behavior |

## Verified Findings

- System detail currently pops before `owner.start`, revealing discovery.
- Custom detail starts another Speaking route that fetches the same detail and
  opens another preview. The create caller currently discards the save result.
- Recorder stop and silent-file deletion are awaited before emitting a terminal
  state without a timeout. A thrown native operation can strand the spinner.
- Native microphone data is WAV (16kHz mono), uploaded for server STT; no partial
  transcript while recording exists. SSE carries server turn snapshots afterward.
- Active reads already coalesce in flight. Sequential start preflights protect
  journal writes and last-moment conflicts; do not remove them casually.
- Session SSE, report recovery, input keys and account-scoped journal already
  enforce canonical identity. Preserve these mechanisms.

## Design

Keep preview visible until a session is accepted, then reveal the already-updated
Speaking owner, never discovery. Disable Back only during the mutation/preparation
to avoid abandoning an uncertain create; normal Back remains available otherwise.
Uncertain creates recover using the original key. Known active conflicts retain
their explicit choices. Reuse fresh mutation results within the same mounted owner;
external/deep-link entries still refresh missing metadata. No global user cache.

Use deadlines around recorder operations and best-effort file cleanup. Late native
results cannot publish or submit recordings. Do not permit a new capture to race a
still-pending native operation. Preserve valid/quiet audio when local evidence is
inconclusive. No local transcript is fabricated. Timing logs contain only fixed
stage names and elapsed time, never text/audio/account data.

## Verification

Regression tests for preview busy/failure/direct transition, mutation-result reuse,
silence/quiet audio, stuck native stop, duplicate taps, late callbacks and disposal.
Run Speaking tests first, full analyzer/tests and production AAB. Review rendered
widget evidence where practical. Physical-device latency and backend partial STT
are NOT VERIFIED without real measurements/contracts.
