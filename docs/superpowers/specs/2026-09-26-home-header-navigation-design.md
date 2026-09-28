# Fixed Home Header And Quiet Tabs

Approved by the user's explicit September 26 request. Current branch and global
design WIP stay unchanged. No applicable installed Superpowers/UX specialist;
use repository UX principles, current tokens and native Material components.

## Screen Contract

Home is a summary/learning entry surface. Move the compact NexLingo name outside
the content scroll, followed in the same row by Pro and existing notifications.
Remove daily header copy, personal greeting and Profile shortcut. The Pro action
pushes the existing `/premium` page; Back returns to the retained Home scroll and
mascot. Notifications remain honestly unavailable, with existing tooltip. No new
inbox, subscription claim, payment behavior, stats logic or backend request.

Home loading/partial failure/refresh and root-tab lifecycle remain unchanged.
Header uses SafeArea, constrained width, natural text height and existing tokens.
Large text may wrap inside its row; action targets remain at least 48dp. Verify
320/360/390/430/tablet, EN/VI and text scale 1.0/1.3/1.6 with existing tests.

Regression review found the existing hero's 76dp bottom reservation overlaps a
wrapped CTA (8dp in the representative 320/1.0 real-Rive widget case). Scope includes
removing that fixed reservation: the mobile CTA lives below the copy/mascot Stack
and grows naturally. No content, responsive matrix or Rive lifecycle assertion is
removed; no fixed per-viewport exception or delay is introduced.

Bottom navigation retains the five destinations, selected semantics/icon/label,
focus order and touch targets. Remove selected capsule and touch ripple/highlight/
hover paint, not keyboard focus feedback or navigation behavior. Tablet rail is
outside this request. No global theme interaction change.

## Verification

Home/Rive/route regressions, shared tab pressed-pixel/semantics checks, formatter,
analyzer and diff check. Inspect a few real-font Home screenshots. No full suite,
APK, profile, device, commit/push/merge or unrelated refactoring.
