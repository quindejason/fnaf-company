# Item 3D models

Hand-built in Blender (`items3d.blend`, one scene per item; the guitar has its own scene too).

| File | Roblox model asset | Used as |
|---|---|---|
| `shovel.glb` | 73634998446613 | `ReplicatedStorage.ShovelModel` (invisible `Grip` part at the top is the root the hand welds to) |
| `taser.glb` | 109112525508328 | `ReplicatedStorage.TaserModel` (invisible `Body` part is the root; nose points -Z) |

- Export a scene with only its objects selected, using `use_selection=True, use_active_scene=True`. Without the second one the export picks up the other scenes.
- Blender Z up becomes Roblox Y up; 1 Blender unit is 1 stud.
- Imported mesh parts arrive grey: colour and material are set by hand in Studio.
