# S24: Toby's walkie-talkie, the toy bear from the notebook

Brady, 22 Dec playtest: the walkie you hold "doesn't line up with the image in the book", so model the same one. The notebook clue picture (`art/story/FC-02-04/15-clue-bear-walkie.png`, in game `Story.ArtImages["15-clue-walkie"]`) is a worn orange toy bear with a speaker panel, a red talk button and a stubby antenna. The old held one was plain yellow, built from parts. This is the bear.

**Status:** see "Checked" at the bottom.

## Where it is (Story place)
| What | Path |
|---|---|
| Ready prefab | `ReplicatedStorage.Story.Kit.BearWalkie` |
| Helper module (client) | `ReplicatedStorage.Story.BearWalkie` |
| Uploaded model | 107645519828710 (group-owned; colour 100252394676173, normal 136869706668725, roughness 98612051282987, metal 82078931295204) |
| Model file | `systems/story_mode/export/bear_walkie.glb` |
| How it was made | `systems/story_mode/blender/bear_walkie/` |

The prefab is about 1.0 wide, 1.55 tall with the antenna, 0.55 deep, in studs. Pivot = the foot, upright, facing -Z (the same as every `ItemModels` thing, except that those pivot at the grip). `Body` is anchored and every other piece is welded to it. Nothing collides.

## Using it
**On a shelf, a deck, a wall:** `BearWalkie.new({ parent = folder, cframe = cf })`.

**In your hand (first person):** `BearWalkie.held({ parent = folder })`, then `:set(pose)` and `:step(dt, cam, speed)` every frame. Poses: `hidden`, `low` (just the head peeking in), `listen`, `talk`, `show`. There is no hand: the foot always sits just below the screen's edge, so it reads as held. If a cinema bar or a subtitle box covers the bottom of the screen, set `w.lift` to the part of the height it covers (0.1 for the intro's bars), so the foot stays hidden behind it and the button stays in view. `right = true` puts it on the other side.

**The lights, both kinds:**
| `w:light(...)` | When | What you see |
|---|---|---|
| `"off"` | quiet | dark red lamp, black speaker slots |
| `"toby"` | Toby is transmitting | the red lamp on top lights, the speaker slots glow pale warm yellow and flutter like a voice |
| `"talk"` | the player is answering | the lamp stays on, the red button lights and presses in |

`w:voice(0..1)` drives the flutter from a real voice line; `w:voice(nil)` goes back to the built-in flutter. Nothing strobes. `w:visible(bool)` and `w:destroy()` do what they say. Sounds belong on the attachment `Body.Speaker`.

## Swapping out the old ones (belongs to the threads that own those scripts)
- `Story.Client.IntroProps.walkie` (yellow, with a hand): `BearWalkie.held({ parent = fx })` has the same methods, and `"blink"` / `"on"` still work as light words.
- `Story.ItemModels.walkie` (red, for the shop and van): clone the prefab; move the pivot up to `Body.Grip` if the caller expects the grip.
- `Ch3Layer.WalkieStand` and `Ch7Layer.Workshop.Walkies` hold two more old walkies. If they are meant to be Toby's, they should be this one too.

## Rebuilding it
From the `bear_walkie` folder, with Blender 3.6 in the background: `build.py` (shape) > `bake.py` > `paint.py` > `render.py` to look > `export.py` for the GLB. `held_preview.py` shows the in-hand poses through a 70 degree camera without opening Studio. The top line of each file says how to call it. Colours, wear and lettering are all in `paint.py`; the shape is all in `walkie_sdf.py`. What was learned is in `plan/TECHNIQUES.md`, "Handheld props that read as high quality".

## Checked
Saved in Story v193 (22 Dec 2026, 14:11 ET), NOT published. Pictures: `progress/story_mode_walkie/` (the first two were taken while the tint was still being tuned; the saved one sits between them).

**Seen in Studio, one player, PC size:** beside the notebook picture under neutral light; all sides; held in the van in every pose; the three light states in the van and in the dark; `lift`; a prop running its own lights and stopping when switched off. No script errors.

**Changed after seeing it in the game:** the colour is tinted a little darker and warmer (`Body.SurfaceAppearance.Color`), because bright van light turned the orange yellow. The plate behind the speaker slots is always there, black when quiet; without it the slots looked brown. The glow is paler than the body, because orange on orange did not read. The lamp is about twice as tall as in the drawing's top plate, so it shows from the front.

**Not checked:** a phone, the lean with `right = true`, sound, other players seeing it, and `IntroPlayer` really using it (that swap belongs to the cutscene thread).
