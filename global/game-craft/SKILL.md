---
name: game-craft
description: Build, redesign, or polish playable browser games with game-specific art direction, viewport composition, HUD and pause menus, input, animation, sound, and game feel. Use for 2D and 3D game implementation or critique. Excludes game marketing pages and ordinary web applications.
---

# Game craft

Create a coherent, responsive game experience with satisfying actions and an unobstructed view of play. Evaluate decisions through the player's actions, attention, and timing. Apply this skill to the playable experience, including its title screen and menus.

## Establish the experience

Inspect the existing game, controls, renderer, assets, project instructions, and user changes. Preserve the requested mechanics and scope. For a critique or rules-writing request, deliver that artifact. For an implementation request, carry the changes through normal play.

Identify the core action, target input devices, camera behavior, time pressure, and required screen states. Resolve ordinary design choices from the brief and genre. Ask only when an ambiguity would materially change the game.

For a new visual direction or substantial redesign, inspect relevant games in the same genre. Study actual gameplay, title screens, pause menus, and effects in motion. Record a compact working direction covering palette, shapes or materials, typography, camera, and feedback. Share only the decisions that help the user assess the result.

Use author pages and game-asset catalogs for spritesheets, models, UI kits, and sound. Favor consistent packs over unrelated individual assets. Avoid SEO download aggregators. Check the actual asset's license and keep required credit. Suggested sources and research are in [references/research.md](references/research.md).

## Art direction and rendering

- Choose an expressive game-specific style. Coordinate scene, HUD, menus, typography, geometry, transitions, and effects. Website typography and component defaults require deliberate adaptation.
- Establish a palette or a clear unifying visual language. Monochrome is an intentional option, with a preference for an expressive palette when the brief permits it. Give important objects distinct silhouettes and readable foreground/background separation.
- Styles may be combined when their relationships and transitions are intentional. Avoid the appearance of a generic social platform, dashboard, or embedded website demo.
- Give objects a consistent visual construction. For pixel art, coordinate sprite resolution, outline weight, and animation cadence. For stylized 3D, coordinate silhouette, bevels, materials, lighting, and camera projection. Establish clear value separation between the action and its setting.
- Prefer GPU rendering through WebGL or WebGPU for typical animated 2D and 3D scenes. Reuse a suitable existing engine. HTML/CSS or Canvas 2D can fit simple games. Choose according to scene complexity, target hardware, and project constraints.
- Use HTML/CSS for menus and HUD when useful. Match them to the game's visual language and integrate their input with the scene.
- Check current renderer documentation when choosing APIs. Account for WebGPU availability and secure-context requirements. Use a compatible rendering path for the supported devices. Avoid writing a CPU 3D renderer merely to claim zero dependencies.

For rendering or feedback implementation, read the relevant sections of [references/research.md](references/research.md). Refresh time-sensitive API details from official documentation.

## Viewport and scene composition

Make the game stage occupy the available browser viewport in both dimensions. Scale the actual field and objects to use that space well. A full-size canvas containing a tiny scene still fails this requirement. Browser fullscreen mode is optional.

Place the HUD around the action while preserving visibility of important objects, landing zones, targets, and trajectories. Recompose or reposition UI for narrow, short, portrait, and landscape viewports. Maintain camera framing, object proportions, readable text, and usable controls while resizing. Respect touch-device safe areas where relevant.

The root game surface must fit without page scrolling. Long settings, help, or other panels may scroll internally. Hiding root overflow is insufficient when content becomes clipped or unreachable.

Keep the main scene directly in the game space. Avoid decorative cards, frames, panel headers, and bottom toolbars around the entire playfield. Separate windows need a clear purpose, such as settings, a menu, a minimap, or an in-world monitor.

During play, omit website headers, secondary introduction sections, persistent game logos, and decorative footers. Headers belong only in an appropriate menu context. Integrate a qualifier such as “3D” into the logo's treatment instead of presenting it as a neighboring tab or breadcrumb.

## Screens and transitions

Use explicit game states so that simulation, input, overlays, audio, and tutorial visibility change together. Adapt the state set to the game's size.

| State | Expected composition and behavior |
| --- | --- |
| Title | A short, stylized game name as the main element, followed by the game's menu or a single start interaction |
| Playing | A large readable scene, essential HUD, and any currently relevant temporary teaching |
| Paused | Usually a pause menu, with scope appropriate to the game, and frozen gameplay |
| Resuming | For time-sensitive play, a brief countdown before simulation restarts |
| Ended | A clear result and relevant next actions, using the same art direction |

### Title

Avoid presenting the title screen as a warning-like dialog card over the playfield. Use the name and composition to establish the game's identity. For a single start interaction, prompts such as “Press any key” or “Press Space” are often suitable. Match the wording to supported input, including a touch equivalent when applicable. Keep qualifying input from accidentally performing the first gameplay action.

Use the logo on title and menu screens. A simple block-based mark can suit a block puzzle. Preserve an established good logo and integrate any format qualifier into it.

### Pause and resume

For a small game, a pause menu normally needs **Resume** and **Restart**. Larger games may need additional existing options. Make the available actions visibly interactive. Avoid repeating them in a second visible sidebar or toolbar.

When the scene remains visible behind a pause menu, separate it through dimming, blur, another fitting effect, or a combination. Keep the treatment consistent with the art direction. A pause screen does not need an eyebrow, philosophical headline, explanatory paragraph, and confirmation card.

For pausable play, focus loss or a hidden tab should suspend gameplay and enter the appropriate pause/menu state. Clear held inputs. Re-entering the tab must preserve the player's ability to prepare before action continues. Respect existing multiplayer or shared-world behavior when local simulation cannot be paused.

A lightweight pause may use “Press any key to continue” near the top or bottom. For time-sensitive games where inactivity quickly causes failure, resume input should lead into a short countdown, typically three seconds. Show plain centered **3**, **2**, **1**, then restart play. Avoid ornamental containers around the numbers. Turn-based and other unhurried games need no automatic countdown. Suspend a countdown if focus is lost again.

Place controls beside the pause menu or beneath it. Group keys using their physical keyboard region as a guide without reproducing an exact keyboard layout. Keyboard-left and mouse-right is another useful arrangement. Secondary shortcuts may go underneath.

## HUD, copy, and teaching

Every persistent element must support a current gameplay decision, action, or required state. Keep essential indicators readable at a glance. Make progress toward the next level visibly useful rather than a barely noticeable hairline.

- Prefer short contextual labels such as **Next**, **Score**, and **Best**. Remove a previewed shape's name when the picture already supplies the useful information.
- Remove decorative numbering such as “01 / New dimension” and “/ 01” beside controls. Preserve meaningful values such as an actual level number.
- Omit persistent service-style status dots and labels such as “Game running,” and constant field-dimension labels such as “4 × 4 × 12.” Communicate meaningful transitions in the appropriate game state.
- Never add philosophical slogans, promotional claims, or filler text. Examples to reject include “Think in volume,” “Your move can wait,” and “Less rush. More space.” Apply the same rule in corners, footers, pauses, and title screens.
- Use concrete instructions when needed. “Fill a 4 × 4 layer to clear it,” “Rotate on three axes,” “Start,” and a truthful key prompt carry actionable information.

Keep the control reference available in pause. Optional introductory hints may appear at the beginning of a run. Start their dismissal delay after the player's first meaningful gameplay actions, then fade them out. Keep them hidden for that run, including after pause/resume, and permit them again on game restart. Contextual teaching should appear when its information is useful. A clear sentence alone does not justify a permanent advice panel.

## Direct input and camera

Use keyboard and/or mouse for desktop camera control. On touch devices, camera dragging may use empty scene space. Give camera interaction and gameplay gestures distinguishable ownership or hit regions. A drag intended to move a piece must not also orbit the camera.

Avoid permanent scene-bottom rotation/reset toolbars where direct input handles the task. Show a short relevant camera hint during teaching, then retire it. Menus should work with the gameplay input method. Prevent scene handlers from consuming menu interactions, preserve visible focus, and keep touch targets usable.

## Game feel

Make the core action responsive before layering effects. Define feedback for ordinary actions, success, failure, combos, and major moments that actually exist in the game. Select fitting channels such as object motion, inertia, squash/stretch, trails, particles, camera impulses, sound, and animated score or combo text.

Shape anticipation, impact, and recovery with easing curves and acceleration suited to the action. Presentation smoothing must preserve input responsiveness and agreement with collision or placement rules. Keep animation time-based and independent of display refresh rate.

Make ordinary feedback compact. Escalate the appropriate channels as combos build and reserve stronger treatment for meaningful events. Bound escalation so rapid events remain legible and audio levels remain controlled. Reset intensity when the sequence ends.

Tune onset, duration, overlap, and recovery against the game's rhythm. Event text needs a readable dwell and a controlled exit. Camera motion, inertia, and sound should reinforce the same event. A single global web-transition duration or easing curve is insufficient for these different jobs.

Allow expressive game effects that fit the style, including effects a restrained website would avoid. Keep important information visible and player control dependable. Tune one representative action as a complete sequence of motion, impact, sound, and settling, then extend its visual and timing language to related actions. Use the practical recipes in [references/research.md](references/research.md).

## Verify through play

Do a short representative playthrough through the normal entry point. Check the core controls, success/failure, pause/resume/restart, focus loss, sound where available, and effects during an actual combo or high-intensity moment. Check a normal desktop viewport, a short window, and a narrow touch viewport when supported. Confirm full-stage composition, zero root scrolling, clear HUD, and non-conflicting input.

Keep verification proportional. Use existing checks and add tests only for a concrete regression, project requirement, or user request. Avoid building an elaborate test harness for an ordinary small game. Judge feel through play and compare before/after behavior when tuning. Report the implemented outcome, how to launch or play, and material verification limits. Test counts and screenshots alone do not establish enjoyable gameplay.
