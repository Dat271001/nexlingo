# Grouped Settings

User-approved refinement: Settings is a grouped navigation index, not a screen
of inline controls. Account, System settings, Support, Account management have
visible headings, flat rows and consistent plain primary-color leading icons.

Account preserves information/plan/password destinations. System rows show live
theme/language selection and push dedicated preference pages under Settings.
Support preserves verified public links and deduplicated browser launches.
Logout/deletion remain explicit confirmations, not new management workflows.

New protected routes: /profile/settings/appearance and /profile/settings/language.
Push/Back returns to Settings; direct entry gets its existing Profile/Settings
ancestors. Changing a preference updates the same Cubit/storage immediately;
no Save, new backend call or new persistence policy. System choice remains
available, with existing light default unchanged. Detail pages use native radio
groups and scroll naturally for large text, retain semantic selection and hide
the shell bar. Existing errors/confirmations/account cleanup remain authoritative.

Check VI/EN, light/dark, 320px/2x text, section ordering/icon consistency, stored
selection, Back/direct entry, action guards, and absence of controls on the index.
Render Settings and both details. No applicable installed specialist skill;
follow current product docs, DESIGN.md, shared rows and Flutter-native controls.

Implemented with feature-local SettingsSection, the existing navigation row's
optional iconColor (default appearance unchanged elsewhere), and RadioGroup
detail pages. Verified all four ordered headings, ten index rows, no inline
controls, persisted theme/locale including system options, pushed/direct-entry
Back, existing account actions and small/large-text rendering. See plan results.
