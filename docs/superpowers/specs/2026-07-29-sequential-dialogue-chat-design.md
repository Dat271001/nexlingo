# Sequential dialogue chat design

## Goal

Refactor dialogue pronunciation practice from a full script list into a guided chronological chat session.

## Key decisions

- Keep the existing Backend and AI contracts unchanged.
- Keep Backend as the authoritative source for learner target text.
- Use a dedicated Flutter session Bloc for conversation visibility and progression.
- Reuse the existing pronunciation practice Bloc for permission, recording, playback, upload, retry and assessment submission.
- Render only reached turns in the active session timeline.
- Keep any full script view behind an explicit preview action, not in the active widget tree.

## Session flow

1. Load dialogue detail.
2. Reveal the first reached turn only.
3. Partner turns appear before learner prompts.
4. Partner speech uses an abstraction and falls back safely to text-only when no speech implementation is available.
5. Learner prompts are visually distinct from completed learner messages.
6. Successful assessed submissions replace the prompt with a completed learner bubble and quick feedback.
7. Unassessed submissions keep the learner on the same turn.
8. Continue reveals the next partner turn, then the next learner suggestion.
9. Completion summary appears only after the final learner turn.

## Non-goals

- No Backend schema or API redesign.
- No AI contract change.
- No model, lexicon, MFA or threshold changes.
- No new recording repository or duplicate result detail screen.
