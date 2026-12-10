# Item 3D models

Hand-built in Blender (`items3d.blend`, one scene per item; the guitar has its own scene too).

| File | Roblox model asset | Used as |
|---|---|---|
| `shovel.glb` | 73634998446613 | `ReplicatedStorage.ShovelModel` (invisible `Grip` part at the top is the root the hand welds to) |
| `taser.glb` | 109112525508328 | `ReplicatedStorage.TaserModel` (invisible `Body` part is the root; nose points -Z) |
| `taser_turret.glb` | 124539564292939 | `ReplicatedStorage.TaserTurretModel` (u95; built by `systems/taser_items/install_models.luau`, parts carry `Rest` poses, invisible `Root`) |
| `infinite_taser.glb` | 84180656020173 | `ReplicatedStorage.InfiniteTaserModel` (u95; invisible `Body` root, `Electrodes` emitter, scaled 0.7) |

- Export a scene with only its objects selected, using `use_selection=True, use_active_scene=True`. Without the second one the export picks up the other scenes.
- Blender Z up becomes Roblox Y up; 1 Blender unit is 1 stud.
- Imported mesh parts arrive grey: colour and material are set by hand in Studio.
- `taser_items.blend` (u95, 10 Dec 2026): scenes `TaserTurret` and `InfiniteTaser`, one joined mesh per material (White / Dark / Black / Neon). Made by code; see `systems/taser_items/README.md`.
