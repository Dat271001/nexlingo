# Global Design System Polish

## Approved Scope

The user's September 24 brief authorizes a global presentation-only migration.
New branch `feat/global-design-system-polish` starts from fetched, clean main
`7d14ba1f7673b6924521a03f936bb83785b1891e`. VNPAY branch/stash is not touched.
No applicable installed Superpowers/UI specialist skill; repository UX/design
rules and this explicit brief govern the implementation.

## Focused Audit

- Existing AppColors/AppColorScheme/AppTypography/AppTheme are sufficient; no
  second theme framework. Dark extension is still teal and seeded Material
  containers leak purple. Explicit Material roles will align with the extension.
- Shared feature cards, summary bands, navigation rows, section headers, dialogs,
  loading/empty/error and notifications already exist. Refine/reuse them.
- Auth has static white surfaces, decorative circles/gradient and a fixed-height
  primary button. Setup repeats three shadowed whole-section card frames.
- Home has a full-page bitmap/translucent overlay and per-feature primitive
  accents. Learn/detail/flashcards use manual light/dark color switches.
- Vocabulary catalog/progress duplicate chip styling. Theme chips once, retaining
  their actual horizontal scrolling/filter state and accessible touch targets.
- Speaking has two custom sheets; keep their state owners and widget lifetimes,
  provide common route chrome only. Dialogs already share NexLingoDialog.
- Premium on main is the pre-existing static selection/callback UI, not paused
  VNPAY. Its fixed-height cards, tiny copy, shader and many glows need migration;
  preserve options, displayed offers and callback selection without new commerce.

## Screen Contracts

| Journey/surface | Goal and existing action | Preserved states/exits | Presentation change |
| --- | --- | --- | --- |
| Auth -> setup -> shell | Existing authentication/setup actions | Validation, keyboard, pending/error, logout and guards | Neutral forms, shared button, compact hierarchy |
| Placement/goal/settings | Complete existing backend-directed task | Question, recording, result, retry, exit confirmation | Unframed task content, semantic inputs/notices |
| Home/Learn/Practice/Progress/Profile | Inspect data then open a supported destination | SWR retained content, refresh/errors, root-only tabs, caller Back | Shared headings/surfaces, restrained accents |
| Vocabulary -> detail -> flashcard/review/game | Read, listen and existing study actions | Filters, paging, flip state, SRS/submit/exit | Neutral media, shared chips, current card structure |
| IPA -> detail -> recording/result | Existing audio/recording/assessment | Permissions, loading, score labels, playback/exit | Theme-aware controls, no glow |
| Speaking -> sheets/session/report | Existing selection/text/hints/record/end | SSE, draft, retries, journal, playback untouched | Shared sheet chrome, neutral themed surfaces |
| Premium | Select same existing offer/callback | Selected plan, support, close, upgrade callbacks | Natural-height neutral cards, localized copy, no shader/glow |

No new business capability, backend assumption, cache policy, route or domain/state
change. Existing missing/disabled capabilities remain missing/disabled. All routes
and primary actions stay the same. Learning text remains readable; text scaling
is respected, content grows/scrolls, fixed boxes are for icons/media only.

## Foundation And Component Decisions

Blue primary, neutral surfaces, supportive teal and restrained amber. AppColors
holds palette values; Material ColorScheme and AppColorScheme expose theme roles.
Explicit light/dark surface/container/text/outline/error mapping replaces seed
defaults. Text roles: screen24-28, appbar20, section18, card16, body16/14, caption12.
Learning targets may use display roles. Keep current font without new downloads.
Existing spacing4/8/12/16/20/24/32 and radii8/12/16/20/24 remain; add only shared
icon/action and motion values, no one-off token inventory.

Use ThemeData for native buttons/inputs/chips/lists/dialog/sheet/banner defaults.
Keep existing NexLingoDialog typed results, wrapping and safe dismiss rules.
One loading-aware primary button replaces Auth's fixed-height implementation;
one inline notice reuses notification semantics/colors; one sheet helper supplies
bounded width/chrome while complex content keeps its own scrolling/keyboard logic.
No blanket scaffold wrappers, card-per-section, new animation loops or dependencies.

## Verification

Formatter, analyzer, scoped existing shared/root/learning/auth UI tests and a
small shared-components regression. Inspect representative rendered light/dark,
EN/VI,320/large-text and tablet samples with existing capture tools. No exhaustive
new visual matrix, full suite, APK, profiling or physical device. User owns final
manual acceptance; no measured performance/FPS claims. Existing assets and mascot
lifecycle remain intact. No commit/push/merge.
