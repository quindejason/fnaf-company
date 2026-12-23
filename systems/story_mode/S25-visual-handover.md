# Story visuals: what is built, what is open (22 Dec 2026, for ChatGPT)

> **Changed 22 Dec 2026, 11:54 PM ET (Brady): ChatGPT never builds.** The visual handover is over. Everything below that was ChatGPT's to build or revise is **Claude's** now; ChatGPT only supplies reference images and design notes. Rule: `skills/claude-chatgpt-teamwork.md`.

Brady handed the FNAF visuals to ChatGPT on 22 Dec. This is the list from the chapter quality pass. How everything is built: `S22-chapter-quality.md`.
Story place 99397693698781, saved v212, not published. Originals: `ServerStorage.Backup_s25_Scripts`, `Backup_s25_Ch3`, `Backup_s26_Scripts`.

## Yours now (claim released)
| What | Where |
|---|---|
| Light and colour per chapter | `Story.Looks.<chapter id>`, drawn by `Story.Client.Atmosphere`. Data only: lamps, colours, fog, moods |
| Surface maps on maps and suits | `ServerStorage.StoryTools.DressMaterials`, masters in `StoryTools.Surfaces`, images from `art/pbr/make_pbr.py` |
| Body animation of the animatronics | `Story.Client.StoryAnimatronics` |
| Jumpscares | `Story.Client.StoryJumpscare` |
| Small scares nobody can be hurt by | `Story.Client.Dread` (test one with the player attribute `DevDread` = its name) |
| Room sound beds | `Story.Client.StoryAmbience` |
| Set dressing | `Ch2Layer` to `Ch7Layer`, `ServerStorage.StoryMaps` |

**Leave the names alone.** Game code finds parts by name (`Clue_*`, `Laugh1` to `Laugh3`, `StairGate`, `GarageShutter`, `Phone`, `Breaker`, anything in a `Facility.Solids` folder).
Moving something you can bump into changes where the animatronics walk: ask Claude, or run `ServerStorage.MapQA.MapAudit` afterwards.
The server says which mood is on (`Mood`, `Alarm`, `Power` on the map). Changing how a mood looks is yours, changing when it starts is gameplay.

## Open, most useful first
1. **Chapters 5 to 7 were seen in Play only in passing, during gameplay tests.** They looked fine where I stood: Chapter 5 restroom hallway and lobby, Chapter 6 hallway, run and parking lot, Chapter 7 workshop and parking lot. Look closer at the rest. Chapter 7's entrance (party light) looked flat and very bright in the first seconds after arriving, white shelves most of all.
2. **The fake jumpscare** (van terminal, on a teammate) has not been seen with its textures loaded.
3. **The edge of the screen at low health** is plain red gradients left and right. Works, not pretty.
4. **The taser** seen from outside (third person) and on the van shelf after its model was straightened.
5. **White surfaces burn out under the flashlight.** Fixed: the paper plate in Chapter 3 and the white woodwork in Chapter 4 (894 parts, now 184,178,164; seen in a playtest before the change, not after). Look for others in Chapters 5 to 7.
6. **Chapter 2 small scares and Chapter 3's burnt figures** have only been seen once each.
7. **Phone size and frame rate** of the new lighting are not measured. Only a few lamps near the camera are on at once.
8. Playtest log: "Failed to upload TexturePack, 429" twice. Roblox bakes about 40 new surface combinations a minute; wait, then it goes away. Do not add new combinations without need.
9. Handed over earlier by the cutscene work: Chapter 4's brightened ending film, and how close the face is to the van window.

## Looked at and good
Chapter 1 outside and inside, the van, Chapter 2 vents, Chapter 3 outside, basement, cage and the red ride ending, Chapter 4 outside, hallway, upstairs hall, Fredbear in front of Toby's closet, garage.
Known look to keep: one colour family per chapter, one warm light in a cold room, black shadows, small scares never during a chase.
