# S5: Chapter 2 "Freddy's: New and Improved" (Ridgeway, Night 2 map)

Built 2026-12-21 in the Story place (99397693698781). Saved (Team Create v54), **not published**.
Night 2 live place (123299741456715) was opened read-only and never saved.

## What a player gets
- Drive to Ridgeway from the van map after Chapter 1.
- Three clues: Toby's sticky note on a cardboard Balloon Boy (game room, by the prize counter), a shipping label on a
  crate of spare parts (Parts and Service, four slumped old animatronics around it), and a tape signed "H." on the
  office desk. A memo on the desk warns "Do NOT turn your back."
- **Toy Bonnie** hunts. He cannot move while a player is looking at him. He hears running, and he now also **sees**
  (45 studs, in front of him, 0.9 s reaction, crouching halves the range). First hit hurts, second kills.
- **Balloon Boy** never hurts or steals. If he sees you he says "Hi!" and Toy Bonnie walks over to look.
  After the last clue he stands just inside the main door; the side door (south west) gets you out.
- The notebook now lists every chapter reached, and the hub lines and "Now" page follow Chapter 2.

## Where it lives
- `ReplicatedStorage.Story.Chapters.ridgeway`: all chapter data (clues, lines, Toy Bonnie and Balloon Boy numbers, loot).
- `Story.Config`: `Locations.ridgeway` and the Ridgeway district.
- `ServerStorage.StoryServer.Ch2Layer`: props added on top of the map (the map itself is untouched).
- `ServerStorage.StoryServer.Ch2Kit`: ToyBonnie, BalloonBoy rigs. `BBAlarm` (server), `Story.Client.BalloonBoyView` (client).
- Changed: ChapterService, FreddyBrain (`inside`, `alert`, `freezeWatched`, `sight`), TravelService, NotebookUI, ClueArt,
  StoryAnimatronics (any model with attribute `Stalker`), StoryJumpscare (`ScareLight` attribute).
- Originals: `ServerStorage.Backup_s5_Ch2`.
- Crate source: `systems/story_mode/blender/ch2_crate.py` (asset 86294016340909).

## Fixed on the way (affects Chapter 1 too)
A zero-length server frame could turn the hunter's velocity into NaN, permanently. His body then snapped to the map
origin on players' screens while his hitbox kept moving. Guarded in FreddyBrain and StoryAnimatronics.

## Tested (solo, in Studio)
Drive there; all three clues by hand; freeze while watched; sight chase and first hit; Balloon Boy alarm; drive home
and chapter complete; notebook clue list; Chapter 1 loads and Freddy patrols after the changes; pathfinding to clues
and along patrol routes; MapAudit on the map is unchanged by the layer, and the layer alone reports 0 issues.

## Not tested
2+ players, phone, gamepad, sound by ear, a full death and respawn in Chapter 2, the "Hi!" bubble seen on screen,
hiding under the game room tables and in lockers on this map, difficulty feel by a real player.

## Not done (from the chapter card)
Foxy for 3+ players, Mangle, the kitchen vent route (not checked), Chapter 2 cutscenes, Chapter 3 (the Ridgeway win
unlocks `fairground`, which has no location yet).

## Observations for Jason
- Old Chica in the parts room is the Night 4 nightmare-style puppet (the only spare Chica model found). It reads darker
  and more jagged than the other three.
- The golden "Buddy" companion follows players into story maps and could be mistaken for an enemy.

## Testing tips
`ServerStorage.StoryDev:Fire("unlock", player, "ridgeway")`, then M, Ridgeway, GO. `"wake"` wakes both at once.
`"reset"` gives a fresh save (restart Play). The test save was reset after testing.
