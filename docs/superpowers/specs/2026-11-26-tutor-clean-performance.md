# Tutor Clean Chat And Rendering

## User-Approved Direction
Refactor the existing AI Tutor for a clean, conversation-first experience inspired
by ChatGPT. Keep NexLingo identity, current Home entry, floating/minimized surface,
drawer, backend semantics and shared notifications. No new AI capability, endpoint,
offline cache, authentication rule or conversation persistence.

## Journey And State Contract
Home/Practice -> open chat -> prompts or transcript -> send -> pending -> streaming
-> terminal; history drawer -> choose/new/delete; source -> existing destination.
Minimize preserves draft; close disposes draft; session end clears private state.
Loading, empty, errors/retry, uncertain sends, stop, upload/document processing,
pagination, denied access and bounded reconnect behavior remain supported.

## Design And Architecture
- Neutral learner bubbles; unframed readable AI responses. Compact toolbar,
  composer and prompt rows; no blur, glow or decorative animation.
- Presentation folders: bloc, pages, widgets, navigation, overlay. Data/domain
  contracts stay unchanged. Split the large combined page into owned components.
- Streaming updates only affected message rows. Stable keyed lazy list preserves
  elements when new messages arrive. Composer/header ignore delta-only changes.
- Reuse immutable reducer snapshots until data changes. Retain drawer state while
  refreshing; do not recreate its controller for every open.
- Bubble owns drag state. Limit repaint boundaries to meaningful independently
  changing surfaces; use existing reduced-motion and lifecycle behavior.
- Preserve reading position; coalesce scroll following and never jump for upload
  progress or unrelated state updates.

## Verification And Limits
Regression tests for reducer snapshots, per-row rebuild isolation, drawer reuse,
draft/minimize/close/account cleanup, waiting/streaming, scroll, narrow/large-text
and keyboard layouts. Inspect rendered light/dark chat and drawer. Analyzer,
format and related tests must pass. Raster/GPU millisecond claims require a real
profile-mode device run; widget-test timings are not raster benchmarks.
