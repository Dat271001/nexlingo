# Artistic Blue AppBars

Approved scope: user-supplied AppBar-only brief and explicit inclusion of Class
details override its previous white-header request. Do not redesign the body.

## Inventory Before Implementation

All existing Material detail bars use `nexLingoAppBar`. There are no production
SliverAppBar or CupertinoNavigationBar constructors. `vocabularyGamesAppBar`
delegates to the same helper and retains its measured toolbar height.

Included callers:
- Classroom list and, by explicit exception, Classroom detail.
- Notifications, Learning, Settings, personal information, change password.
- Account setup waiting/recovery, router loading/not-found/pronunciation pages.
- Progress detail variants (not the editorial root).
- Vocabulary topics/list/detail/progress, assignment entry/submission, round
  catalog/history/words/assignments/session, mini-games and games progress.
- Pronunciation home/rules/rule detail/minimal pairs; IPA library/detail/practice/
  history/bookmarks/mastery/assignment entry.
- Reading/listening/grammar exercise catalog, exercise and result.
- Speaking conversation, scenario detail/custom detail/editor, history/report.

Excluded: neutral Profile tab AppBar, neutral Home personalization, scenic Home,
auth/setup scenic headers, editorial Practice/Roadmap/Progress/Learn roots,
purchase/fullscreen custom headers. No global AppBarTheme changes.

## Contract And States

Add `NexLingoArtisticAppBarBackground` via flexibleSpace only when the shared
helper inherits the branded primary background; local white/transparent themes
remain untouched. Remove only the classroom detail's neutral AppBar wrapper.
Preserve title/back/action geometry, measured heights, SafeArea/status insets,
all routes, scroll behavior and loading/empty/error/content states. The journey
into each detail screen and Back/action exit remains unchanged.

Static blue gradient and three simple horizontal wave paths, with a faint small
open book on the lower right. Keep the toolbar's central text field dark enough
for white titles; brighter accents stay at the bottom. Clip the canvas to its
own bounds. No image decoding, blur, animation, added dependencies or body art.
Use white foreground and light status icons only for artistic bars; preserve
navigation-bar policy. No API, domain, auth, model or progress changes.

No installed applicable Superpowers or specialist skill; follow repository
product/design rules. This is a visual refinement with no material unknowns.

## Verification

Test shared blue/neutral/transparent bars, titles/back/actions, status contrast,
geometry under cutouts and large text, SliverAppBar compatibility and painter
repaint behavior. Render small/large phones, dark mode and all classroom tabs.
Run formatter, targeted analyzer and relevant existing regressions. Device
scroll performance and platform screenshots remain separate manual checks.

## Delivered Files

- `lib/shared/widgets/nexlingo_artistic_app_bar_background.dart`: new painter.
- `lib/shared/widgets/nexlingo_app_bar.dart`: primary-only flexibleSpace and contrast.
- `lib/features/classroom/presentation/pages/classroom_pages.dart`: remove neutral
  detail AppBar override only; leave body and state unchanged.
- `lib/features/notifications/presentation/notification_page.dart`: white
  AppBar action loading indicator, including dark mode.
- `test/shared/widgets/nexlingo_app_bar_test.dart` and
  `test/shared/widgets/nexlingo_artistic_app_bar_background_test.dart`:
  scope, geometry, contrast, callbacks, pixels and SliverAppBar regression tests.
- `test/features/classroom/classroom_pages_test.dart`: new detail-header expectations.
- Component registry and this spec/plan document scope and verification.

Verified: 26/26 initial shared/classroom tests and 335/335 broader regression
tests passed (overlapping shared tests). Targeted analyzer and diff check clean.
Reviewed rendered headers/cutouts/light/dark and all classroom tabs. Artwork
does not cross into the body. No device profiling, build, commit or deployment.

## Book Clarity Follow-up

User requests a more visible, sharper book. Increase its page height within the
existing header bounds, use defined blue cover edges, pale shaded pages and
crisp page/spine strokes. Slightly strengthen the wave highlight. Keep the
book below/right of the title and clear of the trailing action; no changes to
AppBar height, body, navigation or rendering architecture.
