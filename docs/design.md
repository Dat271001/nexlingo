# Nexlingo Design System

This document is the single source of truth for Nexlingo UI implementation. All feature UI must use these documented tokens and component rules instead of raw colors, arbitrary font sizes, ad hoc spacing, or one-off component styles.

Nexlingo is an English-learning app for students and young adults. The interface must feel modern, intelligent, friendly, motivating, calm, trustworthy, personalized, and energetic without being distracting. It supports English and Vietnamese, uses Flutter with Material 3, and must scale across small phones, standard phones, large phones, and tablet-width layouts.

## Quick Reference

| Area | Default token or rule |
| --- | --- |
| Primary brand color | `AppColors.primary` = `#5B5FEF` |
| Secondary progress color | `AppColors.secondary` = `#25B99A` |
| Accent reward color | `AppColors.accent` = `#FFB547` |
| App background | `AppColors.appBackground` = `#F8F9FC` |
| Surface | `AppColors.surface` = `#FFFFFF` |
| Primary text | `AppColors.textPrimary` = `#1D2939` |
| Secondary text | `AppColors.textSecondary` = `#667085` |
| Default font family | `Inter`, fallback `Roboto`, `SF Pro Text`, `Arial`, `sans-serif` |
| Default body text | `AppTypography.bodyLarge`: 16 size, 24 line height, 400 weight |
| Minimum learning text | 16 logical pixels |
| Default screen padding | 16 small phone, 20 standard phone, 24 large phone/tablet |
| Maximum readable content width | 720 |
| Default component padding | `AppSpacing.space4` = 16 |
| Comfortable card padding | `AppSpacing.space5` = 20 |
| Standard card radius | `AppRadius.large` = 16 |
| Learning card radius | `AppRadius.xLarge` = 20 |
| Primary button | Height 52, radius 16, horizontal padding 24, `labelLarge` |
| Text field | Minimum height 52, radius 12 or 16, horizontal padding 16 |
| Icon action touch target | Minimum 44 x 44 |
| Motion | Fast 120-160 ms, standard 200-250 ms, slow 300-400 ms |
| Color ratio | 70% neutral, 20% primary brand, 10% secondary/accent |

## Current Project Audit

The current Flutter project already has a small design-system foundation under `lib/design_system/`, Material 3 themes, light and dark theme modes, English/Vietnamese localization, `go_router`, and constraint-based responsive utilities.

Observed implementation:

| Area inspected | Current state |
| --- | --- |
| ThemeData and ColorScheme | `AppTheme.light()` and `AppTheme.dark()` use `ThemeData`, `ColorScheme.fromSeed`, `useMaterial3: true`, `TextTheme`, `InputDecorationTheme`, button themes, app bar theme, navigation themes, and `AppColorScheme` as a `ThemeExtension`. |
| Existing colors | `AppColors` uses teal primitives (`teal50`, `teal100`, `teal500`, `teal700`, `teal800`), ink neutrals, `success`, `warning`, `info`, and `error`. |
| Existing text styles | `AppTypography.textTheme()` maps Material text roles with sizes 48, 40, 32, 28, 24, 22, 16, 14, 12, and 11. Letter spacing is currently 0. |
| Existing spacing constants | `AppSpacing` has `xs` 4, `sm` 8, `md` 12, `lg` 16, `xl` 24, and `xxl` 32. |
| Existing radius constants | `AppRadius` has `sm` 6, `md` 8, and `lg` 12. |
| Reusable widgets | `AppEmptyState`, `AppErrorState`, `AppLoadingIndicator`, and `AppSectionHeader` exist under `lib/shared/widgets/`. |
| Onboarding | Uses `PageView`, top bar, footer, progress dots, custom-painted learning illustrations, `FilledButton`, `TextButton`, 220-260 ms ease-out motion, and localized English/Vietnamese text. |
| Authentication | Login, register, and OTP pages use `ResponsiveBuilder`, `ContentConstraints`, `SafeArea`, keyboard-aware scroll padding, text fields, `FilledButton`, `TextButton`, `CheckboxListTile`, and inline errors. |
| Home, learning, practice, progress, profile | Home, learning, and practice are placeholder screens. Profile shows the signed-in email. A dedicated progress screen is not present yet. |
| Navigation | `StatefulShellRoute.indexedStack` provides five protected destinations. Widths `>= 600` use `NavigationRail`; smaller widths use `NavigationBar`. |
| Responsive solution | No `flutter_screenutil`. The app uses `LayoutBuilder`, `MediaQuery`, `ResponsiveBuilder`, `ResponsiveInfo`, `DeviceClass`, and content constraints. |

Conflicts with this design system:

| Current style | Required direction |
| --- | --- |
| Teal-led brand palette | Indigo primary `#5B5FEF`, green secondary `#25B99A`, amber accent `#FFB547`, and the documented neutral scale. |
| `AppColorScheme` has only background, surface, title, body, muted, link, success, warning, and info | Expand with full brand, semantic, pronunciation, neutral, and Material 3 mapping tokens. |
| `AppTypography` lacks Inter font family and learning-specific text styles | Use `Inter` and add `vocabularyWord`, `phoneticText`, `exampleSentence`, `pronunciationScore`, `xpValue`, and `streakValue`. |
| `AppSpacing` stops at 32 | Replace with the full 0-80 token scale. |
| `AppRadius` uses 6/8/12 only | Replace with 0, 8, 12, 16, 20, 24, 28, and pill. |
| Buttons and inputs use 8 radius in theme | Use documented button radius 16 and input radius 12 or 16. |
| Some feature widgets use raw sizes such as icon size 48 and local `BorderRadius.circular(8)` | Move icon sizes, radii, dimensions, and special cases into tokens. |
| Feature screens are mostly placeholders | Future screens must implement the learning-specific rules in this document. |

## Design Principles

| Principle | Flutter implementation impact |
| --- | --- |
| Clear before decorative | Every screen starts with the user's next action, status, or learning content. Decorative illustrations must not compete with sentences, answers, or feedback. |
| Friendly but professional | Use soft backgrounds, rounded components, calm copy, and restrained gamification. Avoid loud cartoon styling, overloaded rewards, and childish visual metaphors. |
| Consistent visual hierarchy | Use the typography scale exactly. Screen titles, section titles, body text, labels, progress values, and feedback states must map to documented tokens. |
| Accessible contrast | Normal text targets WCAG AA contrast. Do not place low-contrast gray text on pastel containers. Use labels, icons, and scores in addition to color. |
| Motivating feedback | Correct answers, streaks, XP, and achievements should feel positive but controlled. Use secondary and accent colors sparingly and consistently. |
| Minimal cognitive load | Keep one primary task per learning screen. Avoid dense dashboards, excessive cards, and multiple competing primary actions. |
| Reusable components | Buttons, inputs, cards, chips, loading, empty, and error states must come from shared components or theme-level styles. |
| Responsive on different mobile screen sizes | Use constraints, wrapping, scrollability, and adaptive layout. Do not blindly scale every value from a fixed design canvas. |
| No hardcoded visual values in feature widgets | Feature widgets must not define raw hex colors, raw font sizes, raw spacing, or raw border radii. |
| Every UI decision maps to a token | If a value is needed more than once, or affects visual identity, it belongs in `lib/design_system/` before feature usage. |

## Brand Personality

Nexlingo should feel:

| Keyword | UI expression |
| --- | --- |
| Modern | Clean surfaces, simple geometry, Material 3 structure, restrained motion, and current mobile interaction patterns. |
| Intelligent | Clear progress, explainable AI feedback, precise pronunciation states, and content that adapts to the learner. |
| Friendly | Rounded controls, soft containers, supportive messages, and generous spacing. |
| Motivating | Visible goals, streaks, XP, achievements, and progress feedback without turning every screen into a game board. |
| Calm | Neutral backgrounds, limited saturation, predictable layouts, and low-shadow surfaces. |
| Trustworthy | Consistent states, readable forms, accessible contrast, stable navigation, and professional error handling. |
| Personalized | Learner goals, next lesson, pronunciation advice, and progress summaries should feel specific to the user. |
| Energetic without being distracting | Use accent colors for rewards and motion for completion, not for constant decoration. |

The UI should use soft backgrounds, strong but controlled primary colors, rounded cards and buttons, generous spacing, clear progress feedback, subtle animation, and gamification colors sparingly.

The UI should not use too many saturated colors on one screen, excessive gradients, excessive shadows, very small text, inconsistent corner radii, different button styles for the same action type, children's-game styling, or direct copies of Duolingo patterns.

## Do and Don't

| Do | Don't |
| --- | --- |
| Use `AppColors.primary` for the main CTA and active navigation state. | Use primary color on every icon, every card border, and every decorative shape. |
| Use `AppSpacing.space4` or `AppSpacing.space5` for common padding. | Invent 13, 17, 19, 23, or 27 logical pixel spacing inside feature widgets. |
| Use `AppRadius.large` for standard cards and `AppRadius.xLarge` for learning cards. | Mix 8, 12, 18, and 24 radius values for the same card type. |
| Use `labelLarge` for primary button labels. | Set raw `TextStyle(fontSize: 15)` on a button. |
| Use semantic labels and icons with pronunciation color states. | Mark a word red or green without text, icon, underline, or score support. |
| Use `LayoutBuilder`, `Wrap`, constraints, and scroll views for long localized text. | Disable text scaling globally to hide overflow. |
| Use `Secondary Light` for completed lesson cards. | Fill whole lesson cards with saturated green. |
| Use one strong brand or semantic color inside a card. | Combine primary, secondary, accent, success, and error in the same compact card. |

## Color System

### Primary Colors

| Token | Hex | Flutter token | Usage |
| --- | --- | --- | --- |
| Primary | `#5B5FEF` | `AppColors.primary` | Main CTAs, active navigation, selected learning path, important controls, brand illustrations, focus indicators. |
| Primary Dark | `#4549C8` | `AppColors.primaryDark` | Pressed primary controls, high-contrast primary text on light primary containers. |
| Primary Light | `#EEF0FF` | `AppColors.primaryLight` | Selected states, active lesson containers, low-emphasis primary backgrounds. |
| On Primary | `#FFFFFF` | `AppColors.onPrimary` | Text and icons on `primary` and `primaryDark`. |
| On Primary Container | `#30349F` | `AppColors.onPrimaryContainer` | Text and icons on `primaryLight`. |

Use primary colors for main call-to-action buttons, active navigation state, selected learning paths, important interactive controls, brand illustrations, and focus indicators.

Do not use primary color for every icon, every card, every chart, or every decorative divider.

### Secondary Colors

| Token | Hex | Flutter token | Usage |
| --- | --- | --- | --- |
| Secondary | `#25B99A` | `AppColors.secondary` | Completed lessons, positive progress, correct answers, pronunciation success, completed goals. |
| Secondary Dark | `#168E77` | `AppColors.secondaryDark` | Pressed positive actions, high-contrast text on secondary light containers. |
| Secondary Light | `#E7F8F3` | `AppColors.secondaryLight` | Completed lesson backgrounds, positive feedback containers. |
| On Secondary | `#FFFFFF` | `AppColors.onSecondary` | Text and icons on `secondary` and `secondaryDark`. |

### Accent Colors

| Token | Hex | Flutter token | Usage |
| --- | --- | --- | --- |
| Accent | `#FFB547` | `AppColors.accent` | XP, streaks, rewards, achievement badges, premium highlights, important gamification elements. |
| Accent Dark | `#D98B13` | `AppColors.accentDark` | Pressed reward actions, high-contrast reward text. |
| Accent Light | `#FFF4DE` | `AppColors.accentLight` | Reward backgrounds, XP containers, streak containers. |

Accent must not be used as a normal primary action color.

### Semantic Colors

| Token | Hex | Flutter token | Usage |
| --- | --- | --- | --- |
| Success | `#22A06B` | `AppColors.success` | Successful operations, saved changes, completed goals. |
| Success Background | `#E9F8F1` | `AppColors.successBackground` | Success alerts and positive status containers. |
| Warning | `#F59E0B` | `AppColors.warning` | Warnings, low streak risk, incomplete setup, time-sensitive prompts. |
| Warning Background | `#FFF7E6` | `AppColors.warningBackground` | Warning alerts and caution containers. |
| Error | `#E5484D` | `AppColors.error` | Validation errors, destructive actions, incorrect answers, failed operations. |
| Error Background | `#FDECEC` | `AppColors.errorBackground` | Error alerts and incorrect-answer containers. |
| Information | `#3B82F6` | `AppColors.information` | Hints, AI explanations, neutral learning notices. |
| Information Background | `#EBF3FF` | `AppColors.informationBackground` | Info callouts and hint containers. |

Error and success states must include more than color. Use a readable label, icon, message, score, underline style, or state text.

### Pronunciation Evaluation Colors

| Token | Hex | Flutter token | Usage |
| --- | --- | --- | --- |
| Excellent pronunciation | `#22C55E` | `AppPronunciationColors.excellent` | High-confidence correct phonemes or words. |
| Acceptable pronunciation | `#84CC16` | `AppPronunciationColors.acceptable` | Understandable but improvable phonemes or words. |
| Needs improvement | `#F59E0B` | `AppPronunciationColors.needsImprovement` | Pronunciation that needs targeted advice. |
| Incorrect pronunciation | `#EF4444` | `AppPronunciationColors.incorrect` | Incorrect or missing phonemes and words. |
| Unprocessed word | `#94A3B8` | `AppPronunciationColors.unprocessed` | Words not yet evaluated. |
| Currently spoken word | `#5B5FEF` | `AppPronunciationColors.current` | The word currently being spoken or evaluated. |
| Phoneme highlight background | `#EEF0FF` | `AppPronunciationColors.phonemeHighlightBackground` | Highlight behind focused phoneme or current word. |

Pronunciation status must not depend on color alone. Combine color with at least one of these:

| Status | Required non-color support |
| --- | --- |
| Excellent | Check icon, "Excellent" label, score range, or solid underline. |
| Acceptable | Check/minus icon, "Good" label, score range, or dotted underline. |
| Needs improvement | Warning icon, "Practice this sound" label, score range, or dashed underline. |
| Incorrect | Error icon, "Try again" label, score range, or wavy underline. |
| Current word | Current-word label, animated underline, or visible focus background. |

### Neutral Colors

| Token | Hex | Flutter token |
| --- | --- | --- |
| Neutral 0 | `#FFFFFF` | `AppColors.neutral0` |
| Neutral 25 | `#FCFCFD` | `AppColors.neutral25` |
| Neutral 50 | `#F8F9FC` | `AppColors.neutral50` |
| Neutral 100 | `#F1F3F9` | `AppColors.neutral100` |
| Neutral 200 | `#E4E7EC` | `AppColors.neutral200` |
| Neutral 300 | `#D0D5DD` | `AppColors.neutral300` |
| Neutral 400 | `#98A2B3` | `AppColors.neutral400` |
| Neutral 500 | `#667085` | `AppColors.neutral500` |
| Neutral 600 | `#475467` | `AppColors.neutral600` |
| Neutral 700 | `#344054` | `AppColors.neutral700` |
| Neutral 800 | `#1D2939` | `AppColors.neutral800` |
| Neutral 900 | `#101828` | `AppColors.neutral900` |

### Neutral Role Assignments

| Role | Hex | Flutter token |
| --- | --- | --- |
| App Background | `#F8F9FC` | `AppColors.appBackground` |
| Surface | `#FFFFFF` | `AppColors.surface` |
| Elevated Surface | `#FFFFFF` | `AppColors.surfaceElevated` |
| Surface Variant | `#F1F3F9` | `AppColors.surfaceVariant` |
| Card Background | `#FFFFFF` | `AppColors.cardBackground` |
| Divider | `#EAECF0` | `AppColors.divider` |
| Border | `#E4E7EC` | `AppColors.border` |
| Disabled Background | `#F1F3F9` | `AppColors.disabledBackground` |
| Disabled Text | `#98A2B3` | `AppColors.disabledText` |
| Secondary Text | `#667085` | `AppColors.textSecondary` |
| Primary Text | `#1D2939` | `AppColors.textPrimary` |
| High-Emphasis Text | `#101828` | `AppColors.textHighEmphasis` |

### Color Usage Ratio

Use this screen-level visual ratio:

| Color family | Ratio | Rule |
| --- | --- | --- |
| Neutral colors | 70% | Backgrounds, surfaces, text, dividers, borders. |
| Primary brand colors | 20% | Main actions, active state, selected path, focus. |
| Secondary or accent colors | 10% | Progress, success, XP, streaks, rewards. |

A single card should normally use no more than one strong semantic or brand color. For example, a lesson card can use primary for an active status, secondary for a completed status, or accent for an XP reward, but it should not use all three.

### Color Accessibility

| Requirement | Implementation rule |
| --- | --- |
| Normal text targets at least WCAG AA contrast. | Pair `textPrimary` and `textSecondary` with neutral surfaces. Check tinted containers before shipping. |
| Important text and buttons must not use low-contrast pastel combinations. | White text belongs on `primary`, `primaryDark`, `secondary`, `secondaryDark`, `error`, and other sufficiently dark colors only. |
| Disabled states must remain readable. | Use `disabledText` on `disabledBackground`; do not lower opacity until text becomes unclear. |
| Error and success states must include more than color. | Pair with labels, icons, validation messages, scores, or feedback text. |
| White text requires a dark enough background. | Do not use white text on `primaryLight`, `secondaryLight`, `accentLight`, or semantic backgrounds. |
| Secondary gray text on light tinted containers needs contrast review. | Prefer `textPrimary` or a dark container-specific text token for important labels. |

## Typography System

Use one primary font family throughout the application:

| Role | Family |
| --- | --- |
| Primary | `Inter` |
| Fallback 1 | `Roboto` |
| Fallback 2 | `SF Pro Text` |
| Fallback 3 | `Arial` |
| Generic fallback | `sans-serif` |

One primary font family keeps the app visually consistent, reduces text rendering drift between screens, supports performance by limiting font loading, and provides reliable Latin/Vietnamese readability when paired with the fallback stack.

Supported font weights:

| Weight | Numeric value | Usage |
| --- | --- | --- |
| Regular | 400 | Body text and long reading content. |
| Medium | 500 | Phonetics, metadata, compact labels. |
| SemiBold | 600 | Section headings, buttons, chips, emphasized labels. |
| Bold | 700 | Display, major headings, learning terms, scores, XP, streak values. |

Avoid weights above 700 unless a future brand asset requires it.

### Display Styles

| Token | Size | Line height | Weight | Letter spacing | Flutter token | Usage |
| --- | ---: | ---: | ---: | ---: | --- | --- |
| displayLarge | 40 | 48 | 700 | -0.8 | `AppTypography.displayLarge` | Onboarding hero, major achievement, rare celebratory screen. |
| displayMedium | 36 | 44 | 700 | -0.6 | `AppTypography.displayMedium` | Onboarding hero, large result state, achievement screen. |
| displaySmall | 32 | 40 | 700 | -0.4 | `AppTypography.displaySmall` | Compact hero, pronunciation score header, major empty state. |

Use display styles only for onboarding, major achievements, or hero sections.

### Heading Styles

| Token | Size | Line height | Weight | Letter spacing | Flutter token | Usage |
| --- | ---: | ---: | ---: | ---: | --- | --- |
| heading1 | 28 | 36 | 700 | 0 | `AppTypography.heading1` | Screen title on content-heavy screens. |
| heading2 | 24 | 32 | 700 | 0 | `AppTypography.heading2` | Section hero, lesson title, modal title. |
| heading3 | 20 | 28 | 600 | 0 | `AppTypography.heading3` | Section title, card title, form title. |
| heading4 | 18 | 26 | 600 | 0 | `AppTypography.heading4` | App bar title, compact section header, list group heading. |

### Body Styles

| Token | Size | Line height | Weight | Letter spacing | Flutter token | Usage |
| --- | ---: | ---: | ---: | ---: | --- | --- |
| bodyLarge | 16 | 24 | 400 | 0 | `AppTypography.bodyLarge` | Primary body copy, input text, important learning instructions. |
| bodyMedium | 14 | 22 | 400 | 0 | `AppTypography.bodyMedium` | Secondary body copy, card metadata, helper text. |
| bodySmall | 12 | 18 | 400 | 0 | `AppTypography.bodySmall` | Captions, timestamps, low-emphasis metadata. |

### Label Styles

| Token | Size | Line height | Weight | Letter spacing | Flutter token | Usage |
| --- | ---: | ---: | ---: | ---: | --- | --- |
| labelLarge | 16 | 22 | 600 | 0 | `AppTypography.labelLarge` | Large button labels, important chips, primary tabs. |
| labelMedium | 14 | 20 | 600 | 0 | `AppTypography.labelMedium` | Medium buttons, input labels, filter chips, list actions. |
| labelSmall | 12 | 16 | 500 | 0 | `AppTypography.labelSmall` | Bottom navigation labels, badges, compact chips. |

### Special Learning Styles

| Token | Size | Line height | Weight | Flutter token | Usage |
| --- | ---: | ---: | ---: | --- | --- |
| vocabularyWord | 24 | 32 | 700 | `AppLearningTypography.vocabularyWord` | Main English word on vocabulary cards and word detail screens. |
| phoneticText | 16 | 24 | 500 | `AppLearningTypography.phoneticText` | Phonetic transcription and pronunciation hints. Do not use italics for long phonetic content. |
| exampleSentence | 16 | 26 | 400 | `AppLearningTypography.exampleSentence` | Example sentences and short reading passages. |
| pronunciationScore | 32 | 40 | 700 | `AppLearningTypography.pronunciationScore` | Pronunciation result score and large feedback number. |
| xpValue | 18 | 24 | 700 | `AppLearningTypography.xpValue` | XP values in reward, summary, and progress components. |
| streakValue | 18 | 24 | 700 | `AppLearningTypography.streakValue` | Streak count in home, progress, and reward components. |

### Typography Rules

| Rule | Required behavior |
| --- | --- |
| Body text is generally not smaller than 14 logical pixels. | Use `bodyMedium` or larger for readable content. |
| Text essential to learning is not smaller than 16 logical pixels. | Use `bodyLarge`, `exampleSentence`, `phoneticText`, or larger. |
| Button labels use 14 or 16 logical pixels. | Use `labelMedium` or `labelLarge`. |
| Bottom navigation labels use 12 logical pixels. | Use `labelSmall`. |
| Long paragraphs use line height between 1.4 and 1.6. | Use body and example sentence tokens. |
| Avoid center-aligned paragraphs longer than two lines. | Use left alignment for explanations, examples, and instructions. |
| Do not scale text using arbitrary multiplication inside widgets. | Respect `MediaQuery.textScaler` and token sizes. |
| Respect system text scaling. | Prevent overflow with layout, wrapping, scrolling, and constraints, not by disabling accessibility. |

## Spacing System

Use an 8-point spacing system with 4-point intermediate values.

| Token | Value | Flutter token |
| --- | ---: | --- |
| space0 | 0 | `AppSpacing.space0` |
| space1 | 4 | `AppSpacing.space1` |
| space2 | 8 | `AppSpacing.space2` |
| space3 | 12 | `AppSpacing.space3` |
| space4 | 16 | `AppSpacing.space4` |
| space5 | 20 | `AppSpacing.space5` |
| space6 | 24 | `AppSpacing.space6` |
| space8 | 32 | `AppSpacing.space8` |
| space10 | 40 | `AppSpacing.space10` |
| space12 | 48 | `AppSpacing.space12` |
| space16 | 64 | `AppSpacing.space16` |
| space20 | 80 | `AppSpacing.space20` |

### Spacing Usage

| Value | Usage |
| ---: | --- |
| 4 | Icon and small label gap. |
| 8 | Tightly related elements. |
| 12 | Internal compact content gap. |
| 16 | Default component padding and form field gap. |
| 20 | Comfortable card padding. |
| 24 | Section spacing and page padding on large phones. |
| 32 | Major section spacing and wide layout column gap. |
| 40-48 | Hero, onboarding, or major result spacing. |
| 64-80 | Large-screen separation. |

### Screen Padding

| Width range | Horizontal padding | Flutter token |
| --- | ---: | --- |
| Small phone below 360 | 16 | `AppSpacing.screenPaddingSmall` |
| Standard phone 360-399 | 20 | `AppSpacing.screenPadding` |
| Large phone/tablet 400 and above | 24 | `AppSpacing.screenPaddingLarge` |
| Maximum readable content width | 720 | `ContentConstraints.readableMaxWidth` |

Feature widgets must not invent arbitrary spacing values such as 13, 17, 19, 23, or 27 unless a documented visual reason is added to this file first.

## Border Radius System

| Token | Value | Flutter token | Usage |
| --- | ---: | --- | --- |
| radiusNone | 0 | `AppRadius.none` | Full-bleed edges and square separators. |
| radiusSmall | 8 | `AppRadius.small` | Small chips, compact controls, small media thumbnails. |
| radiusMedium | 12 | `AppRadius.medium` | Text fields, compact buttons, small cards. |
| radiusLarge | 16 | `AppRadius.large` | Standard cards and primary buttons. |
| radiusXLarge | 20 | `AppRadius.xLarge` | Learning cards and large content cards. |
| radius2XLarge | 24 | `AppRadius.x2Large` | Modal sheets, dialogs, navigation container. |
| radius3XLarge | 28 | `AppRadius.x3Large` | Large bottom sheets and prominent navigation container. |
| radiusPill | 999 | `AppRadius.pill` | Chips, pills, badges, progress labels. |

Recommended usage:

| Component | Radius token |
| --- | --- |
| Chips | `radiusPill` |
| Text fields | `radiusMedium` or `radiusLarge` |
| Buttons | `radiusMedium` or `radiusLarge` |
| Standard cards | `radiusLarge` |
| Learning cards | `radiusXLarge` |
| Modal bottom sheets | `radius2XLarge` or `radius3XLarge` |
| Dialogs | `radiusXLarge` or `radius2XLarge` |
| Profile avatar | Circular |
| Bottom navigation container | `radius2XLarge` or `radius3XLarge` |

The same component type must always use the same radius token.

## Elevation and Shadow System

Use subtle neutral shadows. Prefer borders plus shadow when separation is needed.

| Token | Use | Flutter BoxShadow |
| --- | --- | --- |
| elevation0 | No shadow | Empty list `[]` |
| elevation1 | Very subtle card separation | Color `#101828` at 6% opacity, blur 8, offset `(0, 2)` |
| elevation2 | Floating control or navigation bar | Color `#101828` at 8% opacity, blur 16, offset `(0, 6)` |
| elevation3 | Dialog or modal | Color `#101828` at 12% opacity, blur 24, offset `(0, 10)` |
| elevation4 | Important overlay only | Color `#101828` at 16% opacity, blur 32, offset `(0, 16)` |

Rules:

| Rule | Required behavior |
| --- | --- |
| Do not combine strong shadows with thick borders. | Use a 1 px border with `elevation1`, or no border with higher overlays. |
| Prefer border plus subtle shadow. | Standard cards use `BorderSide(AppColors.border)` and `elevation0` or `elevation1`. |
| Do not use black shadows with high opacity. | Shadows are neutral `#101828` at documented opacity only. |
| Avoid shadows on every card. | Use shadows for hierarchy, not decoration. |

## Icon System

| Token | Value | Flutter token | Usage |
| --- | ---: | --- | --- |
| iconXS | 16 | `AppIconSize.xs` | Inline status icons, tiny metadata. |
| iconSmall | 20 | `AppIconSize.small` | Small actions, chips, compact rows. |
| iconMedium | 24 | `AppIconSize.medium` | Standard navigation and action icons. |
| iconLarge | 32 | `AppIconSize.large` | Feature icons and card icons. |
| iconXLarge | 40 | `AppIconSize.xLarge` | Empty state or profile action icons. |
| iconHero | 48 or 64 | `AppIconSize.heroSmall`, `AppIconSize.heroLarge` | Empty-state illustrations and onboarding support. |

Rules:

| Rule | Required behavior |
| --- | --- |
| Standard navigation and action icon | 24 logical pixels. |
| Small inline icon | 16 or 20 logical pixels. |
| Feature icon | 32 logical pixels. |
| Empty-state illustration icon | 48 or 64 logical pixels. |
| Icon family | Use one icon family consistently. Material Symbols or Flutter Material icons are acceptable; do not mix unrelated visual styles on one screen. |
| Inactive state | Prefer outlined icons. |
| Active state | Prefer filled icons when available, or primary-colored outlined icon with active label. |
| Tappable icons | Minimum 44 x 44 touch target. |

## Button System

### Button Sizes

| Size | Height | Horizontal padding | Typography | Radius |
| --- | ---: | ---: | --- | --- |
| Large | 52 | 24 | `labelLarge` | `radiusLarge` |
| Medium | 48 | 20 | `labelMedium` or `labelLarge` | `radiusLarge` |
| Small | 40 | 16 | `labelMedium` | `radiusMedium` |
| Icon-only | Minimum 44 x 44 | 0 | Icon only | `radiusMedium` or circular |

### Button Variants

| Variant | Background | Foreground | Border | Height | Radius | Typography | Usage |
| --- | --- | --- | --- | ---: | --- | --- | --- |
| Primary button | `primary` | `onPrimary` | None | 52 | `radiusLarge` | `labelLarge` | Main CTA such as Continue, Start lesson, Record result. |
| Secondary button | `primaryLight` | `primaryDark` | Optional `primary` at 20% opacity | 48 or 52 | `radiusLarge` | `labelLarge` | Secondary but important action such as Review, Practice again. |
| Tertiary/text button | Transparent | `primaryDark` | None | 40 or intrinsic with 44 touch target | `radiusMedium` | `labelMedium` | Low-emphasis action such as Skip or Edit. |
| Destructive button | `error` | `#FFFFFF` | None | 48 or 52 | `radiusLarge` | `labelLarge` | Delete account, reset progress, remove saved item. |
| Icon button | Transparent or `surfaceVariant` | `textPrimary` or semantic color | Optional `border` | Minimum 44 x 44 | `radiusMedium` or circular | Icon token | Audio playback, favorite, password visibility, close. |
| Floating action button | `primary` | `onPrimary` | None | 56 x 56 | Circular or `radiusLarge` | Icon token | High-priority contextual action. |
| Gamification/reward button | `accentLight` | `accentDark` | Optional `accent` at 24% opacity | 48 | `radiusLarge` | `labelMedium` | Claim XP, view badge, continue streak. |

### Button States

| State | Required behavior |
| --- | --- |
| Disabled | Use `disabledBackground` and `disabledText`. No action. Keep label readable. |
| Loading | Keep original button width and height. Replace leading icon or label area with spinner only when layout remains stable. Disable repeated taps. |
| Pressed | Use darker background for filled buttons or 8% overlay for light/outlined/text buttons. |
| Focused | Use a visible 2 px focus indicator in `primary` or `primaryDark`, outside the component when possible. |

Rules:

| Rule | Required behavior |
| --- | --- |
| One primary action per screen section. | A lesson task can have one primary Continue or Check button. |
| Do not place two equally strong primary buttons side by side. | Pair primary with secondary or text action. |
| Loading buttons keep width. | Do not let button text disappear and shrink the layout. |
| Disable repeated taps while an operation is in progress. | Loading state prevents duplicate submissions. |

## Input System

### Text Field Defaults

| Property | Token or value |
| --- | --- |
| Default height | At least 52 |
| Radius | `radiusMedium` 12 or `radiusLarge` 16 |
| Horizontal padding | `space4` 16 |
| Label style | `labelMedium` |
| Input style | `bodyLarge` |
| Helper/error style | `bodySmall` |
| Default border | `neutral300` |
| Focused border | `primary` |
| Error border | `error` |
| Background | `surface` |
| Disabled background | `neutral100` |

Labels must remain visible. Placeholders must not replace field labels for important forms.

### Input Types

| Input type | Required design |
| --- | --- |
| Email input | Visible label, email keyboard, autofill hint, validation message below, focused border in `primary`. |
| Password input | Visible label, hide/show icon button with semantic label, helper/error text, no password text in logs. |
| Search input | Leading search icon, 52 height, optional clear icon, `surface` background, `radiusLarge`. |
| OTP input | 6 fixed cells or one grouped field, 52 minimum height, numeric keyboard, visible error text, focus indicator. |
| Pronunciation text input | Large readable text, microphone action, clear recording status, transcript support. |
| Long writing answer input | Minimum 120 height, `bodyLarge`, visible label, character or word-count feedback when relevant. |
| Dropdown/select | Visible label, 52 minimum height, chevron icon, selected value in `bodyLarge`. |
| Date picker field | Visible label, calendar icon, formatted date value, clear error text. |

## Card System

### Card Variants

| Variant | Background | Radius | Padding | Border | Shadow | Usage |
| --- | --- | --- | --- | --- | --- | --- |
| Standard content card | `surface` | `radiusLarge` or `radiusXLarge` | `space4` or `space5` | `border` | `elevation0` or `elevation1` | Generic content and grouped actions. |
| Lesson card | `surface` by default | `radiusXLarge` | `space4` or `space5` | `border` | `elevation0` or `elevation1` | Lesson list, current lesson, lesson status. |
| Progress card | `surface` | `radiusXLarge` | `space5` | `border` | `elevation0` | Streak, XP, weekly progress, goals. |
| Vocabulary card | `surface` | `radiusXLarge` | `space5` | `border` | `elevation0` or `elevation1` | Word, phonetics, meaning, examples. |
| Pronunciation result card | `surface` or semantic background | `radiusXLarge` | `space5` | `border` | `elevation1` | Score, status label, advice, replay action. |
| Achievement card | `accentLight` or `surface` | `radiusXLarge` | `space5` | `accent` at 24% opacity | `elevation0` or `elevation1` | Badge and reward display. |
| Premium card | `primaryLight` or `accentLight` | `radiusXLarge` | `space5` | Brand border at 20% opacity | `elevation1` | Premium highlight without excessive gradients. |
| Error/warning card | `errorBackground` or `warningBackground` | `radiusLarge` | `space4` | Matching semantic border at 24% opacity | `elevation0` | Inline alerts and blocked states. |

### Lesson Card Rules

| Property | Required behavior |
| --- | --- |
| Minimum touch height | 72 |
| Content | Show title, subtitle, progress, and action clearly. |
| Status indicator | Use icon, label, and color. |
| Completed state | Use `secondaryLight` and `secondaryDark` text/icon. |
| Locked state | Use `neutral100`, `disabledText`, lock icon, and short label. |
| Active state | May use `primaryLight`, `primaryDark`, and progress indicator. |
| Strong color | Do not color the entire card with highly saturated colors. |

## Navigation System

### Bottom Navigation

| Property | Value |
| --- | --- |
| Height | Approximately 72-80 including safe area |
| Icon size | 24 |
| Label size | 12 (`labelSmall`) |
| Active color | `primary` |
| Inactive color | `neutral500` |
| Background | `surface` |
| Separator | `border` or `elevation1` |
| Main destinations | Maximum 5 |

Current app destinations are Home, Learning, Practice, Profile, and Settings. A later progress destination should replace or be nested under an existing tab unless the product navigation is restructured, because bottom navigation should remain at five destinations or fewer.

### App Bar

| Property | Value |
| --- | --- |
| Toolbar height | 56 |
| Title style | `heading4` or `heading3` |
| Back icon target | At least 44 x 44 |
| Background | `appBackground` or `surface` |
| Elevation | `elevation0`; add border for separation when content scrolls under it |

Avoid oversized app bars on content-heavy learning screens.

### Back Navigation

Use platform-standard back behavior. Back icons must have semantic labels and a 44 x 44 minimum target. Do not use a custom close/back icon style unless it is added to the icon system.

### Nested Navigation

Use `go_router` shell routes for persistent primary destinations. Child flows such as lesson detail, pronunciation review, vocabulary detail, and achievement detail should stay inside the owning tab stack.

### Tab Navigation

Use tabs for parallel views inside one feature, such as vocabulary categories or progress periods. Tab labels use `labelMedium` or `labelSmall`; active indicator uses `primary`.

### Route Transitions

Use standard Material route transitions by default. Use subtle fade/slide transitions for onboarding or lesson step transitions only when the motion helps orientation. Do not delay navigation for decorative animation.

## Responsive Design

Nexlingo uses Flutter-native layout primitives: `LayoutBuilder`, `MediaQuery`, `ResponsiveBuilder`, constraints, `Flexible`, `Expanded`, `Wrap`, `SafeArea`, and scroll views. Do not blindly scale every number with `ScreenUtil`.

### Responsive Ranges

| Width | Screen padding | Grid columns | Max content width | Card behavior | Dialog width | Illustration size | Typography |
| --- | ---: | ---: | ---: | --- | ---: | ---: | --- |
| Below 360 | 16 | 1 | Available width | Single column, compact padding, wrap actions | Full width minus 32 | 160-200 | Keep core token sizes; reduce display usage. |
| 360-399 | 20 | 1 | Available width | Single column, default padding | Full width minus 40 | 180-220 | Use normal token sizes. |
| 400-599 | 24 | 1 or 2 for compact cards | 560 | Single column for forms, optional two-column chips | Full width minus 48 | 200-260 | Use normal token sizes. |
| 600 and above | 24 | 2 or 3 depending content | 720 readable, 1180 page shell | Multi-column allowed when content remains readable | 420-560 | 240-360 | Use normal token sizes; display styles only for hero/result. |

### Responsive Rules

| Rule | Required behavior |
| --- | --- |
| Do not blindly scale every number using ScreenUtil. | Core typography, radii, icon sizes, and touch targets stay stable. |
| Use logical pixels for core typography and touch targets. | Keep reading and tapping predictable. |
| Use LayoutBuilder and constraints for layout changes. | Layout reacts to available width, not device names. |
| Use flexible widgets and wrapping. | Chips, actions, and localized labels wrap instead of overflowing. |
| Avoid fixed heights for text-heavy cards. | Use minimum heights and allow content to grow. |
| Support text scaling without overflow. | Test with large text and Vietnamese strings. |
| Use SafeArea around system UI. | Apply at page boundaries and main shells. |
| Test Android gesture navigation and three-button navigation. | Bottom actions and navigation bars must remain reachable. |
| Test small devices and large phones. | Include below 360 and 600+ widths in UI review. |

### Stable vs Adaptive Values

| Generally stable | May adapt |
| --- | --- |
| Minimum touch targets | Screen padding |
| Core font sizes | Grid columns |
| Border radii | Illustration size |
| Icon sizes | Maximum content width |
| Input height | Section spacing |
| Button height | Modal width |

## Learning-Specific UI Rules

### Pronunciation Screen

| Area | Rule |
| --- | --- |
| Current sentence | Highly readable, at least `bodyLarge`, preferably `exampleSentence` or larger. Keep line height 1.4-1.6. |
| Word evaluation | Individual words may use pronunciation colors, but each state must also include a label, icon, underline style, or score. |
| Feedback | Include score, label, and actionable advice such as "Round your lips for /w/". |
| Recording button | Visually dominant, primary or record-specific treatment, minimum 56 touch size for main action. |
| Recording state | Obvious through label, timer, icon, and motion; do not rely on red color alone. |
| Phoneme correctness | Use more than color: underline style, sound label, tooltip, score, or advice. |
| Waveform and timer | Support recording confidence without distracting from the sentence. Keep waveform low contrast unless recording. |

### Vocabulary Screen

| Area | Rule |
| --- | --- |
| English word | Strongest visual element, use `vocabularyWord`. |
| Phonetic transcription | Secondary, use `phoneticText`, with accessible contrast. |
| Meaning and example | Clear separation with spacing, divider, or section header. |
| Audio playback | Easy to reach, 44 x 44 minimum target, semantic label. |
| Saved/favorite state | Visible through icon state and label or tooltip. |
| Category and level | Use subtle chips with `radiusPill`, `labelSmall`, and neutral or primary-light backgrounds. |

### Lesson Screen

| Area | Rule |
| --- | --- |
| Progress | Show at the top with readable value and progress indicator. |
| Task focus | Keep one main task per screen. |
| Answer feedback | Clear correct/incorrect state with message, icon, and stable layout. |
| Options | Avoid too many visible options at once; use grouping or progressive reveal if needed. |
| Continue button | Predictable position, usually bottom area with SafeArea support. |
| Feedback layout | Correct/incorrect feedback must not shift the layout aggressively. Reserve space when possible. |

### Home Screen

| Area | Rule |
| --- | --- |
| Today goal | Show today's learning goal clearly. |
| Primary action | "Continue Learning" is the main action. |
| Streak and XP | Supporting information, not competing primary content. |
| Dashboard density | Avoid too many cards. The next action has priority over statistics. |
| Personalization | Show level, goal, or recommendation when available. |

### Progress Screen

| Area | Rule |
| --- | --- |
| Charts | Use sparingly. Each chart must answer a user question. |
| Readable values | Always accompany charts with values, labels, and time period. |
| Semantic colors | Use consistent success, warning, info, and accent colors. |
| Decorative charts | Avoid charts that do not drive a decision or next action. |
| Achievements | Use accent sparingly and keep badges readable. |

## Animation and Motion

| Token | Duration | Flutter token | Usage |
| --- | --- | --- | --- |
| Fast | 120-160 ms | `AppMotion.fast` | Button state, small fades, pressed feedback. |
| Standard | 200-250 ms | `AppMotion.standard` | Page control, progress update, card expansion. |
| Slow | 300-400 ms | `AppMotion.slow` | Success feedback, achievement reveal, modal entrance. |

Recommended easing:

| Token | Curve |
| --- | --- |
| easeOut | `Curves.easeOutCubic` |
| easeInOut | `Curves.easeInOutCubic` |

Rules:

| Rule | Required behavior |
| --- | --- |
| Use subtle motion for page transitions, button state, progress, and success feedback. | Motion should explain change or reward completion. |
| Avoid animations longer than 500 ms for normal interactions. | Long animations are reserved for rare celebrations. |
| Avoid repeated looping animation on learning screens. | Recording indicators may pulse subtly while recording. |
| Respect reduced motion settings where possible. | Disable decorative motion and keep essential state changes instant or brief. |
| Do not delay navigation for decorative animations. | User action takes priority. |

## Accessibility

| Requirement | Implementation rule |
| --- | --- |
| Minimum interactive target | 44 x 44; prefer 48 x 48 for important controls. |
| Screen readers | Add semantic labels to icons, recording controls, score summaries, and custom-painted visuals. |
| Color-only status | Forbidden. Pair color with label, icon, score, or pattern. |
| Dynamic text scaling | Support it. Do not disable text scaling globally. |
| Focus order | Logical top-to-bottom, primary task before secondary actions. |
| Visible focus state | Use primary focus ring or Material focus styling. |
| Error messages | Specific, readable, and placed near the field or action. |
| Inputs | Avoid placeholder-only labels. Important forms keep visible labels. |
| Audio/video learning | Captions and transcripts should be available for learning content. |
| Localization | Vietnamese labels may be longer; layouts must wrap or scroll. |

## Flutter Implementation Mapping

Recommended structure:

```text
lib/
  app/
    theme/
      app_colors.dart
      app_typography.dart
      app_spacing.dart
      app_radius.dart
      app_shadows.dart
      app_icon_sizes.dart
      app_theme.dart
      app_theme_extension.dart
  shared/
    widgets/
      app_button.dart
      app_text_field.dart
      app_card.dart
      app_scaffold.dart
      app_loading.dart
      app_error_view.dart
      app_empty_view.dart
```

The current project stores tokens under `lib/design_system/foundations/` and themes under `lib/design_system/theme/`. Either keep that existing folder or migrate to `lib/app/theme/`, but do not split token ownership across both locations.

### File Responsibilities

| File | Responsibility |
| --- | --- |
| `app_colors.dart` | Primitive colors, semantic colors, neutral roles, pronunciation colors, and Material role constants. |
| `app_typography.dart` | Inter font family, fallback stack, Material `TextTheme`, and learning-specific text styles. |
| `app_spacing.dart` | Spacing scale, screen padding constants, and layout gap helpers. |
| `app_radius.dart` | Radius constants and helper `BorderRadius` values. |
| `app_shadows.dart` | Shadow/elevation tokens as reusable `BoxShadow` lists. |
| `app_icon_sizes.dart` | Icon size constants and minimum touch target constants. |
| `app_theme.dart` | `ThemeData`, `ColorScheme`, `TextTheme`, component theme wiring, light/dark mode. |
| `app_theme_extension.dart` | `ThemeExtension` classes for custom colors, learning styles, shadows, motion, and pronunciation colors. |
| `app_button.dart` | Shared button variants and loading/disabled behavior. |
| `app_text_field.dart` | Shared input styling and common field variants. |
| `app_card.dart` | Shared standard, lesson, progress, vocabulary, and feedback card containers. |
| `app_scaffold.dart` | SafeArea, page padding, max width, keyboard-aware layout, and common scroll behavior. |
| `app_loading.dart` | Loading indicators with stable layout and semantic labels. |
| `app_error_view.dart` | Inline and full-screen error states with retry actions. |
| `app_empty_view.dart` | Empty states with icon, title, message, and optional action. |

### Token Naming Recommendations

Use these names:

| Token family | Example names |
| --- | --- |
| Colors | `AppColors.primary`, `AppColors.secondary`, `AppColors.accent`, `AppColors.textPrimary` |
| Spacing | `AppSpacing.space4`, `AppSpacing.space6`, `AppSpacing.screenPadding` |
| Radius | `AppRadius.large`, `AppRadius.xLarge`, `AppRadius.pill` |
| Icons | `AppIconSize.medium`, `AppIconSize.heroLarge`, `AppIconSize.touchTarget` |
| Typography | `AppTypography.heading2`, `AppTypography.bodyLarge`, `AppLearningTypography.vocabularyWord` |
| Shadows | `AppShadows.elevation1`, `AppShadows.elevation2` |
| Motion | `AppMotion.standard`, `AppMotion.easeOut` |

Feature widgets must not access raw hexadecimal colors directly.

Use:

```dart
AppColors.primary
AppSpacing.space4
AppRadius.large
AppIconSize.medium
Theme.of(context).textTheme.bodyLarge
context.appTheme.pronunciation.excellent
```

Do not use:

```dart
const Color(0xFF5B5FEF)
EdgeInsets.all(17)
BorderRadius.circular(18)
TextStyle(fontSize: 15)
Icon(Icons.star, size: 23)
```

Recommended Flutter structures:

| Structure | Required use |
| --- | --- |
| `ThemeData` | Wires global Material behavior, component themes, and Material 3. |
| `ColorScheme` | Maps brand and neutral roles to Material components. |
| `TextTheme` | Maps documented typography to Material text roles. |
| `ThemeExtension` | Stores custom learning colors, pronunciation colors, shadows, radii, spacing, and motion when not represented by Material tokens. |
| Immutable token classes | Use `abstract final class` or immutable extension classes. |
| `const` values | Prefer `const` for tokens and pure visual values. |

## Material 3 Mapping

### ColorScheme Mapping

| Material 3 field | Nexlingo token | Hex |
| --- | --- | --- |
| `primary` | `AppColors.primary` | `#5B5FEF` |
| `onPrimary` | `AppColors.onPrimary` | `#FFFFFF` |
| `primaryContainer` | `AppColors.primaryLight` | `#EEF0FF` |
| `onPrimaryContainer` | `AppColors.onPrimaryContainer` | `#30349F` |
| `secondary` | `AppColors.secondary` | `#25B99A` |
| `onSecondary` | `AppColors.onSecondary` | `#FFFFFF` |
| `secondaryContainer` | `AppColors.secondaryLight` | `#E7F8F3` |
| `onSecondaryContainer` | `AppColors.secondaryDark` | `#168E77` |
| `error` | `AppColors.error` | `#E5484D` |
| `onError` | `AppColors.neutral0` | `#FFFFFF` |
| `errorContainer` | `AppColors.errorBackground` | `#FDECEC` |
| `onErrorContainer` | `AppColors.error` | `#E5484D` |
| `surface` | `AppColors.surface` | `#FFFFFF` |
| `onSurface` | `AppColors.textPrimary` | `#1D2939` |
| `surfaceContainerLowest` | `AppColors.neutral0` | `#FFFFFF` |
| `surfaceContainerLow` | `AppColors.neutral25` | `#FCFCFD` |
| `surfaceContainer` | `AppColors.neutral50` | `#F8F9FC` |
| `surfaceContainerHigh` | `AppColors.neutral100` | `#F1F3F9` |
| `outline` | `AppColors.neutral300` | `#D0D5DD` |
| `outlineVariant` | `AppColors.neutral200` | `#E4E7EC` |

### TextTheme Mapping

| Flutter TextTheme role | Nexlingo typography token |
| --- | --- |
| `displayLarge` | `displayLarge` |
| `displayMedium` | `displayMedium` |
| `displaySmall` | `displaySmall` |
| `headlineLarge` | `heading1` |
| `headlineMedium` | `heading2` |
| `headlineSmall` | `heading3` |
| `titleLarge` | `heading4` |
| `titleMedium` | `labelLarge` or compact section title |
| `titleSmall` | `labelMedium` |
| `bodyLarge` | `bodyLarge` |
| `bodyMedium` | `bodyMedium` |
| `bodySmall` | `bodySmall` |
| `labelLarge` | `labelLarge` |
| `labelMedium` | `labelMedium` |
| `labelSmall` | `labelSmall` |

Custom learning styles should live outside `TextTheme` in `AppLearningTypography` or a `ThemeExtension`, because Material's `TextTheme` does not have named slots for `vocabularyWord`, `phoneticText`, `exampleSentence`, `pronunciationScore`, `xpValue`, and `streakValue`.

## Component Usage Examples

| Scenario | Use | Avoid |
| --- | --- | --- |
| Home primary action | Large primary button: `primary`, `onPrimary`, height 52, `radiusLarge`, `labelLarge`. | A custom `Container` button with a raw blue color and 14 px text. |
| Completed lesson | Lesson card with `secondaryLight`, `secondaryDark` status label, check icon, progress text. | Full saturated green card with no label. |
| Incorrect answer | Error card using `errorBackground`, `error`, error icon, explanation, and stable Continue button. | Red text alone below the answer. |
| Streak reward | Small reward card with `accentLight`, `accentDark`, `streakValue`, and one badge icon. | Multiple gradients, confetti loops, and competing accent buttons. |
| Pronunciation word result | Colored underline plus status label, score, and icon. | Word colored red/green without explanation. |

## UI Review Checklist

Use this checklist before merging any UI pull request:

- [ ] No hardcoded colors in feature widgets.
- [ ] No arbitrary font sizes in feature widgets.
- [ ] No arbitrary spacing values in feature widgets.
- [ ] No arbitrary border radii in feature widgets.
- [ ] Correct design token usage for colors, typography, spacing, radius, icon size, shadow, and motion.
- [ ] Text contrast reviewed against WCAG AA targets.
- [ ] Semantic colors are used consistently and not as decoration.
- [ ] Error and success states include more than color.
- [ ] Responsive on widths below 360, 360-399, 400-599, and 600+.
- [ ] No overflow at large text scale.
- [ ] SafeArea is handled around system UI and bottom actions.
- [ ] Loading states are implemented and prevent repeated taps.
- [ ] Empty states are implemented where content may be absent.
- [ ] Error states are implemented with retry or recovery path.
- [ ] Disabled states are implemented and readable.
- [ ] Touch targets are at least 44 x 44.
- [ ] Dark mode readiness reviewed.
- [ ] Localization readiness reviewed for English and Vietnamese.
- [ ] Radius usage is consistent for each component type.
- [ ] Icon style is consistent on each screen.
- [ ] Primary action is clear.
- [ ] No duplicate custom components when a shared component exists.
- [ ] Screenshot compared with approved design.

## Recommended Next Implementation Step

Refactor the existing `lib/design_system/` foundation to match this document before building new learning screens. Start with tokens and theme wiring, then update shared components, then migrate auth/onboarding, then implement home, lesson, pronunciation, vocabulary, progress, and profile surfaces using the shared components.

Future files or refactors to enforce this system:

| Create or refactor | Purpose |
| --- | --- |
| `lib/design_system/foundations/app_colors.dart` | Replace teal/ink primitives with full brand, neutral, semantic, and pronunciation token sets. |
| `lib/design_system/foundations/app_typography.dart` | Add Inter, exact typography scale, and learning-specific styles. |
| `lib/design_system/foundations/app_spacing.dart` | Replace abbreviated spacing with `space0` through `space20` and screen padding tokens. |
| `lib/design_system/foundations/app_radius.dart` | Replace 6/8/12-only radii with the full radius system. |
| `lib/design_system/foundations/app_shadows.dart` | Add elevation shadow tokens. |
| `lib/design_system/foundations/app_icon_sizes.dart` | Add icon and touch-target tokens. |
| `lib/design_system/foundations/app_motion.dart` | Add motion duration and curve tokens. |
| `lib/design_system/theme/app_theme.dart` | Map the new palette to Material 3 and component themes. |
| `lib/design_system/theme/app_theme_extensions.dart` | Extend custom learning, pronunciation, shadow, and motion theme access. |
| `lib/shared/widgets/app_button.dart` | Centralize button variants and loading state. |
| `lib/shared/widgets/app_text_field.dart` | Centralize text field variants. |
| `lib/shared/widgets/app_card.dart` | Centralize card variants. |
| `lib/shared/widgets/app_scaffold.dart` | Centralize page padding, SafeArea, keyboard handling, and max widths. |
| `lib/features/home/presentation/home_page.dart` | Replace placeholder with goal, continue learning, streak, and XP surface. |
| `lib/features/learning/presentation/learning_page.dart` | Replace placeholder with lesson path components. |
| `lib/features/practice/presentation/practice_page.dart` | Replace placeholder with pronunciation/speaking entry points. |
| `lib/features/profile/presentation/profile_page.dart` | Expand profile, achievements, and preferences using documented cards. |
| Progress feature route/screen | Add progress tracking if it becomes a primary product area. |
