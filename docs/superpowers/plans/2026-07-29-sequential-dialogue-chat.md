# Sequential dialogue chat implementation plan

1. Add session state machine for chronological dialogue visibility.
2. Add partner speech abstraction with text-only fallback.
3. Replace the dialogue detail script list with a chat session timeline.
4. Reuse `PronunciationPracticeBloc` for the active learner practice panel.
5. Add Bloc and widget regression tests proving future turns are absent.
6. Run codegen, format, analyze, tests, debug APK, and Android visual review.
