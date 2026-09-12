# Contextual Vocabulary Design

## Authority And Scope

Implement the user's Module 3 brief dated 2026-09-11. The user authorizes
planning followed immediately by implementation, verification, commits and PR.
The supplied brief is the approved product direction; no additional design
approval cycle is required. Existing Module 1 auth/setup and Module 2 IPA
product behavior and contracts remain unchanged. AI Camera is explicitly excluded.

## Verified Backend

OpenAPI inspected on 2026-09-11:
https://english-app-backend-fvhdetejdng4aceg.japaneast-01.azurewebsites.net/v3/api-docs

| Method / path | Purpose / response data |
| --- | --- |
| GET /api/v1/topic | Paged TopicResponse, nameSearch/isActive and page/size/sort |
| GET /api/v1/topic/{id} | TopicResponse |
| GET /api/v1/vocabulary | Paged VocabularyResponse, topicId/cefrLevel/wordSearch and page/size/sort |
| GET /api/v1/vocabulary/{id} | VocabularyResponse |
| GET /api/v1/gamification/vocabulary-summary | total/newCount/learningCount/reviewingCount/masteredCount/dueTodayCount |
| GET /api/v1/gamification/vocabulary-progress | Paged progress, status/dueOnly/page/size/sortBy/direction |
| GET /api/v1/gamification/vocabulary-reviews/due | dueCount/items/page/size/totalElements/totalPages, optional topicId/cefrLevel |
| POST /api/v1/gamification/vocabulary-reviews/submit | vocabularyId/rating/attemptId, optional durationSeconds |
| POST /api/v1/vocabularies/minigames/submit | vocabularyId/gameType/isCorrect/durationSeconds/attemptId |
| GET /api/v1/gamification/stat | totalXp/currentStreak/longestStreak and backend study statistics |
| GET /api/v1/gamification/minigame-results | Paged historical results |

Regular pages use currentPage/pageSize/totalPages/totalElements/content.
All operations use the existing success/message/data envelope. No student
flow uses admin, topic mutation, vocabulary mutation or AI generation APIs.

Vocabulary has id, topic(id/nameEn/nameVi), word, ipaTranscription, cefrLevel,
definitionVi, imageUrl, audioUsUrl, audioUkUrl, nuanceNote, typed
exampleSentences(sentence/translationVi), collocations(phrase/meaningVi),
dialogue(speaker/text/translationVi), userProgress(status/lastReviewedAt/
nextReviewAt). No JSON-in-string parsing. Optional presentation data remains
optional. Identity and valid page metadata are required for actionable data;
malformed responses produce existing AppFailure instead of fabricated data.

## Architecture And Ownership

One new feature at lib/features/vocabulary follows the existing feature-first
data/domain/presentation pattern. Retrofit and serializable DTOs stay in data;
repositories return Result of plain Dart domain entities. Screen Cubits use
the repository boundary following the current IPA feature. Session-loading
and question generation are domain use cases, not widget business logic.
Use the existing authenticated Dio, token refresh, logger and AppFailure.
Do not introduce a second session/network stack or new persistence.

For a vocabulary submission rejected with 401, the data source may invoke the
existing single-flight refresh coordinator for the same session/token. It still
returns the original failure and never replays the POST. The learner's explicit
Retry sends the frozen attempt using current credentials. Refresh failure uses
the existing session-expiration path; stale-account failures cannot refresh a
new account. No global interceptor retry policy is changed.

Repositories do not retain account data. Route-owned Cubits retain loaded
pages. A vocabulary invalidation revision marks successful writes and causes
visible owners to refresh on return, not every endpoint after every answer.
Account changes reset feature owners and revision; stale completions cannot
display data from a previous account. Audio reuses the existing shared player,
with one route-owned controller, stop-before-play, serialized source changes,
route/background cleanup and generation guards. No player per row/card.
Stopping or replacing a loading source must release vocabulary source ownership
without waiting for playback readiness. The shared playback implementation must
also suppress a late play/error after stop, source replacement, or disposal;
URL/file playback signatures and Placement/IPA behavior remain unchanged.

## UX And Navigation

Use the existing Learning shell slot as Vocabulary Home. Preserve all five
shell indexes, existing tab labels, navigation semantics and tablet rail.
Nested routes under /learning/vocabulary hold topics, filtered word list,
word detail by id, progress, flashcards, due review, games and game history.
Back preserves list search/filter/page/scroll state when mounted. Session
result is in-session state and Done returns to the caller. No question routes.

| Surface | Primary action | States / exit |
| --- | --- | --- |
| Vocabulary Home | Due review when dueTodayCount > 0; otherwise learn words | Independent summary/topics/stats/progress loading, partial failure/retry, zero-state; shell exits |
| Topics / vocabulary list | Open topic / word | Debounced server search (350ms), A1-C2 filter, 20-item paging, footer retry, stale-query guard; Back |
| Detail | Practice word / flashcards | Fixed-ratio image fallback, optional typed context, US/UK audio, missing-media state; Back |
| Flashcards | Reveal then next | Live vocabulary only, bounded session, image/audio/context, 250ms reveal with reduced motion; Back |
| SRS | Reveal then AGAIN/HARD/FAIR/GOOD/EASY | Server due queue, one rating attempt, failed submit preserved and retryable, next only after acknowledgement, completion; exit confirmation after progress |
| Games | Answer, see feedback, continue | Four types, valid-data guards, immediate local learning feedback, server write/retry, result; exit confirmation after progress |
| Progress / history | Open word / inspect results | Server status/due filtering and paging, empty/retry; Back |

Home is a compact learning dashboard with a dominant review/continue action,
small real metrics, topics and four compact game entries. No course progress,
life system, fake badges or unsupported metrics. Backend XP/streak and levelUp
may be displayed; never infer level thresholds. Continue learning opens live
learning/reviewing progress or the vocabulary catalog when no progress exists.

## Learning And Games

Flashcards are a content exploration session, not an implicit progress write.
Only an explicit SRS rating or mini-game answer writes learning results.
SRS due dates/status/SM-2 are entirely backend-owned. A bounded due batch is
loaded before review so page offsets do not skip entries when submissions
remove words from the due queue. Completing a batch offers refreshed due
review if more remain, without claiming all daily review is complete.

Mini-games build questions from a bounded live vocabulary pool (prefer topic
and CEFR, broaden only to real available data). Quick sessions default to 5
questions. LISTEN_CHOOSE requires playable audio and unique word distractors;
WORD_SCRAMBLE uses accessible tap tiles and preserves punctuation/spacing;
FILL_CONTEXT blanks case-insensitive whole-word matches in real examples;
MATCHING_FLASH shows 3-4 unique pairs. Wrong matching attempts report a failed
evaluation for the selected target, then permit another pair attempt only
after acknowledgement; each evaluation has its own stable UUID.

Question/evaluation owns a UUID v4 before submission, outside build/data source.
Answer locks synchronously; feedback is immediate; submit sends the frozen
answer/duration/attemptId. Retry reuses all payload values. No blind POST retry,
no duplicate posts on rebuild/back/rapid input. Only confirmed server results
contribute XP. Duration uses a session-owned stopwatch excluding background
time. Async results after closing are ignored. No offline-sync queue.

## UI, Localization And Accessibility

Reuse ThemeData, AppColorScheme, AppSpacing/AppRadius, Material controls,
ResponsiveBuilder/ContentConstraints, AppLoadingIndicator/AppEmptyState/
AppErrorState, AppNotification and current image/audio infrastructure. Feature
widgets remain feature-local. Use backend image URLs with fixed geometry and
fallbacks. All authored product copy is English/Vietnamese ARB. Server content
is rendered as returned; never translate or generate missing learning data.

Lists are lazy, preserve content during refresh, distinguish empty/error, and
offer explicit load-more footer. Ratings wrap at narrow widths; important text
wraps. SafeArea, scrollable long content, keyboard search, 48px touch targets,
visible focus, speaker accessible names, non-color answer feedback and reduced
motion are required. Games use lightweight selection/feedback/transitions,
not expensive continuous animation. Inspect 320/360/390/430 widths, 1.6 text,
tablet 1024, dark theme, loading/error/empty/long text/media failure.

## Verification And Constraints

TDD covers parsing/envelopes/pages/nullable fields, all game generators,
stable UUID retry, duplicate suppression, stale searches, queue ownership,
answer timing, lifecycle, route taps and responsive rendering. Use actual
rendered controls for navigation tests. Capture all Flutter layout errors.
Run formatter, generation freshness, analyzer, focused suites and full suite.
Build Android where practical and inspect a rendered device/desktop target
if available. Report unavailable live credentials/device separately; never
claim live backend learning writes or measured 60fps without such evidence.
Update concise product source-of-truth docs after verified implementation.

No live account credentials were provided for this module. OpenAPI verification
proves declared contracts, not successful authenticated E2E or content quality.
Protected external audio requirements remain dependent on actual media URLs;
never forward backend bearer tokens to third-party media hosts.
