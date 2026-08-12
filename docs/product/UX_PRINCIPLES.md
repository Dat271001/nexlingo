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
