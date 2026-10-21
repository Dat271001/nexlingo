# Premium Loading Refinement

The user requested shimmer for Upgrade. Replace generic full-block placeholders
with plan-shaped skeletons and benefit rows; reserve the fixed bottom CTA slot
with a noninteractive skeleton on first catalog load. Keep title, introductory
copy, mascot and Close visible. Match the existing responsive plan layout and
known current-tier plan count, without inventing prices or purchase eligibility.

Use NexLingoSkeleton for lifecycle/reduced-motion support and shared pulse.
When catalog data exists, preserve selectors/comparison and only show existing
price placeholders if store prices have not arrived. Warm refresh with known
prices does not reintroduce the page skeleton. Purchase/renew/recovery rules,
error presentation, unsupported platform and cached data stay unchanged.

Verification: update first-load test and add tier-count, narrow/large-text,
dark-mode, close-access and warm-refresh checks. Format and diff-check only;
do not run tests, analyzer or build under the user's standing request.
No rendered verification or CI pass is claimed.
