# In-Button Action Loading

Approved by user: async work, saves and confirmations show loading inside the
pressed button and prevent duplicate taps. Navigation/tab changes remain instant,
without a fake spinner delay. Preserve API/session/idempotency behavior.

Inspected shared dialog/primary button, auth buttons, SessionBloc, Profile,
onboarding/placement/speaking primary actions and vocabulary rating controls.
Existing BLoC-driven loading remains authoritative; callbacks returning a Future
can also be tracked by shared buttons. Feature-specific recording/rating states
and native navigation controls are not replaced with artificial waits.

## Contract

- Logout confirmation paints a busy frame before closing, then keeps the existing
  immediate unauthenticated routing and background revocation. No API wait.
- Delete confirmation stays open and busy until the existing SessionBloc action
  settles. Cancel, Back, barrier and repeat taps are blocked while pending.
  Failure retains the dialog and current Profile banner; explicit retry uses the
  existing action. Success/session expiry closes it without popping another route.
- Shared action wrapper locks synchronously, tracks returned Futures plus caller
  loading, releases in finally, and never updates after disposal. Synchronous
  navigation is not deferred. Errors still belong to feature callbacks.
- Button geometry/labels stay stable; spinner remains inside the pressed button.
  Blue/destructive/outlined contrast and reduced-motion semantics are preserved.

Plan: shared async action/loading content, wire shared primary/auth buttons and
account dialogs; focused dialog/Profile/button/auth tests, formatter/scoped
analyzer, rendered pending states, diff check. No backend/build/device work.
No applicable installed specialist skill; use repository UI/architecture rules.

## Implemented States

| Surface | Pending | Failure | Success/Exit |
| --- | --- | --- | --- |
| Shared primary/auth buttons | Spinner inside button, repeat taps locked | Release local lock; feature owns banner/validation | Release lock; synchronous navigation never waits for a frame |
| Logout confirmation | Busy frame before closing | Existing logout semantics unchanged | Immediate unauthenticated routing, remote logout remains background work |
| Delete confirmation | Button spinner; cancel/dismiss disabled | Keep dialog, release buttons, existing Profile banner, explicit retry | Close only own current dialog; session routing remains authoritative |
| IPA recording submission | Keep three controls, spinner inside Send, disable Play/Redo/Send | Existing recorded-state recovery/banner | Existing practice result |
| Speaking text submission | Spinner in Send; no separate progress widget | Existing draft/reconciliation rules | Existing sheet dismissal |

## Verification

- Formatted changed Dart files; scoped Flutter analysis clean.
- Shared action/dialog, Profile, IPA practice, auth layout/session and Login/Register
  tests pass. Speaking text-sheet test verifies pending Send and duplicate guard.
- Covered async completion/error/disposal, caller-owned loading, same-frame repeat
  taps, Cancel/Back/barrier locking, retry after failure and keyboard activation.
- Reviewed rendered logout/delete pending captures under
  `.dart_tool/action-loading-ui`; centered spinners retain button geometry.
- Scoped diff check clean. No build, device run, backend edit or commit.
