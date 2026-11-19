# Course Curriculum Polish

## Approved Scope And Evidence

The user requests a more polished Course Detail curriculum and removal of the
duplicated Week label. The current header adds a localized Week badge beside
the unmodified backend title, which can already say Week 1 / Tuan 1.
Only presentation changes: published weeks, activity order, assignment/topic
and material destinations, access and separate online lessons stay unchanged.
No Superpowers skill is installed; use this spec/plan for the approved workflow.
UI/UX Pro Max Flutter guidance supports native constraints and large text.
The general UX searches had no verified hierarchy match; repository UX and
implemented tokens are the visual source of truth, not unrelated web results.

## Journey And Screen Contract

Courses -> authorized detail -> Course roadmap tab -> week -> existing
assignment/topic/material action -> native Back. No new progress or locks.

| State | Presentation / behavior |
| --- | --- |
| Week heading | Number marker, one week designation and backend title. When title already begins with Week/Tuan, do not add the designation a second time |
| Week context | Optional real goal/date range and count of visible non-live activities; no fabricated completion or current week |
| Activity | Compact framed item, type symbol/label, clear title, optional note/deadline and existing explicit actions |
| Missing assignment ID | Existing coming-soon state; no guessed destination |
| Missing actions | No empty footer or false interactive chevron |
| Attachments | Familiar paperclip icon buttons with localized tooltip/long-press label; keep the primary lesson/topic action prominent |
| Loading / warm refresh | Existing shared skeleton, retain loaded weeks during refresh |
| Empty / error / access | Existing localized empty, shared banner/retry and protected-content handling |
| Online lessons | Continue outside the tab; never duplicate or count them as curriculum items |
| Small / large text | Flexible rows, natural heights, wrapping actions and localized text; no clipped titles |

Use existing semantic colors, typography, spacing and standard card levels.
Week sections remain unframed; only individual activities are cards. No hero,
new asset, API, state machine, local grading, persistence or permission change.
There are no materially blocking unknowns for this visual-only update.

## Verification

Test duplicate-week headings in both languages, descriptive/long titles,
optional metadata, activity count excluding live, missing actions and IDs,
existing assignment/topic/material callbacks, dark/small/large-text renders.
Run affected course widget tests and scoped analyzer; no app build.
