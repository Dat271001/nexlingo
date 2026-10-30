# Auth API Feedback And Debug Logs

User-approved change: all API error types in registration/recovery use the app's
existing Material banner, without inserted error panels or banner retry buttons.
Route-owned BLoC listeners report API completion, including identical errors on
fast retries, and suppress hidden-route notifications. Shared banners handle expiry.
Local validation and OTP/grant expiry remain near the relevant input/action.
Retry remains explicit through existing submit/resend controls; no API or route
semantics change. Preserve input and rate limits after failures.

Network logs are enabled for non-release builds regardless of dev/staging/
production flavor. Release uses NoopAppLogger and excludes the interceptor;
ConsoleAppLogger and SafeLoggingInterceptor also guard against release execution.
Request/response/error JSON is no longer hidden by endpoint or truncated by
default. Show headers, query, bodies, status, request ID and timing. An explicit
optional length limit remains available. Credentials, OTP, cookies, signed URLs,
payment credentials/receipts and token fields are redacted recursively, including
known secret values echoed elsewhere in the same request/response. Binary and
stream content stays summarized without consumption or mutation. Cycles and
pathological recursion are guarded. No change to remote telemetry or requests.

Verify shared banners, registration/recovery flows, retry/deduplication, long JSON,
credential redaction/echoes, stream safety, formatting and targeted analysis.
Inspect auth banner captures at normal and large text sizes where practical.

## Verification

67 focused tests passed across network logging, registration/recovery and shared
error feedback, including repeated identical failures and reset/resend errors.
Targeted analyzer reports no issues; formatter and diff whitespace checks pass.
Inspected Vietnamese OTP banner captures at 1x and 2x text size under
`artifacts/ui-review/auth-api-banners-2026-10-28/`. No release build, live backend
request or remote CI run was performed.
