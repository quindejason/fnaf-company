# Map QA: finding and fixing clipping, z-fighting and misplaced props

> **Brady's Claudes (26 Dec 2026):** a newer version of this tool and its method are in Brady's private vault, `playbooks/no-clipping.md`. Follow that before you call any map, prop, door or moving body done. Everybody else: this page and the copy here still work.

Started u125 (19 Dec 2026) for Hannah's fix 3: "develop a consistent method to eliminate all clipping of
models and map elements, as well as misplaced map models, and save it to GitHub."

Files:
- `MapAudit.luau`: the audit and fixer. Install as `ServerStorage.MapQA.MapAudit` (ModuleScript).
- `README.md` (this file): why AI-built maps clip (research), the method, the building rules, and results.

- `Night4Config.luau`: the Night 4 roots, structure roots and grouping. Installed as `ServerStorage.MapQA.Night4Config`.

Status: Night 4 audited and fixed (u125). See "Results" at the bottom.

---

## 1. Why maps built by Claude (or any script) clip: research

Sources: Roblox DevForum threads on z-fighting and placement, the Roblox docs on `GetBoundingBox`,
`PivotTo`, `GetPartBoundsInBox`, three community Studio-MCP servers that added spatial tools for exactly this
problem, and this repo's own history (`roblox/lessons.md`, u110 to u124 notes).

The short version: **Claude places objects from numbers it believes, not from geometry it has measured,
and nothing checks the result.** A person dragging a part sees it hit the wall; a script setting
`CFrame = CFrame.new(x, y, z)` does not. Every cause below is a version of that.

| # | Cause | What it looks like in game | How the audit catches it |
|---|---|---|---|
| 1 | **Guessing sizes.** Positions are chosen from a model's name or an intended layout ("sofa against the north wall") without reading `GetBoundingBox()` / `Size`. Imported meshes are rarely the size you think. | Sofa half inside the wall, table legs through the rug, shelf through the ceiling. | `clip` (OBB separating-axis depth between different objects). |
| 2 | **Pivot is not the centre.** `Model:PivotTo(cf)` moves the *pivot*, which on imported or hand-grouped models is often a corner, the origin, or a stray helper part. Code that treats the pivot as the bounding-box centre is off by up to half the model. | Whole props shifted sideways or half underground. | `clip`, `sunk`, `float`. |
| 3 | **Centre vs bottom.** Setting `Position.Y = floorTop` puts the *centre* on the floor, so half the object is buried; forgetting a rug/plinth under it leaves it floating. | Chairs sunk to the seat, crates hovering. | `sunk` / `float` (5 downward raycasts from the prop's bottom). |
| 4 | **Rotation swaps axes.** A part rotated 90° about Y has its `Size.X` running along world Z. Clearance maths done with the unrotated size lets the long side poke through a wall. | Long props (beds, couches, shelves) clipping into walls after being turned. | `clip` uses true OBBs (rotation included), not AABBs. |
| 5 | **Coplanar faces.** Two visible faces on the same plane (rug top = floor top, trim face = wall face, a patch part laid exactly over a floor) fight for the depth buffer and flicker. Round numbers make this *more* likely: every hand-typed `y = 4` lines up with every other. Worse at distance and on mobile / low graphics. | Stripy flickering floors, walls and trims. | `zfight` (same-direction faces within 0.02 studs and overlapping area). |
| 6 | **Bulk transforms.** Scaling or shifting a map (u116, u124) moves parts by their centres; props on furniture, wall decorations and child parts with their own offsets don't follow the same mapping, and walls move away from or into the props that were against them. | Pictures floating off walls, items left in mid-air where a shelf used to be, props now in doorways. | All checks; re-run after every bulk transform. |
| 7 | **Imported asset frames.** `InsertService`/`insert_asset` and the glTF importer give meshes an arbitrary yaw (often 180°) and a pivot that isn't the modelling origin (lessons.md, "glTF import" and "insert_asset"). | Props backwards, facing a wall, or offset. | `clip`, plus the screenshot pass (facing direction is a by-eye check). |
| 8 | **Collision shape is not the drawn mesh.** MeshPart collision (`Box`, `Hull`, `Default`) differs from what is drawn; raycasts and overlap queries hit the collision shape. | A prop that looks clear still blocks a doorway; a ray says "on floor" while the visible legs float. | `pinch` uses the real collision geometry via pathfinding; floating meshes need a by-eye check of the worst cases. |
| 9 | **No pathing check.** Props are placed for looks; nobody walks an animatronic-sized capsule (radius 2.25, height 8.75 here) through the result. | Animatronics stuck on a chair at a doorway; loot spots unreachable. | `pinch` (prop collision within agent radius of a path waypoint) and `unreach`. |
| 10 | **No verification loop.** Claude can't see overlaps in text, and a single wide screenshot hides them. | Defects survive many passes (u116, u117 and u124 each moved dozens of props by hand). | The method below: audit, fix, re-audit to zero, then screenshot the worst offenders. |

DevForum findings worth keeping:
- Z-fighting fixes that work: offset one face by a few hundredths of a stud (0.001 is often enough up close but
  returns at distance; 0.02 to 0.05 is safer), merge into one part / union, or put a texture on a MeshPart instead of a
  Decal on top of a part. Same-colour untextured flat faces can't visibly flicker, so they can be skipped.
- Bounding boxes are only as good as the model: a stray helper part at the origin inside a model makes
  `GetBoundingBox` huge. Reset a model's `WorldPivot` to its bounding-box centre if `PivotTo` misplaces it.
- For "lowest point" (resting on the floor) don't trust the model's AABB on rotated models; compute it from the
  parts (MapAudit's `bottomOf` takes the rotated OBB's true lowest point).
- The overlap-free placement pattern is: measure with `GetBoundingBox`, test the target spot with
  `GetPartBoundsInBox` / `GetPartsInPart`, then move.

Links:
- https://devforum.roblox.com/t/how-do-i-prevent-z-fighting-on-parts-of-the-exact-same-material-and-color/926386
- https://devforum.roblox.com/t/preventing-z-fighting-of-textures-and-parts-on-top-of-the-texture/347111
- https://devforum.roblox.com/t/texture-causes-z-fighting/401764
- https://devforum.roblox.com/t/how-to-prevent-overlapping-on-placement-system/1450837
- https://devforum.roblox.com/t/getboundingbox-returning-incorrect-numbers/3312591
- https://devforum.roblox.com/t/making-a-placement-system-work-with-rotated-parts/247409
- https://www.mintlify.com/code-and-relax/robloxstudio-mcp/api/spatial/get-bounding-box

---

## 2. What MapAudit checks, exactly

Run on a list of roots (Night 4: `workspace.House`, `workspace.BedroomMap2`). It never touches anything
outside them.

**Grouping.** Every part belongs to a *unit*: the highest Model under the root whose bounding-box diagonal is at
most `propMaxDiag` (34 studs). A unit is a prop; parts of one prop may overlap each other freely. A loose part
that is long and thin (a side >= 9 and a side <= 2.5) or very big is *structure* (wall, floor, ceiling, stair).
Structure against structure is never reported: that is how walls join. Names containing Zone, Spot, Marker,
Trigger, Hitbox, Collider, Region, Spawn, Waypoint, Node are skipped (gameplay volumes), and so is anything tagged
`MapQA_Ignore`.

| Kind | Test | Tolerances |
|---|---|---|
| `zfight` | For each visible part, neighbours from `GetPartBoundsInBox`. For each pair of faces pointing the same way (dot > 0.999) whose planes are within `planeTol`, compute the shared rectangle area. Skip pairs with identical colour + flat material + no texture. | `planeTol` 0.02, `minFaceOverlap` 0.04 studs² |
| `clip` | For each part, neighbours of a *different* unit; 15-axis OBB separating-axis test gives the penetration depth and the axis to push along. | `contactTol` 0.12; vertical overlaps < 0.5 are "set into" (rug into floor, book into shelf) and allowed |
| `float` / `sunk` | 5 rays down (centre + 4 inset corners) from just above the prop's true lowest point; the highest hit is its support. Gap above it = float, below = sunk. Props taller than 12 studs aren't judged for floating (wall-mounted). | `floatTol` / `sinkTol` 0.25 |
| `pinch` | Paths (radius 2.25, height 8.75, no jumping) from a hub to every gameplay marker; at each waypoint, any colliding prop part within agent radius that rises above knee height. | agent size in config |
| `unreach` | Same paths: any marker with no path. | |
| `outside` | Prop centre outside the floor footprint. Information only (yards are allowed props). | |

**Fixer** (`A.fix(report, kinds)`):
- `zfight`: keep the bigger face still, grow the smaller part 0.03 studs outward on that face only (its other
  faces don't move). Rescan, because a nudge can line up with a third face.
- `float` / `sunk`: move the whole unit (PivotTo) straight down/up by the gap.
- `clip`: move the prop (never structure; if both are props, the smaller one) horizontally along the separating
  axis by depth + 0.05. Pushes over 3 studs and vertical clips are left for a hand fix and logged.
- Every change stores the old CFrame/Size (`MapQA_OldCF`, `MapQA_OldSize`, `MapQA_OldPivot`), so
  `A.revert(root)` undoes it. Tag `MapQA_NoMove` on doors, ramps and anything a script remembers the CFrame of.

---

## 3. The method (follow it every time a map is built, scaled or edited)

1. **Back up**: clone the roots to `ServerStorage.Backup_uNNN_MapQA`.
2. **Install** `MapAudit.luau` as `ServerStorage.MapQA.MapAudit` (or update its Source).
3. **Audit**: `local r = A.run({ roots = {...} }); print(A.summary(r)); A.store(r, "Before")`.
   Run it in chunks if Studio is slow; it yields every 150 parts.
4. **Look at the worst 5 of each kind** (`A.mark(r)` drops coloured balls; screenshot with
   `screen_capture` at each `pos`). Decide whether each kind is real or an intended overlap. Tag intended
   ones `MapQA_AllowOverlap` / `MapQA_Ignore`, and moving parts `MapQA_NoMove`.
5. **Auto-fix** the safe kinds: `A.fix(r, { zfight = true, float = true, sunk = true })`. Re-audit.
6. **Clips**: `A.fix(r, { clip = true })`, re-audit, then hand-fix whatever it logged as too deep or vertical:
   move the prop to a sensible spot (against a wall, out of the walking line), rotate it to face into the room, or
   delete it to `ServerStorage.Backup_...` if it is clutter.
7. **Gameplay**: fix every `pinch` and `unreach` by moving the prop out of the doorway / stair landing /
   corridor (clear a box of 2 x agent radius + 1 stud around doorways and the stair foot), then re-audit with
   both agent sizes (2.25 and Foxy's 1.75).
8. **Repeat 3 to 7 until clean** (zero zfight/clip/float/sunk/pinch/unreach, or every remaining one listed as
   intended in the notes). `A.store(r, "After")`.
9. **Prove it**: before/after counts in the notes, and before/after screenshots of the worst offenders in
   `RobloxGames/night4_models/qa_uNNN/`.
10. **Re-check everything that remembers a position** (scrap spots' `SurfaceY`, hide spots, Foxy corners,
    `MapReachable`): if a prop with a loot spot moved, move the spot with it.

### Building rules (so new work doesn't need fixing)

- **Measure before you place.** Read `GetBoundingBox()` (models) or `Size` + `CFrame` (parts) of both the
  object and what it goes against. Never place from a guessed size.
- **Place by the bottom, not the centre.** `y = supportTop + size.Y/2` for parts; for models,
  `PivotTo` then correct by `supportTop - lowestPoint`.
- **Know the pivot.** If a model's pivot isn't its bounding-box centre or its floor contact, set `WorldPivot`
  first, then use `PivotTo`. Never `MoveTo` (it jumps on top of obstacles).
- **Rotation changes the footprint.** After turning a prop, recompute its world extents before checking
  clearance.
- **Never put two visible faces on one plane.** Rugs, decals-as-parts and trims sit 0.02 to 0.05 studs proud of
  the surface (or set slightly into it) on purpose.
- **Snap to a grid** (0.05 studs for positions, 15° for rotations) so floats don't drift, but avoid making
  decorative surfaces coincide with structural ones.
- **Keep walking lines clear**: doorways, the stair foot and landing, and corridors keep a clear box of at least
  2 x the biggest agent radius + 1 stud.
- **Run MapAudit before saying a map change is finished.** A pass with no audit isn't done.

---

## 4. Results

### Night 4 (place 111983232059145), u125, 19 Dec 2026

Where the Night 4 house lives (not where the names suggest): `workspace.House` only holds the exterior, street and
doors; the interior is `workspace.Facility` (`Walls` = GroundWalls / UpperWalls / Floors / Stairs, `Solids` = one
Model per room with props inside, `HideSpots` = 8 wardrobes, `ScrapSpots` = 37 loot parts). `workspace.BedroomMap2`
is an imported mesh scene for the upstairs bedroom: visual MeshParts (CanCollide off) plus 524 invisible
`Colliders`. Its visible floor mesh sits at y 25.86 to 26.01, the colliders' top at 26.30, and the Facility upper
slab's top at 25.80.

Backup before any change: `ServerStorage.Backup_u125_MapQA` (House + BedroomMap2 clones). Every moved or resized
instance also carries `MapQA_OldCF` / `MapQA_OldSize` / `MapQA_OldPivot`, so `A.revert(root)` undoes it.

**Tuning the audit on the real map (what a naive audit gets wrong).** The first, untuned run reported
1,124 z-fights, 475 clips, 135 floating and 201 sunk. Almost all were false positives, and each taught a rule now
built into the tool:
- Grouping by size split trees, porches and fences into separate "props" that clip each other: give the tool the
  map's real hierarchy (`unitDepth`), and treat imported scenes (BedroomMap2) as one unit.
- Coplanar faces buried inside a third part can't be seen: only report a patch whose outside point is not inside
  another opaque block. (1,124 down to 33.)
- A big hollow mesh's bounding box is not its surface (BedroomMap2.Room is 77 x 25 x 120): never use it as a clip
  partner or as a floor.
- Invisible colliders are not what a prop visibly rests on: support rays skip transparent parts.
- A prop hung on a wall or ceiling is mounted, not floating: anything touching it beside or above counts as support.
- "Sunk" must be checked by asking whether the prop's lowest point is inside the support, or every cup under a
  shelf looks sunk.
- Bushes in mulch, rugs set into floors and the bottom porch step are meant to be set in (`allowSinkNames`).

Tuned baseline vs after (Edit mode, `Night4Config`):

| Kind | Before | After | What was done |
|---|---|---|---|
| dup | 0 | 0 | |
| zfight | 33 (+2 found after a rug trim) | **0** | 44 nudges of 0.03 studs: locker crown lips vs tops (4 wardrobes), floor vs wall sill/bottom faces, foundation slab vs mulch bed, kitchen backsplash vs microwave, baseboards vs casings, gallery rail vs post, Kid's room wallpaper vs the bedroom mesh posters. |
| clip | 36 | **0** (6 accepted) | 24 props pushed out of walls by 0.2 to 1.2 studs: 6 wardrobes, kitchen upper cabinet, counters, record cabinet, both bathtubs, garage shelving/workbench/pegboard, master wardrobe, picture frame, armchair, sewing boxes, sewing machine, microwave. Three rugs trimmed where they ran under walls into the next room (Playroom 2.76 studs, Master 0.85, Upper hall runner 4.9). Locker_Kid25 moved 16.5 studs along its wall, clear of the window curtains it stood inside. |
| float | 21 | **0** | 12 props dropped onto what they stand on (kitchen mug, bottle and cereal box 0.82 above the counter, linen towel stacks, storage boxes, sewing box, Den board game, upstairs bath bottle). Garage tool, sewing-room curtains and kitchen dish towel snapped sideways onto the wall/pegboard they hang from. Teddy bear (7 studs in the air beside the Kid2 bed) put on the mattress. |
| sunk | 12 | **0** | Study newspaper raised 1.2 out of the table; the rest were the false positives above. |

Accepted overlaps (tagged `MapQA_AllowOverlap`, with reason): door hinges inside door jambs (`House.Doors`);
BedroomMap2 pieces Bone.029/.030/.040/.053/.056 that dip up to 1.4 studs into the upper slab but stay inside it
(not visible from below); the Kid2 teddy (sits on the mattress, the bed's bounding box is bigger than its mesh);
the child bedroom window inside its wallpaper (a window in a wall); Landscaping, Fence and Porch assemblies (their
parts are joined on purpose).

Loot spots that sat on moved props were moved with them: the two bathtub spots (0.36 and 0.45 studs with their
tubs), and the Playroom kids-table spot raised 0.12 so it no longer sinks into the board game. All 37 spots were
raycast-checked: each still sits on the part it names.

**Pathfinding (Server, during a playtest):** 37/37 scrap spots and all 8 wardrobe fronts are reachable from the
foyer for both agent sizes (Fredbear/Chica radius 2.25 height 8.75, Foxy radius 1.75 height 11), upstairs
included. The pinch check flags only close passes, no blocked routes: Dining table and chair (Fredbear 4
waypoints), Upper hall table (3), and for Foxy the Playroom kids table (13), chairs and toy chest. Left as they
are: the routes exist and the props are in their natural places.

Still worth a look by eye: the BedroomMap2 floor mesh (top ~26.0) is 0.3 below its invisible colliders (26.30),
so players walk slightly above the drawn carpet upstairs; the colliders are what the route Y and brains use, so
this pass leaves them.
