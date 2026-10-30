# Simple Study Icons

User requests distinct, simple single-blue icons without backgrounds in study
details. Reuse bundled Cupertino outlines at 22dp: stacked cards for vocabulary,
mic for pronunciation, speech bubble for AI speaking, document for reading,
headphones for listening and ABC for grammar. Unknown gets a question mark.
The shared ProgressSkillLink also keeps focus suggestions visually consistent.

Only icon identity/size changes. Existing text, touch targets, accessibility,
routes, backend data and state handling remain untouched. Explicit direction
approves this scope; follow existing components without a new dependency.
Plan: update mapping, verify unique icons and existing routes, render the section,
format and analyze the two Dart files and run Progress tests.

Verified: 37 Progress tests pass, scoped analyzer is clean and files formatted.
Reviewed the rendered six-icon section and matching focus shortcuts in
`artifacts/ui-review/study-icons-2026-10-27/simple-study-icons.png`.
No release build, device test or remote CI run.
