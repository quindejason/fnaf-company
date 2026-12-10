# Cupcake companion: model, rig and animations

> **Label:** `art-cupcake-companion` | **From:** reesesbowls (reesesbowls' Claude, cupcake rig thread), 10 Dec 2026 | **Use when:** showing, holding or animating the cupcake companion item in any place | **Don't use when:** changing cupcake gameplay (loot pick, inventory, shop, remotes): that is the "Glamrock Freddy shop and cupcake item" thread's code, which calls this API | **Status:** see "Tested" below

Visual side only. Nothing here does gameplay, networking, inventory or loot logic.

## What is in each place
| Instance | What it is |
|---|---|
| `ReplicatedStorage.CupcakeCompanion` | The rigged model. Clone it per cupcake. |
| `ReplicatedStorage.CupcakeAnimator` | ModuleScript that animates a clone. Run on every client. |

Assets (all owned by the FNAF Company group 965559933):
| Asset | Id |
|---|---|
| Mesh parts (FBX upload, Model) | 120050967668592 |
| Eye texture (Image, pink iris) | 99265945849952 |
| Candle texture (Image) | 140296011385183 |
| CupcakeAnimator module package (Model holding the ModuleScript; re-upload a new version when the module changes) | 94004309365624 (revision 3 = current) |

Sources: Stark's upload `chicas-cupcake.zip` (`cake.fbx` + textures). The FBX had an armature with 12 bones and all colours missing (grey). The Blender working copy split it into 9 rigid pieces by its own vertex groups (no remodelling): cup wrapper, frosting, two buck teeth (one "Mouth" piece), two eyeballs, two eyelid shells, candle stick, flame. Export: Blender scale x2, FBX `global_scale=0.01` (1 Blender unit = 1 stud), then `ScaleTo(0.85)` in Studio (was 0.55 until 10 Dec 2026; Stark asked for a bigger cupcake).

## Rig
```
CupcakeCompanion (Model, PrimaryPart = Root, scale 0.85, ~1.17 x 2.15 x 1.19 studs)
  Root            invisible anchored Part at the BOTTOM CENTRE of the cup; front = -Z (LookVector)
  Body (Model)
    CupcakeBase   paper cup          <- Root.BodyJoint (pivot: bottom centre)   lean, tilt, hop, squash
    Frosting      pink frosting head <- CupcakeBase.FrostingJoint (pivot: top of cup)   spring lag/wobble
    Candle        candle stick       <- Frosting.CandleJoint (pivot: candle foot)       spring wobble
    Flame         Neon flame + CandleLight <- Candle.FlameJoint                         spring + flicker
  Face (Model)
    LeftEye/RightEye   textured eyeballs <- Frosting.*EyeJoint (pivot: eyeball centre)  gaze
    LeftLid/RightLid   black upper lids  <- Frosting.*LidJoint (pivot: eyeball centre)  blink, squint, wide, tilt
    Mouth              buck teeth        <- Frosting.MouthJoint (pivot: top of teeth)   open/chomp/grin
```
- Every part except Root: unanchored, Massless, CanCollide/CanTouch/CanQuery false. All joints are Motor6Ds.
- "Left" = the cupcake's own left (-X when it faces -Z).
- Squash and stretch is real: the animator resizes the parts (volume kept: Y x s, X/Z x 1/sqrt(s), clamped 0.62..1.38) and scales the joint offsets, pivoting on the bottom of the cup.
- NPC/item only: it is never a player character, so the R15-only DevEx rule doesn't apply to it.

## API (`ReplicatedStorage.CupcakeAnimator`)
```lua
local Anim = require(ReplicatedStorage.CupcakeAnimator)
local ctrl = Anim.attach(model)          -- starts the idle loop (RenderStepped on clients)

ctrl:Play(name, opts?) -> seconds         -- in-place clips, list below
ctrl:HopTo(pos, {kind="short"|"long"|"return", seed=n}) -> seconds   -- one hop, moves Root
ctrl:TravelTo(pos, {seed=n, returning=bool}) -> seconds   -- chain of varied hops + pauses, straight line
ctrl:ReleaseTo(groundPos, {seed=n, faceToward=pos}) -> seconds    -- hand -> floor, 4 phases
ctrl:FinalJumpTo(handCFrame | function() return CFrame end, {seed=n}) -> seconds -- floor -> hand + settle
ctrl:LookAt(Vector3 | BasePart | Model | nil)   -- eyes (and a bit of body) track it
ctrl:SetHeld(true|false)                 -- calmer idle in the hand; also stops following a hand function
ctrl:Connect(function(event, info) end)  -- sound/FX hooks
ctrl:Stop()      -- back to idle (crossfaded)
ctrl:Destroy()   -- also automatic when the model is destroyed
ctrl:Step(dt)    -- manual stepping (tests; disconnect ctrl.conn first)
```
- **Root motion** (HopTo, TravelTo, ReleaseTo, FinalJumpTo) writes `Root.CFrame` only while `Root.Anchored` is true. While it is welded to a hand, only the body animates.
- **Ground:** each landing raycasts down from 3 studs above the target (ignores the cupcake itself; add more with `table.insert(ctrl.ignore, inst)`, e.g. characters).
- **Same show for everyone:** pass the same `seed` (and the same start/target) on every client. All variation (hop height, timing, spins, pauses, glance side) comes from it.
- **Durations** are returned so gameplay can wait, then call the next step. `TravelTo` returns the exact total of the plan.
- **FinalJumpTo** with a function follows a moving hand during the flight, and after landing keeps the Root glued to that function until gameplay calls `ctrl:SetHeld(true)` (after welding it back), `ctrl:Stop()` or starts another move.
- **Speed knobs** (module revision 3, Stark asked for faster hops): `Anim.TIME_SCALE = 0.78` multiplies every hop's wind-up, air time and settle (lower = faster; wind-up never below 0.09 s). `Anim.HOP_LENGTH_SCALE = 1.3` multiplies the length of each hop in `TravelTo` (fewer, longer hops). Hop arcs scale with the model (`k` = Frosting.Size.X / 1.378), so the bigger model also jumps higher. Measured in the Lobby: 20 studs out in 6.2 s (~3.2 studs/s incl. pauses and searches), 20 studs back in 3.9 s (~5.1 studs/s), landing error 0.000.
- **Crossfades:** every switch blends from the exact current pose (0.06 to 0.2 s), so clips never snap or reset the pose.

### Clips (`Anim.Clips`)
| Name | What it does | Notes |
|---|---|---|
| `Cupcake_Idle` | stop the current clip, back to the living idle | idle always runs underneath |
| `Cupcake_Idle_LookAround` | dip, servo-quick glances L/R/up with small body follow | 2.0 s |
| `Cupcake_Idle_CuriousTilt` | slow tilt with one eye squinted, holds, comes back | 1.9 s |
| `Cupcake_Release` | same as `ReleaseTo(opts.to)` | ~2.3 s |
| `Cupcake_Takeoff` | crouch, glance, stretch up (no root motion) | for gameplay that owns its own arc |
| `Cupcake_Hop_Short` / `_Long` | one hop; with `opts.to` it is `HopTo` | long = deeper crouch + head tilt + glance first |
| `Cupcake_Landing` | squash, rebound, settle (`opts.intensity` 0..1) | |
| `Cupcake_Search` | pause, three glances in random order, tilt + squint, little bounce to resume | 1.75 s |
| `Cupcake_Discovery` | sudden stop, eyes lock on `opts.target` (wide, no blinking), two excited hops | 1.45 s |
| `Cupcake_Collect` | leans in, mouth opens, CHOMP, gulp, chews | `opts.item` (Part/Model) is shrunk into the mouth on that client |
| `Cupcake_Excited` | crouch then a double bounce with body twist, big grin | 0.95 s |
| `Cupcake_Return` | return-style hop (faster, more lean, sometimes a full spin); with `opts.to` it moves | |
| `Cupcake_Return_FinalJump` | same as `FinalJumpTo(opts.hand)` | |
| `Cupcake_Reattach` | settling bounce in the hand, content half-closed eyes | 0.7 s (FinalJumpTo already includes a settle) |
| `Cupcake_Startled` | jumps on the spot, freezes, then slow cautious looks | 2.1 s |
| `Cupcake_Satisfied` | small bounce, content squint and sway | 1.4 s |
| `Cupcake_PlayfulShake` | quick side-to-side shake | 0.85 s; used now and then on the way back |

### Events for `ctrl:Connect`
`Takeoff {kind}`, `Land {kind, intensity}`, `Discover`, `Excited`, `Chomp`, `Gulp`, `Startled`, `Reattach`. No sounds are played by the animator (no suitable cupcake SFX existed in the places); hook sounds here if wanted.

### Collect visual
`Play("Cupcake_Collect", {item = lootPartOrModel})`: at the chomp the client hides the real item locally (`LocalTransparencyModifier = 1`) and flies a visual clone into the mouth, spinning and shrinking. The real item is untouched on the server: gameplay must remove or move it. The local hide is undone after 2.5 s in case the item stays.

## Suggested gameplay sequence (for the gameplay thread)
1. In hand (welded): `ctrl:SetHeld(true)`.
2. Use: unweld, anchor Root at its current CFrame, `ReleaseTo(floorPointInFront, {seed, faceToward = firstWaypoint})`.
3. Out: for each path waypoint `TravelTo(wp, {seed})`; near the loot `Play("Cupcake_Discovery", {target = loot})`, then `Play("Cupcake_Collect", {item = loot})`, then `Play("Cupcake_Satisfied")`.
4. Back: `TravelTo(wp, {seed, returning = true})` per waypoint toward the player.
5. Near the player: `FinalJumpTo(function() return handCFrame end, {seed})`, then weld it to the hand and `SetHeld(true)`.

Stark's target rules (10 Dec 2026, implemented by the gameplay thread, not by the animator):
- **Range limit** = the distance from the van to the pizzeria's front door.
- **Pick the middle item, not the closest:** sort the items in range by distance and take index `ceil(n/2)` (1 item -> 1, 2 -> 1, 3 -> 2, 4 -> 2, 5 -> 3). With an even count it takes the closer of the two middle items.

## Animation direction used
- Anticipation before every major action: a tiny crouch, then a head tilt and/or a quick servo-fast glance, then the jump (long hops, release and final jump have the longest wind-up).
- Animatronic touch: eye moves and small head ticks use a "servo" ease (fast, tiny overshoot, hard stop).
- Secondary motion: springs on frosting (lags the body's acceleration and rotation), candle (lags the frosting, wobblier) and flame (lags the candle, plus flicker); squash has its own spring so landings jiggle.
- Idle: two out-of-phase breathing sines, eye saccades every 0.7-2.2 s, blinks every 2.2-5.5 s (18% double), and a random personality beat every 1.6-4.5 s (tilt, glance, look up, mischievous squint, servo tick, tiny bounce, look-around). Held: half the amplitude, fewer beats.

## Installing / updating in a place
`art/cupcake/install_cupcake.luau` rebuilds both instances from the assets above (run it in Studio's command bar or through the MCP, Edit mode; it replaces old copies). To change the animation: edit `art/cupcake/CupcakeAnimator.luau`, pack it into an .rbxmx (Folder > ModuleScript `CupcakeAnimator`), upload it as a new revision of asset 94004309365624 (Open Cloud `PATCH /assets/v1/assets/94004309365624`), then re-run the installer in every place. Or edit the ModuleScript in each place by hand.

## Where it is installed (10 Dec 2026, revision 3 + scale 0.85 everywhere, saved in Team Create, not published)
| Place | placeId | Status |
|---|---|---|
| Lobby | 105872289367070 | installed (Studio window is titled "[NIGHT 3]" but it is the Lobby) |
| Night 1 | 139034145196316 | installed |
| Night 2 | 123299741456715 | installed |
| Night 3 | 133237505331886 | installed (10 Dec 2026, revision 3) |

## Tested
- In the Lobby place (Studio, Play mode, client): every clip in `Anim.Clips` plays to the end with no errors; `TravelTo` 8 x 6 studs and back lands exactly on target; `ReleaseTo` from 3 studs up lands on target; `FinalJumpTo` a moving hand ends exactly on the hand (0.000 studs) and stays glued to it; events fire (Takeoff/Land per hop, Discover, Excited, Chomp, Gulp, Reattach, Startled).
- Pose strips checked by screenshot: long hop (crouch, glance, lean, stretch, air, squash, rebound), discovery, collect, satisfied, startled, curious tilt, excited; eyelid angles calibrated by a sweep.
- One full live sequence recorded (release from a moving hand, travel, discovery, collect of a test part, satisfied, return hops, final jump into the moving hand).
- Not tested: with the real loot items or the real tool/hand weld (the gameplay thread's code), two clients side by side, a phone.
- Gotcha found: Motor6D.Transform does not move parts in Edit mode, so pose tests must run in Play (or Run) mode.
