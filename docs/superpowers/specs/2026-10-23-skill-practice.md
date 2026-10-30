# Reading, Listening And Grammar

## Approved Scope

The user's October 23 implementation request and `skill_practice_mobile_guide.md`
(October 21) plus `api-docs (4).json` authorize this implementation. Branch:
`feature/reading-listening-grammar`, from local `main-dev` (four local commits
ahead of origin). No commit, push or deployment. CodeGraph was consulted;
no installed Superpowers/UI specialist skill was available.

## Journey And Contracts

Practice -> filtered, paginated catalog -> start/resume -> editable local answers
-> confirm one batch -> official result -> replay/new attempt or Back. Today Plan
opens the same attempt. Assignments additionally link the confirmed result through
the existing assignment API. History only contains submitted backend results.

| Surface | Primary action | States / safety |
| --- | --- | --- |
| Catalog/history | Open exercise/result | Skeleton, empty, retry, paginated, CEFR/grammar filters |
| Attempt | Complete all questions, submit | All six types; item IDs; no grading data; freely editable until frozen |
| Listening | Play/pause/replay | Count starts, not resumes; advisory limit; lifecycle pause; no transcript |
| Pending submit | Retry same attempt/payload | Persist before network; duplicate guard; never start a new attempt |
| Result | Review, replay or return | Server-only score/answers/explanation/transcript |
| Assignment | Link confirmed attempt | Check submitted status before retry; retain result reference across exits |

Use existing blue AppBar, filters, dialogs, skeleton, typography and spacing.
Scrollable question content, wrapping options and SafeArea footer accommodate
small screens, keyboard and large text. Preserve Home scenery and other flows.

Drafts are device-local SharedPreferences records scoped by account/exercise with
attempt identity and ordered item signature. Normal resume revalidates via Start.
Unknown submissions retain their exact payload until confirmed or invalidated.
Logout clears feature records. No cross-device draft guarantee.

9201/9202 return to catalog; 9205/9208 invalidate and offer explicit restart,
never resubmit stale payload. 4001 remains actionable without discarding answers.
Network uncertainty never becomes local success. Backend owns all scoring,
progress, assigned version selection and eligibility. Assignment replay safety,
version pinning and live data consistency require backend integration verification.

## Verification Plan

Domain/mapper tests, cubit batch/draft/retry/assignment tests, audio count tests,
Today Plan mapping/routes, widget small-screen tests and rendered fixture review.
Generate Retrofit/DI/localizations, format, analyze, full test suite and Android
development profile smoke build using FVM. Report environmental blockers honestly.
