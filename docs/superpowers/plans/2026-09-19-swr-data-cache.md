# SWR Implementation Plan

1. [x] Inspect main, fast-forward and create isolated feat/swr-data-cache.
2. [x] Inspect scoped repository/auth/Cubit/storage/lifecycle boundaries.
3. [x] Implement bounded cache, account safety, read adapters and invalidation.
4. [x] Wire existing screens to cached/background/forced read behavior.
5. [x] Run focused regressions, analyzer, formatter and diff check.
6. [x] Prepare concise changes and manual checklist; no build/commit/push.

September 20: focused 244/244 passed (27s); final analyzer clean (9.6s).
Formatter and tracked/untracked whitespace checks passed. No full suite, APK,
device run or capture matrix performed; manual device verification is pending.
