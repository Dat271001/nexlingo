# Debug Network Console

Approved scope: user attachment 2162845b, current branch and worktree preserved.
Infrastructure only; no product journey, route, backend or API behavior changes.
No applicable installed Superpowers/UI specialist skill. Existing AppLogger and
SafeLoggingInterceptor remain the owners; no new dependency or competing ID.

## Contract And Plan

1. Gate interceptor registration and every formatting entry with kDebugMode.
   Console logging and Speaking diagnostics also obey the compile-time gate.
2. Per-request Stopwatch in an Expando, timestamp, existing X-Request-ID, safe
   endpoint/query/headers, bounded pretty JSON. No mutation/consumption of data.
3. Request cyan, success green, redirect warning yellow, failure red, cancellation
   debug only. ANSI auto-detect or debug compile-time override; ASCII labels work
   without color. No raw Dio message/stack (may embed URLs/secrets).
4. Recursive case/separator-insensitive redaction, auth-code handling, opaque
   body summaries, binary/multipart metadata only, size/depth/node limits. Keep
   strict OAuth body suppression. Speaking JSON is visible in debug per the
   follow-up request, with credential redaction. No unredacted URL query/fragment.
5. SSE lifecycle metadata only, no heartbeat or conversation dumps. Existing
   useful development diagnostics retained; report turn metadata remains bounded.
6. Focused logger/network/Speaking transport tests, formatter, analyzer and diff
   check. No full suite, APK/profile/device work or commit/push/merge.

No blocking unknowns. Console ANSI rendering depends on the IDE; a debug-only
override is documented. Release/profile safety is enforced in code, not by a
runtime production setting or assertions alone.

## Completion And Verification

All six plan steps are complete. Existing transport, authentication, retry and
payment behavior are unchanged by this task. No dependency was added.

Files changed for this task:

- `lib/core/logging/app_logger.dart`
- `lib/app/di/modules/network_module.dart`
- `lib/core/network/interceptors/safe_logging_interceptor.dart`
- `lib/core/network/network_log_formatter.dart` (new)
- `lib/features/speaking/data/repositories/speaking_repository_impl.dart`
- `test/core/network/safe_logging_interceptor_test.dart`
- `README.md`
- This spec (new).

Final checks:

- Changed Dart files formatted.
- `fvm flutter analyze`: no issues.
- `fvm flutter test test/core/network test/core/logging test/features/speaking/data/speaking_repository_test.dart test/features/speaking/data/speaking_sse_parser_test.dart --reporter expanded`: 78 passed.
- `git diff --check`: exit 0; only existing Windows LF/CRLF advisories.

No full suite, APK, profile or device tests were run. Release/profile guards were
reviewed in source; no release/profile executable was built. ANSI formatting and
plain-text fallback are tested, but actual IDE color rendering was not visually
verified. Use test accounts: normal debug JSON can still contain learner content
or email even when credential fields are redacted. No commit, push or merge.

## Follow-Up: Speaking Debug Visibility

User approved removing blanket Speaking suppression in debug. Remove only the
Speaking endpoint match from the private-payload rule; preserve kDebugMode gates,
OAuth suppression, recursive credential redaction, size limits and binary/stream
summaries. Ordinary Speaking HTTP JSON (including reports) is now readable;
SSE lifecycle logging remains metadata-only. Test catalog query/response
visibility plus success/error JSON, credential redaction and untouched streams.

Follow-up verification: changed Dart files formatted; 46 focused network/logger
tests passed; `fvm flutter analyze` reported no issues; `git diff --check` passed.
No build or device test was run.
