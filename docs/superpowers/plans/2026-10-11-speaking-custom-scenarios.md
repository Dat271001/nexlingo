# Implementation plan

1. Implemented, focused recovery tests pass: recovery/SSE fixes in Speaking domain,
   session Cubit, parser and page.
2. Implemented, focused tests and rendered review passed: wider message layout,
   text/voice composer, bounded resume overlay.
3. Implemented, editor journey tests and rendered review passed: typed owned-scenario/usage API repository, list/editor Cubits,
   editor/suggestion/detail/list screens and discovery integration.
4. Implemented, focused tests passed: turn-limit DTO/SSE/session enforcement, hints, quota integration.
5. Completed: the single full suite passed all 1,937 tests. Format check passed
   for 59 changed Dart files. Changed-file analysis is clean after fixing the one
   test lint reported by the single full analyzer pass; its other ten diagnostics
   were generated Flutter test-listener files under local build temp. Cleanup of
   that stale directory was blocked by the execution environment; no analyzer
   exclusions or dependency changes were made. See the verification report.

## Compact UX follow-up

1. Implemented: remove automatic usage reads/display; backend quota errors open
   Upgrade/Later with the existing Premium route, preserving editor drafts.
2. Implemented: compact editor, direct AI fill, shared warning validation,
   non-overlapping level menu and explicit current-profile level lookup.
3. Implemented: illustrated create card, System/My tabs, All/Ongoing filters;
   preserve list state and existing session/report navigation. Legacy My route
   redirects to the integrated tab.
4. Completed: 365 Speaking/router tests passed; final UI/capture follow-up passed
   49 tests and the last menu adjustment passed 14 editor tests. Focused analysis
   is clean; 61 changed Dart files pass format check. Reviewed small/large-text,
   light/dark editor/discovery/menu renders. No full suite or builds repeated.

## Detail-first / voice-only follow-up

1. Implemented: uniform compact cards and Ongoing tag; read-only detail preview
   gates existing Start/Resume. Shared detail content for owned/system metadata.
2. Implemented: blue creation card and rounded primary selection tabs.
3. Implemented: voice/hints composer only; shared transient error notifications,
   retain transcript and hide composer on failed recovery including pending End.
4. Completed: 152 targeted Speaking UI/router tests passed. Updated stale UI
   expectations and added detail Back/Start/Resume and shared-banner lifetime
   tests. Real-font UI pass: 52 tests; final corner-badge render pass: 6 tests.
   Scoped analyzer clean, format/diff checks clean. Reviewed phone/large-text/
   dark renders. Composer resizing no longer stops following new replies;
   intentional history scrolling remains respected. No build/commit/push.
