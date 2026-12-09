# Adaptive Testing v2

Approved scope: the attached fast-production task authorizes this additive
integration without intermediate approvals. Change document dated November 25
defines Bayesian metadata; OpenAPI 16 defines existing transport. No new calls,
question selection, local grading, confidence aggregation or eligibility rules.

Journey: existing placement -> result -> setup continuation; existing final
session -> completion -> report -> explicit next roadmap. Preserve all exits,
submission identifiers, retries, audio, 20/25 question flows and account ownership.

| Surface | Change | State handling |
| --- | --- | --- |
| Placement result | Neutral /100 scores, per-skill CEFR and valid probability, disclaimer | Legacy/missing metadata hides optional content; backend disclaimer wins; continuation unchanged |
| Final completion/report | Retain typed completion metadata separately from persisted report | Match completion by report ID; pending/error/retry/generation behavior unchanged |
| Dynamic reports | Hide internal Bayesian fields and unverified numerical deltas | Preserve CEFR before/after and neutral scores; do not invent report model fields |

Audit: placement currently has a skill grid, not a radar chart; preserve it and
the backend radar map. No student history/tests client exists in this repository;
do not add an unrelated history feature. Progress uses its own learner-profile
contract, not placement results, so its charts/deltas remain unchanged.

UI review uses ui-ux-pro-max Flutter guidance: existing tokens, natural-height
content, TextScaler, no new screen or chart package. Probability stays secondary
and skill-specific. Unknown models render neutrally; absent metrics never become
zero. No material unknown requires a new business decision.

Verify serialization/mapping, nested results, state preservation, malformed and
legacy data, score semantics, EN/VI, small/large text, completion/resume/navigation.
Run focused generation, format/analyze/tests and widget render review; no build,
device/emulator or authenticated backend calls.
