# Shared Network Images

## Approved Scope And Audit

The user's supplied network-image brief approves a shared cached image layer,
lightweight loading/failure placeholders, avatar composition, bounded decoding,
and migration without backend or navigation changes. No applicable installed
Superpowers/UI specialist; use repository architecture and design rules.

Before implementation:
- No cached_network_image/flutter_cache_manager dependency or shared remote image.
- Home has Image.network for the authenticated avatar, with local error fallback.
- VocabularyImage has Image.network and its own placeholder/error/resize logic.
  It supplies word lists/details, topic cards, flashcards and mini-game questions.
- SpeakingAvatar uses CircleAvatar.foregroundImage + NetworkImage and a swallowed
  error callback; reused by scenario lists, student/AI messages and pending turns.
- Rule-detail MarkdownBody implicitly supports network images via its package's
  default builder. This must be migrated too, retaining non-network handling.
- Profile currently shows a person icon only; no remote profile rendering or
  editable/uploadable avatar exists. Leave that design and behavior unchanged.
- Roadmap, progress, learning, onboarding, auth and premium use icons/local assets;
  no implemented course/assignment remote-image UI was found.
- Manual Dio byte reads are Speaking audio and IPA TTS, not display images.
- Existing SWR caches hold domain URLs/metadata, not image bytes. Leave them alone.

## Contract And State Matrix

Same entry/exit routes, taps, learning state, image slots and asset fallbacks.
AppNetworkImage in shared/widgets is the only network renderer; AppAvatar composes
it. VocabularyImage/SpeakingAvatar remain feature presentation adapters, with no
network/cache/error logic. Use cached_network_image's shared default disk/memory
cache; no custom manager, headers, cache keys, manual downloads or global clears.

| State | Decision |
| --- | --- |
| Null/blank/invalid URL | Stable neutral fallback, no request |
| Slow first image | Same-sized static neutral placeholder; no shimmer/spinner |
| Success/cache hit | Existing BoxFit/alignment, short token fade, reduced motion respected |
| Network/decode failure | Same-sized fallback; no repeated logs or global error banner |
| Avatar unavailable | Existing initials/person/logo and circular shape |
| URL changes | New URL identity, never retain another user's previous image |
| Small/list slot | DPR-aware decode width, preserve source aspect ratio |
| Large/detail slot | Follow actual layout size; no thumbnail-size cap |
| Offline | Only library cache reuse; no new offline-learning guarantee |

Validate HTTP(S) URLs centrally without modifying query/signature values. Fixed
dimensions or tight parent constraints reserve layout; loose-height generic images
use a stable 16:9 slot. Existing vocabulary aspect ratios and avatar sizes remain.
Markdown remote images use contain, with an allocated slot; local resource/data/
file images retain the package's existing default handling.

No verified same-URL replacement/upload flow exists. New/versioned URLs naturally
change cache identity. Future successful same-URL uploads must evict that URL only
(including any resized memory keys), never flush every image. Cache-Control/ETag
and versioned URLs remain backend/CDN responsibilities; no live header or stale
backend defect is assumed. Image caching does not alter session/SWR invalidation.

## Plan

1. Add only cached_network_image (compatible 3.x line, without unrelated upgrades).
2. Implement one image renderer and avatar adapter, migrate audited call sites.
3. Add deterministic tests for validation, loading/error/success, dimensions,
   decode target, URL replacement, reuse and avatar fallbacks, plus migration guards.
4. Run formatter, full flutter analyze, focused affected tests and diff check.
5. Inspect widget-rendered representative states; document verification/limits.

No device/emulator, release build, commit, push or merge.

Package references: [cached_network_image 3.4.1](https://pub.dev/packages/cached_network_image/versions/3.4.1),
[default cache behavior](https://pub.dev/packages/flutter_cache_manager).

## Verification

- Resolved cached_network_image 3.4.1; flutter_cache_manager stays transitive,
  with no custom manager or unrelated package upgrades. Generated macOS sqflite
  registration follows dependency resolution.
- Formatted the 13 Dart files touched by this task.
- 52 focused tests passed: shared image/boundary (18), Vocabulary catalog (22),
  rule detail (10), Speaking avatar (1), Home avatar URL replacement (1).
  Tests use a deterministic fake cache and local image bytes, not Internet.
- Updated the rule-detail error test to assert the existing notification API
  rather than a removed inline error title; no production error-flow changes.
- Inspected widget-rendered light/dark image states plus small/large-text and dark
  Vocabulary captures in .dart_tool/network-image-ui. Adjusted the dark neutral
  placeholder token for visible contrast; dimensions remain unchanged.
- Production search and the boundary test find no direct remote-image exceptions.
  Profile still uses its existing icon; assets, local images and audio are intact.
- Full `fvm flutter analyze`: no issues found. `git diff --check`: passed.

Limits: real-device disk persistence and live CDN cache headers were not tested.
Memory reuse, URL replacement, decode sizing, fallback and layout are covered;
disk/network behavior delegates to the standard package. No verified backend
cache defect or existing same-URL image replacement flow was found.
