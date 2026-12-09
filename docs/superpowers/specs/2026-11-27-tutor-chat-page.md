# AI Tutor chat page

Home, Practice and contextual entry points open a full-screen Tutor route. Back
closes the history drawer first, then returns to Home. Selecting a
thread or starting a new one replaces the Tutor route without stacking chats.
Teacher conversations keep their own routes and permissions.

| State | Presentation |
| --- | --- |
| New conversation | Local draft, editable suggestions and disclaimer; no create or history request until first valid Send |
| First send | One in-flight create, then send with returned ID; keep draft on failure and reuse known ID on retry |
| Awaiting acknowledgement or streaming | Three dots, accessible status, partial text as received; no Copy |
| Completed answer | Formatted response with Copy when nonempty |
| Loading history, disconnected, limited or failed | Preserve existing history, recovery and server enforcement; no persistent quota label |

Use a Tutor-specific neutral page header with a history action and the
teacher-chat send icon. Both the header and drawer own the status-bar style
for their painted surfaces in light and dark themes. Use a mascot welcome band,
full-sentence draft suggestions with matching icons and no surrounding tiles. Keep the
disclaimer scalable. Use predominantly neutral surfaces, soft blue fills and
small primary accents. User bubbles have dark ink on light blue in light mode.
Reveal only real incoming text; skip animation for history, reduced motion
and terminal snapshots. Render GitHub-flavored Markdown with readable spacing.

The local draft (greeting, sentence suggestions and editable composer) paints
before config resolves. Sending remains gated by config; saved threads retain
their loading/error UI. One pastel gradient covers the chat, with primary icons.
In history, tap to open the thread directly; long-press to highlight a rounded
row and reveal its menu. Keep the NexLingo AI title and show history loading
until messages arrive. Outside taps dismiss the keyboard. Confirm deletion
with the shared destructive NexLingo dialog.
Pin the new-draft plus in the drawer header. Rows preserve server order;
delete is available in an overflow menu and still requires confirmation.
Keep the disclaimer above the keyboard and let it wrap with larger text.
