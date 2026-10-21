# Home: Today, Rhythm, Continue

Approved by the user: replace the vocabulary-heavy Home with Today Plan as
primary action, two small rhythm metrics, and one contextual continuation.
Keep seasonal artwork, personalization, identity, notifications, PRO and navigation.

## Data And Journey

- Entry remains Home; Today Plan and its CTA are unchanged.
- Rhythm reads the existing learner progress summary: streak.current and
  today.totalMinutes. Do not relabel vocabulary XP/streak as app-wide metrics.
  Keep totalMinutes (measured + estimated per backend), not a stopwatch claim.
- Reuse LearningProgressCubit and account-scoped Progress repository cache.
  Read summary only, never profile/history/milestones; replace the previous
  vocabulary stats request. Vocabulary summary still supplies dueTodayCount.
- Continue the first server-ordered IN_PROGRESS, non-completed activity with a
  supported existing Today Plan destination. No guessed most-recent topic.
- Otherwise show due vocabulary review only when dueTodayCount > 0. Wait for
  initial plan read before choosing review; hide when neither is available.
- Open the existing destination, not a new session API; prevent duplicate taps.
- Restore four horizontal quick-action cards below contextual continuation:
  vocabulary review/catalog, pronunciation, speaking and word games. Remove the
  standalone Practice link. Keep shortcuts available during loading/empty/error.
- Refresh on return/resume and pull. Personalization return preserves state
  and scroll without data reads. Plan is shared and single-flight.

## States

Cold rhythm/focus use compact skeletons. Retained refresh does not hide content.
Missing metric is a dash, never an invented zero. Zero is displayed as zero.
Independent read errors retain available content and use existing banner/retry.
Empty focus removes the whole section; unsupported/completed/removed activities
cannot become resume targets. Account-bound Home disposal ignores late reads.
Allow wrapping, 48dp touch targets, light/dark semantic colors and reduced motion.
The revised plan uses 56dp book artwork and an 8dp gap above its controls;
streak uses a soft success tint alongside the blue minutes card.

## Plan And Verification

1. Extend summary parsing with optional today.totalMinutes.
2. Inject the existing progress repository into Home, preserving cache behavior.
3. Replace metrics and duplicate vocabulary overview with contextual content.
4. Update affected Home, parser and router tests plus localization.
5. Generate localization, format and check diffs. Per standing user request,
   do not run build, analyzer or tests; no CI-pass or rendered-UI claim.
