# Chapter quality pass, Chapters 1 to 7 (22 Dec 2026, Brady)

**Progress document for this work. A new Claude can continue from here.** Read `S18-longer-chapters.md` for the stage system first.

Brady's request (21 Dec, 23:56 ET): Chapters 1 and 2 at studio quality, then Chapter 3, then the rest of Act 1.
Plot, length and design of Chapters 1 and 2 stay. From Chapter 3 on, chapters get longer through new rules, not more of the same.

## State
| Part | Built | Seen in Play |
|---|---|---|
| Chapter 1 surfaces, lighting, scares, chase effects | yes | mostly: lot, entrance, dining, west hall, office, restrooms, stage. Not: jumpscare changes, arrival film in the new lighting, kitchen, backstage, safe room |
| Chapter 2 surfaces, look, balloon scare | yes | no |
| Chapter 3 surfaces, look, phantoms, three new stages | yes | no |
| Chapters 4 to 7 looks and scares | yes | no |
| Phone size, performance | no | no |
| Sound by ear, a real phone, 2+ players, gamepad | not possible from Studio tools | no |

The table is updated at the end of each session. Originals: `ServerStorage.Backup_s25_Scripts` and `Backup_s25_Ch3`. Not published.

## How it works
**Lighting.** `Lighting.LightingStyle` is Realistic for the whole place. It can only be set by hand in Studio, never by a script.
`Story.Looks.<chapter id>` holds one look per chapter; `Story.Client.Atmosphere` builds it on each player's own machine.
- `lamps`: placed by hand. `auto`: finds the map's own fixtures by name, puts a better light on them and follows their on/off state.
- `moods`: other lighting for a stage. The server sets one attribute on the map (`Mood`, `Alarm` or `Power`), nothing else.
- Only a few lamps near the camera are on at once, and fewer cast shadows, so the cost stays the same in a big map.

**Colour per chapter.** 1 amber against cold night. 2 mint with toy party colours. 3 sickly green, red in the alarm. 4 moon blue with small warm lamps.
5 is Chapter 1 colder with half the lamps dead. 6 is Chapter 2 wrecked, moonlight and red. 7 is a warm party that goes red.

**Surfaces.** `ServerStorage.StoryTools.DressMaterials` gives map meshes and suits roughness and relief maps (drawn by `art/pbr/make_pbr.py`).
Roblox bakes each new combination once and allows about 40 a minute. So there is one master per combination in `StoryTools.Surfaces`:
`D.masters({roots})`, then `D.bake()` (slow, retries), then `D.sync(root)` once the masters are baked. The attribute `Bake` on `StoryTools` shows progress.

**Small scares.** `Story.Client.Dread` picks one now and then while nobody is being chased: a lamp that dies, a noise behind you, a screen that
turns on, eyes in the dark; plus balloons in Chapter 2, burnt figures in Chapter 3, taps on the window in Chapter 4.
None of them can hurt. They pause during a stage that owns the lighting. Test one: player attribute `DevDread` = its name.

## Chapter 3, the new stages (`StoryServer.Stages.fairground`)
| Stage | The one rule that changes |
|---|---|
| look | he listens |
| alarm, quiet | nobody can hear anybody; then he comes to look |
| cage | Toby's cap is behind a chain. The bolt cutters are at the end of a basement aisle with one way out. The bulbs go out, something stands in the way out, and then it doesn't |
| guard | he stands in front of the cage. Party speakers on the walls laugh when pushed and he always goes to look. Send him away, get in, cut the chain (loud), get out |
| show | everything found: the ride turns itself on. He is deaf, you can sprint, burnt figures stand on the way out |

- `FreddyBrain.guard = { pos, heading }` makes a hunter stand somewhere until something pulls him away. Free for any chapter.
- Client side: `Story.Client.FrightShow`. Props: `Ch3Layer.Cage`, `Cutters`, `Laugh1` to `Laugh3`.
- Test hook: `StoryDev:Fire("stage", player, "alarm" | "quiet" | "cage" | "take" | "guard" | "show")`.
- Dying: whoever dies loses their clues; if nobody is left the cage is chained again. With the cap saved from another night the cage stays open.

## What the best horror games do, and what we took
- **DOORS**: lights flicker and a sound comes before every threat. Ours: every hunter has a warning you can learn.
- **Amnesia: The Bunker**: one hunter driven by sound, and light that costs noise ([interview](https://www.dualshockers.com/amnesia-the-bunker-interview/)). Ours: the speakers, the loud chain.
- **RE7, Until Dawn**: few colours, one warm light in a cold room, black shadows. Ours: the colour per chapter.
- **The Mimic, Pressure**: layered ambience and lighting that shifts with the story. Ours: moods.
- **Tension needs quiet** ([Game Developer](https://www.gamedeveloper.com/), "7 essential ingredients horror games have to build tension"). Ours: small scares never overlap a chase.
- **Roblox lighting cost**: few local lights, about 5 to 8 with shadows, switched by distance (developer forum threads 878634, 3401512, 2212571).
These are articles and forum posts, not measurements.

## Next
1. Play all seven chapters and fix what looks weak. 2. Phone size and frame rate. 3. Save, then Brady's own playtest.
