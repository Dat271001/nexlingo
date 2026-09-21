# Card Polish Plan

1. [x] Read product, routes, state owners, components and relevant prior specs.
2. [x] Update clean main and create isolated feature branch; verify stash.
3. [x] Add minimal shared surfaces and polish five overviews/detail summaries.
4. [x] Run focused regressions, inspect a few rendered samples and fix issues.
5. [x] Run analyzer/formatter/diff checks; report manual acceptance checklist.

Final focused run: 157/157 PASS, 32s. Analyzer clean, 11.7s. Formatter:
13 files, no remaining changes. Diff whitespace check passed. Selected Home
and five-tab captures inspected, including actual Rive/dark and decoded PNG;
these are fixtures, not physical/raster performance measurements. Fixed the
shared title's narrow unbreakable-word fitting, removed intrinsic grid sizing,
and made capture helpers wait for image decoding instead of a delay.
No full suite, APK, physical profiling, commit/push/merge or stash application.
Manual scroll/tap/tab, SWR, large-text and dark/device acceptance remains.
