# Centered Mini-game Reactions

## Approved Follow-up

The user's October 12 request supersedes the October 11 corner/no-backdrop
presentation. Keep the existing game journey, scoring, answer queue, audio
ownership, routes and 300ms advance. No backend or learning changes.

## Screen Contract

- All four games greet immediately, even while question data loads. One centered
  mascot with expression and visible localized text overlays the whole page.
- Blur and mute the underlying page; block answer/footer taps until dismissed.
- Greeting lasts 1600ms. Every three consecutive correct answers, every two
  consecutive wrong answers, and completion show a contextual 1800ms reaction.
- Tap anywhere or Close to dismiss early. Loading completion must not repeat
  the greeting. Replay greets again. Failure/empty data dismisses the overlay.
- Keep the mascot/controller mounted but stop its ticker when hidden. Cancel
  timers on replacement, disposal, inactive route or background. Reduced motion
  uses static feedback. Short/large-text screens can scroll the overlay content.
- Listen & Choose places its icon-only audio control after the options. Keep its
  tooltip, accessible name, busy state, playback toggle and lifecycle behavior.

## Plan And Verification

Update shared reaction/frame, audio placement and localization; adapt interaction
tests for the intentional dismissible modal barrier. Cover initial loading,
all game greetings, milestone/reset behavior, duplicate taps, lifecycle cleanup,
replay, semantics, narrow/large text and landscape. Render real-font captures,
inspect them, format, run scoped analyzer and only affected tests. No full suite,
build, commit, push or CI configuration changes for this follow-up.
