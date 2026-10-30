# Conversation Task Sheet

User requests redesign of the View Task bottom sheet shown in the screenshot.
The active conversation -> View Task -> dismiss/close -> same conversation flow
stays unchanged. All content comes from the existing selected scenario.

Fixed compact title/icon/close row, scenario title, optional AI role/avatar,
labeled context and a pale-blue goal panel replace undifferentiated text.
Omit empty optional fields. Keep content scrollable within a bounded sheet,
respect SafeArea and text scaling, and reuse shared modal chrome. No new API,
draft, route, task completion, input action or inferred goal.

Implement feature-local sheet and localization, then format/analyze and use
existing conversation tests to verify open/close preserves session/input and
capture phone/large-text/wide layouts. Repository UX/design guidance applies;
no applicable specialist skill or material business unknown blocks this change.

Verified formatter, localization generation, scoped analyzer and diff checks.
Three existing messenger interaction cases now also verify task sheet content,
close and retained conversation/hints at 390dp, 320dp/1.6x and 720dp; all pass.
Reviewed normal and large-text sheet captures under
`artifacts/ui-review/speaking-2026-09-13/task-sheet-2026-10-28`.
No device/release build or remote CI run was performed.
