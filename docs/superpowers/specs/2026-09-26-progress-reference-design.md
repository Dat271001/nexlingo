# Progress Reference

User-approved visual adaptation, current branch. Reuse current tokens, section
headers, navigation rows and Material surfaces. No available specialist skill.

Contract: Progress root -> existing vocabulary progress / IPA mastery / history
via push, Back to caller. Keep stats/summary reads, SWR, refresh, missing values,
partial errors and independent retries. No new business behavior or API calls.

Reference adaptation: top vocabulary mastery summary (not an unsupported course
roadmap), XP/streak cards, retained longest streak, vocabulary and pronunciation
destination cards, history under Explore more. No invented A1/week/IPA percentage.
Only valid mastered/total yields a ratio. Missing data stays missing. Responsive
stacking, natural text heights, existing light/dark colors, no shadows or blur.

Plan: implement scoped UI/localization; extend existing progress tests; format,
analyze, focused tests and rendered review. No full suite/APK/commit/push.

Completed: 13 Progress widget tests and 3 focused router tests PASS (16 total).
Analyzer clean, 19.7s. Formatter and diff check pass. Reviewed light/dark,
320px/1.6 scrolling and actual shell widget captures under
`artifacts/ui-review/progress-reference-2026-09-26/`. Captures use local fixtures,
not authenticated production data. Two stats cards have a shared minimum height,
not a text-constraining fixed height. Physical device/TalkBack remain manual QA.

## October 4: Overview Card Polish

User-approved follow-up: place Overview first in a subtle primary gradient card;
XP, current streak and longest streak use light-blue icon backgrounds and primary
icons. Vocabulary progress follows it. Learning details and Explore retain their
existing destinations, presented as bordered, lightly elevated navigation cards.
Reuse NexLingoCard, theme colors, spacing, section headers and localized labels.

Contract/state matrix: initial independent reads keep skeletons; refresh retains
available metrics; missing values stay absent; invalid totals never create a
ratio; errors use the existing transient banner/recovery; destinations push and
return to Progress. No backend, learning-rule or routing changes. Normal and
large text must wrap without clipping; dark theme remains supported.

Plan: reorder and polish presentation; verify real values/order/icon colors with
focused Progress tests; format, scoped analyzer and light/dark/small-screen
captures. No build, device run, full suite or git operations.

Verified: 14 focused Progress widget tests pass; scoped analyzer (page + test)
has no issues; formatter and scoped diff check pass. Inspected rendered light
390px, dark 430px, and 320px at 1.6 text scale (including scrolled destination
cards) in `.dart_tool/progress-overview-polish/`. Longest-streak text now keeps
room to wrap beside its right-aligned value. No device run or build performed.

Follow-up: user requested a stronger blue Overview background. Use a primary-to-
deeper-blue gradient with contrasting light text, retaining blue icon badges.
Shorten the Vietnamese streak label to "Chuỗi ngày". Data and layout unchanged.
