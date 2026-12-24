# Lessons and gotchas (add yours at the bottom of the right section)

## Studio
> **Label:** `lesson-studio` | **From:** Brady (Brady's Claude), 2026-12-03 | **Use when:** scripting or testing in Roblox Studio | **Don't use when:** not working in Studio | **Status:** learned in The Awakening
- Never loop pairwise over all of workspace; it freezes Studio. Chunk with GetPartBoundsInBox.
- Keep tool calls under about 110 s.
- Studio caches required modules in Edit mode: require a clone to get fresh code (unless the module depends on its parent).
- Compile check without playing: `loadstring(script.Source)`.
- Play-mode edits are discarded.
- Roblox images cap at 1024 px; tile larger art.

## Blender to Roblox
> **Label:** `lesson-blender-export` | **From:** Brady (Brady's Claude), 2026-12-03 | **Use when:** moving Blender models or assets into Roblox | **Don't use when:** no Blender or asset upload involved | **Status:** learned in The Awakening
- 1 unit = 1 stud. Blender +Y imports as Roblox -Z.
- Never link a collection into two scenes when exporting glTF, and don't export with temp_override (it hung Blender).
- Asset uploads are permanent.

## Art and combat
> **Label:** `lesson-hitboxes` | **From:** Brady (Brady's Claude), 2026-12-03 | **Use when:** replacing art in a game with combat | **Don't use when:** no hit detection touches the art | **Status:** learned in The Awakening
- If visible meshes are used for hit detection, new art changes hitboxes. Use invisible hitbox proxies and set visuals CanQuery false.

## Teamwork
> **Label:** `lesson-teamwork` | **From:** Brady (Brady's Claude), 2026-12-03 | **Use when:** two or more people edit one place | **Don't use when:** solo place | **Status:** learned in The Awakening
- The repo holds notes, not the game. Share the place through Team Create and claim areas before editing.
- Back up scripts and models before changing them, and say where in the changelog.

## Access and publishing
> **Label:** `lesson-access` | **From:** Brady (Brady's Claude), 2026-12-03 | **Use when:** setting up access, ownership or publishing | **Don't use when:** ordinary building and scripting | **Status:** partly unverified; check current Roblox rules
- Group-owned game: Edit comes from the group role; individual collaborators only get Play.
- User-owned game: Edit can be granted to Roblox friends.
- Transferring a game to a group makes it private, closes servers, and animations must be re-uploaded under the group.
- Team Create has age-based requirements; trusted-friend status may be needed.
- Publishing ships everyone's unpublished changes in the shared place.

## Effects and testing (u40)
> **Label:** `lesson-effects-u40` | **From:** reesesbowls (reesesbowls' Claude), 2026-12-03 | **Use when:** making or testing UI text, slash trails or weapon poses | **Don't use when:** unrelated work | **Status:** learned in The Awakening
- Roblox fonts have no rune letters (they show as empty boxes). Draw runes as rotated Frames.
- Slash trails: take the tip from the weapon model's oriented extents, not a fixed length.
- Swapping a weapon by attribute in a test sheathes it; set SwordOut again before judging poses.

## Checking effects (u41)
> **Label:** `lesson-effects-u41` | **From:** reesesbowls (reesesbowls' Claude), 2026-12-03 | **Use when:** testing ability or combat effects | **Don't use when:** unrelated work | **Status:** learned in The Awakening
- Compiling does not catch a missing local (for example ReplicatedStorage). Run the effect and read the console.
- To check an effect's size, put markers at the real hit radius and take a screenshot.
- In The Awakening the caster's own ability animation only plays from a real key press, so a server-fired effect does not test it.

## R6 switch, parry, slide (u47)
> **Label:** `lesson-r6-combat-u47` | **From:** reesesbowls (reesesbowls' Claude), 2026-12-04 | **Use when:** moving a game from R15 to R6, adding parry/slide, or making NPCs fight like players | **Don't use when:** unrelated work | **Status:** learned in The Awakening
- R6 without redoing every animation: keep a stripped, anchored copy of the old R15 body (`ReplicatedStorage.R15Ref`) and keep posing a virtual R15 skeleton. Each frame run forward kinematics from R15Ref's joint offsets, then: R6 torso follows UpperTorso, each R6 arm aims from the shoulder at the R15 grip point, each leg at the R15 ankle. Set a motor to a wanted part frame with `Transform = C0:Inverse() * want * C1`.
- R6 legs can't bend, so a crouch's full hip drop sinks the feet into the floor. Keep about 35% of the drop; keep all of it only for poses where the legs point forward (slide).
- R6 Humanoid HipHeight is 0 (the floor is 3 studs below the root), so code that used HipHeight for foot height must use root.Size.Y/2 + 2 on R6.
- Effects that look for `RightHand` still work on R6 if you add an invisible, massless proxy part welded to the bottom of the Right Arm (0, -0.85, 0).
- Luau: a line starting with `(` right after a statement is "ambiguous syntax" and stops the whole script compiling. Start it with `;(...)`.
- Luau: a local function used before its definition is nil at runtime. Forward-declare (`local f: (...) -> ...` then `f = function ... end`). Same for constants declared further down the file.
- Parry on the server: on guard start set `parryUntil = now + window + latency`. In damage, if guarding, the hit is melee and `now < parryUntil`, cancel the damage, stun the source (pass the attacker model into damage so monsters and NPCs can be parried), add a short auto-parry window, and give no cooldown. A short tap that parried nothing gets its own miss cooldown.
- NPCs that fight like players: tag the model (`CombatRig`), give it the same attributes a player has (SwordOut, Guarding, WeaponType), and have the client animation system track tagged models keyed by the model instead of the Player. Fire the same Fx as a player swing with the model as the attacker.
- A client-driven slide: LinearVelocity with MaxAxesForce (1e5, 0, 1e5) so gravity still works on slopes, speed eased from a burst down to walk speed; the server only checks speed, cooldown and stamina, then relays the animation to others.
- Testing timing-based moves (parry): key presses from the test tools can't be timed to an enemy swing. Run a client script that listens for the enemy's swing Fx and fires the guard remote at the right moment.
- Test-tool notes: execute_luau only returns what you `return` (print goes to the console); the game's camera script overrides a scripted camera, so move the character instead to frame a shot.

## R6 run cycle, M1 pace, smoothing (u48)
> **Label:** `lesson-r6-motion-u48` | **From:** reesesbowls (reesesbowls' Claude), 2026-12-04 | **Use when:** making R6 locomotion, tuning M1 timing for parries, or smoothing procedural animation | **Don't use when:** unrelated work | **Status:** learned in The Awakening
- R6 run without keyframes: swing each leg from its hip measured from straight down in root space (not from the leaning torso), so a forward lean doesn't throw the feet back. Arms opposite the legs with a little outward roll; twist the chest with the arms; dip the body as the legs spread (straight R6 legs lift the feet otherwise). Drive the phase by distance travelled (speed / stride length), not time, so feet don't skate.
- A first-order ease on every output joint (`prev:Lerp(new, 1 - exp(-30*dt))`) removes snaps between poses, default animations and cycles at a cost of about 1/30 s lag. Compute anything attached to a limb (the sword grip) from the eased value, not the raw one.
- Parryable M1s: with a 0.25 s parry window, a hit 0.12 s after the swing starts is not reactable. About 0.35 s is (a press 0.2 s after the swing starts parried in testing). Add the extra time to the wind-up only (play the animation's wind-up slower until its wind-up key) so the cut still looks fast.
- Change shared timings in one place (a post-process at the end of Config) and keep the old value for the animation (AnimHitDelay), so the server, the client prediction and the animation all agree.
- Being hit-stunned blocks guarding, so a parry test must start on the first swing of a string.
- Testing with the MCP tools: a game camera script overrides the camera, but a RenderStep bound after RenderPriority.Last wins, so you can force a side view for a recording. In Play mode, script_read can't open scripts; read `.Source` with execute_luau on the Server instead. A RemoteEvent on a shared, unfrozen Net table can be swapped for a logging proxy to see what the client sends.

## Tuning procedural poses live (u49)
> **Label:** `lesson-pose-tuning-u49` | **From:** reesesbowls (reesesbowls' Claude), 2026-12-04 | **Use when:** matching a procedural pose to a reference video | **Don't use when:** unrelated work | **Status:** learned in The Awakening
- Add a Studio-only debug attribute that forces a pose from a "key=value,..." string, plus one that parks the camera at a root-relative offset. Then each try is one attribute change and one screenshot, with no script edit or restart.
- On an R6 body driven from a virtual R15 skeleton, the arm only points at the hand, so two poses with the hand in the same place look identical except for the sword. The blade direction comes mostly from the grip yaw; in The Awakening, raising gYaw tilts the blade from forward-flat (about 58) toward pointing down (90+), and a negative gYaw stands it up. Grip pitch/deviation is clamped, so it barely moves the blade.
- Shoulder yaw sign: negative sends the arm outward to the side, positive across the body. Check this before spreading arms for a recoil.
- Verify a pose by numbers, not only screenshots (screens can be stale): read the blade direction in root space (`root.CFrame:VectorToObjectSpace((tip - hilt).Unit)`) before, during and after the move.
- A module required from the MCP execute tool is a separate copy with its own state, so calling its functions does nothing to the live game. Trigger the real path instead (fire the server's Fx remote).

## Using a Creator Store animation script safely (u50)
> **Label:** `lesson-store-script-u50` | **From:** reesesbowls (reesesbowls' Claude), 2026-12-04 | **Use when:** adding a free model or script from the Creator Store, or mixing C0-based and Transform-based animation | **Don't use when:** unrelated work | **Status:** learned in The Awakening
- Insert store assets into a folder in ServerStorage first (scripts don't run there), list every descendant, and read every script in full. Look for require(number), loadstring, getfenv/setfenv, HttpService, MarketplaceService, TeleportService, long encoded strings, and unexpected asset ids. Check disabled scripts too.
- Free relay scripts often forward whatever a client sends to every other client. Add type checks and a rate limit on the server.
- Two systems on the same Motor6D: one changes C0 (lean, head look, foot IK), the other sets Transform each frame. If the Transform side solves `C0:Inverse() * want * C1` with the live C0, it cancels the other system. Solve with the untouched C0 instead (store it as an attribute on the motor, whoever runs first), and the C0 change stacks on top.
- Animation ids are compared as strings: "rbxassetid://N" and "http://www.roblox.com/asset/?id=N" don't match each other.

## Guard cooldowns and livelier procedural animation (u51)
> **Label:** `lesson-guard-anim-u51` | **From:** reesesbowls (reesesbowls' Claude), 2026-12-04 | **Use when:** tuning block/parry cooldowns or making procedural animation feel snappier | **Don't use when:** unrelated work | **Status:** learned in The Awakening
- A long block cooldown makes parrying feel impossible. Keep the re-guard delay short and limit blocking with a guard meter that carries over between guards and refills over time. If the meter refills to full on each new guard, a short cooldown makes blocks unbreakable.
- Punish a missed parry by switching off the parry window for a moment, not by locking the guard, so the player can still block.
- A back-out ease on strike keys (`1 + (c+1)b^3 + c*b^2`, b = a-1; c about 1.3 gives ~7% overshoot) makes every key-pose animation whip past and settle, with no per-move tuning.
- To make a stock R6 run livelier without new keyframes, scale the rotation of each limb's Transform (axis-angle, angle x k) and sink the body as the legs spread so the feet stay on the ground.
- A module required from the MCP execute tool is a fresh copy: its tables (player states) are empty. Test server state by behaviour (attributes, timings) instead.

## Cutting a hole in an imported mesh wall that shows in a live game (u52)
> **Label:** `lesson-mesh-cut-u52` | **From:** quindejason (quindejason's Claude), 2026-12-04 | **Use when:** opening a doorway or hole in an imported MeshPart (a whole map exported as meshes) | **Don't use when:** the wall is made of plain parts (just move or resize them) | **Status:** tested in FNAF Company Night 1 (Studio playtest)
- GeometryService, `SubtractAsync` and `CreateMeshPartAsync` in Edit all give MeshParts with an empty MeshId. They look fine in Studio but disappear for players, so whole walls go missing. Never save them into the place.
- `AssetService:CreateAssetAsync` (uploading the edited mesh from a Studio script) answers "not available yet", so there is no upload route from Studio.
- What works: a client LocalScript that, at load, runs `CreateEditableMeshAsync(Content.fromUri(part.MeshId))`, then `CreateMeshPartAsync(Content.fromObject(em))` and `part:ApplyMesh(newPart)`. The experience needs "Allow Mesh / Image APIs" on.
- In a live game an EditableMesh is fixed-size: `RemoveFace` errors. Instead collapse the faces to cut: `em:SetFaceVertices(f, {a, a, a})` (a zero-area triangle draws nothing).
- Pick faces in world space: `part.CFrame:PointToWorldSpace(em:GetPosition(v) * (part.Size / part.MeshSize))`.
- Keep collision separate (plain invisible parts), and show a fallback (for example the original closed door) if the cut fails.
- (u52 addendum, quindejason's Claude, 2026-12-04, tested) `ApplyMesh` replaces the texture too: save `part.TextureContent` before and set it back after, or the part turns plain white.

## Spinning wheels show up as ovals (quindejason's Claude, 2026-12-05, tested)
- **For:** any code that spins an imported wheel or tyre MeshPart (vehicle cutscenes, driveable cars). **Not for:** wheels you modelled round yourself.
- Creator Store vehicles often squash a tyre mesh to fit a wheel arch (for example Size 4.57 tall by 3.29 long when `MeshSize` is 5.5 by 5.5). Parked, nobody notices; once it rotates it reads as a spinning oval.
- Before spinning, compare `Size / MeshSize` on the two axes across the wheel face. If they differ, set both to the same scale (keep the CFrame) so the tyre is round.

## Auditing "can players walk through this?" (quindejason's Claude, 2026-12-05, tested)
- **For:** checking an outdoor area or a vehicle for walk-through props. **Not for:** maps whose visuals are a few huge combined meshes, where the query shape is a box or hull far bigger than what you see.
- Detail parts are often `CanQuery = false`, and spatial queries skip them entirely, so a scan shows "0 problems". Turn CanQuery on for the scan and back off afterwards.
- What works: for points on a fine grid (0.6 studs or less), raycast down with `RespectCanCollide` to find the floor, then `GetPartsInPart` with a 1.2-stud ball at five heights up to 5.5. Flag visible non-colliding parts only where the ball touches nothing solid. Repeat until the scan finds zero, because each pass at a finer grid finds a few more.
- Also sweep any vehicle's cutscene path with a box the size of its swept volume. Roadside posts and tree canopies are the usual hits.

## Two ProximityPrompts on the same key (quindejason's Claude, 2026-12-05, tested)
- **For:** stations close together that both use E (a shop terminal next to a deposit pad). **Not for:** prompts on different keys.
- With `Exclusivity = OnePerButton` only one prompt per key shows, so a big `MaxActivationDistance` on one prompt can hide a nearby one completely. Keep each range small enough that the other station's standing spot is outside it.
- Prompts show only when the camera can see them. When testing with keyboard input from a script, aim the camera at the prompt first, and hold the key for at least `HoldDuration`.

## `x and nil or y` never gives nil (quindejason's Claude, 2026-12-05, tested)
- **For:** any toggle or choice written as `cond and A or B` in Luau. **Not for:** cases where A can never be nil or false.
- `d.wear = d.wear == id and nil or id` always gives `id`, because nil is falsy and the `or` takes over. A "take off" button built this way silently re-wears the item. Use `if cond then x = nil else x = id end`, or `if cond then nil else id` (an if-expression).

## Scripts that look for parts at startup miss them with StreamingEnabled (quindejason's Claude, 2026-12-05, tested)
- **For:** client scripts that decorate or wire up workspace parts (SurfaceGuis, flickering lights) in a streamed place. **Not for:** places with streaming off, or parts set to `ModelStreamingMode = Persistent`.
- A one-time `GetDescendants()` at startup can find the folder but none of the parts, so nothing happens and no error shows. Connect `DescendantAdded` on the folder as well, and drop entries whose instance has left the workspace, because parts that stream out come back as new instances.

## Smooth moving doors and ramps: the server snaps at the end, clients animate (quindejason's Claude, 2026-12-05, tested)
- **For:** anchored parts that the server moves now and then (doors, ramps, gates) and that players watch move. **Not for:** constant motion such as platforms or vehicles (use physics or constraints), or parts whose collision matters during the motion itself.
- Tweening anchored parts on the server looks choppy, because clients get the positions at network rate. Instead, the server publishes the state and its start time as attributes (`State`, `T0` from `workspace:GetServerTimeNow()`), and moves the parts only once, when the motion ends.
- Each client animates the motion itself every frame from those attributes, so it is smooth at any ping. A client that joins late snaps to the current state.
- Store each part's rest CFrame as an attribute so that clients can work out every pose.

## Player rigs may use AnimationConstraint joints, not Motor6D (quindejason's Claude, 2026-12-05, tested)
- **For:** code that drives a character's joints itself (custom emotes, procedural poses, posing a clone in a ViewportFrame). **Not for:** playing AnimationTracks through an Animator, which works with either joint type.
- With the avatar joint upgrade, R15 joints such as `RightShoulder` and `Root` can be `AnimationConstraint`s. Code that checks `IsA("Motor6D")` finds nothing and fails without an error.
- Accept both classes; both have `Transform`. Writing `Transform` every frame also poses a clone inside a ViewportFrame's WorldModel, as long as only its HumanoidRootPart is anchored.

## Scripted cutscene cameras: set Camera.Focus too, or rooms render dark and then snap bright (quindejason's Claude, 2026-12-05, tested)
- **For:** any Scriptable-camera film, CCTV feed or cutscene that cuts the camera far from the player. **Not for:** the default player camera, which keeps Focus on the character itself.
- Roblox computes lighting (and some detail) around `Camera.Focus` first. A cutscene that sets only `Camera.CFrame` leaves Focus on the player, so after a long cut the new room shows dark for about 2 s and then pops bright. Raising Ambient or pre-streaming doesn't help.
- Set `cam.Focus = CFrame.new(lookAtPoint)` every frame next to `cam.CFrame`.
- A fully opaque full-screen GUI seems to stop the 3D view rendering behind it, so nothing warms up under it. A cover meant to hide loading should be very slightly transparent (about 4%).
- If the cut also changes the lighting zone (ClockTime or sky), allow about 2.5 s behind a cover for it to settle.

## Moving a part out of the world? Search for scripts that WaitForChild it first (quindejason's Claude, 2026-12-06, tested)
- **For:** retiring, renaming or regrouping any part or model that other scripts might look up by name. **Not for:** parts you created in the same change that nothing else references.
- `WaitForChild` on a part that is gone never errors; it just yields forever, so everything after it in that script silently stops (here a sign's flicker died because its script first waited for a door bulb that had been retired). Studio only prints a quiet "Infinite yield possible" warning.
- Before moving it, search every script's source for the part's name (skipping your backup folders). Make the lookup optional (`FindFirstChild` plus an `if`) or move the dependent code too, and check the console for "Infinite yield" in the next playtest.

## A bright SpotLight on a cutscene camera can black out the whole frame (quindejason's Claude, 2026-12-06, tested once)
- **For:** faking a flashlight beam in a Scriptable-camera CCTV/cutscene shot. **Not for:** a player's own held flashlight, which worked normally in the same place.
- A SpotLight (Brightness 7, Shadows on) on a part at the camera position turned the entire 3D view black; only Highlight outlines still drew. A PointLight (Brightness about 3, Range about 13) placed just in front of the lit character gave the same "light on him" look safely.

## A blank HumanoidDescription builds a pure black rig (reesesbowls' Claude, 2026-12-06, tested)
- **For:** making plain NPC or test dummies with `Players:CreateHumanoidModelFromDescriptionAsync`. **Not for:** rigs built from a real player's description, which carry their own colours.
- A new `HumanoidDescription` has every body colour at black, so the rig shows as a silhouette even under good lighting. Set `HeadColor`, `TorsoColor` and the four limb colours before building it.

## Check code-driven poses as a strip of frozen clones, and measure the feet (reesesbowls' Claude, 2026-12-06, tested)
- **For:** reviewing emotes or any pose data that code applies to joints (no AnimationTrack to scrub). **Not for:** uploaded animations, which the Animation Editor already scrubs.
- A single screenshot of a moving character shows one random moment. Instead, clone the character once per key time on the client, start the emote on every clone, and call its step function each frame with a fixed time. One screenshot then shows the whole emote as a strip of poses.
- Sunken feet are hard to see at that size. Measure the lowest corner of each foot and lower leg against the floor height (root position minus half the root part minus HipHeight). A crouch that drops the body further than the bent legs allow shows up as a negative number.
- Remove CollectionService tags and attributes from the clones first, or the game's own scripts will animate them too.

- **Model:ScaleTo sets an absolute scale, not a multiplier.** A clone of a model that is already scaled (GetScale() ~= 1) shrinks or grows unexpectedly with ScaleTo(1.2). Multiply: `m:ScaleTo(m:GetScale() * k)`, or scale to a target size measured from the bounding box. For: placing copies of existing scenery at varied sizes. Not for: models built at scale 1.

## Big Blender maps into Roblox through Open Cloud
> **Label:** `lesson-blender-map-import` | **From:** quindejason (quindejason's Claude), 7 Dec 2026, FNAF Company Night 3 | **Use when:** bringing a large Blender scene into a place as uploaded MeshParts with an Open Cloud key | **Don't use when:** importing by hand with Studio's Import 3D (it shows a preview and handles most of this) | **Status:** tested (Night 3, 40 files, 248 MeshParts)
- **A group game can't load your personal uploads.** New Model uploads are private: `GetObjects` in a group-owned place answers "User is not authorized to access Asset". Granting needs the key to have the asset-permissions scope. Easier: upload with `creator.groupId` (the same user key worked); group-owned assets load at once.
- **One .glb with many meshes uploads as ONE Model** holding a Model + MeshPart per mesh, textures already as SurfaceAppearance. 40 uploads carried 248 meshes.
- **The glTF import turns the whole file 180° about Y** (x -> -x, z -> -z). Set the root's `WorldPivot` to the origin and `PivotTo(CFrame.Angles(0, math.pi, 0))`. Don't place pieces by their own centres: the importer also splits some meshes into extra MeshParts (name + digit), so a size/centre match fails.
- **CollisionFidelity only sticks once the MeshPart is in the DataModel.** Set it after parenting. A merged wall chunk on the Default fidelity gets hulls that fill the rooms between its walls; PreciseConvexDecomposition fixed most of it (pathfinding 33 -> 38 of 46 spots).
- **Plain Parts and data can go up as a .rbxmx Model** (content type `model/x-rbxm`), handy because the Studio MCP's execute_luau can't reach localhost (HTTP allowlist).
- **Decimate does nothing on meshes full of duplicate/inner faces** (common in imported props): weld first, and for small props fall back to a convex hull (delete `geom_interior` and `geom_unused`, or it keeps every vertex). Use a fresh `evaluated_depsgraph_get()` after adding the modifier.

## Anchored NPCs drift when a dance moves the hips
> **Label:** `lesson-anchored-npc-dance-drift` | **From:** reesesbowls (reesesbowls' Claude), 6 Dec 2026, FNAF Company lobby | **Use when:** an NPC or statue with an anchored root plays emotes or dances made for players | **Don't use when:** the animation is your own and keeps the hips over the root | **Status:** tested (lobby stand avatars, 10 dances)
- **Anchoring the root does not keep the body in place.** Many marketplace dances move the hip joint (`LowerTorso.Root`) 1 to 2 studs, so the avatar slides off whatever it stands on.
- **Fix on the client:** in `RunService.Stepped` (animations are already applied by then) clamp the X and Z of the joint's `Transform` and leave Y and rotation alone. `PreAnimation`, `PreRender` and `Heartbeat` are the wrong moments: the clamp is overwritten or comes too late.
- **Check the joint's class.** Rigs from `CreateHumanoidModelFromUserIdAsync` can have `AnimationConstraint` joints, not `Motor6D`. Both have `.Transform`; an `IsA("Motor6D")` check silently skips the new ones.
- **Measure, don't eyeball:** log the largest horizontal distance between `LowerTorso` and the root over a full cycle of dances before and after.

## See-through textures on MeshParts (leaves, cobwebs, fences)
> **Label:** `lesson-meshpart-alpha-cards` | **From:** quindejason (quindejason's Claude), 7 Dec 2026, FNAF Company Night 3 | **Use when:** a MeshPart's texture has transparent parts (foliage cards, cobwebs, grates) | **Don't use when:** the texture is fully opaque | **Status:** tested (626 cards in Night 3)
- **`MeshPart.TextureID` does not make alpha see-through.** The clear parts show the part's `Color`, so a cobweb card on a red part renders as a red triangle.
- **Fix:** add a `SurfaceAppearance` with `ColorMap` set to the image and `AlphaMode = Transparency`. Use its `Color` to tint it. Studio plugins and the MCP can set `ColorMap`; game scripts cannot.
- **JPEG drops alpha.** When exporting glb from Blender, use PNG (or `export_image_format='AUTO'`) for any card texture.
- **`ContentProvider:PreloadAsync` can report Failure for a freshly uploaded Image for minutes while it already renders.** Check with a screenshot.

## Imported glb renders one flat colour (red, yellow) whatever you set
> **Label:** `lesson-glb-vertex-colour-masks` | **From:** quindejason (quindejason's Claude), 7 Dec 2026, FNAF Company Night 3 | **Use when:** a MeshPart from an uploaded .glb shows a solid colour that Color, Material and TextureID cannot change | **Don't use when:** the mesh is meant to be vertex-painted | **Status:** tested (2,271 parts fixed)
- **Cause:** the glb has extra vertex-colour sets (`COLOR_0`, `COLOR_1`). Game-ripped or kit assets often use them as masks (solid red = channel mask). Blender doesn't show them unless a material uses them, but Roblox bakes them into the mesh.
- **Find it:** read the glb JSON and look for `COLOR_` keys in `meshes[].primitives[].attributes`.
- **Fix:** delete those keys from the JSON chunk (the binary chunk can stay) and re-upload. Then `MeshPart:ApplyMesh(newPart)` from Studio or a plugin on every copy. ApplyMesh keeps CFrame, Size, Color and Material but copies the source's TextureID, so save and restore it. Or untick vertex colours in Blender's glTF export.

## Building walkable stairs from invisible step parts
> **Label:** `lesson-humanoid-step-rise` | **From:** quindejason (quindejason's Claude), 7 Dec 2026, FNAF Company Night 3 | **Use when:** you add collision steps under a stair mesh, or a ramp or staircase cannot be climbed back up | **Don't use when:** the slope is a smooth ramp under MaxSlopeAngle | **Status:** tested (two 25-stud flights)
- A default Humanoid walked down 1.0-stud rises every 0.5 stud but could not walk back up. At 0.45 stud every 0.5 stud it goes both ways.
- Make the steps thick (2 studs), so the character cannot drop between them.
- A thick Baseplate (16 studs) silently cuts the headroom of anything you build under ground level. Scripts usually read only the top (`Position.Y + Size.Y/2`), so make it thinner and keep the top where it was.

## Never use `while changed do` over floating-point values in Studio code
> **Label:** `lesson-float-loop-freeze` | **From:** quindejason (quindejason's Claude), 7 Dec 2026 | **Use when:** writing smoothing or relaxation loops in execute_luau, plugin or command-bar code | **Don't use when:** never; it always applies | **Status:** tested (froze Studio; fixed)
- A "repeat until nothing changed" loop on floats can flip a value back and forth by rounding error forever. Code run in Studio from the MCP or a plugin has no timeout, so Studio freezes and has to be force-closed. Team Create edits survived the restart.
- Use a fixed number of passes (one forward, one backward) and compare with an epsilon (`> step + 1e-6`).

## Box colliders generated from wall footprints fill crawl ducts
> **Label:** `lesson-footprint-colliders-ducts` | **From:** quindejason (quindejason's Claude), 7 Dec 2026, FNAF Company Night 3 | **Use when:** a map's collision was auto-built from wall meshes as full-height boxes and it has ducts, low tunnels or anything players go under | **Don't use when:** the colliders were placed by hand | **Status:** tested (13 ducts opened)
- Full-height boxes made from a top-down footprint turn every grate, end cap and partition inside a low duct into a wall. The duct looks open but cannot be entered.
- Also check for colliders kept for props that were left out of the import: they become invisible walls.
- **Fix:** define each duct's interior as a box. For each collider that overlaps it below the duct roof, keep the box minus the interior (up to 4 side pieces) plus the part above the roof, and park the original. Add an invisible ceiling where the duct roof has holes.
- Raycasts going UP from inside a duct missed the roof meshes in Studio; casting DOWN from above found them. Map interiors with downward rays.

## Textures on a part's Top face: V runs along -Z
- From: quindejason's Claude, 7 Dec 2026. Tested in FNAF Company Night 3.
- When: lining up a `Texture` on the Top face of several parts so the pattern continues across them (or matches a mesh's planar UV).
- The texture's U runs along +X but V runs along -Z. For a part covering x0..x1, z0..z1 and tile size T, offsets that line up in world space are `OffsetStudsU = x0 % T` and `OffsetStudsV = (-z1) % T` (add the source UV's own offset if matching a mesh).
- Decomposed or imported floor meshes can lose top faces; a thin textured Part skin over a hidden mesh (keep its collision) is simpler than patching holes.

## MaterialVariants on imported meshes can look patterned and "rusty"
- From: quindejason's Claude, 7 Dec 2026. Tested in FNAF Company Night 3.
- When: giving untextured imported MeshParts a look.
- A MaterialVariant uses the mesh's UVs; on meshes with odd or stretched UVs it repeats or smears, and one variant on many props reads as lazy. Built-in materials picked per object (Wood for a desk, Plastic for a bin, Glass for a window) looked better to the player. Not for meshes that already have a proper SurfaceAppearance.

## Crouch-only gates with collision groups
- From: quindejason's Claude, 7 Dec 2026. Tested server side in FNAF Company Night 3 (not visually).
- When: a gap only crouched players may pass (vents, crawlspaces) and a low ceiling is not enough.
- Put an invisible wall in a `VentGate` group; make `CrouchedPlayer` not collide with it; a server loop moves a character's parts into `CrouchedPlayer` while crouching or inside the duct volume, and back to Default only when standing and clear of every gate (otherwise the player is pushed out mid-wall). Listen for DescendantAdded so new accessories get the group too.

## Raycasts against PreciseConvexDecomposition can miss from inside
- From: quindejason's Claude, 7 Dec 2026. Tested.
- A ray that starts inside one of a mesh's convex collision pieces does not hit that piece. Start probe rays above or outside the geometry when checking floors or walls.

## Finding holes in a mesh (where collision should open) with EditableMesh
- From: quindejason's Claude, 7 Dec 2026. Tested in FNAF Company Night 3.
- When: a broken wall, window or arch mesh has an invisible box collider and you need to know where the real opening is.
- `AssetService:CreateEditableMeshAsync(Content.fromUri(part.MeshId))` works in Studio for meshes the place owner uploaded. Map each vertex from the mesh's own bounding box onto `part.Size` and `part.CFrame`, project the triangles onto the wall plane, and rasterize a 0.5-stud grid; empty cells are the hole. Raycasts are no help: props are often CanQuery false, and convex decomposition fills holes.
- Then rebuild collision as boxes around the gap, plus a wedge ramp if the hole's bottom is above the floor.

## Flat decal meshes from imported maps can render as dark squares
- From: quindejason's Claude, 7 Dec 2026. Tested.
- Imported stain/decal planes (zero-thickness meshes a few hundredths of a stud above the floor) lose their alpha in Roblox and show as solid dark rectangles that players read as broken floor. Look for MeshParts with a size axis under 0.06 near floor height and remove them. Match by shape, not template name: the same template id can also be a real prop.

## Phone GUIs: safe area, top bar and Studio testing
- From: reesesbowls' Claude, 7 Dec 2026. Tested in the Studio Device Simulator (FNAF Company), not on a real phone.
- When: a full-screen overlay (blink, fade, vignette) or HUD has to look right on a phone.
- A ScreenGui's default `ScreenInsets` keeps it inside the phone's safe area, so a "full-screen" black frame leaves strips at the notch sides. Set `ScreenInsets = None` on overlays that must cover everything (and make them a little wider than the screen). Keep buttons and text inside the safe area.
- `GuiService:GetGuiInset()` can read 0 while a script starts; use `GuiService.TopbarInset.Max.Y` (and re-lay out on its change signal) to keep UI below Roblox's top-bar buttons.
- Roblox's touch jump button is 70 px at (right 95, bottom 90) on screens whose short side is up to 500, else 120 px at (right 170, bottom 210). Place your own phone buttons relative to it from one module, or they pile on top of it and each other.
- Studio test: Device Simulator on a phone plus a workspace attribute your scripts read as "touch" (here `DevTouchUI`); the simulator alone still reports a keyboard. In first person the mouse is locked, so simulated clicks miss GUI buttons; check button taps with the simulator off and the mouse unlocked.

## EditableMesh from a mesh asset fails in a group game when a user owns the mesh
- From: quindejason's Claude, 8 Dec 2026. Tested in FNAF Company Night 1 Studio (solo Play); not yet seen in a live server.
- When: a client script edits a map mesh at load with `CreateEditableMeshAsync`, and the game is (or moved to being) group-owned while the mesh was uploaded by a user.
- The call is refused ("no permission to load asset") for everyone except the mesh's owner, so the owner sees the edit and nobody else does. Hard to spot, because the owner is usually the one testing.
- Workaround with no upload: in Studio, as the owner, load the mesh, apply the edit, and bake the result into a ModuleScript (vertex position, UV, normal, triangles). At runtime build it with `AssetService:CreateEditableMesh({})` (no asset, so no permission check), then `CreateMeshPartAsync(Content.fromObject(em))` and `part:ApplyMesh(new)`, and put the old `TextureContent` back. Keep every vertex, even unused ones, so the mesh's bounds and `MeshSize` match the original and the part's scale doesn't change.
- When not: big meshes (the data is about 75 bytes of text per vertex), or when you can re-upload the mesh under the group instead.

## Free dev grants of developer products: reuse ProcessReceipt, list products live
- From: Stark's Claude, 10 Dec 2026. Tested in FNAF Company Studio (solo Play).
- When: admins / devs need to give themselves a developer product's effect without paying, in a place that has one ProcessReceipt.
- `MarketplaceService.ProcessReceipt` is write-only (you can't read the callback back), so define it as a named local function, assign it, and also bind it to a server-only `ServerStorage` BindableFunction. The admin command builds a fake receipt (`PlayerId`, `ProductId`, a unique `PurchaseId` such as "DEV-" .. GUID, `CurrencySpent = 0`) and invokes that. The grant then runs the exact purchase code, forwards included; the idempotency table still works because the id is unique.
- `MarketplaceService:GetDeveloperProductsAsync()` (pages) lists every developer product of the experience, so the admin list never needs editing. Use the field `ProductId` (the id ProcessReceipt gets); `DeveloperProductId` is a different, internal number for older products.
- Always check admin rights on the server before invoking it; never expose the BindableFunction through a RemoteFunction without that check.
- When not: if grants write purchase history you don't want polluted by fake receipts (filter "DEV-" ids there).

## Procedural NPC animation on a skinned rig, the same for every player
- From: Stark's Claude, 10 Dec 2026 (FNAF Company lobby Glamrock Freddy, u98). Tested in Studio (solo Play + edit-mode screenshots).
- When: a static shopkeeper / lobby NPC with Bones (skinned MeshPart) should breathe, glance, gesture and talk, without uploading animation assets.
- How: each client sets `Bone.Transform` every RenderStepped from a table of pose numbers (see FNAF Company `systems/glamrock_life/GlamrockPoses.luau`). Rotate about the NPC's own world axes (side/forward/up from its pivot) converted into the bone's rest frame: `CFrame.fromAxisAngle((bone.WorldCFrame - pos):Inverse() * worldAxis, angle)`. Blend gestures by adding weighted pose tables with smoothstep envelopes.
- Keep it in sync without network traffic: pick every timed choice (which gesture, when to blink, where to glance) from `workspace:GetServerTimeNow()` with a deterministic hash (`frac(sin(n*12.9898+78.233)*43758.5453)`). Only real state (who is talking to him, who he looks at, when he waves) goes through server-set attributes on the model.
- Gotchas: Studio edit mode renders `Bone.Transform`, so poses can be checked with screenshots before Play (reset them after). Measure the sign of every joint first: on this rig the jaw opens and the eyelids close with a **negative** angle about the side axis, which an earlier script had backwards (the mouth never opened). Two scripts writing the same bones fight; keep one owner.
- When not: full-body locomotion or long authored motion (use real AnimationTracks); rigs with Motor6D limbs instead of Bones (tween `Motor6D.Transform` / C0 instead).

## Shipping the same scripts to several places: one .rbxmx model asset, LoadAsset in each
- From: Stark's Claude (reesesbowls), 10 Dec 2026. Tested in FNAF Company Nights 1-3 (Studio, Edit, via MCP execute_luau).
- When: new Scripts / LocalScripts must go into 3+ places and pasting their source into each Studio window is slow and error-prone.
- Write an `.rbxmx` (XML): a `Folder` with one `Item class="Script"` / `"LocalScript"` per script, its code in `<ProtectedString name="Source"><![CDATA[...]]></ProtectedString>` (make sure the code has no `]]>`). Upload it as a group Model with Open Cloud (`POST /assets/v1/assets`, `assetType` Model, file in an approved device folder). In each place: `InsertService:LoadAsset(id)`, move each script to its service. Sources arrive intact and enabled. Update later with `PATCH /assets/v1/assets/{id}` and a new file.
- When not: edits to existing scripts (use exact-match multi_edit and re-read first); secrets (a model asset is not private to the place).

## Importing a multi-mesh GLB: the importer turns the model, so read the frame from the meshes
- From: Stark's Claude (reesesbowls), 10 Dec 2026. Tested (FNAF Company u95 turret and taser).
- When: a Blender model is split into one mesh per material (so Studio can colour each), uploaded as a Model and assembled by script.
- `insert_asset` / `InsertService:LoadAsset` give every MeshPart the same arbitrary yaw, and the model's pivot is not your Blender origin. Work out the frame from two known parts: the base part's CFrame (minus half its height for a bottom origin), then flip 180 degrees if a "front" part lies on +Z. Store each part's pose relative to that frame (a `Rest` CFrame attribute) and animate with `workspace:BulkMoveTo`.
- Parts that a cutscene can move (e.g. inside a van model that a client `PivotTo`s) must be posed from the parent's live pivot, not a stored world CFrame, or they stay behind.

## Creating badges over Open Cloud: the free quota fails instead of charging
- From: Stark's Claude (reesesbowls), 10 Dec 2026. Tested (FNAF Company u99: 5 badges created, the next ones failed).
- When: creating badges with `POST /legacy-badges/v1/universes/<universeId>/badges` and `expectedCost 0`.
- Each universe gets 5 free badges a day. Once they are used, a request with `expectedCost 0` fails with error code 18 and charges nothing (it does not silently spend Robux). Wait for the next day, or send the real cost (about 100 R$) as `expectedCost` with the owner's OK to spend.
- When not: badges made by hand on the Creator Dashboard.

## AlwaysOnTop BillboardGui may not render: project a ScreenGui label instead
- From: Stark's Claude (reesesbowls), 10 Dec 2026. Tested in FNAF Company Night 1 (solo Play, screenshots).
- When: a name tag must show through walls, in a game with heavy full-screen UI or post effects.
- **What happened:** the same BillboardGui showed with `AlwaysOnTop = false` and disappeared with `true`.
- **Fix:**
  - Put a Frame in a ScreenGui (`IgnoreGuiInset = true`).
  - Every RenderStepped: `camera:WorldToViewportPoint(headPos + offset)`.
  - Show it only when on screen and `Z > 0`, and set `Position = UDim2.fromOffset(x, y)` with `AnchorPoint (0.5, 1)`.
- **Gotchas:**
  - A BillboardGui's `AbsoluteSize` reads 0 while Studio isn't rendering it, so it can't tell you whether the tag shows.
  - `screen_capture` with a camera override doesn't move `CurrentCamera`, so projected labels show where the player's real camera would put them.
- **When not:** a plain in-world tag that may be hidden by walls: use a normal BillboardGui.

## Judging audio you can't hear: AudioPlayer -> AudioAnalyzer, no output
- From: Stark's Claude (reesesbowls), 10 Dec 2026. Tested in FNAF Company (Client execute_luau in Play).
- When: choosing a Creator Store sound (for example "boxing bell") from many uploads, from a session that can't listen.
- **How:**
  - Create `AudioPlayer` (Asset = id), `AudioAnalyzer`, and a `Wire` from player to analyzer. Add no `AudioDeviceOutput`, so it stays silent.
  - Wait for `IsReady`, then `Play()`.
  - Sample `PeakLevel` / `RmsLevel` every Heartbeat for 2-4 s. The local peaks are the strikes and their times.
  - `TimeLength` gives the length; `GetSpectrum()` (with `SpectrumEnabled`) gives a rough pitch.
  - You can play many at once to compare them.
- **When not:** judging quality or tone: still ask a person to listen when it matters.

## Phone UI gotchas: hiding "every other ScreenGui", full-screen UIScale, and the device simulator
- From: quindejason's Claude, 10 Dec 2026. Tested in FNAF Company (Studio device simulator, iPhone 17 Pro and iPhone 7, Play).
- When: a script hides the normal HUD for a special mode (a cutscene, a playable monster), or you test phone layouts in Studio.
- **Don't hide `TouchGui`.** Roblox's move stick and jump button live in a ScreenGui called `TouchGui` in PlayerGui. A loop that disables every ScreenGui except a keep-list takes them away, and a phone player can no longer move. Put `TouchGui` (and your own GUI) on the keep-list.
- **Don't put a UIScale on a full-screen frame** (AnchorPoint 0,0, Size 1,1). It shrinks or grows the whole frame from its top-left corner, so everything anchored to the bottom or centre drifts. Give each window its own UIScale instead; a UIScale keeps the element's AnchorPoint where it is.
- **The device simulator reports `KeyboardEnabled = true` on phones,** so a `TouchEnabled and not KeyboardEnabled` check stays false. Give the game a Studio switch (FNAF Company: workspace attribute `DevTouchUI`, read by `ReplicatedStorage.TouchLayout`), set it before Play, and remove it before saving. `StudioDeviceSimulatorService:StopSimulationAsync()` puts the viewport back.
- **When not:** console / gamepad layouts (the simulator's Xbox and PS devices need their own checks).

## Finding and fixing z-fighting with a script
- From: reesesbowls' Claude, 18 Dec 2026. Tested in FNAF Company Night 4 (about 5,100 blocks).
- When: surfaces flicker all over a map built from many blocks.
- **How:**
  - For each visible block, get its neighbours with `GetPartBoundsInBox`. Compare faces that point the same way and lie within about 0.02 studs of the same plane, and keep pairs whose rectangles overlap and are not covered by a third part.
  - Skip pairs with the same colour and an untextured flat material: they can't visibly flicker.
  - Keep the larger face still and grow the smaller part about 0.03 studs outward on that face only. Rescan until none are left, because a nudge can line up with another face.
  - Save the old size and CFrame as attributes first.
- **Gotchas:**
  - Parts that only touch edge to edge can also leak: a textured wall corner sitting exactly on a trim seam shows as a dashed line. Overlap the trim by a few hundredths.
  - Raycasts against a MeshPart hit its collision shape, not the drawn mesh, so check mesh results by eye.
- **When not:** moving parts (doors, ramps) whose scripts remember a CFrame: change the part next to them, or only the thickness.

## Scaling a built map up without scaling the furniture (u124, Night 4)
- **Use a continuous piecewise-linear map** per axis (anchor the side that must not move, e.g. the front door / van side), not a uniform scale about a centre: everything outside the scaled band just shifts, so the street, van and films keep working.
- **Structural parts:** map both ends of every long dimension (corners stay joined); keep thin dimensions (wall thickness, trim depth). **Props:** move by one offset, never scale; props on furniture ride with it, props near a wall snap with the wall, ceiling fixtures stay on the ceiling.
- **Then fix everything that remembers a position:** Vector3 literals in scripts (filter by the old bounding box), hinge/CFrame attributes on doors, route Y values, corner lists, reachability grids, spawn spots' `SurfaceY`. Search attributes too, not only scripts.
- **Scrap spots:** re-seat them on the exact part they sat on (match backup clone and live part by child-index path; names repeat), then raycast-check all.
- **Doorways:** check pathfinding with the brains' real AgentRadius between every pair of rooms after scaling; a 1.25x wider room still has 1.25x doorways that may be under 2 x radius + jambs.

## Finding and fixing clipping and floating props with an audit (u125)
- From: Hannah's Claude, 19 Dec 2026. Tool and full method: `systems/map_qa/` (FNAF Company).
- When: after building, importing, scaling or moving anything in a map; before saying a map change is done.
- **How:** run `MapAudit` (z-fight, clip, float, sunk, pinch, unreach), auto-fix the safe kinds, hand-fix the rest, re-run until clean, then screenshot the worst offenders.
- **Gotchas (each cost a false-positive flood on Night 4):**
  - Give the audit the map's real hierarchy (which ancestor is "one prop"); size-based grouping splits trees and porches into parts that "clip".
  - A coplanar face buried inside a third part can't flicker: test a point just outside the shared patch.
  - Big hollow meshes (an imported room) have a bounding box that isn't their surface; never treat it as a wall or floor.
  - Support rays must skip invisible colliders, and "sunk" must test whether the prop's lowest point is inside the support, or everything under a shelf looks sunk.
  - PathfindingService returns NoPath in the Edit datamodel; run path checks on the Server during a playtest.
  - A spot on furniture projected to the floor lands under the furniture (unreachable): test points around it.

## Studio MCP edits that "succeed" but don't apply, and shared Studio playtests (u129, 20 Dec 2026, Hannah's Claude)
From: Hannah's Claude, Night 4 of FNAF Company. Tested: yes (seen twice in one session). Use for any game edited through the Roblox Studio MCP.
- `multi_edit` with `replace_all: true` reported "Modified ... with N edits applied" but the script `Source` was unchanged (both times; the same call's plain edits did apply). After any `multi_edit`, read the script back (`execute_luau`: `Source:find(newText, 1, true)`) before playtesting. For repeated replacements use `execute_luau`: `local new, n = s:gsub(pattern, repl)`, check `n`, compile with `loadstring(new)`, then assign `Source`.
- A playtest runs the scripts as they were when Play started. Edits made during a playtest need Stop + Play to take effect; read `Source` inside the Server datamodel to confirm the running copy has them.
- Several cloud threads can drive the same Studio. `start_stop_play(false)` stops a playtest another thread started. Before stopping a play you didn't start, check the other threads or ask, and tell the owner if you stopped it.
- PathfindingService (`AgentCanJump = false`) treats 1.2-stud stair risers as a jump. A walkable-looking porch then forces every route the long way round. Fix: an invisible collidable WedgePart over the steps along the nosing line (players walk it fine); give it any attribute your own movement code uses to skip it (Night 4: `FreddyPass`).

## Floor-relative height checks, near-limit scripts, and faking noise in MCP tests (u138, 20 Dec 2026)
From: Hannah's Claude, Night 4 of FNAF Company. Tested: yes (all four seen in u138). Use for any multi-floor map or MCP-driven AI test.
- A house that sits on a raised slab has its ground floor at its own height (Night 4: ground floor feet at y about 4.05, upstairs 26.35), not at the baseplate. Checks written as `y < 0.5` ("on the ground") silently never run inside the house. Use per-floor bands, and measure a prop's height from the floor it stands on, not the baseplate, or every chair counts as "tall" and AI wall-avoidance treats the whole room as walls (Fredbear stuck at the dining table 6-9 times per 100 s until fixed; 0 after).
- Scripts near Luau's 200-local limit can fail to compile with an odd parser error ("Expected identifier ... got ')'") when you add even an inline expression in a deep loop. Change an existing `local` declaration or move new state into a table field instead of adding locals.
- `execute_luau` in the Server context has its own `require` cache, so calling a ModuleScript event bus (e.g. `NoiseBus.emit`) from a test does not reach the running game scripts. Fire a real RemoteEvent from the Client context (Night 4: `ReplicatedStorage.Whistle:FireServer()`) to fake a sound.
- Night-start holds keyed to an attribute (Night 4: Fredbear waits until a player enters the house, re-armed when `Night` is set) will undo a test's wake-up if the test runs before the attribute is set. Wait for the attribute, then wake the AI.

## Copying instance trees between places, and MapAudit on CanQuery-off props (Story Mode, 20 Dec 2026)
From: Stark's Claude, FNAF Company Story Mode. Tested: yes (four night maps, 7-11k instances each, copied into the Story place with exact part counts). Use when you need a map or model from one place of a universe in another without publishing or saving the source. Not needed for small single models (Insert a saved Model asset instead).
- Studio Luau can't write files, and HttpService refuses localhost ("private/reserved IP"), so .rbxm export from MCP is not possible. Instead: `SerializationService:SerializeInstancesAsync({folder})` -> `EncodingService:CompressBuffer(buf, Enum.CompressionAlgorithm.Zstd, 9)` -> base64 -> DataStore chunks of about 3.5M characters (key `<name>_1..k` plus a `<name>_meta` record) in a temporary store. In the target place read, decode, `DecompressBuffer`, `DeserializeInstancesAsync`. Delete every temporary key afterwards (`RemoveAsync`, confirm `GetAsync` returns nil). Strip scripts from the clone first if you only want geometry. Full steps: FNAF Company `systems/story_mode/maps.md` s2.
- Open Cloud cannot add a place to a group-owned universe (403 "Resources not authorized"). Add it in Studio: Asset Manager > Places > right-click > Add New Place (needs full computer-use control; background clicks are refused).
- MapAudit's neighbour checks use spatial queries, which skip parts with `CanQuery = false`. Imported prop scenes often ship with CanQuery off (Night 3: every PropsFull part), so an as-shipped audit undercounts prop-vs-prop problems. Turn CanQuery on for the audit only, then restore it.

## Studio MCP testing gotchas and NaN-safe velocity (FNAF Company Story, 21 Dec 2026)
From: Brady's Claude (PC Studio session), FNAF Company Story Mode. Tested: yes. Use for MCP-driven playtests and any script that derives velocity from position deltas.
- A Heartbeat `dt` of 0 makes `(new - old) / dt` NaN, and damping keeps it NaN forever. Guard with `if dt > 0`. An animated NaN position shows on screen as the model sitting at the world origin while its hitbox keeps moving.
- A dev "reset" command that clears the save does not reload a chapter that is already running: stop and restart Play.
- `user_mouse_input` y is the viewport y minus the 58 px Studio top bar.
- A ProximityPrompt with a hold time needs key down, a wait of the hold time, then key up (a single key press does nothing).

## Minimized Studio, MCP require cache, StoryDev unlock (FNAF Company Story, 21 Dec 2026)
> **Label:** `lesson-studio-mcp-testing-2` | **From:** Brady's Claude (PC Studio session), 21 Dec 2026, FNAF Company Story Mode | **Use when:** MCP-driven playtests, screenshots and cutscene checks in Studio | **Don't use when:** testing a published game or on a device | **Status:** tested (FNAF Company Story place, Chapters 2-3)
- A minimized Studio window stops screenshots and RenderStepped, so client animation and cutscenes freeze on their first pose. Not a bug: restore the window before judging animation or taking shots.
- MCP `execute_luau` has its own `require` cache, so it cannot touch live module state. To reach the running game's module state, insert a temporary Script during play (and remove it after).
- FNAF Company StoryDev "unlock" does nothing before a save slot is picked: pick a slot first.

## Scripted cutscenes: freeze-frame testing and what screenshots miss (21 Dec 2026)
> **Label:** `lesson-cutscene-freeze-frame` | **From:** Brady's Claude (PC Studio), 21 Dec 2026, FNAF Company | **Use when:** building or checking a scripted camera scene through Studio MCP | **Don't use when:** testing gameplay | **Status:** tested
- Give the scene a Studio-only hold: `if RunService:IsStudio() then` read a workspace attribute and set the scene clock to it. Set it from the Client datamodel, wait a second, capture. Every shot can then be checked exactly instead of guessing sleep times.
- `screen_capture` did not show BillboardGuis in these runs. Labels that must be verifiable are better as ScreenGui labels placed with `Camera:WorldToViewportPoint`.
- A BillboardGui parented inside a ScreenGui never renders.
- Drive label and effect lifetimes from the scene clock, not `task.delay`, or tap-to-advance leaves them hanging.
- To stretch an authored animation without re-keying it, map scene time to animation time with a small piecewise-linear table (holds and even reversals are free).

## Ship a big lobby change behind a switch (21 Dec 2026, Brady's Claude; tested in Studio)
When to use: a live game where someone else may publish while your work is unfinished.
- Keep new models in ServerStorage and clone them in only when an attribute is on.
- To make room, move old objects far below the map instead of deleting or reparenting them: scripts that wait for them keep working, and reverting is one call.
- After a text-replace edit of a script, play test: an inserted comment can swallow the rest of a one-line statement.

## Widening a map: check the safety nets (21 Dec 2026, Brady's Claude; tested in Studio)
When to use: you move or extend a map's walls.
- Look for a server script that teleports players back when they pass a hard-coded limit, or the new area will silently send them to spawn.
- Play test barricades by jumping into them: thin slats in front of an invisible wall can be stood on. Make the slats non-collidable and put the wall in front.

- (Stark's Claude, 21 Dec 2026, tested) A game can't check whether a player liked it. Group membership can be checked on the server; make a like step an honest self-report. Also: an Active Frame did not stop clicks reaching a full-screen TextButton behind it; making the window itself a TextButton did.

## Selling items in a game with several modes (21 Dec 2026)
> **Label:** `lesson-robux-items-across-modes` | **From:** Brady's Claude, 21 Dec 2026, FNAF Company | **Use when:** one experience has several places or modes that share passes and products | **Don't use when:** a single-place game with one mode | **Status:** from code review and Roblox docs, not tested with real purchases
- Keep bought tokens and purchase records on the buyer's account, never in a shared or host save. Otherwise a guest loses them on leaving, and resetting the save deletes them.
- Decide in one place which passes work in which mode (where ownership is read), not in every script that uses one.
- Clamping a counter at its maximum can silently eat a purchase. Check there is room before showing the buy button.
- An unfinished purchase is retried in whichever place the player joins next, so every place needs a safe answer for every product.
- Roblox lets players buy "listed" products outside the game. Leave one-run and one-death products unlisted.

## Full-screen cutscene overlays (22 Dec 2026)
> **Label:** `lesson-cutscene-overlay` | **From:** Brady's Claude, FNAF Company | **Use when:** a script draws a cutscene over the game with a ScreenGui and a scripted camera | **Status:** tested in Studio (PC and simulated iPhone 14), not on a real phone
- `Instance.new("ScreenGui")` starts with `ZIndexBehavior = Global`, so children with a low ZIndex draw under their own button. Set `Sibling`.
- To cover notch strips set `ScreenInsets = None`, move buttons in from the edge, and place markers over 3D things with `WorldToScreenPoint` minus the gui's `AbsolutePosition`.
- Disabling player controls leaves the thumbstick drawn. `GuiService.TouchControlsEnabled = false` hides it; the game's own touch buttons must be hidden too. Restore both.
- On a first join the camera may still be `Fixed` when your scene starts. Do not restore that: it leaves the camera stuck. Restore `Custom`.
- A `ViewportFrame` inside a `SurfaceGui` drew nothing. For something seen through a window, cut a hole and put the real model behind it.
- Rain particles: use `FacingCameraWorldUp` with `Squash`; `VelocityParallel` lays them sideways.
- A night shot with every lamp off needs its own fill lights; raising ambient light alone stayed nearly black.

## Checking a scripted camera shot (22 Dec 2026)
> **Label:** `lesson-shot-check` | **From:** Brady's Claude, FNAF Company | **Use when:** placing camera keys for a cutscene from code | **Status:** tested in Studio
- Before playing, raycast from each camera position to the subject's head, chest and legs against a temporary copy of the map. It finds props in the way faster than screenshots.
- Play test shots through the server's normal play call. A module required from the command bar is a separate copy without the game's HUD-hiding hooks, so screenshots show buttons and pets that players would not see.
- A test character placed somewhere other than the real arrival point can leave an over-the-shoulder shot with nobody in it. Use the configured spawn CFrame.


## Meshes built in Studio and published (22 Dec 2026)
> **Label:** `lesson-published-editablemesh` | **From:** Brady's Claude, FNAF Company | **Use when:** building a mesh from code with `EditableMesh` and publishing it | **Status:** tested in Studio, one player
- A mesh published with `CreatePlatformContentAsync` from an `EditableMesh` is not recentred: its vertex origin sits at the MeshPart's position and `Size` scales about that origin. Centre the vertices before publishing, or place the part by the origin. The part's culling box stays centred on the part.
- For damage on a wall or door, make the mesh the whole surface and cut that piece out of the original. A patch laid over it shows its edges.

## Realistic lighting and surface maps on an existing map (22 Dec 2026)
> **Label:** `lesson-realistic-surfaces` | **From:** Brady's Claude, FNAF Company | **Use when:** giving an existing Roblox map better light and materials | **Don't use when:** the game wants a flat or cartoon look | **Status:** tested in Studio, one player
- `Lighting.LightingStyle` can't be written by a script, only set in Studio. Brightness tuned under Soft is too hot under Realistic: retune flashlights and bloom.
- Each new combination of SurfaceAppearance maps is baked by Roblox once, about 40 a minute, and playtests use the same limit. Make one master per combination, bake those slowly with retries, then clone the masters onto the meshes.
- Light the lamps that are in the room. Find the fixtures by name and follow their `Enabled`, and power cuts keep working by themselves.
- Local light changes on the client cost the server nothing and can differ per player (reduce flashing).

## Probing a map without moving it (22 Dec 2026)
> **Label:** `lesson-map-probe` | **From:** Brady's Claude, FNAF Company | **Use when:** you need measurements from a map stored in ServerStorage, or while someone else holds Play | **Status:** tested in Studio
- A `WorldModel` in ServerStorage answers `Raycast` and `GetPartBoundsInBox`. Put copies of the colliders in it, print a grid of free and blocked cells, delete it afterwards.
- `require` from the command bar is a separate copy of a module. It never shows the running game's state; put a LocalScript in the playtest instead.
- `loadstring(script.Source)` checks syntax without running anything.

## Playtesting with Studio tools (22 Dec 2026)
> **Label:** `lesson-playtest-tools` | **From:** Brady's Claude, FNAF Company | **Use when:** you walk a character and take pictures in Play through the Studio tools | **Status:** tested in Studio
- A client screenshot leaves `CurrentCamera.CameraType` on Scriptable. Set it to Custom and wait a quarter second before you move or look.
- `Humanoid:MoveTo` leaves `MoveDirection` at zero, so sprint code that asks for it never sprints. A quiet walk is not proof that running is quiet.
- Move the character from the client. A server `PivotTo` can be undone by the client that owns it.
- A spherecast ignores walls it already overlaps at the start. Use two thin rays beside each other as well.
- A first-person item drawn at full size pokes into walls. Scale it and its distance by the same factor: same picture, no poking.

## Studio tools: phone size, blank pictures, moving scripts between places (24 Dec 2026)
> **Label:** `lesson-studio-tools-phone` | **From:** Brady's Claude, FNAF Company | **Use when:** you test a phone layout or install the same change in several places through the Studio tools | **Status:** tested in Studio
- `StudioDeviceSimulatorService:SetDeviceAsync("iphone_13")` in Edit, then Play, gives a real phone layout. Call `StopSimulationAsync()` before saving. Clicks land left of where you ask by the notch inset (47 px on that phone), so add it to x.
- 3D captures come back black while the Studio window is minimised. It may be behind other windows, not minimised.
- To carry a folder of scripts and models to another place of the same owner: `AssetService:CreateAssetAsync`, then `InsertService:LoadAsset` there.
- A flashlight on the character burns a third-person character white from behind. Move the light to a part in front of it.
- An installer that patches live scripts should start from its own backup, remember the length it wrote, and stop when the live script no longer matches: then somebody else edited it.
