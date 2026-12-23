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

## Cutscenes: what makes them land (21 Dec 2026, cutscene thread; research + tried practice)
Use for every cutscene. "Rule" lines are from the sources; "Ours" lines are house numbers to tune by screenshot.

### Shots and camera
- Every shot needs an event. A shot where nothing happens is dead; cut transit and stretch the peak beat (Barwood).
- Low camera = the character is in charge (boss, monster). High camera = the player is small and watched.
- Keep one side of the line between two subjects; cut to a clearly different angle, never a 10 degree nudge.
- Camera moves ease in and out and are motivated (following, pushing in on a discovery). No free flying.
- Ours: move the camera on a spline through keys (never stop-start between keys), add layered noise for handheld
  (position + a little roll), and "trauma" shake for impacts: shake amount = trauma squared, trauma decays over
  time, driven by smooth noise, mostly rotational (Eiserloh, GDC 2016 camera talk).
- Ours: lens = drama. FOV 70+ for fear and speed (walls rush past), 35-45 for faces, menace and comedy deadpans.
  A slow push-in (3-6 studs over 2-3 s) reads as dread; a snap zoom (FOV jump over 2-3 frames) reads as a sting.
- Ours: always compose for 844x390 as well as PC: keep the subject in the middle 60% width, nothing vital under
  subtitles or the skip button.

### Dread and scares (horror)
- Give a little of what is coming, never when, how or where (M. Smith, FAITH talk).
- Hold the monster back: it loses power the moment it is fully seen (Until Dawn). Show parts first: eyes, a hand on
  a door frame, a shadow, a shape that was not there a moment ago.
- Set up something safe (the van, the light, a brother's voice), then break it.
- Take a tool away at the worst moment (lights die, radio turns wrong).
- Show the approach when the threat matters; a scare with no run-up is only loud.
- Ours, scare shape: notice -> wrong detail -> silence (cut ambience 0.8-1.5 s before the hit) -> hit (sound, light,
  camera shake and motion on the SAME frame) -> aftermath held in near silence -> one small last wrong thing.
- Ours: eyes are two small neon dots that appear before the body does; light the threat from behind (rim) so the
  silhouette reads and detail stays hidden.

### Comedy
- Pause before the punchline, react after it (never during it), hold the deadpan one beat longer than feels right.
- A smash cut is a punchline. A reaction shot of the player's avatar is the cheapest laugh we have.
- Ours: about 0.5 s of nothing before the joke line; 0.8-1.2 s hold after.

### Animation weight (animatronics and people)
- Anticipation (small opposite move), then a fast main move, then overshoot and settle. Heavy = longer wind-up, later
  stop, a rebound.
- Never land every joint on the same frame: hips lead, chest, then head, then forearms and hands (overlap).
- Pose to pose in Blender; hold strong poses; never perfectly still (breathing, servo twitch).
- Machines: a tiny stepped servo jitter on top of smooth motion reads as "animatronic" without looking choppy.

### Hiding what is hard
- Cover actions that would look poor with a sound and a reaction instead of showing them.
- Mask the gameplay-to-cutscene seam with a cut or a flash of black, not a camera fly from the player's view.

Sources: gamedeveloper.com "How to build a better cutscene", "Until Dawn: anticipation as horror", "Cutting to the
chase: cinematic construction for gamers", "Eight tools for creating chilling horror (FAITH)", "The 12 principles of
animation in video games"; GDC Vault 1023146 "Juicing your cameras with math". Sound notes are from general practice
and Alien: Isolation coverage (pcgamer.com), not a measured rule.

## Handheld props that read as high quality (22 Dec 2026, bear walkie-talkie; research + tried)
"Rule" lines are from the sources; "Ours" lines are what worked on this prop.

### Shape
- Rule: big shapes, then medium, then small. If the grey shape without paint isn't recognised as a walkie-talkie, stop and fix the shape.
- Rule: size it from the real thing (about a phone in the hand), then leave out screws and parts that do no work.
- Ours: **measure the picture, don't eyeball it.** Untilt the drawing, read every centre and radius off it in one unit, build from
  those numbers, then overlay the outline and count the overlap. This one: 95% (antenna not counted).
- Ours: fat, soft edges everywhere, wide enough to catch a light line at arm's length. A hand-held prop is seen at 300-500 px, so an
  edge radius under about 5% of its width vanishes.
- Ours: one clear focal point (the face), one accent colour (the red button), everything else quiet.

### Surface
- Rule: order = base colour, colour variation, edges, dirt in the creases, then roughness built like the colour map.
- Rule: wear goes where hands and tables touch (corners, rims, the grip side), never evenly; too many big chips look cheap.
- Rule: broken-up edge highlights, not a clean outline. Creases never go fully black.
- Rule: neutral white light when judging colour; then a rim light for the silhouette.
- Ours: three wear passes were needed. The first looked like a rusty map: chips too large, too dark, hard borders, all over the
  speaker bars. Fix: smaller marks, soft smudgy borders, and "calm" zones round the parts that must read (speaker slots, face).
- Ours: place the drawing's own marks (forehead crack, corner chips, side scrapes) in the same spots; that is what makes it "the same toy".
- Ours: roughness tells materials apart more than colour: shiny nose and eyes, satin plastic, chalky muzzle, dull rubber antenna.
- Ours: the side the drawing doesn't show carries the story: belt clip, battery door, raised FAZ-TALKIE, tape with TOBY in marker.

### In the hand, first person
- Rule: the held thing keeps its size on screen when the FOV changes (move it nearer as the FOV narrows).
- Ours: show the face, tilted about 10 degrees like the drawing, foot cut off by the screen edge so it feels held without modelling a hand.
- Ours: a light in the dark tells the state faster than text: glow behind the speaker slots and a red lamp while Toby talks, button lit
  and pressed while you talk. Pulse gently, under 3 flashes a second.

### How it was made (repeatable: `systems/story_mode/blender/bear_walkie/`)
- Shape as maths (signed distances) -> voxels -> detailed mesh -> reduced to about 10k triangles -> detail transferred to a normal map.
  Soft joins, grooves and slots come free; changing one number rebuilds it.
- Paint is computed per texel from its position on the toy (not in UV space), so scuffs never break at a seam.
- Thin plates (the belt clip) come out of the voxel route badly; model them as clean bevelled boxes.
- When transferring shading in Blender 3.6, switch off the light mesh's ray visibility and hide helper meshes, or they cast shade.

Sources: 80.lv "How to create a visually compelling post-apocalyptic walkie-talkie", "Prop art tips: creating a realistic radio
receiver", "Stylized PBR weapons: workflow for creating props", "The flare pistol: texturing and lighting a 3D weapon";
gamesartist.co.uk "Motorola Handie Talkie"; create.roblox.com texture specifications; Epic's first person rendering page.
- Ours, from the first look in the game: judge colour under the game's own lamps. Saturated orange turns yellow when it is lit brightly, so
  the texture needed a darker, warmer tint. A glow must be paler than the paint around it, or it vanishes. Put a black unlit plate behind
  any slots, so they stay black in every light.

## Boss-office cutscene rework (22 Dec 2026, opening cutscene thread; research + tried)
Use for any dialogue cutscene. "Ours" = tried in the Lobby company intro; "Rule" = from the sources.

### Captions and pacing
- Rule: a caption stays 5/6 s to 7 s, with a small gap between two; do not end one within half a second of a cut, hold it to the cut (Netflix).
- Rule: at least 46 px at 1080p on a dark plate, with the speaker's name (80.lv, Game Developer, Xbox guideline 104).
- Ours: 1 s + 0.3 s a word, one idea a line, whole phrase at once instead of typing. Held upright, size the text by the screen's WIDTH, or the third row is cut off.
- Rule: a one-sided phone call works when the reaction carries the other half (The Guilty; John August).

### Acting for block avatars
- Rule: eyes lead, then head, then body; anticipation before, follow-through after (12 principles).
- Ours: pose the HAND (target and turn) and solve elbow and shoulder from it. A phone looks right when its earpiece is pinned to the ear and the hand is measured from the phone, never the other way round. Block hands need thin finger parts round the handset, touching the fist.
- Ours: glance at something between the camera and the real target, or his head turns away and you lose the face.

### Headlights through a window
- Rule: one hard source through blinds (film noir), headlights as the reveal (Blood Simple). Roblox Beams light nothing: SpotLight for the light, Beam for the visible shaft.
- Ours: per lamp: a shadowed SpotLight, a round Neon disc in the real lens, 4 soft beams, lit drops, and a glare of 48 very faint rings (26 stronger ones showed as bands).
- Ours: the payoff is what the light hits. Cut to the faces before the van. Lower ExposureCompensation in that shot (-0.9), or yellow heads burn out.
- Ours: at low graphics the lot's lamps hardly draw; raise Ambient for outdoor shots only.

### Sound sync
- Ours: a new Sound instance is heard 0.1 to 0.25 s late, even after PreloadAsync. Keep one loaded spare of each in SoundService, play that one, restock.

Sources: backlothelp.netflix.com/hc/en-us/articles/360051554394 and 215758617; 80.lv/articles/10-golden-rules-on-subtitles-for-games;
gamedeveloper.com/audio/how-to-do-subtitles-well-basics-and-good-practices; devdocs.xbox.com/gaming/accessibility/xbox-accessibility-guidelines/104;
studiobinder.com/blog/the-guilty-movie-cinematography-maz-makhani; johnaugust.com/2005/formatting-the-one-sided-phone-conversation;
gamedeveloper.com/production/the-12-principles-of-animation-in-video-games; premiumbeat.com/blog/lighting-for-film-noir;
premiumbeat.com/blog/low-budget-solutions-for-filming-nighttime-car-scenes; devforum.roblox.com/t/light-influence-doesnt-work-on-beams-in-future/2593734.
