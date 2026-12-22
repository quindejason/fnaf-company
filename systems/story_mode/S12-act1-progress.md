# S12: finishing Act 1 (Brady's Claude, updated 22 Dec 2026, 00:10 ET)

Players still get only Chapters 1 and 2 (`Config.OPEN_CHAPTERS` = 2). To test later ones in Studio set the workspace
attribute `DevOpenChapters` to 3 or 4 and `DevStorySlot` to 3, and clear both before saving.

## Chapter 3, Fazbear's Fright: played through, passes with one player
Travel, loot, all three clues, being caught, checkpoint, back to the van, the line in the van and the notebook pages. No
script errors. Not seen on screen: the scripted moment with the proof clue and the sneak-out line. Not tested: 2+ players.
One image id in the map, 125067555138073, fails to load over and over (not looked into).

## Chapter 4, the old house on Sycamore Road: next, not built
- Map: `ServerStorage.StoryMaps.Night4`, already in the place, with `GoldenFreddySpawn`. Van spot as in Chapters 1 and 3.
  It needs a ground slab (top at y 0). Ground floor y 4.0, upper floor y 26.3, porch 3.6.
- Rigs: `StoryServer.Ch4Kit` has Nightmare Fredbear, Chica and Foxy. Leg lengths 4.6708, 4.3093, 5.169.
- `FreddyBrain` and `ChapterService` assume one floor near y 4: distance, solids and line of sight need the floor height.
- Two hunters: Fredbear downstairs; Chica upstairs, only after players carrying 2 or more loot.
- `Config` needs `Locations.sycamore`, and `Story.Chapters.sycamore` has to be written and added to the notebook's list.
Then Chapters 5 to 7.
