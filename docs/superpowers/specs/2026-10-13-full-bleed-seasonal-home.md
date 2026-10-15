# Full-Bleed Seasonal Home

## Approved Structural Change

The new user prompt supersedes the seasonal Today Plan card composition and
pinned greeting. Home becomes one scrolling column: edge-to-edge scenic header
with greeting/PRO/bell and lower-right palette, separate compact Today Plan,
vocabulary statistics, vocabulary progress and existing suggestions.

## Screen and State Contracts

- Home: artwork starts at viewport y=0 and both side edges, behind the status
  area. Foreground controls use real top/side safe insets. Bottom corners only
  are rounded. No pinned scenic region, global Android changes or scroll listener.
- Status style: a local annotated region over the bright, locally scrimmed header
  uses dark system icons. The page's themed region applies when it scrolls away;
  navigation bars and other routes retain their existing owners/styles.
- Today Plan: unchanged Cubit/repository and route behavior, one primary CTA,
  actual minutes and backend progress in a compact non-image section. Field
  skeletons on first load; retained data during refresh; existing banner/retry.
- Statistics and secondary content: unchanged vocabulary scope/actions, no
  invented values. Width constraints apply to content, not scenic artwork.
- Personalization: shared header presentation and crop, without Today Plan.
  Preview-only controls cannot navigate. Four finite pages/thumbnails; only
  Apply writes, Back discards; pending/error/applied states remain unchanged.
- Preferences remain account-scoped and device-local. Returning keeps Home
  scroll/plan/stat state; scene changes never initiate learning requests.
- Long names use existing accessible ellipsis; header actions wrap at large
  text. Preview scrolls on short screens. Real plan text is never clipped.

## Rendering and Scope

Move the existing decode-before-crossfade scene widget into Home's seasonal
presentation ownership. Reuse all four local assets with bounded DPR-aware cover
decoding. Shared header composition supplies one local contrast scrim. No new
packages, particles, blur, parallax, per-pixel BLoC updates or backend work.
Reduced motion, route/app inactivity and disposal remain guarded.

No applicable Superpowers/UI specialist skill is installed. Repository design
and product rules govern the implementation. Explicit user direction approves
the design and there are no new business unknowns requiring clarification.

## Verification

Update stale pinned-header/card tests to assert full-bleed geometry, safe controls,
natural scroll-off, fixed bottom navigation, separate backend-driven plan, shared
preview, cancelled/applied theme preservation and root-route system UI isolation.
Exercise all seasons, long names, narrow/large text, cutouts, DPR, reduced motion
and delayed decoding. Inspect rendered captures, format/analyze, run focused
tests while iterating and a final full suite. No device/build or Git publishing.
