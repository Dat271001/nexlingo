# Shared Dialogs

Approved scope: September 22 user brief, current branch and existing WIP retained.
Use one feature-neutral dialog/helper, not a modal framework. No specialist skill
is available; follow repository UX principles, theme and native Flutter behavior.

## Contract

Entry is each feature's existing confirmation/error/info action. Copy, session
guards, duplicate-dialog guards, effects after confirmation and navigation remain
owned by that feature. A typed primary/secondary/null result replaces local
Navigator.pop boilerplate. Dismissal is not confirmation.

| Surface | Primary / secondary | Dismissal and outcome |
| --- | --- | --- |
| Logout | Logout / Cancel | Existing default dismissal; only primary dispatches logout with existing session checks |
| Placement exit | Exit / Cancel | Primary invokes existing cleanup/intro; no Skip/Complete |
| Placement submit error | Continue / Exit later | Barrier stays non-dismissible; secondary alone exits; primary/null never resubmits |
| Vocabulary session exit | Leave / Stay | Retain pause/resume, pending copy and caller-aware exit |
| Vocabulary level-up | Done / none | Information only, unchanged receipt source |
| Speaking leave/end/abandon | Existing confirm label / Stay | Preserve existing suspend/end/selection calls and guards |
| IPA recording discard | Discard / Keep | Preserve recording guard/cleanup; primary only confirms |

Primary is first/top and secondary follows for every layout. Narrow available
content width or larger text stacks equal-width buttons with 12dp gap, min52dp
height and natural text wrapping. At >=360dp content width with normal text,
equal-width actions may sit horizontally. No fixed dialog/text height.

Use Dialog (max460dp), 16dp horizontal inset, 24dp padding, token radius20,
left-aligned title/body, optional icon and theme surfaces. One scroll viewport
keeps long content/actions reachable under keyboard/small-height constraints.
No IntrinsicWidth/Height, blur, custom paint, package, heavy shadow or animation.
Primary is FilledButton; secondary OutlinedButton. Explicit destructive primary
uses colorScheme.error/onError. Preserve standard focus, keyboard, Back and
barrier behavior via showDialog; focus does not execute an action.

Speaking text/hints bottom sheets stay custom; no other complex dialogs found.
Loading/error screen widgets and MaterialBanner are not dialog migrations.

## Verification

Small shared widget test coverage for responsive geometry, results/dismissal,
large text and theme. Update existing logout geometry assertions to the approved
stacked contract, keep existing functional assertions, and run scoped placement,
auth/settings, vocabulary, Speaking, IPA and router regressions. Inspect a few
real-font renders, run analyzer/formatter/diff; no full suite, APK, profile, live
backend/device mutations, branch change, commit/push/merge.
