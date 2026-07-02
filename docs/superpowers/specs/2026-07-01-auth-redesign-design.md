# Auth Redesign Design

## Approved Direction

Use visual direction A from the browser companion: a large indigo learning header and a prominent white authentication card rising from the bottom. Keep the UI modern, premium, friendly, and suitable for students and young adults. Use `docs/design.md` tokens and avoid raw visual values in feature widgets when a token exists.

## Scope

Redesign only the authentication presentation layer for Login and Register.

Do not modify authentication BLoC logic, repositories, use cases, API contracts, token handling, dependency injection, or route structure.

## Screens

Login keeps the current supported fields and behavior:

- Email field.
- Password field.
- Password visibility toggle through `LoginBloc`.
- Forgot password text action, with current no-op behavior preserved.
- One primary login button.
- Navigation prompt to Register.
- Existing login success behavior dispatching authenticated user to `SessionBloc`.

Register keeps the current supported fields and behavior:

- Full name field.
- Email field.
- Password field.
- Confirm password field.
- Terms checkbox.
- One primary create-account button.
- Navigation prompt to Login.
- Existing register success behavior navigating to OTP challenge.

Social login is not rendered because the project has no working social authentication.

## Layout

Each page uses:

- `SafeArea`.
- Stack-style auth surface.
- Header height around 30-36% of available height, reduced on short screens.
- Indigo header using the documented primary colors.
- Learning icon in a soft white container.
- Large localized header title and subtitle.
- White auth card starting around the lower header edge.
- Strong rounded top corners.
- Scrollable card content so small-height devices, keyboard insets, and large text scale remain usable.
- Maximum form width of 520 on large screens.

## Components

Create auth presentation widgets only when they carry reusable visual responsibility:

- `AuthBackground`: header color, subtle decorative shapes, surface structure.
- `AuthHeader`: learning icon, title, subtitle, entrance animation.
- `AuthCard`: rounded white form container, keyboard-aware scroll area, entrance animation.
- `AuthTextField`: 54-min-height field with persistent label, prefix icon, focus/error states.
- `AuthPrimaryButton`: full-width primary button with stable loading width.
- `AuthNavigationPrompt`: localized prompt plus text action.

Do not create tiny one-text widgets.

## Animation

Use one `AnimationController` per page.

- Header fades in and slides up 12-20 logical pixels over 320-400 ms with `Curves.easeOutCubic`.
- Card fades in and slides up 48-64 logical pixels over 450-520 ms with `Curves.easeOutCubic`.
- No per-field animation, bounce, pulsing, rotation, particles, or heavy blur.
- Form remains usable while animation is running.

## Localization

Add English and Vietnamese ARB keys for the new visible copy:

- Login header title and subtitle.
- Register header title and subtitle.
- Login/register supporting descriptions where needed.
- Navigation prompt text that combines with existing action labels where possible.
- Password visibility semantic labels.

Generated localization files must be regenerated with Flutter gen-l10n or equivalent.

## Testing

Add or update widget tests for:

- Login renders required fields.
- Register renders API-supported fields only.
- Password visibility toggle still works.
- Validation errors still display.
- Loading state disables the main button.
- Navigation prompt callbacks are present.
- Small viewports do not overflow.
- Large text scale does not break layout.
- Social login is hidden while unsupported.

## Design-System Conflict

The current token implementation is older than `docs/design.md`. Add the missing token names while preserving old aliases to avoid unrelated breakage:

- `AppColors.primary`, `primaryDark`, `primaryLight`, `onPrimary`, `surface`, `border`, `textPrimary`, `textSecondary`, and related roles.
- `AppSpacing.space*` aliases.
- `AppRadius.medium`, `large`, `xLarge`, `x2Large`.

Update `AppTheme` only as needed to support the new design defaults.
