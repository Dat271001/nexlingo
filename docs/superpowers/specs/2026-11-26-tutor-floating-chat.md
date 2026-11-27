# Floating AI Tutor

## Requested UX
Applies to NexLingo AI, not teacher messaging. Home exposes a chat icon beside
notifications. The authenticated tab shell hosts a dismissible floating bubble
and a keyboard-safe chat panel. Minimize retains only in-memory conversation and
draft; close disposes UI state, not the server conversation. The shell remembers
only the selected conversation ID for reopening; logout clears it. No new persistence,
endpoints, permissions, or learning behavior.

## Journey And States
Home/Practice -> floating chat -> ask -> animated waiting -> streamed answer.
First entry opens the composer/prompts directly. History opens in a drawer with
new/open/delete and existing server pagination. Material/deep links still work.
Opening a learning source minimizes the panel before navigation. Focused learning
screens suppress the bubble. Session end clears private UI and draft.
This UI contract supersedes the list-first entry in the earlier AI Tutor V1 spec.
Material and deep-link destinations use the same drawer workspace as full pages.

| Surface | States / exits |
| --- | --- |
| Bubble | Open, draggable within safe bounds, close; Home can reopen |
| Panel | Loading, prompts, content, existing retry/errors, minimize, close, Back |
| History drawer | Loading, empty, retained refresh, pagination, delete confirmation |
| Answer | Sending, waiting dots, streaming, stop, failed/uncertain recovery |

## UI Review Decisions
Use existing theme/spacing, compact icon toolbar, >=48dp interaction targets,
bounded panel width, scrollable content and drawer, keyboard insets once. Avoid
new decorative media or marketing copy. Respect reduced motion and suspend
animation/network recovery when hidden. Keep shared error notifications.

## Verification
Test first entry, drawer selection, draft retention, close/reopen, account reset,
waiting-to-stream transition, keyboard/small/large text, and Home icon. Review
rendered panel/drawer. Run formatter, analyzer and relevant regressions; no native
dependency changes or APK build required.
