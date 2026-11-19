# Course Leaderboard Medals

## Approved Scope

The user requests distinctive gold, silver and bronze trophies for ranks 1, 2
and 3. This is a presentation-only update to the existing course-detail
leaderboard, not a new ranking or reward system.

## Screen Contract And Journey

Course detail -> Leaderboard -> existing full-course/weekly filter -> ranked
learner list. Keep native Back, pull refresh, loading, empty and error handling
unchanged. Keep the existing preference for rankings, falling back to topThree;
do not merge, sort or infer missing entries.

Use the backend rank, not row position, to choose the trophy. Show the numeric
rank as well as the trophy so color is not the only distinction. Top-three rows
have subtle opaque medal-tinted surfaces and matching borders; other ranks keep
neutral surfaces. Per the user's follow-up, do not emphasize the current viewer:
all styling follows rank only, with identical borders for the same rank whether
or not it is the viewer. Preserve names, scores and submission/study metadata.

## Layout And Review

Reuse NexLingoCard, spacing, typography and native Material trophy icons. Medal
colors are a local semantic exception because there are no existing medal
tokens. No new package, bitmap, route, endpoint or business state is needed.
Use natural row heights; narrow/large-text layouts place the score below the
learner metadata. Check Vietnamese/English, light/dark, long names and sparse or
tied ranks. UI/UX specialist guidance supports constraint-based layouts and
TextScaler-aware adaptation. No material product unknowns.

The user's explicit visual request approves this bounded design. Superpowers
skills are unavailable in this session; this document records the local spec.
