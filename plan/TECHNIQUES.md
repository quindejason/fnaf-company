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

## Chapter 3 and the avatar pass (2026-12-21)
- Charge animation: wind down first (the warning the player reads), then lean the torso well forward, pump the arms,
  keep the head up. Do not blend over the wind-up. (gamedeveloper.com, 12 principles.)
- Classic Roblox look on an R15 avatar: hide the dynamic head, add a 2x1x1 part with a Head SpecialMesh (scale 1.25)
  and a face decal. Custom shirt and pants are 585x559 templates.
- Props that read as detailed for little cost: bevel every edge, one focal object per prop (the reels, the red cap),
  slightly crooked knobs and boards, grime at the base, lighter tops, one small light so the eye finds it in the dark.
- Give each clue its own stand (desk, crate) so placement never depends on the map's furniture.
- Upload a whole prop set as one GLB (objects spaced apart) and split it by name: one upload, one moderation wait.
  Imported as-is, a Blender prop's front (-Y) faces Roblox -Z and Blender +X lands at Roblox -X.

## Lobby and shop UI (21 Dec 2026, lobby thread)
- One clear hero offer; featuring everything features nothing. Show prices and "SOON"/"OWNED" on the button itself.
- Phone first: buttons at least 44 px, one window scaled to the viewport, icon plus 1-3 words, mode icons on each item.
- Horror lobby mood comes mostly from lighting: dark base, warm pools where players should walk, one unexplained light (a gap under a sealed door) for curiosity.
- Play tests matter: a new client script can pass in Edit and fail at runtime (a ScreenGui has no ZIndex).

## Stealth AI (2026-12-21, Story systems fixes)
- Detection feels unfair when it is instant. Several shapes (a narrow main cone plus a wide weak one) or a short reaction
  time feel fairer; slower with distance, low light and crouching. Ours: `sight.react` seconds before a chase.
- Give each sound a radius from how loud it is, send the guard to the last place he heard, and let the player see their own noise
  (HUD meter). Meter and AI must share one rule for "silent", or the player feels cheated.
- Let sound tell the player where the enemy is (steps, servo), so waiting and listening is a real choice.
- A lurking character needs a chosen spot, not a path node: we scanned the map for floor points with a wall 2-3.5 studs away on two
  sides and open space on the other two, checked each with pathfinding, then faced him along the longest open ray.
- Sources: gamedeveloper.com "Bringing balance to stealth AI in Splinter Cell: Blacklist" and "Examining the essential building
  blocks of stealth play"; GDC Vault 1020195 (Modeling AI Perception and Awareness); pcgamer.com "The audio of Alien: Isolation".
  They give the principles; the numbers are ours, tuned in Studio.

## Swinging doors and remotes (2026-12-21)
- Doors parked flat against the outside of a van must swing 270 degrees outward to close; the short 90 degrees cuts through the wall.
  Turn CanCollide off while they move so they never shove a player.
- A shop opened by a prompt still needs a distance check on the server for its buy and sell remotes.
