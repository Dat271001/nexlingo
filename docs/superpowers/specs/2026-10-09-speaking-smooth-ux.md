# Speaking continuity and smooth UI

Approved scope: the user's FAST AI Speaking Integration request and follow-up
confirmation that `D:/api-docs (3).json` is the intended OpenAPI. Implement on
`feature/speaking-smooth-ux`, from main-dev
`61e06f4c91f551666ae482587d89cf31d1802a5f`. No deployment or unrelated changes.

## Journey and screen contracts

| Screen/state | Presentation | Action and exit |
| --- | --- | --- |
| Scenario selection | Existing cards, prepare reusable media resources in background | Existing Start/resume and Back |
| Greeting/input pending | Existing timeline; keyed pending student bubble and dots only without text | Prevent duplicate submission; normal leave/end policy |
| Text available, TTS pending | Snapshot text immediately; stable audio action space | Translation only for finalized text; no fake streaming/TTS |
| Audio ready | Existing player, authenticated endpoint | Autoplay once per session/turn; manual replay |
| Brief read failure | Keep history, one transient MaterialBanner | Bounded read-only report/SSE recovery; no mutation replay |
| Exhausted/failed generation | One labeled client-only system bubble | Normal navigation; no technical retry controls or endless spinner |
| End/evaluation/report | Existing backend-derived report lifecycle | Preserve zero-student End -> selection without report |

## Contract decisions and limits

- Full snapshots upsert by turn ID. Accept both documented terminal events with
  turn metadata and the minimal session-only events supplied by the user.
- Terminal SSE events never complete the session. Resolve errors from report/turn
  snapshots when terminal metadata is absent.
- Share a bounded recovery budget across failed report reads and reconnects.
  Authentication/permanent failures stop. Never automatically retry Start/Input
  or worker retry endpoints: OpenAPI does not establish quota-free job retry.
- Pending student content is presentation only; backend STT replaces it. System
  notices never enter domain turns, persistence, scoring or playback.
- Audio endpoint specifies no-store. Reuse only the active playback resource for
  replay, release it on session change/background/exit; no persistent HTTP cache.
- Prewarm native player using a short silent local WAV, never played. Existing
  just_audio configures its audio session; do not acquire microphone focus early.
  Real audio decoder loading and server TTS latency cannot be eliminated.
- Warm existing on-device translation resources without downloading models before
  user intent. Existing translation request retains model-download behavior.
- No existing local TTS provider is configured, so no new voice fallback.
- Native MaterialBanner is scoped to Speaking through its ScaffoldMessenger,
  uses theme tokens, no retry action, replaces rather than queues errors, expires
  and clears on recovery/exit. Other app notifications remain unchanged.
- Preserve reduced motion, readable large text, touch targets, and manual scroll.

## Verification

Focused parser/recovery/audio/translation/widget tests first, including pending
identity, banner/system notice isolation, no forced scroll, 360px/large text.
Format, focused analysis/tests, then one full analyze/test run and diff check.
Inspect a rendered test capture where practical. No emulator/release build.
No latency or native-device claims without measurements.

## Follow-up: compact chat controls (2026-10-10)

User-approved refinements on the same journey:
- Put AI audio before message text with a stable reserved slot; narrow bubbles
  while retaining readable wrapping and accessible touch targets.
- Leave sheet has a concise title/subtitle and adjacent Leave/End actions.
  Dismissal keeps practicing; End eligibility and zero-turn policy stay intact.
- Hide AI typing until student text exists, including accepted empty STT turns.
  Pending student audio retains its recognition indicator and stable key.
- Reveal requested translations inside the visible timeline after layout.
- Compact the active mic, keeping duration/stop semantics but no instruction.
- Hints stay on demand, explicitly confirmed by the user. Never prefetch this
  consumptive endpoint. Cached hints open immediately; first-request progress
  belongs in the button, not a chat bubble. Loaded hints use only a primary
  outline and phrases, without a heading/icon.

No STT latency guarantee: upload and backend recognition remain server-owned.
Verify affected Speaking tests, focused analysis, narrow/large-text captures.

## Follow-up: playback and viewport continuity

Approved by the next user request: reveal translations with clearance above the
composer and recheck after scroll layout; use a plain leading speaker icon;
compact the resumable-session card; keep only Cancel and End/start in the
different-scenario sheet. Resume remains available on the session card.

Overlap read-only audio download with player preparation/stop, retaining the
durable autoplay claim and stale-operation cleanup. Connect SSE after durable
input acceptance without awaiting best-effort old-file deletion; retain audio
events that precede their AI turn snapshot. Never bypass auth or use untrusted
audio URLs, auto-replay mutations, or invent client STT/TTS output.

On End from a failed conversation, show the existing report-loading destination
for spoken/terminal sessions; for zero student turns preserve the conversation
notice until End succeeds and then show selection directly. Preserve preflight,
deferred End for genuinely pending input, and failure recovery semantics.

Targeted tests only: page/geometry, audio cancellation/deduplication, session SSE
ordering and lifecycle End states. No backend latency guarantee or full suite.
