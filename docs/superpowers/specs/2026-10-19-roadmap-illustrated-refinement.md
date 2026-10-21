# Personalized Roadmap and Fixed Root Headers

Explicit user approval: follow the supplied mountain-card reference, without
internal tabs or module-leading icons. Pin the title/subtitle of Roadmap and
Practice; scroll all learning content beneath. Keep existing routes, backend
status gates, refresh retention, week ordering/expansion and review navigation.

Roadmap summary: real CEFR level and backend overall percentage, generated pale
blue mountain/trail illustration. No new target level, percentage calculation,
calendar action or unlock rule. Missing metadata stays omitted. Week headings
omit Upcoming text; current-week designation remains. Lesson numbers are display
ordinals across the sorted modules, including collapsed/preview modules, not IDs.
Three content rows: ordinal, topic title, available item count and CEFR metadata.
Available/in-progress cards are pale blue with Continue; completed cards are
pale green with Completed and retain review navigation. Locked/unknown/preview
cards remain disabled, gray with a trailing lock and accessible status label.
Remove repeated progress/footer/status copy from modules. No progress mutation.

Practice: fixed title/subtitle; CTA becomes Start with a 36dp visual surface and
48dp minimum touch target. Card descriptions increase from bodySmall to
bodyMedium; utility descriptions follow. Recheck image/text separation.

States: initial skeleton matches summary/modules under the stable header;
existing error/retry, empty, retained refresh and failure behavior remain.
Small screens/large text stack module actions when necessary, preserve readable
titles and scrollability. Dark mode uses semantic surfaces. Local artwork has
no network dependency, animations or blur; failed image still leaves usable UI.

Plan: update localized copy, header placement, summary/artwork, ordinal module
cards and matching skeleton; update only affected layout/navigation/state tests;
format, analyze, run focused tests and review real Flutter captures.

Asset: `assets/images/roadmap_mountains.png`, generated with built-in image_gen.
Prompt: reference-matched wide 3:1 pale icy-blue card background, left 60% empty
for live copy, right 40% layered blue snowy mountains, cobalt summit flag, winding
white dotted trail/blue waypoints, small blue trees/white clouds. Soft flat/paper
illustration, clear bottom space for progress, no UI/text/frame/watermark/bokeh.
