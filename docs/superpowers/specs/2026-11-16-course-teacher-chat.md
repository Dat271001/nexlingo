# Direct Course Teacher Chat

## Approved Scope

The user requests replacing Course Detail's top-right decorative school symbol
with Messages, opening the responsible teacher directly. Clarification confirms
that non-Pro-Max plans go to Premium. The Courses overview keeps its shared inbox.
Reuse current-plan and authorized contacts; course.requiredPlan is not the user's
entitlement. OpenAPI 12 CourseResponse.teacher.id is the teacher identity source.
No name matching, general picker fallback, new endpoint or per-course conversation.

## Journey And Screen Contract

Authorized Course Detail -> filled primary Messages icon -> immediate teacher
conversation surface -> current-plan check -> exact authorized contact ->
existing pair resolution -> history in the same route. The user's follow-up
requests no intermediate screen/second navigation: reuse the conversation
AppBar and disabled composer while resolving, then render ChatDetailPage in
place. Only message history loads inside this same surface. No speculative
conversation, new cache or bypass of authorization is introduced.
At large text sizes, omit the nonessential branded subtitle to keep teacher
identity readable above the shared AppBar artwork.
Non-Pro-Max/9451 replaces destination
with Premium, with Back to the course and without an error banner.

| State | Behavior |
| --- | --- |
| Any plan | Header icon visible; remove the old inline Messages row and school symbol |
| Pending | Navigate once, keep the conversation header/background/composer stable while checking; disable composer and show existing history skeleton; never spin on header icon |
| Pro Max | Fresh authorized contacts, exact teacher ID, existing open/reuse pair behavior; render resolved conversation in place without pushing/replacing another chat route |
| Insufficient | Existing Premium route, no contacts/open mutation before confirmed access |
| Missing teacher/contact | Recoverable destination failure, never another teacher or inbox |
| Network/unknown plan | Shared error feedback/retry, never infer insufficient plan |
| Back/account change | Ignore stale results; after leaving, a delayed permission/contact read must not start a new conversation |
| Duplicate taps | One navigation; retry unavailable during in-flight work |
| Other messaging entries | Keep shared inbox, authorized read-only history and push behavior unchanged |
| Responsive | Natural-height name/teacher column, 48dp filled blue/white message icon with localized tooltip, long text/dark/small layouts |

Existing tokens, shared AppBar, skeleton, notification and chat connection lease
remain. No installed Superpowers skill; this spec/plan records the approved
workflow. UI/UX specialist guidance from the prior course refinements applies to
native constraints, large text and icon accessibility. No unresolved business
decision remains after the user's upgrade clarification.

## Verification

Cover all plans, exact teacher (not first contact), stale backend 9451, missing
teacher/contact, unknown plan, duplicate taps, Back/account races, direct header
placement and responsive renders. Scoped formatter/analyzer and affected tests
only; no app build or real backend/device test.

Follow-up verification also covers a single route across plan/contact/pair/history
resolution, fixed composer/header position, no send before history is loaded,
Back to the course, late pair completion and account change after resolution.
