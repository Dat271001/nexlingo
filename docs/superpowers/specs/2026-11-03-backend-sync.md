# Backend sync v2 — approved scope

The user requested implementation of the supplied Big Update v2 and explicitly
confirmed auto-login after registration OTP. This supersedes the October 28
registration success/login screen behavior. The audit matrix records baseline
gaps before edits; this spec adds no backend business rules.

## Journeys and states

| Journey | Change | States and exits |
| --- | --- | --- |
| Register → shared OTP → existing session resolver | Persist verified AuthResponse via existing authentication guard; notify SessionBloc with user/snapshot | Invalid/expired/rate-limited OTP retains recoverable state; pending registration expiry returns to form; success resolves onboarding/Home; no duplicate POST |
| Forgot → OTP → reset → Login | Preserve existing grant lifetime; friendly documented error codes and return email | No persisted reset grant; expired grant restart; generic email response |
| IPA detail → playback/record → result | Protected TTS bytes; validated upload; nullable syllables and phoneme correction | Preserve existing empty/null stress behavior, recording on retry, stop/dispose; AI 429 shows contextual message and provided retry interval |
| Assessment → report → next roadmap | Documented skipped/evidence flags, optional settings | Pending/unknown payload remains safe; no fabricated comparison; optional 5–120 minutes and target >= achieved CEFR; cancel settings makes no request; generation uses existing reconciliation/version guard |

Use current design tokens, semantic color chips, wrapping content, existing form
controls and localization. Test 320px/large text and EN/VI; no Home header change.
No UI specialist/Superpowers package is installed; repository principles govern
the review. Report flexible-node nesting remains unverified without backend
examples; expose only supported content without guessing scoring semantics.

## Implementation and verification plan

1. Auth/session changes and error metadata, targeted contracts/Bloc/router tests.
2. Final settings/report flags and definite-rejection recovery; session regressions.
3. IPA and assessment pronunciation typed details, playback/size/rate limits;
   regenerate only affected DTOs/localizations; DTO/repository/widget tests.
4. Verify goal/streak/classroom/notifications and preserve aligned flows.
5. Format changed Dart, analyzer, affected regressions, inspect rendered UI,
   production-flavor AAB compile without version override, local phase commits.

Physical device/backend delivery and flexible JSON examples are external
verification limits, not claims of local success.
