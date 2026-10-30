# Silent Foreground Notifications

Explicit user request: remove the generic new-notification banner, including
during roadmap generation. Foreground delivery silently refreshes unread count
and the inbox when visible. Do not interrupt another banner or navigate. Inbox
content, badge, OS notification taps, target routing and account isolation stay
unchanged. No API or system-notification configuration changes.

Plan: remove the foreground banner and unused copy; verify visible/hidden inbox
refresh, existing feedback preservation, notification taps and registration copy.
Existing notification scope and auth screen contracts cover loading/errors and
navigation. No new visual component or specialist skill is needed.

Verified: 37 notification scope/FCM/Cubit tests, one registration router test and
nine RegisterPage tests pass. Checks cover badge refresh, visible inbox refresh,
no foreground banner/navigation, preserving existing feedback, direct Login and
no verification copy. No live push, live registration, release build or remote CI.
