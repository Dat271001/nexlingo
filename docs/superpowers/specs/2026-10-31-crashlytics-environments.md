# Crashlytics Environment Configuration

Approved scope: user's environment-configuration implementation prompt.
No new screens, routes, auth changes, analytics, dependencies or consent UX.

## Contract And States

| State | Collection / user journey |
| --- | --- |
| Development, any build mode | OFF; existing local debugging unchanged |
| Valid staging flavor/client | Automatic ON after existing Firebase startup |
| Production without reviewed approval | OFF |
| Production with reviewed approval reference | Automatic ON on subsequent builds |
| Emergency stop / missing or mismatched flavor | OFF; queued app events dropped |
| Native cold start / persisted SDK override | OFF before Firebase providers |
| Firebase failure | Existing startup/FCM retry remains; no telemetry-only init |
| Sink failure | Contained; no UI delay, no recursive diagnostics |
| Disabled/unknown prior policy | Delete pending SDK reports before enabling |

## Sources And Boundaries

`CrashlyticsReleaseConfig` is compiled from reviewed repository source at the
exact CI-verified release SHA. Production approval reference is empty until the
owner supplies an approved privacy review record. The existing release pipeline
already compiles this source; no per-build activation flag or workflow variable
is needed. Native collection is deliberately held OFF during startup, then the
same Dart policy sets the SDK override. `appFlavor` must match BuildConfig.
Emergency source switch or disable-only build flag wins over approval.

Preserve bounded/deduplicated allowlisted errors, handler ownership and Firebase
Messaging. The SDK's cold-start report retention is not per-event consent proof;
document the pre-Dart crash gap and require physical-device privacy review.
No existing user-consent setting was found or reset.

## Plan And Verification

1. Replace manual activation flags with reviewed configuration and flavor guard.
2. Revoke stored approval before fallible SDK transitions; preserve native guard.
3. Document missing staging client at its standard flavor-specific location.
4. Test policy, compiled defines, sink rollback, Firebase retry and existing flows.
5. Format/analyze/full suite; Google Services and merged-manifest checks.
6. Record remaining Console/device approval gates, without commit/push/deploy.
