# Implementation Plan

- [x] Audit Home, shell, system overlays, preview, state owners and tests.
- [x] Extract shared scenic header and separate Today Plan presentation.
- [x] Recompose Home scroll and preview; preserve preferences and route behavior.
- [x] Update regression tests and inspect rendered UI across supported layouts.
- [x] Format, analyze, run the full suite and record remaining limitations.

See the matching full-bleed verification report: 2,049 full-suite tests pass;
source/test analyzer is clean. Root analyzer still reports ten infos in an
existing ignored build artifact, documented without changing CI/lint rules.
