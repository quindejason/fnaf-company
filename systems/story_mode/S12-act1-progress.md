# S12: finishing Act 1 (Brady's Claude, updated 22 Dec 2026, 00:10 ET)

Players still get only Chapters 1 and 2 (`Config.OPEN_CHAPTERS` = 2). To test later ones in Studio set the workspace
attribute `DevOpenChapters` to 3 or 4 and `DevStorySlot` to 3, and clear both before saving.

## Chapter 3, Fazbear's Fright: played through, passes with one player
Travel, loot, all three clues, being caught, checkpoint, back to the van, the line in the van and the notebook pages. No
script errors. Not seen on screen: the scripted moment with the proof clue and the sneak-out line. Not tested: 2+ players.
One image id in the map, 125067555138073, fails to load over and over (not looked into).

## Chapter 4, the old house on Sycamore Road
Built: see `S17-chapter4.md` for how it works, what is tested and what is left.

## Chapters 5 to 7: built
See `S19-chapter5.md`, `S20-chapter6.md` (also Chapter 3's extra stage) and `S21-chapter7.md`.
To reach a chapter in Studio set `DevOpenChapters` to 7, `DevStorySlot` to 3, and fire `ServerStorage.StoryDev` (server) with `unlock`, the player, and the district id. `stage` with a stage name jumps inside a chapter.
