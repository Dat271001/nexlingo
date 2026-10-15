# Home Loading And Scenario Detail Polish

## Scope And Approval

The user's October 11 request approves presentation-only changes: stable Home
loading cards and a cleaner scenario preview with a bottom-pinned Start/Continue.
No new endpoint, cache, session owner, learning rule or navigation destination.
No applicable specialist/Superpowers skill is available; use repository product
principles, DESIGN.md and existing components.

## Screen Contracts

- Home: signed-in tab entry; show existing identity, Today Plan, vocabulary and
  journey metrics. Keep existing route actions and refresh behavior. First load
  uses the real card frames with field-sized placeholders, not list skeletons.
  Reserve the backend date line without substituting the device date. Cached
  values remain visible during refresh. Never synthesize zero progress or XP.
- Scenario preview: discovery card -> metadata -> existing Start/Continue flow.
  Back writes nothing. System/ongoing and owned previews share readable metadata
  sections and a SafeArea footer. Body scrolls independently from the primary
  action. Custom edit/delete remain existing secondary actions with confirmation.

## State Matrix

| State | Decision |
| --- | --- |
| First load / slow network | Home card-shaped placeholders only in unknown fields; custom detail keeps skeleton and disabled footer |
| Refresh | Keep existing content; reuse current request deduplication |
| Success | Replace placeholders with server fields; no intermediate page |
| Missing / empty data | Existing honest empty presentation; no invented metrics |
| Failure / retry | Existing shared banner and recovery; keep card shell and prior data |
| Busy custom operation | Disable footer and edit/delete, preserve confirmation |
| Small screen / large text | Natural wrapping, stacked Home metrics/actions, scrolling detail body |
| Long scenario content | No truncation in detail; primary action stays reachable |
| SafeArea / dark mode / reduced motion | Existing theme tokens, inset footer, shared skeleton lifecycle |

No material business unknown blocks this scope. Verification covers relevant
Home/Today Plan/Speaking widget tests and real-font captures at narrow/large-text
and normal viewports. Remote CI is not claimed by local verification.
