# Speaking exits and course sessions

Scope approved by the user's direct implementation request. Keep the existing
architecture, endpoints, session journal, backend status and joining rules.
No installed Superpowers skill is available; this records the scoped contract.

| Journey/state | Behavior |
| --- | --- |
| Speaking -> Leave, no learner input | Existing bounded End cancels the untouched session; clear recovery only after backend acknowledgement |
| Speaking -> Leave, submitted/pending input | Preserve current resume/recovery; never silently grade or discard learner input |
| End failure/background/disposal | Retain unconfirmed journal; keep existing retry/reconciliation and mounted/owner guards |
| New scenario | Existing conflict sheet and single-flight guards; no Start from suspended/closed owner |
| Report | Remove fluency/intonation score tiles only; retain server data and other feedback |
| Course detail | One LIVE_NOW item, otherwise earliest UPCOMING exact start; backend decides join eligibility |
| History | Same-row secondary action opens existing shared sheet with COMPLETED/CANCELLED items newest first, read-only; explicit empty state |
| Catalog | Equal image/text slots at the same text scale; ellipsis previews open existing full detail; optional data does not alter height |
| Loading/error/access | Preserve section loading/retry and course authorization; no invented schedule/status or new request |

Implementation: update existing Cubit/page/widgets and localized copy, add
regressions, run formatter/analyzer and CI. No screenshots or manual UI review,
as requested. UI/UX guidance is limited to shared controls, scalable text slots,
SafeArea and an explicit history empty state. No material business unknowns.
