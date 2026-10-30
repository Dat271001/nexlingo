# Speaking Entry Check And Chat Controls

## User-Approved Journey

Check unfinished sessions before starting a scenario. No unfinished session:
show scenario details and require explicit Start. Unfinished session: explain
the state and offer Continue, explicit End and start, or Cancel. Cover direct
scenario links, discovery and custom scenarios with the same session owner.

## State Contract

- Fresh `/active` read before scenario entry; failed reads never start sessions.
- Duplicate taps are ignored while checking, previewing or resolving a conflict.
- Existing cubit preflight remains authoritative immediately before Start, resume
  and end/start; a session appearing during preview opens the conflict sheet.
- Backend-selected newest ongoing candidate retains existing multiple-session
  policy. Evaluating/completed sessions remain in their existing report flow.
- Pending local writes retain existing recovery; no guessing successful writes.
- Cancel/Back never ends or creates a session. Dispose/account owner changes
  suppress stale navigation callbacks.
- Resume of another scenario cannot submit its report to the selected assignment;
  existing assignment-created-at eligibility remains intact.
- Temporarily hide chat translation buttons/content and skip model warmup.
  Keep translation services/components for later re-enabling.
- Audio remains an accessible icon-only action, with transparent background,
  no circular decoration, existing playback/loading/recording guards and tooltip.

## Plan And Verification

Inspect existing session recovery, preview and conflict components; consolidate
entry checks, add explicit resume action, update localized explanation and chat
controls. Update obsolete translation UI assertions while retaining underlying
translation unit tests. Exercise active/empty/error/race/cancel paths and normal
playback, run formatter/analyzer/affected tests, inspect captured UI where practical.
