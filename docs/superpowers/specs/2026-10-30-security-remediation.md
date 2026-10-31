# Security Remediation Contract

Approved scope: user's attached Security Remediation & Production Hardening
prompt. Branch `fix/owasp-mobile-production`, base `50faa7c9`. Audit reports
remain historical evidence. No backend protocol invention, telemetry SDK,
deployment, unrelated redesign or package upgrade.

## Ownership And Journey

Reuse TokenManager.sessionRevision for cache/request/storage ownership. Login,
logout, expiry, accepted deletion and replacement invalidate earlier work;
ordinary refresh preserves the revision. Public IPA detail remains shareable.
Authenticated requests keep the original revision through retry and reject late
success/error results. Speaking recovery remains available in the active account;
terminated-account cleanup is serialized with storage writes, scoped to verified
paths and retried after interrupted cleanup. No network request is added.

## Startup Screen Contract

Purpose: recover from initialization failure without depending on failed DI,
preferences, router or services. Entry: failure before successful app startup.
Normal success retains the existing intro/login/session routing.

| State | Decision |
| --- | --- |
| Initializing | Minimal loading, no extra route |
| Recoverable error | Vietnamese title/subtitle and one Retry action |
| Retry in progress | Lock repeated taps; await disposal of partial resources |
| Invalid build config | Explicit update/reopen guidance; no futile retry |
| Success after retry | Replace fallback with existing NexlingoApp |
| Repeated failure | Remain recoverable, never retry automatically |
| Small screen / large text | SafeArea, constrained width, scrollable natural height |
| Technical details | Never expose exceptions, identifiers or stack traces |

Use existing AppTheme/tokens and simple Material controls. No new visual asset,
onboarding step or navigation destination is needed. No suitable installed
Superpowers/UI specialist skill is available; repository product/design rules
and the explicitly approved task define the implementation.

## Plan And Gates

1. Implement/test IPA and request revision guards.
2. Implement/test speaking cleanup, cancellation and interrupted-write recovery.
3. Verify documented refresh/logout contract; document backend blocker if needed.
4. Implement/test independent startup failure and retry lifecycle.
5. Correct verified documentation; record external hardening requirements.
6. Format, generate required DI/Retrofit code, analyze, focused/full tests as feasible,
   inspect rendered fallback where practical, review diff and write result report.

External unknowns: OAuth binding/origin relationship, logout body support,
telemetry approval, platform backup and signed artifacts. They block those
specific changes/sign-off, not the approved mobile fixes.

## Follow-Up Approval

On 2026-10-30 the user committed the first implementation and merged main-dev
into this working branch (`ddcb07a`). The user explicitly authorized a follow-up
commit and confirmed refresh JSON body support via Swagger. Refresh alone is
migrated to `{"refreshToken":"..."}`; logout remains contract-blocked. No push,
deployment or telemetry integration is included.
