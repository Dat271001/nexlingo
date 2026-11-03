# Reference-led Profile

Approved visual direction: the user's supplied Profile screenshot and request
to implement it, reuse current code, preserve architecture and smooth scrolling.
No installed Superpowers/UI specialist skill is available; repository product,
UX, design, component and responsive guidance were reviewed before implementation.
This refines the November 2 Profile/Settings separation only in presentation and
adds the reference's shortcuts to already-supported Roadmap and Premium routes.

## Journey and screen contract

Profile tab -> greeting/name/email -> CEFR and mastery -> Roadmap or Premium.
Gear -> Settings -> existing account/preferences/support actions; Back returns
to Profile. Ability details retain the existing Skills destination through a
compact link. Existing shell navigation and account-keyed refresh lifecycle stay.

Use an editorial title, static blue mountain landscape with a wave edge,
unframed ability summary with a 270-degree mastery gauge, assessment date/source,
pale illustrated Roadmap destination and blue illustrated Premium destination.
The gauge represents server mastery / 100, never a locally inferred CEFR rank.
All text and data remain live localized widgets. No fake carousel indicators,
fixed sample identity/score/date, fabricated offers, or unlimited entitlement
claims. Premium opens the existing plan comparison, never launches checkout.
Use existing bundled illustrations; image_gen is unavailable and CLI generation
was not requested. Artwork fidelity is consequently limited to existing assets
and lightweight native scenery. No new package or network image request.

| State | Treatment |
| --- | --- |
| First load | Shared skeleton; identity and destinations usable |
| Success | Real CEFR/mastery and matching source/date |
| Refresh / partial error | Retain snapshot, shared banner and explicit retry |
| Empty / missing fields | Existing unassessed action; never substitute zero |
| Placement required 5017 | Hide retained assessment; existing resolver action |
| Small / large text / long identity | Natural heights, wrapping, stacked metrics |
| Dark / EN / VI | Semantic theme roles and ARB copy |
| Navigation | Existing push/Back; safe scroll clearance above shell pill |
| Submission / keyboard | No new form or mutation on Profile |

Static CustomPainters repaint only for changed data/theme; bounded asset decode,
no timers, continuous animations, blur or extra API calls. Reuse current Cubits,
repository, formatting, shared card, skeleton, header and notification patterns.
No blocking product unknown is introduced. Keep account management in Settings.

## Verification

Follow-up approved by the user's bug report: the Roadmap shortcut switches to
the canonical Roadmap tab with `go`, rather than pushing Roadmap on the Profile
branch. Returning via Profile must show Profile, not a duplicate Roadmap.
Pin the Profile title/settings toolbar outside the scroll viewport; the scenic
identity and other content remain scrollable. Preserve SafeArea, natural title
height, Settings push/Back, refresh and bottom-navigation clearance.
Verify actual shell selectedIndex and repeated tab switching, and assert the
toolbar stays at the same position after scrolling at normal/large text sizes.

Formatter, analyzer, Profile/Settings/Progress/router tests; rendered VI, EN dark,
320px and 2x text plus loading/unassessed/error review. Widget evidence does not
establish physical-device frame timing or live billing/backend correctness.
