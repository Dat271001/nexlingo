# Premium Seasonal Study Room

Generated with OpenAI's built-in image generation tool on 2026-10-14. Summer
is the base photograph-style generation; the other three are image edits of
that exact composition. No remote dependency, embedded text or UI.

Four 1536 x 1024 JPEGs, quality 90, mechanically encoded from generated PNGs.
Total about 1.45 MB (each 343-374 KB), replacing the earlier stylized PNG set.
Decode size is bounded to the actual cover width at device density, capped at
1536. Thumbnails are capped at 320. The previous scene stays while a replacement
decodes; only the active scene and normal Flutter image-cache entries are used.

| Asset | Original generated PNG |
| --- | --- |
| `summer.jpg` | `exec-a4775827-e507-4d69-af64-35d702899305.png` |
| `spring.jpg` | `exec-6fd82bbe-dd11-4b4c-956b-4b8c7258f18d.png` |
| `autumn.jpg` | `exec-c5e0e314-5abc-42ab-abca-71841545d557.png` |
| `winter.jpg` | `exec-3ca6f547-3f26-4bfa-a236-d7ad0d7533b9.png` |

The shared header uses BoxFit.cover, top-right alignment and a quiet left wall.
The shallow oak desk replaces the old oversized empty foreground. Runtime
ambience is separate from the assets and clips to conservative clear-glass
bounds in source pixels, avoiding window frames and the indoor plant/lamp.
Changing composition requires reviewing SeasonalAmbiencePainter.glass.

## Exact Prompts

### Summer

Use case: photorealistic-natural. Create one production mobile app header background bitmap, 1536x1024 landscape 3:2. An authentic premium editorial interior photograph of a cozy compact study room in SUMMER, not a 3D render. Camera at seated eye level looking straight toward the back wall and right window, natural 40mm lens, straight architectural verticals. Quiet pale cool-blue plaster wall occupies the left 38 percent, top-left clean low-detail space for real UI to be overlaid later. A single large white-framed rectangular window occupies the right 58 percent, starts near top edge and ends at 74 percent image height; two vertical panes, narrow center mullion, NO horizontal crossbars. Fine realistic tree leaves and soft clear blue sky outside, lush summer garden at a believable distance. At bottom-right beneath window a shallow natural light oak study desk with one open notebook, two neutral blue books, small white ceramic mug, muted blue task lamp at far right, small indoor plant at far edge. Desk occupies only bottom 15 percent, no second foreground table, no broad empty foreground, no cropped oversized chair. Delicate material imperfections, soft natural daylight and coherent gentle shadows, restrained exposure, balanced realistic saturation. Tasteful small room, visually rich scene through window with convincing photography, not illustration, not game art, not plastic CGI, no glow or bokeh blobs. Output ONE finished scene, no montage. No people, no mascot, no text, no writing, no logos, no buttons, no UI, no watermark. Composition must remain consistent for subsequent season edits; keep clear glass regions for sparse outdoor weather animation later.

### Spring

Use case: lighting-weather. Edit this exact summer study-room photograph into SPRING for the same app's seasonal set. Preserve exact 1536x1024 dimensions, camera, crop, blue wall, window frame/panes/mullion, desk, chair, books, notebook, cup, lamp, indoor plants and their precise locations. Change only the outdoor foliage to fresh spring greenery with a few natural pale pink and white flowering branches among the existing trees, and softly cool gentle spring sunlight. Flowers small realistic scale, not giant ornamental flowers; natural garden photography. Maintain the clean calm top-left wall and shallow bottom desk, no extra foreground. No text, no UI, no logos, no watermark, no new indoor objects, no snow/petals inside room. Photorealistic editorial photograph, subtle real textures, not 3D rendering. Output one scene, not a collage.

### Autumn

Use case: lighting-weather. Edit this exact summer study-room photograph into AUTUMN for the same app's seasonal set. Preserve exact 1536x1024 dimensions, camera, crop, blue wall, window frame/panes/mullion, desk, chair, books, notebook, cup, lamp, indoor plants and their precise locations. Change only outdoor foliage to realistic golden ochre, amber and a little muted orange autumn leaves on the same garden trees; warm afternoon sunshine and matching natural soft interior shadows. Indoors plants stay green. Keep photographic restrained exposure, not saturated orange CGI; subtle real materials and natural imperfections. No extra table or foreground, no leaves falling inside. No text, no UI, no logos, no watermark. Output one scene, not a montage. Keep clear window glass geometry exactly unchanged, important for composited exterior-only effects.

### Winter

Use case: lighting-weather. Edit this exact summer study-room photograph into WINTER for the same app's seasonal set. Preserve exact 1536x1024 dimensions and precise camera, crop, blue wall, window frames/two panes/mullion, desk, chair, books, notebook, mug, task lamp, indoor plants. Change only exterior to authentic snowy winter garden: same branches with snow, bare deciduous tree branches, snow on distant shrubs and roofs, pale cool blue-grey winter sky. No lush summer foliage outside. Soft cool natural daylight through the window, desk lamp is on casting subtle warm light just on desk. Cozy interior but no orange wash. All snow stays OUTSIDE behind window glass. No snowflakes painted inside; no window frost obscuring the view. Keep existing indoor plants green. Photorealistic natural editorial photograph, real detailed textures, believable snow, not 3D animation. Keep quiet top-left wall, shallow bottom desk, no extra foreground table, no text/UI/logos/watermarks, output one scene.
