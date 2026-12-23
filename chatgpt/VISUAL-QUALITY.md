# How to make FNAF Company look good

> **Claude builds, ChatGPT designs (Brady, 22 Dec 2026).** Claude follows this page when it makes models, animations and maps. ChatGPT reads it so its reference images, layouts and critiques fit the style and can really be built; it never builds itself.

This page is the working summary; **the linked files are the authority** and change as Brady and Jason give new preferences.

## 1. The look
A co-op horror game: a small-town crew, a van, abandoned children's pizza restaurants and animatronics. Modes: the classic nights, **Story "Missing"** (Brady) and **Backstage** (Harry). The bar is **big-studio (AAA) quality**, far beyond typical Roblox horror.

- **Realistic, scary, not cartoony.** Muted, desaturated colours; worn, dusty, cracked; warm practical light (flashlight, old bulbs) against cool dark shadows. Silhouettes that still read on a phone. Never blocky or crude.
- **This is not The Awakening's "Awakening OS" style.** Don't bring that over.
- **Lobby (Jason):** a parking lot at night, thick fog, a few flickering streetlights, abandoned cars, broken signs, the pizzeria behind; a low creepy drone (`ART_DIRECTION.md`).
- **In-world signs:** weathered wood or metal, typewriter lettering, chalk-cream text, gold titles.
- **UI:** **every UI follows FazOS** (`systems/fazos/README.md`; check beside ELEVATOR.EXE; no emoji, no rounded cards, one menu at a time, 44 px touch targets; lead with an icon plus 1 to 3 words). **One exception: the Story notebook is a real paper notebook** (`art/notebook_ui/`).
- **Cutscenes:** raise quality only; don't change plot or how they work. Short, mostly gameplay. **Minimal dialogue:** one line per thing; explain each animatronic once, when first relevant, and log it in the notebook. The boss intro must be immaculate: not draggy or rushed, funny, hooks the player, never glitchy.
- **Accessibility:** subtitles for speech and important sounds, at most 3 flashes a second, never rely on colour alone (`plan/18-chapter-build-cards.md` G6).
- **Horror craft:** hold the monster back and show parts first; notice, wrong detail, silence, hit (sound, light, shake and motion on the same frame), quiet aftermath (`plan/TECHNIQUES.md`).

## 2. References and research (before building)
**Research before every important model or animation**, then append what you learned to `plan/TECHNIQUES.md` with sources.
1. Read your task in `plan/INDEX-BY-TASK.md`; open the matching images in `art/`; look at the live model or map you must match.
2. Look at real things (1980s and 90s pizza restaurants, arcades, animatronic mechanisms, worn materials, people performing the motion) and at successful horror games, especially on Roblox.
3. Write 5 to 10 concrete targets before building.
4. **Record:** images Brady or Jason gave, or we made, go in `art/<topic>/` with a README line (file, what to take, who, date). **For anyone else's image save the link and notes, not the file** (public repo). References catalog for FNAF easter eggs: `plan/03-story/09-reference-catalog.md`.

## 3. Models (all in Blender)
- **Match what exists first:** scale (maps run about 1.25x), proportions, rig and materials of the live models. Reuse maps and animatronics; build new things to match them.
- **Silhouette and big forms first**, chunky enough to read on a phone; **bevel every hard edge**; detail and contrast on the focal point, calm elsewhere; one focal object per prop; slightly crooked boards and knobs, grime at the base, lighter tops; a small light where the eye should go.
- **Paint:** per-face tint variation, darker toward the floor, dust on top, or hand-painted textures with `SurfaceAppearance`, one per material, 1024 px maximum.

| Thing | Triangles (`plan/18-chapter-build-cards.md` G7) |
|---|---|
| Clue and valuable props | 300 to 1,500 |
| Room dressing | 2,000 to 6,000 |
| Animatronic | 8,000 to 20,000 over at most 3 meshes |
| Any single mesh | **20,000 maximum** (Roblox limit) |

- **Roblox import** ([specs](https://create.roblox.com/docs/art/modeling/specifications), [export](https://create.roblox.com/docs/art/modeling/export-requirements)): closed mesh, transforms applied, one material and UV set per mesh, at most 4 bone weights per vertex, leaf bones off.
- **Tested pitfalls here** (`plan/TECHNIQUES.md`, `roblox/lessons.md`): the import turns models 180 degrees; delete extra `COLOR_` vertex-colour sets or meshes render solid red or yellow; see-through textures need `SurfaceAppearance` with `AlphaMode = Transparency`; upload under the group (`creator.groupId`); upload a whole prop set as one GLB and split by name; use simple invisible colliders.
- **Art list and 2D sheet prompts:** `plan/07-art-and-chatgpt-sheets.md` (paste its style block first; never ship crude 2D art).

## 4. Animations (all in Blender)
- **The game is R15** (not R6, unlike The Awakening). Animatronics are their own rigs: check the live rig before posing.
- **Existing method without uploads:** pose joints in Blender, export quaternions per key, play them in code with a per-joint time lag and ease-out-back on snappy keys (`plan/TECHNIQUES.md`).
- **Weight:** anticipation (a small opposite move), a fast main move, overshoot and settle; heavier means a longer wind-up, a later stop, a rebound. Hips lead, then chest, head, forearms and hands; never every joint on one frame. Hold strong poses; never perfectly still (breathing, servo twitch).
- **Machines:** a tiny stepped servo jitter on top of smooth motion reads as animatronic.
- **Gameplay:** the wind-up is the warning the player reads; keep it visible, don't blend over it.
- **Review:** a strip of key poses (wind-up, contact, follow-through, loop seam), measure the feet, then watch it in Play.

## 5. Maps
- The night maps are Jason's. Story layers go **beside** a map (`StoryLayers/<Location>`), never inside it (`systems/story_mode/maps.md`).
- Every space has a purpose and a route; clues and loot must be reachable; keep doorways, stair feet and corridors clear for the biggest animatronic (about radius 2.25, height 8.75).
- Night shots and dark rooms need their own fill lights: readable, not black.
- **Required:** run **MapAudit** (`systems/map_qa/README.md`) on what you placed, fix to zero or list why each is intended, give before and after counts.
- Check on a phone size (844 x 390): nothing vital under subtitles or buttons.

## 6. Review before you report
1. Review animations, cutscenes, scares and timed effects from recorded gameplay using native video understanding. Check transitions and audio, revisit quick motion at higher sampling rates, then record again after revisions. Use screenshots only for static work. Check PC and phone views.
2. Compare, in order: **Brady's words and reference images** (pass or fail for each), **work already approved**, then this page and `ART_DIRECTION.md`.
3. Sort each: **acceptable**, **needs Brady's input**, or **revise**. Revise and re-check (about 3 rounds, then say what is still wrong).
4. **Test by playing**, not only by checks.
5. Report a short table with video timestamps for motion, screenshots for static work and verdicts. **If you could not capture or hear something, say so.**
