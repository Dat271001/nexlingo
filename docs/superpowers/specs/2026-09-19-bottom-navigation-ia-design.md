# Bottom Navigation Information Architecture

## Approved Scope

The user's September 19 implementation brief authorizes exactly Home, Learn,
Practice, Progress and Profile on the current branch. Preserve Home/Rive WIP,
Subscription stash, auth/setup guards, repositories and business outcomes.
No applicable installed specialist/Superpowers skill; use repository UX rules.

## Existing Evidence

StatefulShellRoute.indexedStack currently owns Home/Learning/Practice/Profile/
Settings. Vocabulary, IPA and Speaking details are outside the shell. Existing
root observer handles Vocabulary audio/return. Shell selection derives from
branch index, not path prefixes; repeated active-tab taps currently reset branch.
The separate shared bottom bar exists but is unused; consolidate onto it rather
than maintain two nav implementations. Current Profile is email-only.

## Screen Contracts

| Surface | Goal and entry | Data/action/exit |
| --- | --- | --- |
| Home | Summary and next action; tab0 | Preserve real metrics/mascot/shortcuts |
| Learn | Knowledge catalog; tab1 | Existing VocabularyHomePage and flows |
| Practice | Choose skill; tab2 | IPA and Speaking entries, no new network logic |
| Progress | Inspect progress; tab3 | Existing vocabulary stats/summary, links to real vocabulary progress, game history and IPA mastery |
| Profile | Account/app controls; tab4 | Session identity, existing Settings/password/logout; no entitlement |
| Settings | Preferences; Profile entry or old link | Existing theme/language/password/logout; Back to Profile |

Progress preserves nullable fields and real zero, never derives level, daily
completion, achievements or charts. No additional backend contract needed.
Settings and Speaking keep legacy path aliases. Progress detail paths reuse
existing pages. Learn/Practice details move under their existing stateful branch
without new router technology or a manual back stack. Same-tab tap is a no-op;
other-tab taps preserve existing branch state. Direct nested URLs build ancestors.
Cross-area shortcuts use go_router's declarative destination (`go`), not an
imperative push onto the originating branch. A regression test reproduced the
latter keeping Home selected; Back now follows the destination's real ancestors.
Home stays mounted in the stateful shell and is reached again using its tab.

## State And Safety

Progress: section loading, partial failure with local retry, absent metrics,
retained data while refreshing, guarded duplicate reads, account-keyed disposal.
No persistence or client awards. Practice is a local choice page, not fake data.
Profile reads only existing session identity. EN/VI, 320..tablet, scale1.6,
bottom insets, keyboard, labels and selected semantics are required.

Important safety decision: immersive recording/review/game routes already use
PopScope confirmations. Do not let a new tab strip bypass those guards. Preserve
focused full-screen presentation for these flows, with logical branch ownership;
Speaking selection can show navigation, active conversation focuses the session.
User explicitly confirmed: keep learning/recording full-screen. It does not
authorize changes to recorder, transport or learning outcomes.

## Verification

Test five destinations, legacy/direct routes, nested context, Back, repeat taps,
retained branch trees and zero mutation from navigation. Verify responsive EN/VI
shell and new pages, existing Home/Rive lifecycle, feature regressions and auth.
Run formatter, analyzer, full/focused tests. Physical profile navigation uses
read-only screens only; no new Speaking session or recording. Document any login
or device blocker honestly rather than bypass authentication.
