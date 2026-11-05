# Temporarily Hide Home Continue

Explicit user request: remove the redundant Continue learning section from Home.
Hide its title, card, skeleton and associated spacing in every state. Keep Today
Plan, rhythm, final assessment, classes and suggestions unchanged. Existing plan
and vocabulary routes remain reachable through Today Plan and quick suggestions.
No API, caching, entitlement or progress behavior changes.

HomePage defaults showContinueLearning to false; the retained component can opt
back in without reconstructing its routing logic. Legacy resume-flow tests opt in
explicitly. Shipping-off tests cover class placement, quick review access and
loading/loaded absence. Router tests now use the existing review suggestion.

Plan: inspect composed sections/callers -> gate only Continue -> update tests ->
format/analyze, Home/router tests and render review. No new product unknowns or
applicable installed specialist skills.

Verification: formatter and scoped analyzer passed; 160 Home widget tests and
18 Home router tests passed. Shipping-off tests verify absence during loading
and loaded states, no retained gap, class/suggestion placement and review access.
Reviewed `artifacts/ui-review/home-without-continue-2026-11-04/home-without-continue-true.png`.
No backend or native configuration changes; no APK rebuild performed.
