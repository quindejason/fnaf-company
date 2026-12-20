# Story Mode: night maps copied into the Story place

Story place: **99397693698781** (Team Create). Copies saved in **version 4**. The Night 3 fix pass is saved in **version 7**.
Date: 2026-12-20, Stark's Claude. Nothing was published. The live places (Lobby, Nights 1-4) were opened read-only and never saved.

## 0. Avatar check (read-only)
The universe avatar type is `MorphToR15` (R15 Only), read from the public games API for universe 10775635031. No change was needed or made. (Studio's Avatar Settings Body tab could not be clicked in the background, so the API value is the source.)

## 1. What was copied
Every map lives in its own folder, `ServerStorage.StoryMaps.NightN`:
- the map roots, at the top level of the folder
- `Deps/`: the things the map needs from outside Workspace
- `Deps/Lighting/`: the night's Lighting children (sky, atmosphere, post effects)
- `Attributes` (StringValue): source place id and copy time; every Workspace attribute (name = value (type)); the collision groups registered in the source place and the groups the map's parts use; the main Lighting properties; a deps note; the full path of every script that was stripped.

No scripts, brains or animatronics were copied from the map roots: every LuaSourceContainer inside a map clone was deleted from the clone. Deps keep their ModuleScripts because those are data tables (height maps, door tracks). For every root, the live part count equals the copied part count.

| Story folder | Source place | Map roots (`workspace.<name>`, parts) | Deps | Scripts stripped | Collision groups | Copy size |
|---|---|---|---|---|---|---|
| Night1 | Night 1, 139034145196316 | PizzeriaMap 419, MapCeiling 373, Facility 9239, SafeSpawn, GoldenFreddySpawn | `ServerStorage.MapReachable`; Lighting: SunRays, HorrorDOF, HorrorBloom, DepthOfField, Bloom, Sky, ColorCorrection, HorrorCC, HorrorAtmosphere | 0 | Default only | 11,299 instances / 10,033 parts |
| Night2 | Night 2, 123299741456715 | Night2Map 47, Vents 6, Facility 7370, SafeSpawn 1, GoldenFreddySpawn 1 | `ReplicatedStorage.MangleCeiling` (ModuleScript height map, kept as data); Lighting | 1: `Facility.BuildingFront.SignFlicker` | registered Default, VentCeiling, PlayerBody; VentCeiling used by 3 parts | 8,333 / 7,425 |
| Night3 | Night 3, 133237505331886 | Facility 8910 (includes `Facility.Walls.Night3Map`), SafeSpawn, BaseplateCut_N / _S / _E | `ServerStorage.MapReachable`, `N3_PlayerReach`, `N3_ChunkLayout` (StringValues); `ReplicatedStorage.MinimapGeometry` (868 parts); Lighting | 0 | registered Default, VentGate, CrouchedPlayer; VentGate used by 11 parts | 10,548 / 9,782 |
| Night4 | Night 4, 111983232059145 | House 812, BedroomMap2 642, GameplayMarkers 50, Lures 0, Facility 4546, SafeSpawn, GoldenFreddySpawn | `ServerStorage.MapReachable`, `N4FoxyCorners`; `ReplicatedStorage.MinimapGeometry` (868), `GarageDoorTrack` (ModuleScript data); Lighting incl. Atmosphere | 0 | Default only | 8,112 / 6,920 |

Not copied on purpose: TimeHub, HorrorSetup, the plain Baseplate (Night 3's BaseplateCut pieces are part of its map), animatronics, and all game scripts.

Before Story uses VentGate, VentCeiling, CrouchedPlayer or PlayerBody, it must register those collision groups itself. Each folder's `Attributes` value lists them.

**Live map fixes do not flow into these copies.** If a live night map gets a fix Story also needs, port it by hand and note it in the Story log.

## 2. How the copy was made (works for any instance tree between places in the universe, no publish)
Studio's Luau can't write files, and HTTP to localhost is blocked ("Request to private/reserved IP addresses is not allowed"), so the copy went through a temporary DataStore in the same universe.
1. Open each live night place read-only and clone the roots and deps into a Folder, stripping scripts from the map clones.
2. Serialize: `SerializationService:SerializeInstancesAsync({folder})` -> `EncodingService:CompressBuffer(buf, Zstd, 9)` -> `Base64Encode`.
3. Write to DataStore `StoryMapTransfer_tmp`: chunks of 3.5M characters under keys `NightN_1..k`; `NightN_meta` = {chunks, len, compressed, raw}. Sizes (raw -> base64): N1 1.47 MB -> 1.81 MB; N2 1.60 -> 1.98; N3 4.37 -> 5.64 (2 chunks); N4 2.36 -> 3.03.
4. Close the live place without saving.
5. In Story, read the chunks back: `Base64Decode` -> `DecompressBuffer` -> `DeserializeInstancesAsync`, then parent under `ServerStorage.StoryMaps`.
6. Delete every temporary key with `RemoveAsync`; `GetAsync` confirmed all return nil.

## 3. Night 3 fix pass (Story copy only)

### Method
- Tool: `ServerStorage.MapQA.MapAudit` in the Story place, copied from Night 4's ServerStorage (the newer version: 28,348 characters vs 26,080 in this repo's `systems/map_qa/MapAudit.luau`). Method per `systems/map_qa/README.md`.
- Night3 was moved into the Story Workspace for the pass and moved back afterwards (Baseplate parked, then put back). Lighting brightened only for screenshots, then restored (Ambient/OutdoorAmbient 70,70,70).
- Backup before any change: `ServerStorage.Backup_Story_s1_N3MapQA` (clones of the 11 audited Night3Map folders). Every moved or resized part carries `MapQA_OldCF` / `MapQA_OldSize`, so `A.revert(root)` undoes it.
- Roots: the 11 folders under `Facility.Walls.Night3Map`: Props, PropsFull, RebuiltWalls, Structure, StaticDoors_u3, DoorFrames_u3, BackDoor_u2, BasementAccess_u3, BrokenWallHole_u4, VentLining_u7, FloorSkin_u3. `unitDepth` 1 except BasementAccess_u3 (auto grouping). `nav=false` (pathfinding needs a playtest). structRoots: Structure, RebuiltWalls, VentLining_u7, FloorSkin_u3, BasementAccess_u3, BackDoor_u2, StaticDoors_u3, DoorFrames_u3, BrokenWallHole_u4.

### Counts
Every PropsFull part in Night 3 has `CanQuery = false`, as shipped, so MapAudit's neighbour queries miss most prop-against-prop problems. For a full run `CanQuery` was turned on for the audit only; the as-shipped value is restored on all parts in the saved copy.

| Kind | Before, as shipped | After, as shipped | Before, all queryable* | After, all queryable |
|---|---|---|---|---|
| dup | 0 | 0 | 2 | **0** |
| zfight | 175 | **0** | 250 | **0** |
| clip | 976 (742 visible-into-visible) | 56 | 1,263 (1,053 visible) | 393 |
| float | 40 | 17 | 24 | **0** |
| sunk | 24 | 9 | 143 | 119 |

\* This run came after the first ceiling-hanging tags below, so the untagged number would be higher.

What the remaining "after, all queryable" findings are:
- **326 clips inside one imported scene.** Props and PropsFull are flat Blender scene imports (1,708 and about 330 loose MeshParts) where one object (scaffold tower, shelf, cable bundle) is several meshes. Per the README rule ("treat imported scenes as one unit") these may overlap each other; left as built.
- **30 PropsFull vs Structure clips that touch only by bounding box.** Structure is 99 merged per-material chunks with PreciseConvexDecomposition; `GetPartsInPart` against the real shapes shows they don't touch.
- **25 clips where one side is invisible** (collision bricks inside walls).
- **12 clips between Props and PropsFull or BasementAccess** (hanging decor crossing hanging decor; truss beside the basement shelf).
- **119 sunk:** 54 ceiling-level (a ray down from a ceiling fitting hits another ceiling fitting); 65 rest on another piece of the same imported scene. 71 such raises the tool made were undone.
- **As-shipped float 17 / sunk 9:** props standing on other props that the shipped run can't see (CanQuery off). The all-queryable run shows float 0.

### What was changed (Story copy only)
- **Z-fighting: 134 faces grown 0.03-0.05 studs** over 6 passes until 0 were left: mostly VentLining_u7 ceiling/wall panel corners (38), RebuiltWalls Cube/Plane pairs and door frames, Props panels, basement pit walls vs BasementFloor, the stair landing tread.
- **Floating/sunk props: 32 moved straight down or up onto what they stand on:** basement crates (the U318 stack), balloon weights (U505-509), ground-floor props raised out of the floor by 0.3-1.5 studs. Only floor-level props (y < 10, plus the basement).
- **Clips: 7 props pushed out of walls by 0.5-1.2 studs:** B23 (out of PitWallN), B10 (out of the stairwell CentreWall), U243 (out of PitWallE), two U464 (out of vent walls D3/D4), two U206 (out of the Wall2 chunk). Scaffold pieces U500, U503 were pushed then put back so their assemblies stay joined.
- **Duplicates: 2** exact copies, PropsFull U235 and U236 at (-12, 11.4, 73), parked in `ServerStorage.Backup_MapQA.RemovedDuplicates`, not deleted.

### Accepted overlaps
Tagged `MapQA_AllowOverlap` (721) or `MapQA_Ignore` (12), each with a `MapQA_Reason` attribute.

| Group | Count | Reason |
|---|---|---|
| Hanging cable/streamer bundles (U482, U193, U185, U321, B# bundles) | 478 | Hang from the ceiling; tops set into it |
| Ceiling and roof sheets (thin, horizontal, > 8 studs, above y 9) | 29 | Cables, beams and fittings hang from or pass through them |
| Roof truss beams (U185 above y 12) | 153 | Beams cross each other and seat into the roof |
| Stairwell wall lamps StairLamp1-3, basement bulbs and cords | 12 (Ignore) | Wall- or ceiling-mounted, not floating |
| Cable ends into pillar bases / vent walls (U193, y < 6) | 31 | |
| Trim pieces on pillar bases (U185, y < 6) | 5 | Hidden behind the base |
| Vent fans / covers set into vent walls (U467, U73, U74) | 5 | |
| Props sitting in the FloorSkin overlay (tables, floor grates) | 10 | Floor surface unchanged |
| Hanging decor crossing hanging decor; truss beside shelf; U206 0.57 into floor | 10 | |
| Scaffold pieces U500/U503 put back | 2 | |

Screenshots (Stark's PC, `RobloxModels/story_mode/maps/`): `N3_01_basement_crates_BEFORE.jpg` / `_AFTER.jpg`; `N3_02`-`N3_04` cable bundles and ceiling sheets; `N3_05` stairwell lamp; `N3_06` scaffold tower; `N3_07` basement shelf; `N3_08`, `N3_10` pillar bases; `N3_09` table in the floor skin.

### Not done
- No pathfinding check (`nav`): needs a playtest.
- Nothing outside the 11 Night3Map folders was audited. Facility outside Night3Map, MinimapGeometry, and Nights 1, 2 and 4 are copied as they are.

## 4. State of the Story place after this task
- `ServerStorage.StoryMaps`: Night1, Night2, Night3 (fixed), Night4.
- `ServerStorage.MapQA`: MapAudit; stored reports `N3Copy_Before`, `N3Copy_Before_AllQueryable`, `N3Copy_After`.
- Backups: `ServerStorage.Backup_Story_s1_N3MapQA` (before the fix pass), `ServerStorage.Backup_MapQA` (the 2 parked duplicates).
- Workspace unchanged: Baseplate at (0, -8, 0), SpawnLocation. Lighting back to its original ambient.
- Saved: Team Create **version 7**.
