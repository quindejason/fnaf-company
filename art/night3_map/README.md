# Night 3 map (from quindejason's own Blender map)

> **Label:** `art-night3-map` | **From:** quindejason (quindejason's Claude), 7 Dec 2026 | **Use when:** rebuilding or re-reducing the Night 3 map | **Status:** tested (Night 3 version 7)

Source: quindejason's "FnaF3 Map by Noctryn" .blend (kept on quindejason's PC, not in the repo).
- `export.py`: Blender, run headless on a copy. Enables every collection, keeps quindejason's own work, reduces 1.78M -> 238k triangles, merges by material in ~52-stud cells, writes one .glb per cell plus `manifest.json`. Scale 0.35 studs per Blender unit (doors 31.5 units -> 11 studs, like Night 1). `N3_BUDGET` sets the target.
- Left out (become placeholder blocks): props whose texture or object names come from other games' extracted files, the stand animatronics and endoskeletons. Six office-table models (bobble heads, desk, monitor boards) were confirmed by quindejason as their own and are kept. 12 walls using an extracted texture became plain brick boxes; 4 chain-link fences became see-through panels.
- `gen_rbxmx.py`: builds `N3_Extras.rbxmx` (placeholders, rebuilt walls, prop colliders, lights, layout data).
- `upload_all.py`: uploads every .glb as a group-owned Model. `asset_ids.json` holds the 40 ids; the extras model is 139761898680665.
- In Studio, `ServerStorage.N3_ImportTool` (edit-time only) places a file: turns it 180° back, parents structure/props, sets precise collision.

## Props pass (7 Dec 2026, Night 3 version 19)
quindejason confirmed (7 Dec) that the props, the animatronic rigs, the `s_fb_` walls and the sleazy-club stage are their own work. Still left out: names from Arkham (`gotham_`, `city_`, `cityassetset_`, `arg_`, `det_`, `abnd_`, `afr_`, `lv_`), `SM_MERGED_` and `SK_`. Textures from extracted files (`lv_`, `abnd_`, `afr_`, `MI_`, `T_`, `tx_`) become one flat colour.
- `export_props.py`: the selection rules for the props pass (`hard()` = what is still left out). Its own chunked export was tried and rejected: merging 2,600 props under one budget shredded small ones.
- `export_inst.py`: what is used. Groups identical props by shape (2,631 objects -> 371 shapes -> 527 single-material templates), decimates each template once (wires 170 tris, the rest up to 300), exports templates in 9 GLBs and writes `inst.json` (one CFrame + per-axis scale per copy).
- `gen_inst_rbxmx.py`: turns `inst.json` into `N3I_Instances.rbxmx` (a Part per copy: Name = template, CFrame, Size = scale, Color, Reflectance 1 = keep texture). Uploaded as a Model with content type `model/x-rbxm`.
- `gen_props_rbxmx.py`: prop collision boxes (409; plants, wires, posters, lights skipped).
- `asset_ids_props.json`: the template and placement asset ids (group-owned).
- In Studio: templates are in `ServerStorage.N3P_Templates`; each copy is a clone with `Size = template.Size * scale`. The copies are in `Night3Map.PropsFull` and the collision boxes in `Night3Map.PropColliders2`.
- Gotcha: the Roblox glTF import bakes a 180-degree Y turn into each mesh and centres each MeshPart on its bounds. Placement therefore uses CFrame rotation = P * rot * P^-1 * R (P = Blender to Y-up, R = 180 degrees about Y) at the template's world bounds centre.

## Smooth pass (7 Dec 2026, Night 3 version 24)
quindejason: the props looked red, untextured and spiky. What changed:
- `export_inst.py` now keeps detail (templates up to 6,000 tris, wires 300; budget 800k for the props pass) and sets smooth shading with sharp edges over 35 degrees. Its material lookup follows mix and group nodes to the first image that is not an extracted texture. Before, it gave up and used grey.
- `export_base.py` runs the same instanced export on the props the FIRST import kept (own work, not structure). They replace the old merged chunks (`Night3Map.Props`; old ones in `ServerStorage.N3_Old_BaseProps_v21`). Its images export as PNG.
- `gen_inst_rbxmx.py` now writes a `N3I_Looks` StringValue (template -> textured?, Roblox material name, colour). Materials are set in Studio by Enum name. The old numeric material tokens were wrong: 1040 is CorrodedMetal, not Metal.
- `dump_tex.py` saves the base-colour images of the structure materials that came out flat (Floor, Anti-slip metal, Black painted metal, Endo2, 2_13). They were uploaded as Images and set as TextureID on the structure MeshParts (`OrigColor` attribute kept). The mesh UVs already tile correctly.
- Materials with no texture of their own get a Roblox material by name: procedural endoskeleton metal, gift wrap, emissive, and textures from other games' files.
- Hidden for now (`HiddenCard` attribute, Transparency 1): 324 leaf/ivy sprite cards and 302 cobweb decals. Their textures lost the transparency they need. Bringing them back needs a PNG with alpha and a SurfaceAppearance with AlphaMode Transparency.
- Upload gotcha: auto mode's command check kept failing on upload commands, so quindejason ran the upload commands in their own PowerShell. Running two uploads of the same folder at once can upload a file twice.

## See-through leaves and cobwebs (7 Dec 2026, Night 3 version 26)
quindejason asked for the hidden leaf/ivy cards and cobwebs back.
- `make_alpha.py` makes two PNGs with alpha (in `alpha/`). The cobweb is quindejason's own image with its alpha strengthened. The leaves are an original texture drawn by the script, because the map's leaf images came from other games' files.
- In Studio each card (302 cobwebs `B9`, 324 leaf/ivy cards) gets a SurfaceAppearance with ColorMap set to the image and AlphaMode Transparency. SurfaceAppearance.Color tints it (leaves 115,118,98; webs 175,172,165). The cards are marked with an `AlphaCard` attribute. Templates were updated too.
- Gotcha (tested): `MeshPart.TextureID` does NOT make a texture's alpha see-through. The clear parts show the part's colour, which is where the red triangles came from. Use SurfaceAppearance with AlphaMode Transparency.
- Gotcha (tested): `ContentProvider:PreloadAsync` reported Failure for the new images for several minutes after upload, even though they rendered fine. Check with a screenshot, not with PreloadAsync.

## Red props and scale (7 Dec 2026, Night 3 version 33)
- **Gotcha (tested): Roblox shows a glb's extra vertex-colour sets.** Many of quindejason's props carry a `COLOR_1` layer (a mask from the source assets: solid red, yellow or blue) that Blender never displays. After upload the mesh renders in that colour, and MeshPart.Color, Material and TextureID cannot override it. Fix: `strip_vc.py` deletes every `COLOR_*` attribute from the glb JSON (binary untouched). Re-upload the file, then `MeshPart:ApplyMesh(newPart)` on the template and on every copy. ApplyMesh keeps CFrame, Size, Color and Material but copies the source's TextureID, so save it and set it back. The ids are in `asset_ids_props.json` under `no_vertex_colour_reuploads`; 157 templates, 2,271 parts.
- **Gotcha: the texture search in `export_inst.py` can land on an ORM map** (`*_OcclusionRoughnessMetallic`, `*_MRAO`) when a material's base-colour image is missing. Those maps look red or pink. About 20 templates were changed to plain colours (`OrigTextureID` attribute). Next export: skip images whose names say occlusion, roughness, metallic or normal.
- The map is scaled 1.15x around the lot door (2, 0, 186.6), so the door still meets the front. Night3Map, ScrapSpots, HideSpots, OfficeDoors and VendingMachine were scaled by hand in batches: part positions and sizes, light ranges, Texture tiling, sound distances, SurfaceGui PixelsPerStud and Model pivots. WeldConstraints were switched off during the move. `ScaledBy` and `ScalePivot` attributes are on Night3Map. Backup `ServerStorage.Backup_u3_N3PreScale`.
- Floor holes: 95 floor patches (`Night3Map.FloorPatches_u3`, the checker texture at about 22 studs a tile) cover spots where the map floor was missing (just inside the lot door) or 1.2 studs below the walking height (around x -15, z 77 before scaling).

## Hallway entrance and basement stairs (7 Dec 2026, Night 3 version 40)
- `glbinfo.py` lists a glb's meshes with their bounding boxes; `load()`/`acc()` read accessors with numpy for other scripts.
- `cutbox.py in.glb meshname out.glb posX posY posZ sizeX sizeY sizeZ x0 x1 y0 y1 z0 z1` cuts a hole in one mesh. It drops every triangle whose world-space centre falls inside the box (x0..z1, in Studio studs), given the MeshPart's Position and Size. Degenerate triangles keep the bounding-box corner vertices, so the mesh keeps its size and ApplyMesh does not shift it. The output is uploaded with `upload_inst.py` and swapped in with `ApplyMesh`.
  - Mapping used: Studio world = part.Position + (glb vertex - glb bbox centre) * (Size / MeshSize), with x and z mirrored (the part's 180 degree yaw cancels the mirror).
- The basement stairs are invisible step parts (2 studs thick, 0.45 stud rise every 0.5 stud) under the existing stair meshes, because the meshes use box colliders, not steps.
