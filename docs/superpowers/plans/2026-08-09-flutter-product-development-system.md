# Flutter Product Development System Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Establish a minimal documentation and workflow source of truth for future Nexlingo Flutter feature/UI work without changing application behavior.

**Architecture:** This is a documentation-only slice. `AGENTS.md` becomes the agent workflow gate, root `DESIGN.md` becomes the canonical visual rule entrypoint, and `docs/product/` becomes the product/UX reasoning layer. Existing architecture docs, `docs/design.md`, README, and prior Superpowers specs remain referenced sources rather than rewritten.

**Tech Stack:** Markdown documentation, existing Flutter project structure, PowerShell verification commands, `rg`, and `git`.

## Global Constraints

- Create or update only: `AGENTS.md`, `DESIGN.md`, `docs/product/PRODUCT.md`, `docs/product/UX_PRINCIPLES.md`, `docs/product/USER_FLOWS.md`, `docs/product/SCREEN_CONTRACTS.md`, `docs/product/COMPONENTS.md`.
- Reuse and reference existing repository evidence rather than inventing product behavior.
- Keep `USER_FLOWS.md` evidence-tiered with `Known / Verified`, `Inferred From Current Implementation`, and `Unknown / Unresolved`.
- Keep `COMPONENTS.md` small and scannable.
- Preserve the existing Flutter architecture and application behavior.
- Make no Dart changes.
- Add no packages or new tooling.
- Avoid documentation duplication.
- Include verification steps for links, consistency, scope, and repository instructions.
- Root `DESIGN.md` is the canonical entrypoint and mandatory rule layer; `docs/design.md` remains the deeper reference.
- Do not add Widgetbook, golden-test infrastructure, or a custom Codex skill.

---

## File Structure

- Create: `AGENTS.md`
  - Repository instructions for Codex and future agents.
  - Owns mandatory reading order, Superpowers workflow, feature/UI workflow, UI/UX specialist governance, autonomy boundaries, and verification expectations.

- Create: `DESIGN.md`
  - Canonical visual-design entrypoint.
  - Owns the mandatory design rules and points to `docs/design.md`, `lib/design_system/`, and `lib/shared/` for details.
  - Records the drift rule: implement consistently with the current system now; resolve system drift deliberately through approved alignment work.

- Create: `docs/product/PRODUCT.md`
  - Evidence-based product source of truth.
  - Owns known domains, target users, product principles, terminology, known constraints, unknown business decisions, and a lightweight follow-up backlog.

- Create: `docs/product/UX_PRINCIPLES.md`
  - Mobile UX rules for screen purpose, actions, async states, validation, recovery, navigation, responsive behavior, localization, accessibility, and visual review expectations.

- Create: `docs/product/USER_FLOWS.md`
  - Evidence-tiered user journey reference.
  - Owns initial baseline flows and keeps inferred or unknown behavior out of confirmed requirements.

- Create: `docs/product/SCREEN_CONTRACTS.md`
  - Compact screen contract and applicable-state matrix templates.
  - Owns task-local contract rules and unknown-decision blocking criteria.

- Create: `docs/product/COMPONENTS.md`
  - Small registry of meaningful shared components and component families.
  - Owns the search-before-create rule for shared abstractions.

---

### Task 1: Agent Workflow Gate

**Files:**
- Create: `AGENTS.md`

**Interfaces:**
- Consumes: approved spec at `docs/superpowers/specs/2026-08-09-flutter-product-development-system-design.md`, `README.md`, `docs/architecture-boundaries.md`, `docs/feature-template.md`, `docs/responsive-layout.md`, `DESIGN.md`, and `docs/product/*.md`.
- Produces: repository-level instructions future agents read before feature/UI work.

- [ ] **Step 1: Confirm target file state**

Run:

```powershell
Test-Path AGENTS.md
```

Expected: `False`, unless another worker has created it since this plan was written. If it exists, preserve useful content and merge the sections below instead of deleting it.

- [ ] **Step 2: Create `AGENTS.md` with the required sections**

Create the file with this structure and concise prose:

```markdown
# Nexlingo Agent Instructions

## Mandatory Reading

For meaningful feature/UI work, read these before proposing or implementing:

- `docs/product/PRODUCT.md`
- `docs/product/UX_PRINCIPLES.md`
- `docs/product/USER_FLOWS.md`
- `docs/product/SCREEN_CONTRACTS.md`
- `DESIGN.md`
- `docs/product/COMPONENTS.md`
- `README.md`
- `docs/architecture-boundaries.md`
- `docs/feature-template.md`
- `docs/responsive-layout.md`
- relevant `docs/superpowers/specs/*` and `docs/superpowers/plans/*`

## Required Feature/UI Workflow

Use applicable Superpowers skills. For meaningful feature/UI tasks, follow:

requirement -> product context -> user goal -> complete user journey -> affected screens -> screen contract -> applicable state analysis -> UI/UX specialist analysis where available and relevant -> DESIGN.md/component check -> Superpowers design/spec approval -> implementation plan -> implementation -> analyzer/tests -> rendered UI review -> fixes -> verification.

Do not implement a requested screen in isolation. Inspect related routes, screens, BLoCs, repositories, models, localization, tests, and components first.

## Source-Of-Truth Priority

Priority order:

1. Explicit user requirements.
2. Known / Verified product behavior.
3. Existing application behavior and architecture.
4. `PRODUCT.md`, `USER_FLOWS.md`, and `UX_PRINCIPLES.md`.
5. `DESIGN.md` and the implemented design system.
6. UI/UX specialist recommendations.

## UI/UX Specialist Governance

Use an available UI/UX specialist skill for meaningful UI analysis or review where relevant. Treat it as an advisor, not product truth. Adapt recommendations to Flutter/mobile constraints and reject recommendations that invent unsupported product behavior or apply web/desktop-only patterns.

If no suitable UI/UX skill is available, continue with repository UX principles, `DESIGN.md`, existing components, and Superpowers reasoning.

## Product Behavior Boundary

Agents may complete UX behavior autonomously when it does not change product semantics: loading presentation, empty presentation, understandable errors, retry UI for existing retryable operations, validation feedback, duplicate-submit prevention, layout/responsiveness, accessibility, localization-safe layout, keyboard/focus handling, SafeArea, long-text handling, interaction feedback, and navigation clarity inside an already-supported flow.

Agents may not invent new capabilities, business states, backend contracts, persistence/offline semantics, roles, permissions, learning/progress rules, AI behavior, analytics requirements, destructive/irreversible actions, or changes to established business outcomes.

Material unknowns must be recorded in the Superpowers design/spec and approved before implementing the affected behavior.

## Verification

For docs-only work, verify scope, links, and consistency. For code/UI work, also run formatter, analyzer, relevant tests, rendered UI review where practical, fixes, and final verification. Do not claim visual correctness without rendered evidence when no rendered evidence was inspected.
```

- [ ] **Step 3: Verify required workflow language is present**

Run:

```powershell
rg -n "Required Feature/UI Workflow|UI/UX Specialist Governance|Product Behavior Boundary|Material unknowns|Do not implement a requested screen in isolation" AGENTS.md
```

Expected: one match for each required phrase.

- [ ] **Step 4: Verify scope**

Run:

```powershell
git diff --name-only
```

Expected: `AGENTS.md` plus any previously existing unrelated working-tree files. Do not modify Dart files.

- [ ] **Step 5: Commit task**

Run:

```powershell
git add -- AGENTS.md
git commit -m "docs: add agent workflow instructions" -- AGENTS.md
```

---

### Task 2: Canonical Design Entrypoint

**Files:**
- Create: `DESIGN.md`

**Interfaces:**
- Consumes: `docs/design.md`, `lib/design_system/foundations/*`, `lib/design_system/theme/*`, `lib/shared/widgets/*`, and the approved design spec.
- Produces: mandatory visual-design rule layer for future UI work.

- [ ] **Step 1: Create `DESIGN.md` without duplicating token tables**

Create the file with this structure:

```markdown
# Nexlingo Design Rules

This file is the canonical entrypoint for visual design decisions. Read it before UI work. Use `docs/design.md` as the deeper reference and inspect current implementation under `lib/design_system/` and `lib/shared/` before coding.

## Rule Priority

1. Explicit feature requirements.
2. Known / Verified product behavior.
3. Existing Flutter architecture and route/component patterns.
4. `docs/product/PRODUCT.md`, `docs/product/USER_FLOWS.md`, and `docs/product/UX_PRINCIPLES.md`.
5. This file, `docs/design.md`, and implemented design-system tokens/components.
6. UI/UX specialist recommendations.

## Drift Rule

Implement consistently with the current system now; resolve system drift deliberately later.

If this file, `docs/design.md`, and implemented tokens/components disagree, use current implemented tokens/components for the immediate change, record the mismatch as design drift, and propose explicit alignment before changing the system.

## Mandatory UI Rules

- Use existing `ThemeData`, `AppColors`, `AppColorScheme`, `AppTypography`, `AppSpacing`, `AppRadius`, and `AppThemeExtensions` where they fit.
- Do not introduce arbitrary colors, font sizes, radii, shadows, or spacing when a current token fits.
- Search `docs/product/COMPONENTS.md`, `lib/shared/widgets/`, and relevant feature-local widgets before creating new UI components.
- Do not create shared abstractions such as `AppCard`, `AppButton`, or `AppScaffold` during unrelated feature work without demonstrated reuse or a clear product-level pattern.
- Preserve the existing friendly, modern, focused learning identity.
- Review responsive behavior, long text, localization, accessibility, SafeArea, and keyboard behavior where applicable.

## Deeper Reference

Use `docs/design.md` for detailed visual principles and historical design-system direction. When `docs/design.md` drifts from implementation, follow the drift rule above.
```

- [ ] **Step 2: Verify root design entrypoint references existing sources**

Run:

```powershell
rg -n "docs/design.md|lib/design_system|lib/shared|Implement consistently with the current system now" DESIGN.md
```

Expected: all phrases are present.

- [ ] **Step 3: Verify no duplicated token tables were added**

Run:

```powershell
rg -n "0xFF|#[0-9A-Fa-f]{6}|Primary \\||Neutral \\|" DESIGN.md
```

Expected: no matches. The root file should govern usage and link deeper references, not duplicate token definitions.

- [ ] **Step 4: Commit task**

Run:

```powershell
git add -- DESIGN.md
git commit -m "docs: add canonical design entrypoint" -- DESIGN.md
```

---

### Task 3: Product Source Of Truth

**Files:**
- Create: `docs/product/PRODUCT.md`

**Interfaces:**
- Consumes: `README.md`, `docs/production_readiness_checklist.md`, `docs/superpowers/specs/2026-06-28-nexlingo-foundation-design.md`, `docs/superpowers/specs/2026-07-15-flutter-pronunciation-backend-integration-design.md`, routes in `lib/app/router/app_router.dart`, and current feature folders under `lib/features/`.
- Produces: concise product facts, product principles, unknown decisions, and follow-up backlog.

- [ ] **Step 1: Ensure product docs directory exists**

Run:

```powershell
New-Item -ItemType Directory -Force docs\product
```

Expected: directory exists at `docs/product/`.

- [ ] **Step 2: Create `PRODUCT.md` with evidence-based content**

Create the file with this structure:

```markdown
# Nexlingo Product Source Of Truth

## Product Summary

Nexlingo is a Flutter mobile English-learning app. Current repository evidence supports bilingual English/Vietnamese localization, onboarding, authentication/session routing, protected shell navigation, theme/language settings, and a developed pronunciation-practice vertical.

Evidence: `README.md`, `lib/app/router/app_router.dart`, `lib/features/authentication/`, `lib/features/onboarding/`, `lib/features/pronunciation/`, `lib/features/settings/`.

## Target Users

- English learners using a mobile app.
- Vietnamese-speaking learners are directly supported by current localization and copy.
- Additional user roles are not confirmed.

## Known Product Domains

- Auth/session: onboarding, login/register/OTP surfaces, session restoration, logout, protected routes.
- Main navigation: Home, Learning, Practice, Profile, Settings shell destinations.
- Pronunciation exercises: exercise list, difficulty filtering, recording, assessment submission, result display.
- Dialogue pronunciation practice: dialogue list/detail, scenario framing, learner turns, recording, quick feedback, completion.
- Pronunciation history/detail: assessment list and attempt detail.
- Settings: theme mode and language selection.

## Product Principles

1. The user must always understand what to do next.
2. Every screen must have a clear purpose.
3. Primary actions must be visually obvious.
4. Avoid unnecessary screens and unnecessary user input.
5. Prefer existing user information instead of asking the user to re-enter data.
6. Never leave the user at a dead end.
7. Important operations must provide visible feedback.
8. Network-dependent features must have proper loading and recovery behavior.
9. Destructive actions require appropriate confirmation.
10. UX improvements may be proposed proactively.
11. Agents must not invent new business capabilities without explicit requirements or verified evidence.
12. Existing product behavior takes priority over generic UI trends.

## Terminology

- Exercise: a single pronunciation target sentence.
- Attempt: a submitted recording and its assessment result.
- Dialogue: a multi-turn speaking practice scenario.
- Turn: one partner or learner line in a dialogue.
- Assessment: backend-generated pronunciation evaluation for an attempt.
- Session: authenticated app state and route access state.

## Unknown / Unresolved Business Decisions

- Real lesson progression rules.
- XP, streak, daily goal, and progress semantics.
- Production profile data model.
- Subscription, payment, or premium behavior.
- Analytics/audit requirements.
- Offline cache or persistence semantics.
- Additional roles or permissions.
- New AI behavior beyond current pronunciation assessment flows.
- Production backend availability for authentication.

## Follow-Up Backlog

### Design Drift

- Align older `docs/design.md` notes with current implemented color/token state through a dedicated future plan.
- Audit raw visual constants outside the design-system token layer.

### Localization

- Move hardcoded Vietnamese UI copy into ARB files when touching affected flows.
- Check suspected encoding issues in rendered UI and source files before copy cleanup.

### Component Reuse

- Shared state widgets exist, but broader shared app scaffold/card/button/input/status/skeleton patterns are not confirmed.
- Add shared abstractions only after demonstrated reuse or clear product-level patterns.

### Architecture/Maintainability

- `PronunciationDialogueDetailScreen` is large and may need focused decomposition.
- Mature feature-local pronunciation widgets may be documented as families before extraction.

### Product Ambiguity

- Do not add offline persistence, learning progression, XP/streak rules, subscriptions, analytics, or new auth behavior without approved requirements.
- Treat the current temporary login bypass as implementation state, not permanent product policy.

### Testing/Visual Verification

- UI review should cover applicable states, not only successful rendering.
- Do not add golden-test or Widgetbook infrastructure until a future plan proves value.
```

- [ ] **Step 3: Verify unknowns and backlog are explicit**

Run:

```powershell
rg -n "Unknown / Unresolved Business Decisions|Follow-Up Backlog|Product Principles|Evidence:" docs\product\PRODUCT.md
```

Expected: all headings or labels are present.

- [ ] **Step 4: Commit task**

Run:

```powershell
git add -- docs/product/PRODUCT.md
git commit -m "docs: add product source of truth" -- docs/product/PRODUCT.md
```

---

### Task 4: Mobile UX Principles

**Files:**
- Create: `docs/product/UX_PRINCIPLES.md`

**Interfaces:**
- Consumes: approved spec, `docs/responsive-layout.md`, `docs/design.md`, shared state widgets, and existing auth/pronunciation UI behavior.
- Produces: UX rules future agents use before screen contracts and implementation.

- [ ] **Step 1: Create `UX_PRINCIPLES.md`**

Create the file with this structure:

```markdown
# Nexlingo UX Principles

## Screen Purpose

Every screen must answer:

- Why did the user arrive here?
- What are they trying to accomplish?
- What is the primary action?
- What happens next?
- How can they leave?

## Actions And Feedback

- Use one visually dominant primary action per decision context.
- Keep secondary actions available without competing with the primary action.
- Confirm destructive or irreversible actions.
- Disable actions only with an understandable reason or clear state.
- Prevent duplicate submissions for network or recording operations.
- Show loading, progress, success, empty, error, retry, validation, and disabled states where applicable.
- Retry UI is appropriate when an existing operation can be retried.

## Applicable-State Analysis

Evaluate states based on the actual feature, data source, and architecture. Do not create product behavior to satisfy a checklist. Offline presentation for network failure is allowed; offline cache or persistence semantics require verified support or approval.

## Mobile Behavior

- Use SafeArea at page boundaries and around bottom actions.
- Preserve platform-standard back behavior unless an approved flow requires otherwise.
- Account for Android system back and iOS navigation expectations.
- Use keyboard-aware padding for forms.
- Use appropriate keyboard types and text input actions.
- Keep focus behavior predictable.
- Use scrolling for long content instead of clipping.
- Avoid fixed heights for text-heavy content.
- Ensure interactive controls meet appropriate platform accessibility touch-target guidance and prefer existing component/theme constraints. Do not shrink established Material/Cupertino interactive target sizes merely to make layouts denser.
- Support long text, Vietnamese strings, and large text scale.
- Use the responsive approach in `docs/responsive-layout.md`; do not add a competing responsive framework.

## Accessibility

- Do not communicate state by color alone.
- Use labels, icons, scores, semantic labels, or explanatory text for important status.
- Keep contrast readable.
- Ensure icon-only buttons have tooltips or semantic labels.
- Keep focus and reading order logical.

## Navigation Clarity

- Avoid dead ends.
- Preserve entry and exit paths.
- Keep cancellation/back behavior clear.
- Do not create new navigation outcomes without product evidence or approval.

## UX Autonomy Boundary

Agents may resolve minor UX details that do not change product semantics. Material unknowns affecting business behavior, navigation, permissions, required data/backend contracts, persistence semantics, irreversible actions, or the user's final outcome require approval before implementing affected behavior.
```

- [ ] **Step 2: Verify mobile and autonomy rules**

Run:

```powershell
rg -n "Applicable-State Analysis|Mobile Behavior|Accessibility|UX Autonomy Boundary|do not create product behavior" docs\product\UX_PRINCIPLES.md
```

Expected: all phrases are present.

- [ ] **Step 3: Commit task**

Run:

```powershell
git add -- docs/product/UX_PRINCIPLES.md
git commit -m "docs: add mobile ux principles" -- docs/product/UX_PRINCIPLES.md
```

---

### Task 5: Evidence-Tiered User Flows

**Files:**
- Create: `docs/product/USER_FLOWS.md`

**Interfaces:**
- Consumes: `PRODUCT.md`, `app_router.dart`, `SessionBloc`, auth/onboarding/pronunciation/settings screens, repository interfaces, tests under `test/features/**`, and prior Superpowers specs.
- Produces: baseline journey reference with evidence tiers.

- [ ] **Step 1: Create the evidence-tier rules**

Start the file with:

```markdown
# Nexlingo User Flows

This file is a reasoning aid, not a rigid product specification.

## Evidence Tiers

### Known / Verified

Behavior directly supported by code, docs, tests, routes, BLoCs, repositories/services, or prior Superpowers specs. Known behavior may be relied on.

### Inferred From Current Implementation

Candidate behavior implied by current UI or demo surfaces. It may inform proposals, but future agents must not silently promote it into confirmed business requirements or extend it into new functionality without approval or stronger evidence.

### Unknown / Unresolved

Business decisions future agents must not invent. Unknown behavior must be recorded in the Superpowers spec when it materially affects business behavior, navigation, permissions, required data/backend contracts, persistence semantics, irreversible actions, or the user's final outcome.
```

- [ ] **Step 2: Add Known / Verified baseline flows with evidence**

Add concise sections for these flows:

```markdown
## Known / Verified

### Onboarding / Auth / Session

Evidence: `lib/app/router/app_router.dart`, `lib/features/authentication/`, `lib/features/onboarding/`, `README.md`, `test/app/router/app_router_test.dart`, session/auth tests.

Flow:
App launch -> splash/session restoration -> onboarding when required -> auth route when unauthenticated -> authenticated shell -> logout returns to auth flow.

Applicable alternatives: session restoring, onboarding completion in progress, session expired, unknown route.

### Shell / Main Navigation

Evidence: `StatefulShellRoute.indexedStack` in `lib/app/router/app_router.dart`, localized tab labels, `test/app/router/app_router_test.dart`.

Flow:
Authenticated shell -> Home, Learning, Practice, Profile, or Settings tab -> branch keeps its own navigation stack.

Applicable alternatives: compact bottom bar, medium/expanded navigation rail.

### Pronunciation Exercise Selection

Evidence: `AppRoutes.pronunciationList`, `PronunciationExerciseListScreen`, `PronunciationExerciseRepository`, exercise list widget tests.

Flow:
Practice -> pronunciation exercise list -> optional difficulty filter -> exercise card -> pronunciation practice screen.

Applicable alternatives: loading exercises, empty exercises, load failure with retry.

### Recording -> Assessment Submission -> Result

Evidence: `PronunciationPracticeScreen`, `PronunciationPracticeBloc`, recording/playback repositories, assessment repository, practice BLoC/widget tests.

Flow:
Practice target loads -> user records -> recording is available for playback/retake/discard -> submit assessment -> upload progress -> assessment result -> continue/back path.

Applicable alternatives: microphone permission denied, upload cancellation, submission failure, retake, missing target.

### Pronunciation Failure / Retry Paths

Evidence: `PronunciationPracticeStatus`, `RecoverableErrorPanel`, `UploadProgressPanel`, `pronunciation_user_messages.dart`, pronunciation BLoC tests.

Flow:
Submission or load operation fails -> user sees understandable failure -> retry same operation when supported or retake/reload when needed -> returns to recording or result flow.

Applicable alternatives: network unavailable, model not ready, request in progress, terminal failure, preserved recording availability.

### Dialogue Pronunciation Practice

Evidence: `AppRoutes.pronunciationDialogues`, `PronunciationDialogueListScreen`, `PronunciationDialogueDetailScreen`, `PronunciationDialogueSessionBloc`, dialogue widget/BLoC tests.

Flow:
Practice -> dialogue list -> dialogue detail/lesson intro -> optional phrase bank -> start session -> partner turn -> learner turn recording/assessment -> quick feedback -> continue/retry -> completion.

Applicable alternatives: dialogue list loading/empty/failure, permission denied, retry current turn, completion summary.

### Pronunciation History -> Detail

Evidence: `PronunciationHistoryScreen`, `PronunciationAttemptDetailScreen`, history/detail BLoCs, attempt repository, widget tests.

Flow:
Practice or pronunciation routes -> history list -> attempt item -> attempt detail -> review result/feedback.

Applicable alternatives: history loading, empty history, paginated load more, detail not found, load failure with retry.

### Theme / Language Settings

Evidence: `SettingsPage`, `ThemeCubit`, `LocaleCubit`, storage tests, `lib/l10n/arb/`.

Flow:
Settings -> choose theme mode or language -> preference persists -> app rebuilds with selected mode/locale.

Applicable alternatives: system theme, system locale, logout action.
```

- [ ] **Step 3: Add inferred and unknown sections without inventing flows**

Add:

```markdown
## Inferred From Current Implementation

- Home quick actions suggest pronunciation and dialogue practice are currently the strongest product entry points.
- Some home copy suggests daily goals, streaks, or quick learning actions, but real progress semantics are not confirmed.
- Profile currently exposes minimal authenticated-user information and does not confirm a full profile product model.
- Learning currently exists as a shell destination, but real lesson progression is not confirmed.

## Unknown / Unresolved

- Real lesson map, curriculum, or progression logic.
- XP, streak, daily goal, and achievement rules.
- Profile editing, avatar, learner level, or account management depth.
- Subscription/payment/premium behavior.
- Offline learning or cache semantics.
- Analytics/audit events.
- New AI capabilities beyond current pronunciation assessment behavior.
```

- [ ] **Step 4: Verify evidence tiers and baseline coverage**

Run:

```powershell
rg -n "Known / Verified|Inferred From Current Implementation|Unknown / Unresolved|Onboarding / Auth / Session|Recording -> Assessment Submission -> Result|Dialogue Pronunciation Practice|Theme / Language Settings" docs\product\USER_FLOWS.md
```

Expected: all flow headings and evidence tier headings are present.

- [ ] **Step 5: Commit task**

Run:

```powershell
git add -- docs/product/USER_FLOWS.md
git commit -m "docs: add evidence-tiered user flows" -- docs/product/USER_FLOWS.md
```

---

### Task 6: Screen Contracts And Applicable State Matrix

**Files:**
- Create: `docs/product/SCREEN_CONTRACTS.md`

**Interfaces:**
- Consumes: `UX_PRINCIPLES.md`, `USER_FLOWS.md`, approved spec.
- Produces: reusable screen contract and applicable-state matrix templates.

- [ ] **Step 1: Create `SCREEN_CONTRACTS.md`**

Create:

```markdown
# Screen Contracts

Screen contracts are task-local reasoning tools. For meaningful feature/UI work, derive the affected screen contracts inside the Superpowers design/spec before implementation. Create permanent feature documentation only when complexity or long-term product value justifies it.

## When A Contract Is Required

Create or derive a contract before implementing a new screen, substantially changing an existing screen, changing navigation, or adding a new user-facing state.

For very small UI changes, the contract may be short, but the user goal, entry/exit path, primary action, and applicable states must still be understood.

## Contract Template

```text
Screen:
Feature:
Evidence:
Purpose:
Entry points:
User goal:
Primary action:
Secondary actions:
Required data:
Optional data:
Navigation:
States considered:
Validation:
User feedback:
Accessibility:
Reusable components:
Unknown business decisions:
```

`Evidence` may include: `Known / Verified`, `Inferred From Current Implementation`, or `Unknown / Unresolved`.

## Applicable State Matrix

Use this as analysis, not a command to implement every state.

```text
State | Applies? | Existing support | UX decision
Loading
Success
Empty
Error
Retry
Offline
Disabled
Long text
Small screen
Large text scale
Keyboard visible
Slow network
Submission in progress
Submission success
Submission failure
Permission denied
```

Implement only states that make sense for the feature, current architecture, and data source. Do not invent caching, offline persistence, backend behavior, or business states to satisfy the matrix.

## Unknown Decision Rule

Unknown decisions block implementation only when they materially affect business behavior, navigation, permissions, required data/backend contracts, persistence semantics, irreversible actions, or the user's final outcome.

Minor UX decisions that do not change product semantics may be resolved proactively using `docs/product/UX_PRINCIPLES.md` and `DESIGN.md`.
```

- [ ] **Step 2: Verify templates are present**

Run:

```powershell
rg -n "Contract Template|Applicable State Matrix|Unknown Decision Rule|State \\| Applies\\?|Evidence:" docs\product\SCREEN_CONTRACTS.md
```

Expected: all template markers are present.

- [ ] **Step 3: Commit task**

Run:

```powershell
git add -- docs/product/SCREEN_CONTRACTS.md
git commit -m "docs: add screen contract workflow" -- docs/product/SCREEN_CONTRACTS.md
```

---

### Task 7: Component Registry

**Files:**
- Create: `docs/product/COMPONENTS.md`

**Interfaces:**
- Consumes: `lib/design_system/foundations/*`, `lib/design_system/theme/*`, `lib/core/responsive/*`, `lib/shared/widgets/*`, auth widgets, pronunciation widgets, and `DESIGN.md`.
- Produces: small registry of shared primitives and meaningful reusable families.

- [ ] **Step 1: Create `COMPONENTS.md`**

Create:

```markdown
# Component Registry

This registry is intentionally small. It lists shared primitives and meaningful reusable component families that future agents should inspect before creating new UI.

Do not catalog every feature-local widget. Do not create a new shared abstraction merely because a shared `AppCard`, `AppButton`, or `AppScaffold` is absent. Add shared abstractions only when there is demonstrated reuse or a clear product-level pattern.

## Design-System Primitives

- `AppColors`: primitive, semantic, neutral, accent, and pronunciation color values.
- `AppColorScheme`: app-specific theme extension for background, surface, text, link, and status roles.
- `AppTypography`: Material text theme mapping.
- `AppSpacing`: spacing scale and screen padding values.
- `AppRadius`: radius scale and pill radius.
- `AppTheme`: Material 3 light/dark theme wiring.
- `AppThemeExtensions`: `BuildContext` access to app color extensions.

Use these before hardcoded visual values.

## Responsive And Layout Helpers

- `ResponsiveBuilder`, `ResponsiveInfo`, `DeviceClass`, `ContentConstraints`, and shared constraints.
- Use Flutter-native constraints, SafeArea, flexible layout, wrapping, and scroll views.
- Do not add a second responsive framework.

## Shared State Widgets

### `AppLoadingIndicator`

Use for centered loading states with optional semantic label.

Relevant states: loading, slow network, submission progress when a feature-specific progress component is not needed.

### `AppEmptyState`

Use for empty collections or not-found style states with optional action.

Relevant states: empty, no result, not found.

### `AppErrorState`

Use for recoverable full-screen errors with optional retry.

Relevant states: error, retry, network failure presentation when retry is supported.

### `AppSectionHeader`

Use for simple section headings with optional trailing action.

## Feature-Local Families To Inspect

### Auth UI Family

Inspect before auth-related UI changes: `AuthBackground`, `AuthCard`, `AuthHeader`, `AuthTextField`, `AuthPrimaryButton`, `AuthNavigationPrompt`.

### Pronunciation UI Families

Inspect before pronunciation-related UI changes:

- result/detail/history cards;
- recording controls;
- feedback chips and word/phoneme feedback widgets;
- upload progress and recoverable error panels.

These are feature-local references unless a future approved plan extracts shared patterns.
```

- [ ] **Step 2: Verify registry stays small and family-based**

Run:

```powershell
rg -n "Design-System Primitives|Responsive And Layout Helpers|Shared State Widgets|Feature-Local Families|Do not catalog every feature-local widget" docs\product\COMPONENTS.md
```

Expected: all headings and the registry boundary rule are present.

- [ ] **Step 3: Commit task**

Run:

```powershell
git add -- docs/product/COMPONENTS.md
git commit -m "docs: add component registry" -- docs/product/COMPONENTS.md
```

---

### Task 8: Scope, Link, And Consistency Verification

**Files:**
- Modify only if verification finds a documentation inconsistency:
  - `AGENTS.md`
  - `DESIGN.md`
  - `docs/product/PRODUCT.md`
  - `docs/product/UX_PRINCIPLES.md`
  - `docs/product/USER_FLOWS.md`
  - `docs/product/SCREEN_CONTRACTS.md`
  - `docs/product/COMPONENTS.md`

**Interfaces:**
- Consumes: all files from Tasks 1-7 and approved spec.
- Produces: verified documentation slice with no Dart/app behavior changes.

- [ ] **Step 1: Verify only approved files changed in this slice**

Run:

```powershell
git diff --name-only HEAD~7..HEAD
```

Expected: only these paths:

```text
AGENTS.md
DESIGN.md
docs/product/PRODUCT.md
docs/product/UX_PRINCIPLES.md
docs/product/USER_FLOWS.md
docs/product/SCREEN_CONTRACTS.md
docs/product/COMPONENTS.md
```

If the commit count differs because tasks were squashed or corrections were committed separately, run:

```powershell
git diff --name-only 8d52fb3..HEAD
```

Expected: the same approved paths, plus the plan file only if the plan was committed separately.

- [ ] **Step 2: Verify all referenced source docs exist**

Run:

```powershell
Test-Path README.md
Test-Path docs\architecture-boundaries.md
Test-Path docs\feature-template.md
Test-Path docs\responsive-layout.md
Test-Path docs\design.md
Test-Path docs\superpowers\specs\2026-08-09-flutter-product-development-system-design.md
```

Expected: all outputs are `True`.

- [ ] **Step 3: Verify product docs exist**

Run:

```powershell
Test-Path AGENTS.md
Test-Path DESIGN.md
Test-Path docs\product\PRODUCT.md
Test-Path docs\product\UX_PRINCIPLES.md
Test-Path docs\product\USER_FLOWS.md
Test-Path docs\product\SCREEN_CONTRACTS.md
Test-Path docs\product\COMPONENTS.md
```

Expected: all outputs are `True`.

- [ ] **Step 4: Verify workflow sequence is represented**

Run:

```powershell
rg -n "product context|user goal|complete user journey|screen contract|applicable state|UI/UX specialist|DESIGN.md|implementation plan|rendered UI|verification" AGENTS.md docs\product\*.md DESIGN.md
```

Expected: every workflow concept appears in at least one governing doc.

- [ ] **Step 5: Verify evidence tiers are preserved**

Run:

```powershell
rg -n "Known / Verified|Inferred From Current Implementation|Unknown / Unresolved" docs\product\USER_FLOWS.md docs\product\SCREEN_CONTRACTS.md
```

Expected: all three evidence tiers appear in `USER_FLOWS.md`; `SCREEN_CONTRACTS.md` references them for task-level evidence.

- [ ] **Step 6: Verify no Dart files changed**

Run:

```powershell
git diff --name-only 8d52fb3..HEAD -- '*.dart'
```

Expected: no output.

- [ ] **Step 7: Verify no package/tooling files changed**

Run:

```powershell
git diff --name-only 8d52fb3..HEAD -- pubspec.yaml pubspec.lock analysis_options.yaml l10n.yaml
```

Expected: no output.

- [ ] **Step 8: Run documentation completion review**

Read the changed Markdown files and confirm they do not contain drafting
markers, bracketed blanks, instructions for a future reader to supply missing
content, or vague implementation language that would leave a worker guessing.

- [ ] **Step 9: Commit verification corrections when needed**

If a verification command finds a documentation inconsistency, edit only the approved docs from this plan and commit the correction:

```powershell
git add -- AGENTS.md DESIGN.md docs/product/PRODUCT.md docs/product/UX_PRINCIPLES.md docs/product/USER_FLOWS.md docs/product/SCREEN_CONTRACTS.md docs/product/COMPONENTS.md
git commit -m "docs: align product workflow references"
```

If all verification commands pass with no edits, no commit is needed for this task.

---

## Plan Self-Review Checklist

- Spec coverage: Tasks 1-8 cover all approved files, document responsibilities, evidence-tiered flows, UI/UX specialist governance, autonomy boundaries, component governance, applicable-state analysis, Definition of Done rules, and verification.
- Scope: The plan creates or modifies only approved implementation files, plus this plan file.
- Behavior: The plan makes no Dart changes and adds no packages or tooling.
- Duplication: Root `DESIGN.md` links to `docs/design.md` instead of duplicating token tables.
- Evidence: Product and flow docs cite routes, BLoCs, repositories, tests, README, and prior Superpowers specs where practical.
- Review: Verification checks cover links, required workflow concepts, evidence tiers, approved file scope, and no Dart/package/tooling changes.
