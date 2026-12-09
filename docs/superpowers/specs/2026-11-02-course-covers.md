# My Classes Course Covers

Approved scope: user's supplied prompt and screenshot. Redesign only list items
in My Classes; preserve its artistic AppBar, route, course fetching, pagination,
refresh, empty/loading/banner/retry states. Do not add background filler artwork,
course progress or fake metadata. Home and Class details remain unchanged.

Journey: My Classes -> existing course detail -> Back refreshes the existing
list. Card shows cover, optional CEFR badge, real title, optional teacher and
available dates; the entire card opens the existing course route. White/dark
theme surface, subtle existing interactive card elevation, readable hierarchy.
Small large-text layouts keep cover/title together with metadata below.
Latest follow-up approved by user: place the CEFR badge over the bottom-left
corner of the cover, inset 6px. Use dd/MM/yyyy dates separated by " - " in these
list cards only; keep other screens' date formatting unchanged.

Verified StudentCourse has id/name/active/teacherName/description/cefr/requiredPlan/
startDate/endDate. It has no category or cover. No reliable production-ID mapping
is available; do not invent one. Pure presentation CourseCoverResolver matches
whole normalized title phrases (case, Vietnamese accents, combining marks,
whitespace/punctuation). Exactly one category matches -> that asset; unknown or
ambiguous -> default. Never infer theme from CEFR or call a remote image service.

Six original imagegen covers: communication, travel, business, exam, beginner,
default. Export 800x600 WebP under assets/images/courses; bundled immutable
assets, display-size/DPR decode cap, BoxFit.cover and reserved dimensions. Real
fallback cover on asset failure; icon only if even the fallback cannot decode.
No UI text/logos in images. Keep asset generation separate from app runtime.

Check normalization/ambiguity, decode all assets, missing metadata, one/multiple
classes, Back/navigation, 320px/large text/dark layouts, current AppBar and no
changes to domain/backend contracts. No suitable installed specialist skill;
repository UX/design guidance governs. User explicitly requests implementation.
