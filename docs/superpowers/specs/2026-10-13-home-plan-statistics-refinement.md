# Home Plan and Statistics Refinement

## Scope and Approval

The user's explicit prompt approves only the Today Plan card and the three
vocabulary statistics. Seasonal header, assets, personalization, greeting,
routes, bottom navigation, vocabulary and suggestions must remain unchanged.
No applicable Superpowers/UI specialist skill is installed; repository UX and
design rules govern this narrow visual change. There are no business unknowns.

## Screen Contract

Home remains the entry and return point. Today Plan opens its existing detail
route; learning returns and refresh ownership are unchanged. The learner sees
the existing contextual title, a short state-appropriate supporting sentence,
backend minutes/progress and one primary CTA. Use the existing NexLingoCard:
surface, 24 dp radius, light border and interactive elevation 1. Keep natural
height, 16 dp padding, one slim progress bar and a compact bottom action row.
No overlap with the header is needed, so its composition stays untouched.

Statistics remain vocabulary-scoped and backend-owned. One lightly tinted,
20 dp rounded surface holds three equal centered columns with 32 dp icon wells,
values and labels, separated by quiet dividers. If text scale leaves insufficient
column width, use compact horizontal rows inside the same surface. Missing
values remain absent; explicit zero stays zero. No count animation or new data.

## Applicable States

| State | Decision |
| --- | --- |
| First load | Keep real card/group frames, existing field skeletons, disabled plan CTA |
| Refresh | Keep previous values and geometry; existing shared request ownership |
| Ready/in progress | Existing title, supportive habit copy, actual minutes/progress |
| Complete/empty | Existing localized state-specific body, review/view action unchanged |
| Failure | Existing transient banner and supported retry, no inline error panel |
| Unknown metrics | No invented values, percentages, rewards or global XP |
| Small/large text | Natural wrapping, responsive action/stat rows, no clipped text |
| Reduced motion | Preserve existing progress behavior and skeleton accessibility |

Existing lower-section spacing and widgets remain byte-identical. No new
dependencies, business logic, global tokens, API calls or seasonal effects.

## Verification

Focused tests cover card/group shape, zero/nonzero/partial metrics, first-load
and refresh stability, failure retry, long complete/empty copy, narrow/large
text, CTA routes and authoritative progress. Existing Home navigation and
seasonal tests remain intact. Compare rendered captures including dark mode.
Then format, analyze, run the complete suite once, and check diff whitespace.
Report pre-existing local generated-file analyzer noise separately; do not
change CI or suppress lints. No build/device/commit/push operations.
