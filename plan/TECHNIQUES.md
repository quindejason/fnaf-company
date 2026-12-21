# Techniques learned (Brady's rule, 21 Dec 2026: research before any important model or animation; append here)

## Animation
- Anticipation and follow-through work as a pair: a small opposite move before an action, a small overshoot and settle after it.
- Overlap: parts move at different rates; heavier and outer parts lag and settle later. Not everything should trail.
- In cutscenes, hold strong poses long enough to read; keep wind-ups visible (no long blends over them).
- Never fully still: breathing, tiny sway.
- How we do it in Roblox without uploading animations: pose joints in Blender (by world direction of upper arm and forearm), export quaternions per key, play them with per-joint time lag and ease-out-back on snappy keys.
- Sources: gamedeveloper.com "The 12 principles of animation in video games" and the "Adding weight to your game design" series (parts 2 and 5); evl.uic.edu follow-through note.

## Modeling (stylised semi-realistic, low poly)
- Silhouette and big forms first, then cut vertices; chunky proportions read at phone size.
- Bevel every hard edge so it catches light.
- Vertex-colour paint: per-face tint jitter, darker toward the floor, lighter dust on tops.
- Keep detail and contrast on the focal point; calmer elsewhere. A dim key light on the face of whoever is talking.
- Sources: 80.lv "stylized low poly 3D for video games", "creating visual interest in low poly artworks".

## Pipeline pitfalls (tested)
- Blender glb with one vertex-colour set, uploaded with Open Cloud (`creator.groupId` for this group game), keeps colours; set MeshPart.Color white.
- The import is turned 180 degrees about Y: `WorldPivot = CFrame.new()`, `PivotTo(CFrame.Angles(0, math.pi, 0))`. After that, move with `PivotTo(offset * model:GetPivot())`, not `PivotTo(offset)`.
- Exec'ing several Blender scripts into one namespace: don't reuse global names (a clashing `PIVOT` silently hid the torso).
- TextScaled + RichText font sizes shrinks SurfaceGui text; use two labels.

## Story props and rigs (2026-12-21, Chapter 2)
- Cardboard cutout: clone the character model, scale its thickness to about 4%, add a wooden base and a back strut.
  Reads as a printed standee at no extra asset cost.
- Posing a Motor6D rig in Edit: rotate joints about world-space axes at the joint, parent before child, then anchor.
- A slumped "switched off" animatronic needs dead eyes (dark, no glow, pupil lights removed) and a slightly greyed
  colour; glowing pupils make it read as alive.
- Scare lighting depends on the body colour: the brightness that suits a brown bear blows out a glossy blue one.
