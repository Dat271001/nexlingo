# Settings Cards

Approved by the user's request to polish Settings with cards. Presentation only.

Use the existing NexLingoCard for each preference: theme and language keep their
segmented controls, with compact blue tonal icons and 14px headings. Password
change uses a separate card with the existing compact navigation row. Logout is
red outlined, matching Profile; its existing confirmation remains unchanged.

Constrain content to formMaxWidth, use 16px page/card padding and 12px gaps.
Keep the shared primary AppBar, scrolling and SafeArea. Narrow/large-text layouts
stack segments vertically; controls retain 48px minimum targets and use theme
roles for dark mode. No new preferences, strings, routes or storage behavior.

Keep ThemeCubit/LocaleCubit updates, password-change feedback and logout logic.
Formatter and scoped diff check only; no test/analyzer/build/rendered run in this
quick pass. Existing settings tests were inspected for keys and callbacks.
