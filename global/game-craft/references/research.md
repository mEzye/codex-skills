# Research and implementation notes

Read the sections relevant to the current work. This reference develops practical decisions for visual construction, motion, impact, and presentation. The viewport, copy, title, and pause composition rules in `SKILL.md` incorporate the user's design requirements.

## Feedback and camera

Martin Jonasson and Petri Purho's *Juice It or Lose It* demonstrates adding expressive response to a simple game. Treat it as a source of techniques to evaluate against the current game's needs. The event hierarchy and bounded-combo guidance in this skill are a practical synthesis of the user's requirements. They are not a numerical standard from the talk. The session page and the speaker's own link to the recording are available here. [GDC session](https://gdcvault.com/play/1016487/Juice-It-or-Lose), [Petri Purho's talks](https://petripurho.com/).

Itay Keren's *Scroll Back* explains camera windows, forward framing, interpolation, velocity-aware smoothing, and shake through actual games. Use a camera window to let small movements occur before the camera follows. Frame ahead of motion when upcoming space matters. Choose distance-based interpolation for a direct settling response or velocity-aware smoothing for a more inertial response. Tune this to the playable space and speed. [Author's GDC-derived article](https://www.gamedeveloper.com/design/scroll-back-the-theory-and-practice-of-cameras-in-side-scrollers).

Implement each effect with a trigger, target, intensity, envelope, retrigger behavior, and cancellation rule. For example, a short impact impulse can decay while a score label stays readable. A new combo can replace or extend its existing callout instead of accumulating unreadable labels. These are implementation recommendations derived from the design goals.

Use elapsed time to evaluate tweens. For exponential smoothing, a frame-rate-independent interpolation factor is `1 - exp(-response * dt)`, with `dt` in seconds. Put camera impulse offsets on a presentation layer so the underlying aim or simulation remains stable. Use pooling or reuse when bursts create allocation pressure. Profile before adding complexity.

Choose timing by testing the actual action. Match the sound onset to the meaningful event. A particle tail may outlast an impact, while collision feedback must remain immediate. Restrict text movement during its readable dwell. Any deliberate hit-stop needs explicit treatment of gameplay clocks, animation clocks, and resume behavior.

## Practical feedback recipes

The following recipes are design syntheses for applying the user's goals. Select and tune the channels that suit the game. Use a representative repeated action to establish the baseline response before designing its stronger variants.

| Event | Motion and visual treatment | Sound and timing |
| --- | --- | --- |
| Move or rotate a grid piece | Accept the valid position immediately, then quickly settle the rendered object into it. Give rotation its own angular response. | Put a compact tick on the accepted action. Tune repeat cadence together with movement. |
| Land or hit | Concentrate deformation or displacement at the contact. Let a brief compression recover, with particles following the surface or impact direction. | Synchronize the transient with contact, then allow a short tail. A stronger hit can add a camera impulse or deliberate hit-stop. |
| Clear or collect | Show the recognized success, transform or dissolve the affected objects, then settle the remaining field. Animate the corresponding score change. | Use a distinct success phrase whose timing follows the visual sequence. End the response in time for the next decision. |
| Build a combo | Increase a chosen combination of particle spread, scale response, camera energy, or text emphasis across the series. | Develop a pitch or rhythmic phrase as the combo grows. Let the series resolve audibly when it ends. |
| Reach a milestone | Give the event a recognizable accent or transition that exceeds the ordinary success response. | Coordinate the accent, callout, and scene transition as one sequence. |

Construct motion as an envelope. Establish its attack, peak, and recovery. A decisive landing can have a fast compression and a slower settling tail. A text callout can enter with a brief overshoot, hold at a readable size, and leave through a short fade or directional motion. Adjust durations relative to the action cycle so frequent events build rhythm.

Build camera shake from an event impulse with a decaying envelope. Tune translation, rotation, frequency, and direction independently. Preserve the baseline framing beneath the offset and let it settle after the event. Compare the same action with and without each feedback layer to hear and see what that layer contributes.

## Visual construction

Build the visual hierarchy around the active object, actionable space, and feedback. Assign palette roles for the setting, normal objects, the current action, and important events. Use value contrast and silhouette to keep these roles readable through movement.

For sprite work, establish a shared pixel scale, outline thickness, and shading approach across objects, HUD art, and menu ornament. Choose crisp pixel stepping or smooth movement intentionally, and apply the choice consistently. Keep sprite animation cadence compatible with movement speed.

For stylized 3D, tune bevel width against the object size, establish a coherent roughness/material family, and light the visible faces so their orientation reads. Use contact shading to communicate placement and weight. Choose camera projection and angle for the game's spatial decisions. Render a representative arrangement before extending the material system to every object.

Carry the scene's geometry, palette, and motion language into menu lettering, buttons, transitions, and score effects. If styles are combined, define which layer uses each style and how transitions connect them. Evaluate a moving sequence containing the scene, HUD, and feedback together.

## Rendering and runtime

Choose a renderer for the scene and supported devices. WebGPU has secure-context and compatibility requirements, so feature detection and the actual target environment matter. Babylon.js documents WebGL and WebGPU paths. Verify current initialization APIs before implementing one. [MDN WebGPU](https://developer.mozilla.org/en-US/docs/Web/API/WebGPU_API), [Babylon.js WebGPU support](https://doc.babylonjs.com/setup/support/webGPU/).

PixiJS's performance guidance emphasizes scene complexity, batching, and the cost of changing graphics, filters, and text. For sprite-heavy work, use suitable atlases and reuse resources. Cap render resolution and effect density when needed for target hardware. Keep idle and paused work proportional to what is visibly changing. [PixiJS performance guidance](https://pixijs.com/8.x/guides/concepts/performance-tips).

Window focus and document visibility describe different situations. Browser animation callbacks and timers can be throttled in the background. Handle both according to the game's pause behavior, clear held input, and reset the frame timestamp before resuming so hidden time does not become a simulation jump. [MDN Page Visibility API](https://developer.mozilla.org/en-US/docs/Web/API/Page_Visibility_API).

## Art and asset research

Use real games in the relevant genre to study framing, object scale, menu identity, palette roles, and feedback timing. Extract principles that fit the brief. Build a consistent asset family and inspect how it reads at the intended play size.

Kenney provides game assets and documents CC0 licensing on its support page. Read the chosen pack's included license. Quaternius is another author-operated source of game-ready art, with terms to check per chosen resource. For creator storefronts and community catalogs, follow the original pack and its license rather than assuming a catalog-wide permission. [Kenney assets](https://kenney.nl/assets), [Kenney license information](https://kenney.nl/support), [Quaternius](https://quaternius.com/).

Research reviewed on 2026-11-11. Recheck API availability and specific asset terms when implementing a game.
