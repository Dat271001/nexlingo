# Profile And Settings Separation

Follow-up: [Grouped Settings](2026-11-02-grouped-settings.md) replaces the inline
preference controls with grouped navigation rows and dedicated detail pages.

Approved by explicit user request: move all account/support/management entries
behind the Profile gear. Keep the root tab a concise learner overview,
not another Roadmap or Progress dashboard. Supersedes the action placement and
detailed snapshot in the earlier learner-profile spec.

## Screen Contract

- Profile: real identity, one CEFR/mastery card with source/date, one Skills
  detail entry. Remove individual skill scores, focus and activity/streak panels.
- Gear -> existing Settings: account information, learning plan, password,
  appearance/language, legal/support, logout and deletion. No new routes needed.
- Details use push/Back to their actual caller. Settings Back returns to Profile;
  legacy Settings direct entry retains its existing safe exit.
- Preserve confirmation, busy locks, explicit retry and mandatory session cleanup.
  Browser launches remain deduplicated and errors use the existing banner.
- No new data, inferred strengths, awards, goals, backend rules or persistence.

## States And Layout

Profile keeps existing first-load skeleton, retained-data refresh, partial data,
unassessed and 5017 recovery. Skeleton now matches the compact card/link layout.
Settings reads live SessionBloc identity and deletion state, without extra reads.
Account and support lists are unframed with plain icons; preferences remain
accessible segmented controls. Use theme tokens, natural heights, 48dp targets,
VI/EN, light/dark and 320px/large text. No nested decorative cards.

## Verification

Formatter, scoped analyzer and Profile/Settings/router/account tests. Verify real
Back paths and confirm no account actions remain on Profile. Review rendered
Profile and Settings screenshots including small/large-text and dark states.

Completed: account actions live only in SettingsAccountContent; confirmation,
launch deduplication, failure banners and password-success feedback are retained.
Profile keeps the existing account-keyed read lifecycle and reduced skeleton.
Tests assert action absence on Profile, presence under the gear, real Back
destinations, session expiration, large text, legal-link failures and destructive
action cancellation/duplicate-submit guards. See the plan for verified results
and the unrelated optional Home-capture limitation.
