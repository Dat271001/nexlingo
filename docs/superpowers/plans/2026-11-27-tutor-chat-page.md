# Tutor page change

1. Move Tutor routes above the tab shell and remove the floating presentation.
2. Update chat actions, prompt layout, streaming feedback and localized footer.
3. Exercise Back, history, new chat, streaming and keyboard layouts in widget
   tests; run analyzer and inspect rendered screens.
4. Separate local drafts from saved threads; move creation into the guarded
   first-send path. Update the history header, row actions and regression tests.
5. Give Tutor its own header and adaptive status-bar contrast; simplify starters
   and deletion styling, then check the rendered chat/drawer and widget tests.
6. Restore sentence starters in the reference layout, adopt primary-based
   surfaces and style Markdown. Test bounded incremental reveal, final snapshots,
   reduced motion and small-screen layouts.
7. Paint drafts immediately; test delayed config and guarded submission.
   Simplify the welcome area, unify icons, and verify contextual history actions.
8. Keep a fixed title, separate tap navigation from long-press management,
   and verify slow history, Home exit, unframed prompts and keyboard dismissal.
