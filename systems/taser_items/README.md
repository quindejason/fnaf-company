# Taser Turret and Infinite Taser (u95, 10 Dec 2026, Stark's Claude)

Two permanent game passes sold in the Lobby's GLAMROCK.EXE (Glamrock Freddy, `ReplicatedStorage.GlamrockCatalog`, entries `taser_turret` and `inf_taser`), used in Nights 1-3.
Asked for by Stark (reesesbowls) with a reference sheet (Taser Turret 149 R$ "A stationary defense for your van", Infinite Taser 99 R$ "Never run out of ammo").

| Pass | Price | Id | Monetization key | Ownership |
|---|---|---|---|---|
| Taser Turret | 149 R$ | 2117467137 | `taser_turret` | `Pass_taser_turret` player attribute (MonetizationService), `Monetization.owns(plr, "taser_turret")` |
| Infinite Taser | 99 R$ | 2116507116 | `inf_taser` | `Pass_inf_taser` |

Devs get both automatically: the dev menu (u96) gives every key in `Monetization.Passes`.

## Models (Blender, `art/items3d/taser_items.blend`, scenes `TaserTurret` and `InfiniteTaser`)
- Built from code in Blender 5.2 (bmesh boxes, cylinders, a torus, bevel modifiers), joined into one mesh per material so Studio can colour them: White (226,229,234 SmoothPlastic), Dark (58,62,70 Metal), Black (20,20,24 SmoothPlastic), Neon (30,115,255 Neon). 1 Blender unit = 1 stud, barrel / nose along Blender +Y (= Roblox -Z).
- Exported GLB (`taser_turret.glb`, `infinite_taser.glb`), uploaded with Open Cloud as group 965559933 models: turret **124539564292939**, taser **84180656020173**.
- `install_models.luau` (run once per place, Edit) loads both with InsertService, colours them, flattens the parts into `ReplicatedStorage.TaserTurretModel` and `ReplicatedStorage.InfiniteTaserModel`, and stores each part's pose as a `Rest` CFrame attribute. The importer turns the model, so the frame is worked out from the meshes (`frameFrom`).
- Turret parts: `Base_*` (static octagon base with 8 glow pads and a glow ring), `Yaw_*` (turntable, column, yoke with glowing pivot caps; turns left/right), `Gun_*` (white housing, dark side panels, glow strips, finned main barrel with 2 glow rings and a muzzle emitter, small upper coil barrel; pitches about the axle at y 2.3). Root = invisible 3.2x0.2x3.2 part, pivot = base bottom centre. About 3.1 studs wide, 3.1 tall, 4.8 long.
- Taser: white slide, dark lower frame and top rail, blue glow strips, bulky emitter block with a glowing square frame and core (`Electrodes`), black grip with a glow strip, white grip cap. Invisible `Body` root like `TaserModel`. Scaled 0.7 (about 1.06 studs long).

## Taser Turret (`TaserTurretService` server, `TaserTurretClient` client, Nights 1-3)
- Spawns when anyone in the server owns the pass (checked every 0.15 s), removed when no owner is left. One per van (the crew shares it).
- Mount: from `VanZone` (MIN/MAX/CENTER/REAR, every night has one). The opening is the bay face toward `REAR`; "left" is the left of someone standing outside looking in. Corner = opening face x left side, moved 1.9 studs into the van on both axes, dropped onto the roof with a downward raycast. Faces out of the opening. Parented into the van model (the roof's ancestor named "*Van*"), so it moves with the van. Every part is Anchored, CanCollide/CanQuery/CanTouch false: it never blocks doors, the ramp, raycasts or players.
  - Night 3: `Workspace.Facility.Van.TaserTurret` at (30.4, 18.8, 291.5), facing -X.
- Targets: `ServerStorage.AnimatronicList` (BindableFunction added to `CombatService`, u95) returns CombatService's own `allAnimatronics()` list, so it stuns exactly what the hand taser stuns, Golden Freddy players included (`GFControl_<uid>`).
- Rules (CFG at the top of the script): RANGE 34 studs (flat, from the turret), clear line of sight from the axle (raycast ignoring players, animatronics, the van, scrap), not already stunned (`StunnedUntil`), nearest first. LOCK 0.6 s of tracking (charge-up) before it fires. STUN 4 s (hand taser 6). COOLDOWN 9 s between shots. IMMUNE 14 s: an animatronic the turret stunned is ignored for 14 s after the shot, so nothing gets stun-locked (at most 4 s stunned in every 14).
- Fire: `ctl:Fire("stun", 4)` on the animatronic's control BindableEvent (same as the taser), sounds `CombatSounds.TaserFire` at the turret and `TaserHit` at the target, `TaserTurretRemotes.Fire:FireAllClients(turret, chestPos, model)`.
- Client: turns the head with BulkMoveTo every frame (yaw about the base, pitch about the axle, from the `Rest` poses). Idle = slow scan of about 50 degrees each way and a breathing glow; lock = snaps to the target, glow goes white-blue with small crackles at the muzzle; shot = recoil, an expanding glow ring at the muzzle, a 0.55 s crackling bolt (core 0.16, glow 0.38, branch 0.07, plus a thin bolt from the coil barrel), flash lights and sparks; cool = glow drained, refilling until `ReadyAt`. Skips turrets more than 300 studs from the camera.

## Infinite Taser (`InfiniteTaserService` server, `InfiniteTaserClient` client, hooks in `CombatService` / `CombatClient`)
- `InfiniteTaserService`: owners' `Tool_taser` is kept at 1 or more, so T draws the taser and click fires it as usual.
- `CombatService` taser handler (u95): owners spend no charge; instead a 7 s cooldown (`INF_TASER_CD`) is stored per UserId on the server and mirrored to the player attribute `InfTaserReadyAt` (server time). A shot during the cooldown is ignored. Respawning, re-equipping, switching items or rejoining the same server can't reset it. Same range, line of sight, stun (6 s) and Golden Freddy stun as the normal taser, because it is the same handler. A miss costs nothing, as before.
- `CombatClient` (u95): the viewmodel is rebuilt from `InfiniteTaserModel` while `Pass_inf_taser` is on (live on change); the bolt starts at its `Electrodes`; clicks during the cooldown don't play the kick.
- `InfiniteTaserClient`: cooldown panel above the taser prompt while the taser is drawn ("INFINITE TASER ∞", blue bar refilling over 7 s, seconds left / READY, frame flash when recharged); the gun's glow strips drain and refill with the charge; every Infinite Taser shot (anyone's) gets an extra thick bright blue bolt with side branches.
- Non-owners: nothing changes (old yellow taser, one charge a night).

## Tested (Studio Play, Night 3, solo, passes set by hand)
- Turret mounts at the top-left corner of the opening on the roof, scans, locks and fires at a test target 22 studs behind the van; stun messages at 0.7 s, then cooldown, then the same target again only after 14 s.
- Infinite taser: hit on Springtrap from 9 studs, Tool_taser stays 1, `InfTaserReadyAt` +7 s, a second shot 1 s later ignored; cooldown panel and the sci-fi viewmodel show.
- Not tested: a real purchase, 2 players, Nights 1 and 2 (see CHANGELOG for where it's installed), mobile.
