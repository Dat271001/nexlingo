# NexLingo Mascot

Reference/fallback: `../../assets/rive/image.png`, supplied by the user.
Runtime asset: `../../assets/rive/nexlingo_mascot.riv`.
Editable source: `generate.mjs` (vector geometry and keyframes) and generated
`scene.rml`. No images, fonts, scripts, network assets or watermark are embedded.

Authoring tool: official Rive CLI 1.0.4. From the repository root:

```powershell
node design/mascot/generate.mjs
rive design/mascot --verify
rive inspect design/mascot --summary
rive design/mascot --once
Copy-Item design/mascot/build/nexlingo_mascot.riv assets/rive/nexlingo_mascot.riv
```

One artboard `NexLingoMascot`, one machine `MascotStateMachine`, number `mode`
and an optional `replay` trigger for explicit new reactions.
0 idle, 1 greeting, 2 thinking, 3 listening, 4 speaking, 5 success,
6 celebrate, 7 encourage. Eight timelines, 57 vector shapes. Greeting (800ms),
success (667ms) and celebrate (900ms) settle into separate idle-hold states;
holding the same input does not restart the gesture. Idle is a four-second loop.
Mode transitions blend over 160ms. Facial/limb keyframes use cubic easing:
greeting blink/wave, success wink, smiling celebration eyes, and an encouraging
nod with softened eyebrows and smile. `generate.mjs` keys shared pose properties
in every timeline to reset interrupted expressions without invalid mixed states.

The input is intentionally retained to meet the requested asset contract even
though newer Rive APIs prefer data binding. Features never manipulate it:
`NexLingoMascot` maps the domain-independent enum internally.

Script-free files do not require script signing. Local CLI `--once` output was
imported and executed with the official Flutter runtime, not renamed from PNG.
See [Rive CLI](https://rive.app/docs/cli/overview) and the
CLI's local `rive docs publishing` documentation for signing distinctions.

Native widget tests require the platform core once after dependency restore:

```powershell
fvm dart run rive_native:setup --platform windows
fvm flutter test test/shared/mascot
```

CI installs the Linux equivalent. The app loads bundled assets only and selects
Rive's Flutter renderer for these simple vectors; no remote runtime is needed.
