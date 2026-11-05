# Personal information API update

Explicit request supersedes the previous read-only personal-information contract.
Source: supplied `D:/api-docs (10).json`. GET/PUT `/api/v1/users/me` returns
UserResponse. PUT requires fullName and permits phone/avatarUrl; email is not
editable. POST `/api/v1/upload-image` accepts multipart `file`, image <=5 MB,
and returns `data.url`. User requested checking upload availability, not a new
photo-picker workflow in the first request. The explicit follow-up now authorizes
gallery selection and upload-before-PUT avatar updates.

## Avatar follow-up contract and plan

Personal information -> Edit -> Change picture opens the platform gallery.
Cancel keeps the draft; selection previews locally. Save uploads multipart `file`
first, validates `success` and `data.url`, then PUTs fullName/phone/avatarUrl.
Upload failure or malformed URL prevents PUT; PUT failure keeps server/session
identity unchanged and retains the draft for an explicit retry (which repeats
the upload). There is no verified upload deletion API, so no cleanup endpoint
is invented. No camera/crop/remove feature or broad Android storage permission.

Validate nonempty image signature and <=5 MB before upload; keep at most one
bounded in-memory draft and decode previews at display size. Disable selection,
save and navigation while busy. Guard the same account/session across both HTTP
requests; do not automatically replay either mutation. Update avatar in the
shared session/cache only from accepted PUT response. Profile's existing header
can render the verified avatar with the shared cached `AppAvatar`.

Plan: add native gallery adapter/domain draft and image-upload API; extend
guarded repository/Cubit; reuse existing form/error/dialog/avatar components;
localize EN/VI and iOS permission description; regenerate and verify sequence,
failure/session guards, cancellation, size/type validation, small-screen render.
The explicit user requirement approves this sequence; no unresolved business
decision or applicable installed Superpowers/UI specialist skill blocks it.

Journey: Profile -> Settings -> Personal information -> Edit -> Save or Cancel.
Read current server fields before enabling edits, including phone. Keep existing
read-only summary and Back fallback. Form edits fullName (required) and optional
phone; preserve verified avatarUrl in PUT and never send email/role/provider.
Use returned UserResponse, update the account-scoped profile cache and SessionBloc
and safely refresh secure display identity without rotating/reverting tokens.

| State | Decision |
| --- | --- |
| Loading | Show verified session identity, disable Edit until GET succeeds |
| Read failure/offline | Shared banner, originating-page reload, no guessed phone |
| Editing | Local draft, name required, keyboard-safe form, explicit Cancel |
| Saving | Disable fields/actions, block duplicate PUT and Back |
| Save failure | Preserve draft; shared localized error, Save can retry |
| Save success | Display server values, notify session and cache, success banner |
| Leaving dirty draft | Existing shared confirmation dialog |
| Account changes/disposal | Ignore stale responses and never cache/publish another account |
| Small screen/large text | Wrapping read-only values, natural form/action heights |

No new validation regex/length limits or avatar capabilities are inferred from
the schema. Phone uniqueness errors get localized feedback where identifiable.
Implementation: repository/API + phone mapping + guarded Cubit, existing page
edit state, router/DI wiring, localization, generation, analyzer, contract/state/
widget/navigation tests and rendered review. No applicable specialist skill is
installed; use repository product and design rules. No material unknown blocks.

## Verification

- Retrofit/injection and localization regenerated successfully.
- `flutter analyze --no-pub lib test`: no issues. Focused analyzer rerun after
  final test edits also passed.
- `flutter test --no-pub test/features/profile test/core/auth/token_manager_test.dart test/features/authentication/data`:
  155 passed, including request fields/auth header, duplicate phone mapping,
  canonical server identity, session-switch guards, concurrent token rotation,
  duplicate-save prevention, failed-save draft retention, and discard confirmation.
- Production router tests filtered by `Profile information`: 3 passed (normal
  Back, direct entry fallback and unauthenticated access).
- Inspected captures under `artifacts/ui-review/profile-update-2026-11-04/`:
  `personal-edit-false.png`, `personal-edit-true.png`, `personal-saved-false.png`.
  Small 320px/1.6 dark and normal light layouts fit; actions/text remain legible.
- Changed Dart sources formatted; `git diff --check` passed.
- HTTP tests use the supplied OpenAPI contract with a fake transport; no live
  backend write, image picker/upload UI or device performance measurement claimed.
