# P0-03: read-only audit of Nights 1-4

20 Dec 2026, Stark's Claude, Roblox Studio on Stark's PC (Edit mode, Team Create).
**Read-only:** nothing in the Lobby or any Night place was changed, saved or published. Only the editor camera moved (for screenshots). MapAudit was run with `A.run` only (no `fix`, `store` or `mark`).

Files on Stark's PC, `RobloxModels/story_mode/audit/` (not in git):
- Floor plans (SVG, top-down, x right / z down, walls from the invisible collider/wall parts): `N1_plan.svg`, `N2_plan.svg`, `N3_plan.svg`, `N4_plan_ground.svg`, `N4_plan_upper.svg`. Source data + plotter: `plan_data/` (`plot_plan.py`, `N*.json`).
- Screenshots (Edit viewport, night lighting, so dark): `N1_top_ingame.jpg`, `N1_stage.jpg`, `N1_office.jpg`, `N1_kitchen.jpg`, `N1_lot_van.jpg`, `N2_stage.jpg`, `N2_office_to_hall.jpg`, `N2_foxy_cage.jpg`, `N2_west_vent.jpg`, `N3_entrance_hall.jpg`, `N3_party_tables.jpg`, `N3_stage_dark.jpg`, `N4_exterior.jpg`, `N4_foyer.jpg`, `N4_garage.jpg`.

| Place | Id | Streaming | Map | Animatronics (brain script) |
|---|---|---|---|---|
| Night 1 | 139034145196316 | on | Blender pizzeria `PizzeriaMap`, 16 rooms | Freddy (FreddyBrain), Bonnie (BonnieBrain) |
| Night 2 | 123299741456715 | on | `Night2Map`, 4 mesh chunks + vents | Toy Bonnie (BonnieBrain), Foxy (FoxyBrain), Balloon Boy (BBBrain), Mangle (MangleBrain) |
| Night 3 | 133237505331886 | on | `Facility.Walls.Night3Map` (Fazbear's Fright), basement + 14 vent ducts | Springtrap (SpringtrapBrain) |
| Night 4 | 111983232059145 | on | `House` + `BedroomMap2`, two floors | Nightmare Fredbear (`workspace.Freddy`, FreddyBrain), Nightmare Chica (`workspace.Springtrap`, SpringtrapBrain + ChicaRules), Nightmare Foxy (FoxyBrain) |

All four places share the same game frame: van on a parking lot, scrap quota rounds (GameLoop), hide spots, one life + spectate, blink meter, DevTools (group rank >= 254).

---

## Night 1 (139034145196316)

**Workspace:** Freddy, Bonnie, Facility, PizzeriaMap (16 room Models: Saferoom, Restrooms, Backstage, PirateCove, DiningArea, Office, EastHall, ShowStage, WHallCorner, WestHall, Kitchen, Lamps, EHallCorner, SupplyCloset, FloorBars, Entrance; 419 non-colliding MeshParts), MapCeiling, TimeHub, HorrorSetup, Baseplate, SafeSpawn, GoldenFreddySpawn. Workspace attribute MapScaleK = 1.25.

**Facility:** ScrapSpots 24; Walls 396 (all invisible); Solids 2343 invisible collider Parts; OfficeDoors (DoorL/R, PanelL/R, HallLightL/R); HideSpots 8 (Locker1-6, KitchenDoor, BackstageDoor); NavBlockers 148; ParkingLot (Facade, Ground, Props, Roadside, Forest); Van; DepositTerminal.

**Size:** building x -78..75, z -78..194, y -1..34 (153 x 272 studs). Van x 10..66, z 278..312. Van cargo zone (VanZone) (28.5, 3, 289.6)-(50.4, 20, 300.4); exit door inside (1.9, 0, 180), wall z = 186, second door (-30.5, 0, 180).

**DevTools teleport spots:** Office (0, 3.2, -52.5), StageFront (0, 141.2), Dining (0, 96.2), WestHall (11.2, 11.9), EastHall (-11.2, 11.9), PirateCove (24.4, 88.8), Restrooms (-50.6, 101.9), SupplyCloset (30, 30.6), Entrance (9.4, 169.4), Backstage (45, 116.9), Base (0, -150).

**FreddyBrain** (70k chars): SIZE 0.75; sight 30 studs, 50 deg half-FOV, close sense 7, notice 0.9 s; HEAR_MULT 2.5, HEAR_ERR 0.1, hears during a chase; blind lunge 16; LOSE_TIME 6; CATCH_DIST 5.6; CHASE 2.25 (~13.5 studs/s); SWIPE_DMG 55 (one-shot on hard/nightmare); swipe shield 3 s; INVESTIGATE 1.35; no lurking; UNSEEN_BOOST 1.75; turn 1.8/3.4; HOME (-1.2, 0, 155); siege give-up 9 s; grudge 14 s. Uses HuntPlanner, OutsideRule and `ServerStorage.MapReachable` (StringValue, 30k chars, flood fill on a 1.875 grid).

**BonnieBrain** (79k): sight 70 / 75 deg / close 10, notice 0; HEAR_MULT 0.5, HEAR_ERR 0.18, no hearing in chase; LOSE 6; CHASE 2.6 (~15.6); SWIPE 35; INVESTIGATE 1.65; UNSEEN_BOOST 2.6; lurk gap 25-45 s; HOME (6.5, 0, 155); freezes while watched; flank chance normal .55 / hard .7 / nightmare .85, flank gap 12.

**OutsideRule** (animatronics leaving the building): lost sight 8 s, max 40 s outside, stuck 5 s, cap = clamp(players-1, 1, 2), sealed when the van ramp is shut.

**Difficulty module:** SPEED normal .85 / hard 1.25 / nightmare 1.4; SENSE 1/1/1.4; LOSE 1/1/2; PAY 1/1.5/2; Rookie: speed .72, sense .8, lose .7.

**Shared systems (names):** GameLoop (QUOTA 160, ROUND_TIME 420, INTERMISSION 8, QUOTAS_BY_NIGHT {2,4}, DAWN_TIME 120, BOARD_HOLD 4, DRIVE_TIME 9, SCRAP_PER_NIGHT 99, REVIVE_GRACE 12, ARRIVAL_TIME 18.4), HubService (credits ledger, DataStore `CreditGrants_v1`; the `ServerStorage.CreditGrant` BindableFunction exists only in the Lobby; N4Items writes directly), VanRamp/VanRampFx, VanSpawnGuard/VanSpawnFix, VanDriveOff, SupplyTerminal, Movement (WALK 11, SPRINT 17, CROUCH 5, stamina drain .2 / regen .14, carry weight slow .006 per lb, min .7), CrouchService, Health (StarterCharacterScripts, empty = no regen), LifeService (one life, spectate), CombatService, BlinkService (fill normal 30 / hard 24 / nightmare 20 s, eyes shut .42 s) + BlinkMeter, TutorialTape (DataStore `TutorialSeen_v1`, TAPE_MAX 46), PlaceConfig (NIGHTS table, SHOP), Monetization + MonetizationService + NightProducts, DevTools + DevPanel, HideSpots, OfficeDoors, DoorScare, HuntPlanner, MatchService, NightResults, Telemetry, NoiseBus, GoldenFreddyService, CupcakeService, FriendlyFreddyService, PrankJumpscare, TaserTurret, N4Items, MotionRadar, AvatarRules.

**MapAudit** (read-only, roots PizzeriaMap depth 2, Walls/HideSpots/OfficeDoors/MapCeiling depth 1; structure = Walls, MapCeiling, FloorBars): 867 parts, 16 units. dup 0, zfight 14 (OfficeDoors HazardLow strips vs the doors), clip 16 (door frames, hide doors and office doors poking into invisible walls/ceiling, max 0.86 studs), float 0, sunk 0, outside 1 (Locker1).
Second pass (Walls + Solids + HideSpots + OfficeDoors, clip only): 2835 parts, clip 10 (HideSpots into walls 4, OfficeDoors into walls 6); Solids vs Solids 0.
Limitation: the pizzeria meshes are merged per material (`*_Node`) and MapAudit skips names containing "Node", so props inside PizzeriaMap are not checked one by one.

## Night 2 (123299741456715)

**Workspace:** Night2Map (Folder: mesh chunk Models Part1-4, x -144..68, z -89..118), Vents (WestVentCeiling, EastVentCeiling, LinkVentCeiling, 3 VentZones), Facility, TimeHub, Bonnie (Toy Bonnie), Foxy, Mangle, BalloonBoy, MangleAudio, SafeSpawn.

**Facility:** HideSpots 15 (Locker1, 3-10, PartyRoom1-4Door, CageRoomDoor, CageGate), ScrapSpots 24, Walls 287 (invisible, incl. NorthDoorClosed), Solids 526 invisible (attributes FreddyPass, Src), Ceiling 22, NavBlockers 0, ParkingLot (+ LotFence_u15), VentCaps_u57, Van, BuildingFront, SideHall_u58, SideDoor_u15, StageWall_u10, BackDoor_u11, WestVestibule, NorthWall, DepositTerminal.

**Size:** walls x -132..76, z -62..101 (209 x 163). Van about (-226.5, _, 75.6); the lot is rotated (workspace attribute LotRotatedU4). Doors: front (-106/-124, 39.25), back (-3, 94/107), side (-112/-125, -38.3); WALL_X -118.4. **No MapReachable** in this place.

**DevTools spots:** Office (0, -52.5), MainHall (2.3, 0), UpperHall (-20, 42), GameRoom (-80, 25), Stage (-82, 60), StageNook (-82, -16), BackRooms (-21, 75), BackRooms2 (-2, 80), RightRooms (32, 55).

**BonnieBrain (Toy Bonnie)**: sight 70 / 75 deg / 10, LOSE 6, CATCH 5.6, CHASE 2.75 (~15.7), SWIPE 35, INVESTIGATE 1.8, UNSEEN 2.6, HEAR_MULT .5, lurk 25-45 s, HOME (-77.5, 0, 62).
**FoxyBrain**: cage (26.5, 0, 61); wake delay 8; rest early 18-34 s / late 9-18 s; rage at 480 s; RUN_SPEED 21, accel 45, return 30; CATCH 4.3; max run 26; stopped by flashlight: range 48, 30 deg cone, 5 flashes in 2.4 s; windup 1.6; body radius 1.2.
**BBBrain (Balloon Boy)**: thief. Wake 10; gap normal 40-70 s / hard 25-45; walk 13; steal distance 3.4; stolen time 10; max chase 24; spawn 22-55 studs away; flee 2.6 s.
**MangleBrain**: ceiling crawler. Speeds ceiling 11 / creep 7.5 / stalk 6.5 / floor 14 / flee 16 / pounce 17; pounce distance 10; bold after 22 s; flees after .45 s lit; strike radius 4.4, hit 5.2, reach 9.8; stalk 30 / lose 65; hunt range 80; face distance 34; seen cooldown 11; HOME (-82, 0, -15.5); wake 8; hears sprint 34 / walk 12 / door 42 / locker 24; search 7 s; rage 360 s. Uses the `MangleCeiling` height map.
**OutsideRule N2:** same 8 / 40 / 5, but the cap is ALL animatronics (u4).
**GameLoop N2:** QUOTA 500, ROUND 420, QUOTAS_BY_NIGHT {3,3}, DAWN 120.
**Extra systems:** VentService (crouch under a 3.2 stud crawl ceiling; collision groups VentCeiling / PlayerBody), FoxyView, MangleView, BBView, BaseRadio, FacadeFx, ToyBonnieSting. Movement and Blink same as N1.

**MapAudit** (roots Walls, Solids, HideSpots, Ceiling, Night2Map, VentCaps_u57 depth 1; SideHall, SideDoor, BackDoor, StageWall, WestVestibule, NorthWall, BuildingFront depth 0; structure = Walls, Ceiling, Night2Map): 1786 parts, 551 units. dup 0; **zfight 85** (top: BuildingFront sidewalk pieces, GroundS vs Shell.Back, SideHall seal vs ceiling); **clip 890**, of which visible-into-visible only 2 (BackDoor JambE into BuildingFront Shell FrontR 0.43; NorthWall BandL into BackDoor JambW 0.43), visible-into-invisible 36, invisible-into-invisible 852 (overlapping Solids colliders, harmless); float 0; sunk 0; outside 3 (BackDoor_u11, StageWall_u10, WestVestibule: expected, they sit on the building edge).

## Night 3 (133237505331886)

**Workspace:** Facility, TimeHub, Springtrap, Plush Freddy, Baseplate + BaseplateCut_N/S/E, SafeSpawn, HorrorSetup.

**Map:** `Facility.Walls.Night3Map` (x -99..133, z -4..192, y -53..28; 4288 parts): PropsFull 1708 (U###), Props 378 (B###), Structure 99, RebuiltWalls 21, N3Colliders 1226, PropColliders 79, PropColliders2 270, Ceiling_u5 135, StaticDoors_u3, DoorFrames_u3, BackDoor_u2, BasementAccess_u3 (stairs down to a basement at y -53), BrokenWallHole_u4, VentLining_u7, VentFloors_u4, VentCeilings_u3, VentGates_u3, VentZones_u3 (14 ducts: A1, A2, A12, D1-D10, D3W), VentRaisedFloor_u8, FloorSkin_u3, TableColliders_u4, Lights 15, N3Spawn.
**Facility:** ScrapSpots 49, Solids 0, HideSpots **0**, NavBlockers 0, OfficeDoors, ParkingLot, Van (same lot as N1), DepositTerminal.
**Disabled scripts left in place:** FreddyBrain, BonnieBrain, OfficeDoors, TutorialTape (server + client), and client BonnieWatch, GateGuide, PowerMeter, DoorCut, ViewmodelHands.

**SpringtrapBrain:** sight 48 / 55 deg / 7, notice .5, HEAR_MULT 1.6; stalk near 30 / follow 24 / lose 42 / max 35; ambush 8; sprint burst 3.2 for 2.5 s, cooldown 6; LOSE 6; CATCH 5.6; CHASE 2.6; SWIPE 55; INVESTIGATE 1.55; lurks (NO_LURK false); no door scare; UNSEEN 2.1; HOME (37.5, 0, 131.2). ROUTE/LURK point lists present (the far-east room is unreachable, u82).
**VanZone N3:** door inside (-32.65, 0, 178), outside (-32.65, 0, 192), wall z 186.
**GameLoop N3:** QUOTA 220, ROUND 420, QUOTAS_BY_NIGHT {3,4,3}. OutsideRule 8 / 40 / 5.
**Extra systems:** VentCrawl (collision groups VentGate / CrouchedPlayer, `InVent` attribute), Minimap (client, uses `ReplicatedStorage.MinimapGeometry`). ServerStorage: MapReachable, N3_PlayerReach, N3_ChunkLayout.
**Issue:** DevTools teleport spots in N3 are stale copies of Night 1's (they point at N1 rooms). There are no named rooms in N3.

**MapAudit** (roots Props, PropsFull, RebuiltWalls, Structure, StaticDoors_u3, DoorFrames_u3, BackDoor_u2, BasementAccess_u3, BrokenWallHole_u4, VentLining_u7, FloorSkin_u3 at depth 1; structure = Structure, RebuiltWalls, VentLining_u7, FloorSkin_u3; collider folders excluded): 2500 parts, 2134 units. dup 0; **zfight 175** (top: Structure "Antislipmetal" tiles at y 13.6 ceiling, basement stair landing, basement floor vs pit walls, RebuiltWalls Plane.014 vs Cube.130); **clip 832** (visible-into-visible 739, visible-into-invisible 91, invisible 2; worst: PropsFull.U482 and Props.B300 into the Structure ceiling, up to 5.18 studs); **float 21** (basement props up to 19.4 studs off the floor, e.g. U324, U240, BasementBulb2); **sunk 23** (e.g. U193 ~1.4).
This is the messiest map of the four for visible props.

## Night 4 (111983232059145)

**Workspace:** GameplayMarkers (PlayerSpawn x6 on the porch, EnemySpawn: Garage, UnderStair, Den, UHall_North, ChildBed_Closet, Master; Extraction: FrontStreet, BackGate; Collectible, Hiding), Facility, TimeHub, Lures, BedroomMap2 (Model, 660 parts incl. ClosetDoor, Colliders 524), House (Structure, Exterior 830, Rooms, Doors 57), Plush Freddy, Baseplate, SpawnLocation_Disabled_u116, GoldenFreddySpawn, SafeSpawn, Foxy, Springtrap, Freddy, HorrorSetup.
`House.Structure` and `House.Rooms` are empty Models (geometry lives in `Facility.Walls`: UpperWalls, GroundWalls, Floors, Stairs).
**Facility:** Walls (1984 desc.), Solids (2175), ScrapSpots 37, HideSpots 8 (Locker_UpperHall3, Foyer8, Garage2, Foyer4, Den1, Playroom6, Kid27, Kid25), NavBlockers, ParkingLot, Van (at about (38, 9.5, 295)), DepositTerminal.
**Size:** walls x -108..40, z 37..197, y 0..49; two floors (upstairs floor about y 26-31). Ground floor rooms include foyer, den, garage; upstairs: hall, playroom, kids' rooms, master. Workspace attributes U124Scaled, U124Doors (map was scaled in u124).

**Animatronic identities** (the workspace names are reused from older nights):
- `workspace.Freddy` = **Nightmare Fredbear**, FreddyBrain v3 (85k chars): SIZE 0.75, sight 30 / 50 deg / 7, notice .9, **HEAR_MULT 3.2** (u129, Hannah: more responsive to sound), LOSE 6, CATCH 5.6, CHASE 2.25, SWIPE 55, UNSEEN 2.2, HOME (-33.15, 0, 140.8). HomeFloor = 1 (ground floor; follows a fleeing player upstairs, then walks back).
- `workspace.Springtrap` = **Nightmare Chica**, SpringtrapBrain (105k): sight 48 / 55 deg / 7, **notice .15** (u138), HEAR_MULT 1.6, LOSE 6, CATCH 5.6, CHASE 2.6, sprint 3.2 for 2.5 s / cool 6, SWIPE 55, UNSEEN 2.1, HOME (-47.15, 26.35, 182.92) upstairs. HomeFloor = 2. **ChicaRules:** she only targets players carrying 2+ scrap; seeing her (60 studs, in front) while carrying 2+ triggers a panic event; holding G (drop all) makes her lose interest.
- `workspace.Foxy` = **Nightmare Foxy**, FoxyBrain (34k): unseen until he appears in a dark corner 28-60 studs from a player with line of sight; creeps while watched; charges after 10 s of line of sight (LOS_CHARGE 10); windup .7 s; CHARGE 26 studs/s (u130); a flashlight on him for 1.5 s makes him vanish (FLASH_NEED 1.5, decay 3, cone 24 deg); sight 75, catch 5.2; first spawn 30 s.
- Shared N4 tuning modules: **N4Chase** (outside-chase: N4OutChaseMax 30, N4OutLoseTime 3.5, N4OutCooldown 10, N4OutNear 10, N4OutStartDist 16, N4OutDoorHear 14, N4ChicaCheckCool 12) and **N4Wander** (N4InvestMult 1.5, N4ChaseMult 1.75, memory 5, hunt bias .25, pause chance .4, stuck 4 s, min dist 22, head turn rate 4.5 / max 75 deg). Many live values are Workspace attributes (N4Fred*, N4Out*, N4Garage*: e.g. N4FredSeeDist 8, N4FredTouch 3.5, N4GarageLureRange 140, N4GarageLureTime 30).
- **GarageDoorService** (u133): press E on the garage door, 2.5 s loud animation that lures Fredbear.

**Player feel differs from Nights 1-3:** Movement WALK **14**, SPRINT **21**, CROUCH 5 (u130), vs WALK 11 / SPRINT 17 in N1-N3. Blink same (30/24/20, .42).
**GameLoop N4:** QUOTA 220, ROUND 420, QUOTAS_BY_NIGHT {3,4,3,3}, DAWN 120; adds night events (double, golden, surge), shift vote (15 s), solo return.
**Extra N4 systems:** ClosetDoorServer/Client, HouseDoorServer, JourneyService, TitleService, RankService, FriendBonus, ScaredexService, RewardItems, PlaytimeService, BadgeTracker, ProximityChat, BodyCollision, PlayerScale, N4SpawnGuard, InfiniteTaserService, GuitarService, LiveNightBeacon, StationAnchors, FlashlightSync, CarryWarning. ServerStorage holds MapQA (MapAudit + Night4Config + After_u125), many `Backup_u110..u139_*` folders, `Archive`, `N4_Animatronics`, `PropLibrary`, `MapReachable`, `N4FoxyCorners`.

**MapAudit** (installed module, `require(ServerStorage.MapQA.MapAudit).run(require(ServerStorage.MapQA.Night4Config)())`): 3765 parts, 509 units, 0.9 s. dup 0, zfight 0, clip 0, float 0, sunk 0, pinch 0, unreach 0, nojump 0, **outside 214**: all yard pieces (Facility.Solids.Fence posts, Landscaping bushes/trees) outside the house footprint, which is expected. pinch/unreach/nojump read 0 in Edit mode; those navigation checks probably did not really run without a server playtest (see "Not checked").
N4 is the cleanest map (it already had the u125/u126 MapQA fix passes).

---

## What Story Mode can reuse
1. **The four maps are usable as chapter sets.** N4's house is clean; N1/N2 have only small door/frame clips; N3 needs a prop cleanup pass (739 visible clips, 21 floating basement props, 175 z-fights) before story cameras get close to it.
2. **Brains are copies, not shared modules.** FreddyBrain exists in N1, N3 (disabled) and N4 with different values; SpringtrapBrain is "generated from FreddyBrain, keep in sync". For Story, copy the brain into the Story place and expose a small config (sight, hear, chase, home, route) per chapter instead of hand-editing constants. N4 already shows the way (N4Chase/N4Wander DEFAULTS + Workspace attribute overrides).
3. **Player movement must be picked once for Story** (11/17 like N1-3 or 14/21 like N4). Brain speeds are tuned against those numbers (e.g. Foxy CHARGE 26 was scaled from 21 for the faster sprint).
4. **Data:** live stores seen: `CreditGrants_v1` (credits ledger, HubService) and `TutorialSeen_v1`. Story should only add its own (`StorySave_v1`, `_dev` suffix for tests) and grant CR only through the existing ledger path (the `CreditGrant` BindableFunction exists only in the Lobby, so a Story place needs its own call into the ledger, same as N4Items does).
5. **Copying a map into Story:** each map depends on more than its folder: `ServerStorage.MapReachable` (N1, N3, N4), `MangleCeiling` (N2), `MinimapGeometry` (N3/N4), VanZone constants, collision groups (VentCeiling/PlayerBody in N2, VentGate/CrouchedPlayer in N3), and workspace attributes (MapScaleK, LotRotatedU4, U124*, N4*). Copy those with it.

## Not checked / failed
- **Navigation checks** (MapAudit pinch / unreach / nojump) need a Server playtest; live places were not play-tested, so they were not run on any night.
- **Screenshots are dark**: Edit viewport with each place's night lighting; lighting was not changed and ceilings not hidden because Team Create would replicate that to everyone. N1 top view is blocked by the ceiling. A proper set needs a local copy of each place (File > Save to file) where lighting can be changed freely.
- **N1 props** inside the merged `*_Node` meshes are skipped by MapAudit.
- **N3 DevTools spots** are stale N1 copies (not fixed, read-only).
- **N2 has no MapReachable**, so anything that relies on the reach map won't work there as-is.
- Brain knobs listed are the top-of-file constants; per-difficulty multipliers and Workspace-attribute overrides change the live values.
- Not every client script was read; systems are listed by name only.
