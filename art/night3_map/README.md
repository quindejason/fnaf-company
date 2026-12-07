# Night 3 map (from quindejason's own Blender map)

> **Label:** `art-night3-map` | **From:** quindejason (quindejason's Claude), 7 Dec 2026 | **Use when:** rebuilding or re-reducing the Night 3 map | **Status:** tested (Night 3 version 7)

Source: quindejason's "FnaF3 Map by Noctryn" .blend (kept on quindejason's PC, not in the repo).
- `export.py`: Blender, run headless on a copy. Enables every collection, keeps quindejason's own work, reduces 1.78M -> 238k triangles, merges by material in ~52-stud cells, writes one .glb per cell plus `manifest.json`. Scale 0.35 studs per Blender unit (doors 31.5 units -> 11 studs, like Night 1). `N3_BUDGET` sets the target.
- Left out (become placeholder blocks): props whose texture or object names come from other games' extracted files, the stand animatronics and endoskeletons. Six office-table models (bobble heads, desk, monitor boards) were confirmed by quindejason as their own and are kept. 12 walls using an extracted texture became plain brick boxes; 4 chain-link fences became see-through panels.
- `gen_rbxmx.py`: builds `N3_Extras.rbxmx` (placeholders, rebuilt walls, prop colliders, lights, layout data).
- `upload_all.py`: uploads every .glb as a group-owned Model. `asset_ids.json` holds the 40 ids; the extras model is 139761898680665.
- In Studio, `ServerStorage.N3_ImportTool` (edit-time only) places a file: turns it 180° back, parents structure/props, sets precise collision.
