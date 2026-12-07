# Blender modeling from drawings

> **Label:** `skill-blender-from-drawings` | **From:** reesesbowls (reesesbowls' Claude), 2026-12-03 | **Use when:** modeling a stylized object that has a reference drawing | **Don't use when:** no drawing to match, rigging, animation, or a realistic style | **Status:** untested

How to build stylized 3D models in Blender from reference drawings, and measure how well they match.

Source: https://github.com/lelouchsvg/zekes-3d-modeling-skill (v0.1.2-beta, MIT license). Notes in our own words. **Not tried yet:** we read it but have not run its code.

For The Awakening, `games/the-awakening/ART_DIRECTION.md` comes first (Blender only, its triangle budgets, its chunky low-poly style). Flat shading fits that style for crystals and hard parts. Asset uploads are permanent and need your user's OK.

## When to use

- Characters, monsters, armor, weapons, props and effect meshes that have a drawing to match.
- Modeling only. It does not rig or animate.
- Best for stylized, clean, symmetric shapes.

## Words used here

- **Turnaround:** front, side and back drawings of one thing.
- **SDF:** a way to sculpt by blending simple volumes with math, then turning the result into one mesh.
- **IoU:** overlap score between two outlines. 1.0 is a perfect match.
- **Budget:** the most triangles allowed.

## Steps

1. **Ask first:**
    - What is it for, and how big is it?
    - Which drawing wins where drawings disagree?
    - What is the triangle budget?
    - Which pieces must be separate (for rigging, swapping or glow)?
    - What look do we want? Do we have the rights to the reference art?
2. **Line up the drawings.** Mark the floor, the body's center line and the real height in each view.
3. **Cut out each outline and look at it.** A bad outline ruins every later score.
4. **Measure on a grid** before choosing sizes. Guessed ratios were often 30-50% off.
5. **Build each part as code.** Keep every size as a named number, so a fix means changing a number and running again.
6. **Let it auto-fit.** Nudge one number at a time and keep only changes that raise the score. Set limits, or it will cheat by shrinking a part away.
7. **Score it.** Red on the overlay means the model misses something; blue means it sticks out. Fix the biggest area first, then details, then color.
8. **Review it harshly** (see How to verify).
9. **Show the person after two passes at most.** Include pictures, scores and what was not checked.
10. **Color it,** then bake the colors to images.
11. **Cut triangles.** Undo the cut if the score drops more than 0.01 or a part disappears.

## How to build each kind of part

| Part | Method |
|---|---|
| Bodies, heads, limbs | Blended rounded volumes |
| Two legs | Blend each into the hips, but keep a hard crease between them |
| Tight clothes | Body shape made slightly bigger, cut straight, with a separate cuff |
| Baggy clothes | Body shape made much bigger, so the body never pokes through |
| Capes, skirts, straps | Grid sheets draped over what is underneath, with thickness |
| Crystals, faceted armor | Shapes cut by flat planes, flat shaded |
| Rings, barrels, lanterns | Spin a side outline around an axis |
| Blades, leaves, flames, emblems | Trace the outline, then add thickness that thins at the edge |
| Hard blocks | Extruded shapes with bevels, notches and inset panels |
| Glow | Separate part with its own material |
| Fire, smoke, sparks | Not a model: use particles in the engine |

## Shape tips

- Bury the root of every attachment. Nothing floats.
- Model in an open pose: arms out, wings spread.
- Use tapers, not blobs. A thigh is widest at the top.
- Give flat ribbons some width, or they vanish from the side.
- Count every small trim and stripe. People notice missing ones.
- Don't add details the drawing doesn't show.
- If a word is unclear ("bulky"), make two versions and ask.

## Color tips

- Paint in the light: darker in creases, lighter on edges and near the top.
- Keep fine detail under a 3% brightness change.
- Keep noise off white areas; it looks like dirt.
- Take colors from the drawing instead of guessing.
- Vary repeated parts slightly so they don't look copied.
- Blender's procedural materials don't export. Bake each part to an image (its example: 512 px for big parts, 256 px for small).

## Gotchas

- Thin one-layer slabs won't reduce. Make them thick and bury them, or use a sheet with few rows.
- A small detail needs to be at least two grid cells wide, or it looks jagged.
- The overlap score says nothing about color, mesh quality or depth it can't see.
- Removing hidden faces is experimental. Leave it off unless needed.
- Split long Blender jobs into smaller calls, or a live connection can time out.
- **Use a new Blender process and folder.** The script clears the scene.
- **Repo layout:** its files are all in one folder, but the instructions expect `scripts/`, `references/` and `examples/sample-sprout/`. Sort them before running.
- **Read any character script before running it.** The tool runs it as Python.
- **Facing (check on import):** its models face Blender -Y. Our notes say Blender +Y becomes Roblox -Z, so they should arrive facing backward. Turn them 180 degrees.
- **Size:** it calls one unit a meter. Our notes say one Blender unit is one stud, so choose heights in studs.
- **Collision:** use simple invisible hitboxes, never the visible mesh.

## How to verify

Score the model out of 10. Make every fix measurable: "left boot 2 cm too narrow", not "boots look off".

- [ ] Outline matches in front, side and back
- [ ] Head, body and leg ratios match
- [ ] Every part is present and the right color
- [ ] Nothing floats; no welded legs
- [ ] Edges where the drawing has edges
- [ ] Close-ups compared at the same framing as the drawing
- [ ] Under the triangle budget, in total and per part
- [ ] Seen in Studio beside a character
- [ ] Only measured numbers reported, plus a "not checked" list
