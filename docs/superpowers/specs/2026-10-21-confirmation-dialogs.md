# Compact Confirmation Dialogs

Approved reference: leading semantic icon, left-aligned title and supporting
message, compact trailing actions with Cancel on the left and confirmation on
the right. Destructive confirmation uses a red outline and light red surface;
ordinary primary actions retain blue emphasis. No business flow changes.

## Scope And States

Update the existing NexLingoDialog used by logout, account/scenario deletion,
unsaved scenario changes, placement/IPA/vocabulary exits and upgrade prompts.
Add the missing scenario-discard explanation and explicit destructive semantics
for scenario deletion/discard. Preserve existing labels, typed results, barrier
policy, async spinner, repeat-tap guard, retry and route ownership.

Measure localized action labels at the actual text scale before choosing compact
layout. Short labels use a trailing row; labels that cannot fit compact buttons
retain the existing full-width stacked/equal-width wide layout and action order.
Preserve specialized Speaking sheets with long action labels. Scrolling, dark
theme, keyboard/Back behavior and 48dp touch targets remain supported.

## Plan And Verification

1. Refine shared dialog chrome/action sizing and add missing feature copy/icons.
2. Update shared and Profile tests for layout, destructive style and async locks;
   cover long labels, large text, both themes and typed results.
3. Generate localization, format and inspect scoped diff. Per user request do not
   run tests, analyzer or builds; no CI-pass or rendered-device claim.

No applicable Superpowers/UI specialist tool is installed in this session;
repository product/design rules and the supplied reference govern this change.

Implemented shared compact/fallback layout and localized scenario explanation.
Updated focused dialog/Profile assertions, including 320-800dp, scaled text,
dark theme, action order, semantic colors and preservation of long-label layouts.
Localization generation and scoped Dart formatting completed. Test/analyzer/
build execution and rendered review are intentionally not performed.
