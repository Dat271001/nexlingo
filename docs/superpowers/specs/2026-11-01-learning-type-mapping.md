# Extensible Learning Types

Approved by the user's request and confirmation: centralize learning type
mapping across Roadmap, Today Plan/Home and assignment entry points. Keep
unknown server identifiers instead of failing an entire response. Do not change
auth/payment enums or infer new assessment formats, scoring or completion.

## Journey And State Contract

- Roadmap -> supported learning catalog/topic -> Back refreshes roadmap.
- Today Plan/Home -> validated server navigation -> existing practice engine.
- Class/inbox/assignment -> same shared assignment resolver and engine.
- READING/LISTENING/GRAMMAR support uses the existing RLG engines (wire names
  READING/LISTENING/GRAMMAR). Other known types retain existing destinations.
- Swagger (8) is authoritative: map isAccessible; explicit false or LOCKED
  denies access. Explicit true permits an otherwise supported module even if
  its status is new or its week is later than currentWeek. Preserve legacy
  week presentation when access metadata is absent.
- Unknown types retain their raw value; known navigation routes may still be
  resolved with validated IDs. Unknown routes/engines are unavailable, not
  locked, and never redirect to a guessed vocabulary lesson.
- Do not reinterpret roadmap contentItemIds as exercise/phoneme/scenario IDs:
  this schema has no documented per-type ID contract or module-start endpoint.
- Existing loading, errors, retry, localization and safe Back behavior remain.

## Implementation And Verification

Use a domain-owned open type identifier and a single map of supported learning
capabilities, separate from UI/navigation. Existing internal renderer enums stay
typed. Add coverage for all six known types, aliases/case normalization, future
types, explicit access denial, future statuses, future-week access, malformed
destinations and caller return paths. Regenerate DTOs, format/analyze and run
affected mapper/widget/navigation tests. Review rendered roadmap fixtures.

No applicable installed Superpowers/UI specialist skill is available. Follow
repository product, architecture, DESIGN and existing component contracts.
