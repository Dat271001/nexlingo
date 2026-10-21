# Mobile Plan Benefits

Approved request: make Free, Premium and Pro Max differences explicit with
checked benefit rows, readable on mobile. No entitlement changes.

## Latest Refinement

Use Basic, remove current-plan header, comparison lead and catalog disclosure.
Selection uses border only; the owned plan has a separate "Your plan" badge.
Basic sees all catalog plans; Premium sees Premium/Pro Max; Pro Max sees only
Pro Max. Revalidate selection if the current plan or catalog changes.
Missing prices display `--` and disable the primary action. Do not change
purchase recovery in BillingCubit, or allow a same-plan native buy.
The current paid plan offers Manage renewal through the existing verified
subscription management link, not a new immediate renewal charge. Without a
verified subscription/store price, keep that primary action disabled. Existing
subscription management remains available independently. Google Play renewals
and resubscribe behavior are controlled by the subscription center:
https://developer.android.com/google/play/billing/lifecycle/subscriptions?hl=en

## Contract And Journey

Keep Home/Profile/quota entry, close, current plan, store prices, subscription
management and the fixed checkout action. Basic is the display name for BASIC,
not a new plan. Available paid columns come from the existing catalog.

Benefit copy uses the production catalog supplied by the user: Premium includes
unlimited AI uses, up to 20 custom scenarios and 20 turns/session; Pro Max
includes Premium plus teacher tracking, assignments and feedback. Basic is
described only as basic learning; do not invent its quotas. A dash means the
specific enhanced benefit is not included, not that Basic cannot use AI at all.
Catalog descriptions remain in the data model, not a separate UI disclosure.
This is presentation copy, not a local entitlement/access-control mechanism.

## Layout And States

Compact equal-width plan selectors, then an unframed benefit comparison with
checks and selected-column tint. No horizontal scrolling at normal mobile text
sizes. Large text uses stacked plan options and wrapping benefit statuses.
All text remains visible; no truncation of prices or benefits.
Cold loading matches the new compact selector area; retained content, missing
prices, purchase locks, unavailable/dev/unsupported states remain unchanged.

## Verification

Update focused UI tests for check allocation, selection, disclosure, narrow and
large-text layout. Generate EN/VI localization and format changed Dart files.
Per user request, do not execute build, tests or analyzer; do not claim CI pass
or rendered visual verification. Do not commit.
