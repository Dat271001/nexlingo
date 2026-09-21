# Overview And Detail Surface Polish

## Approved Scope

The user's FAST PRODUCTION brief authorizes visual hierarchy and information
placement changes only. Work starts on feat/premium-card-ui-polish from clean,
updated main. Subscription stash remains untouched. No applicable installed
Superpowers/UI specialist skill; repository UX principles and tokens apply.

## Screen Contracts

| Surface | Goal, entry and primary action | Secondary actions and data |
| --- | --- | --- |
| Home | Tab -> continue current supported learning route | Compact backend stats, four shortcuts, recommendation, progress/history; same mascot owner |
| Learn | Tab -> choose Vocabulary, Review or Games | Topics and flashcards remain reachable; full lists stay on existing destinations |
| Practice | Tab -> choose IPA or Speaking | Existing destination routes; no new session or recording |
| Progress | Tab -> inspect backend snapshot | Compact vocabulary counters and existing progress, mastery, history links |
| Profile | Tab -> inspect identity | Grouped password, settings and logout; no entitlement or editing added |
| Vocabulary detail/topic | Catalog -> inspect word/topic summary | Existing audio, filters, practice, examples and lazy list preserved |
| IPA detail | Library -> inspect sound summary | Existing bookmark, media, practice and history unchanged |

## State And Render Decisions

Initial loading/error/retry, absent metrics, real zero, retained SWR data on
refresh/failure, account disposal and auth guards stay supported. Learn reads
only the summary needed for its overview; data lists load at their existing
destinations. No repository/cache policy or business state change.

Reuse existing AppRadius (16/20/24), spacing, typography and Material icons.
Small shared family: solid feature card, unframed summary band and compact
navigation row. No generic framework or card-inside-card structure. Home hero
keeps stable mascot geometry and controller ownership; remove its redundant
image/tint layers. Unframed secondary sections, solid fills, thin borders,
InkWell feedback; no blur, shadow, animation or blanket repaint boundaries.
Actual images retain bounded decoding/clipping only where necessary.

Text wraps without fixed content heights, icon boxes stay stable, actions have
48dp targets, optional metrics are omitted rather than invented. EN/VI and
light/dark use existing semantics and tokens. Active study/recording remains
full-screen with existing exit guards. No route or state-owner replacement.

## Verification

Formatter, analyzer, focused overview/navigation/detail/mascot tests, a few
representative rendered samples, diff check. No full suite, screenshot matrix,
APK build or device profiling. User owns final device/raster acceptance; no FPS
or measured performance improvement is inferred from simpler paint structure.
