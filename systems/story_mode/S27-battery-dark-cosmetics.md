# S27: battery, lights out, dialogue skip, taser and cosmetics in Story (22 Dec 2026, 21:10 ET, Brady's Claude)

Story place 99397693698781, saved **v234, NOT published**. Backup of every script touched: `ServerStorage.Backup_u222_StoryFixes`.

## Brady's rules (keep these)
- **The dark only hurts players.** Animatronics see exactly as well with the power off. Never give the player a stealth bonus for the dark; it takes away the reason to save battery. (The first version did. Brady: "lights out is more a disadvantage of a player than an advantage, make it so animatronics see just as well, making flashlight battery more valuable".) `opts.glare` still exists in `FreddyBrain` and nothing passes it.
- The battery must really run out.
- Every animatronic wanders, investigates and chases at least as fast as Chapter 1's Freddy. Foxy is faster.
- The taser does nothing at all unless an animatronic is in range.
- What can be bought can be put on and taken off in the same place.
- The held Fredbear plush looks at the player.

## What changed
| Thing | Now | Where |
|---|---|---|
| Toby's note, Chapter 1 | Flat on the wall, moved; the balloon is beside it | `Chapters.oldtown` |
| Dialogue skip | Q, tap or R1 goes straight to the next box. Each player skips only their own screen | `MonologueUI` |
| Stamina and battery bars | Bottom left on PC, top left on touch, above the item list | `ChapterHud` (`Vitals`) |
| Battery | 140 s of light, almost no recharge while off, refilled in the van and after a death. F with a flat light puts in a spare | `Flashlight` |
| Spare batteries | Green outline on the floor, players + 1 per visit, carry 2 | `LootService` |
| Lights out | Chapters 1 and 2: once per visit, about 10 s after the second clue, for 55 s. Chapters 4 and 7 already had their own | `ChapterService.powerCut`, `powerCut` in the chapter config, `moods.dark` in `Looks` |
| Taser | Client checks the range and the server confirms. Miss: no effect, no charge, no cooldown. The name tag turns amber when a click would hit | `HeldItems`, `InventoryUI`, `ItemService` |
| Cosmetics | Terminal > R$: beam colours, Xmas Tree, Haunted Lantern, Plush, Buddy, three outfits, with WEAR / TAKE OFF | `TerminalUI`, `StoryCosmetics`, `Config.RobuxPasses` |
| Plush | An item in the hand that squeaks. The squeak lures nobody | `HeldItems`, `ItemModels` |

`Buddy` and `Plush` on/off are Story preferences (`BuddyOff`, `PlushOff`). Outfits, skins and beams use the shared cosmetic data, so they follow the player to the Nights.

## Haunted Lantern
It is sold only inside the Night 4 Pack (249), so the Story row sells the pack and says what else is in it. **No game pass was made or removed.** The pack is advertised with a "pack-only" lantern, so selling it alone would break a promise to people who bought the pack. That is Brady's and Jason's decision. To do it: create the pass, add `lantern = <id>` to `Monetization.Passes`, then remove `sells` from the lantern row in `Config.RobuxPasses`.

## Tested (one player, Studio)
Chapter 1 and 2 power cuts, battery run flat and spare put in, battery pickup, plush, taser in and out of range, all R$ rows' looks, WEAR / TAKE OFF, touch layout, Chapter 7's dark stage.
**Not tested:** 2+ players, a real phone or gamepad (R1 skip works with a simulated button), real purchases, sound by ear, Chapters 3 to 6 at the new speeds.

## Learned
- A measured walk speed from `RootX`/`RootZ` is an average over turns and stops. Compare the numbers in the configs, not that.
- Doors gives about 2 minutes per full flashlight (https://doors-game.fandom.com/wiki/Flashlight). Long enough to use freely, short enough that leaving it on costs you.
- Dialogue skip: one press should always do one visible thing; ours moves on at once (https://github.com/nathanhoad/godot_dialogue_manager/discussions/302).
- A button bound for dialogue must sink its input, or it also triggers what that button normally does.
