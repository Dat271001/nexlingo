# Backend Security Changes Required

Updated: 2026-10-31. Remediation branch: `fix/owasp-mobile-production`.

## SEC-003: MOBILE TRANSPORT FIXED - STAGING VERIFICATION REQUIRED

Evidence inspected: `authentication_api.dart`, generated Retrofit transport,
existing auth contract tests, and the endpoint matrix in
`../superpowers/specs/2026-08-19-real-backend-auth-integration-design.md`.
The user subsequently confirmed the deployed refresh contract on 2026-10-30,
with a Swagger screenshot showing an application/json `refreshToken` body and
the same authentication response envelope. Mobile refresh now uses that body;
its Retrofit client is regenerated and URI/body contract tests cover the change.
This confirms the requested contract, not a live staging verification.
The 2026-10-31 implementation request explicitly confirms the same JSON-body
support for logout. Its annotation, caller and generated transport now use that
body, preserving the captured bearer and local cleanup on revocation failure.

Current verified client contract:

| Method/path | Credential location | Existing response model |
| --- | --- | --- |
| POST `/api/v1/auth/refresh-token` | JSON body `refreshToken`; no query | `ApiResponseAuthResponseDto` |
| POST `/api/v1/auth/logout` | JSON body `refreshToken`; no query; captured Authorization when available | `ApiResponseVoidDto` |

POST does not protect query strings from proxy/access-log/APM capture. Client
redaction remains enabled, but does not sanitize receiving infrastructure.
Actual production URL retention has not been established by this work.

### Confirmed Refresh And Logout Body

Refresh now sends the following body with `Content-Type: application/json`.
The same format is now implemented for logout, following backend confirmation; keep
existing paths/methods and response envelopes/status semantics:

```json
{"refreshToken":"SYNTHETIC_TEST_VALUE_ONLY"}
```

Do not include credentials in the URI, redirects, response messages or traces.
Keep refresh public (no valid access token required) and preserve logout's
existing bearer/revocation policy until the backend explicitly documents it.
Backend must define expiry/reuse/rotation behavior, atomic refresh replacement,
logout idempotence and handling of a body and query supplied simultaneously.
Recommended: reject conflicting values rather than selecting one silently.

No new response fields are proposed. Keep published Swagger/examples consistent
with the confirmed body contract. Neither endpoint falls back to query
credentials after errors.

### Migration Order

1. Configure gateway, reverse proxy, load balancer, APM, exception collectors and
   application access logs to redact/drop `refreshToken` query values immediately.
   Body capture must also redact credentials. Review access/retention/deletion
   policy for existing logs without exporting real tokens to tickets or consoles.
2. Backend deploys and documents additive body support; preserve query support
   temporarily for older mobile versions. Agree a version/deprecation window.
3. Verify on authorized staging using synthetic accounts/credentials: refresh,
   rejection, rotation, logout, expired access token and simultaneous requests.
4. Mobile changes source annotations to a JSON body, regenerates Retrofit with
   the pinned SDK, adds URI/body contract tests and reruns auth/network suites.
   Implemented and locally tested for both refresh and logout.
   Never fall back automatically to query after a body error: that would restore
   the exposure and could duplicate security operations.
5. Release-owner validation of the mobile candidate, then backend observes
   sanitized legacy usage and removes query support on the agreed schedule.

Staging acceptance: URI/redirect/log entries contain no synthetic credential;
JSON body is accepted; unchanged response envelopes parse; transient failures do
not expire sessions; rejected refresh cannot revive credentials; logout revokes
only the intended session. Verify oldest supported app compatibility during the
transition. Real production calls, revocation and rollout are not authorized here.

## OAuth: UR-001 And PR-003

Current authorization host is explicitly documented as
`https://api.englishapp.id.vn`; exchange uses configured API base URL. This work
does not assume those origins must be equal and does not change either contract.
Obtain an approved development/staging/production origin matrix and verify:

- Exchange code is short-lived, single-use and atomically consumed.
- Code is bound to the initiating mobile client/transaction; explain how cold
  callbacks resume without accepting another device's login transaction.
- Document nonce/state/PKCE-equivalent validation actually supported, including
  where verifier/state is generated and how exchange validates it. Do not invent
  request fields on mobile without this agreement.
- Reject expired, reused, malformed, wrong-client and unsolicited codes. Test
  cancellation, duplicate delivery, cold/warm links and account replacement.
- Evaluate custom-scheme interception and whether verified HTTPS links are
  supported. The UUID parser alone is not evidence of end-to-end OAuth security.

## Other Evidence Required

| Review item | Required evidence / owner |
| --- | --- |
| UR-002 | Backend tests for 10-minute OTP expiry, attempts/rate limits, resend invalidation, anti-enumeration, reset grant one-use, refresh rotation/reuse and revocation, resource ownership and Play receipt/account binding |
| UR-003 | Device backup/restore and Keychain/Keystore/file protection; cleanup retries under storage failure; no claim of forensic secure erasure |
| UR-004 | Deployed TLS, redirects, origin allowlist and media URL policy; manual build URL validation now rejects non-HTTPS staging/production but does not establish server trust |
| UR-005 / PR-005 | Native dependency inventory/locks/checksums, advisory matching for installed packages, signed artifact hashes and durable symbol retention |
| UR-006 / PR-006 | Approved Android artifact inspection and store test; macOS/device validation before any iOS release; Android push support is not proof of iOS support |
| UR-007 | Approved privacy/retention/voice-processing disclosures, offline sign-out FCM revocation/TTL, debug use of synthetic users only |
| PR-002 | Crashlytics uses flavor policy: development OFF, staging automatic, production gated by reviewed release-source approval (currently absent). Official staging client is now configured; approve privacy/retention and verify sanitized dashboard/native events before production approval. Synthetic live events need approval. Release console logging remains disabled. See SECURITY_REMEDIATION_RESULT.md. |

## PR-004 Measurement Plan

Do not rewrite SWR persistence based on source-only cost estimates. Measure a
representative near-limit cache on a lower-end Android device: encoding time,
write count/queue depth, frame-time percentiles and memory during Home refresh,
login/restore and rapid tab changes. Compare identical device/build/data sets.
Any coalescing must retain persistence ordering and session-clear barriers, with
SWR/cache/auth tests. No performance improvement is claimed by this remediation.

Production sign-off still depends on these backend/device/release results.
