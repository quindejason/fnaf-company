# S9: systems fixes from Brady's playtest (21 Dec 2026)

> **23 Dec 2026:** the door lever below is replaced by the regular nights' ramp (Stark). See `S29-van-ramp-and-crouch.md`.

Story place 99397693698781, saved as Team Create **v71**, **not published**. Originals of every changed script, the
three vans and the Balloon Boy cutout: `ServerStorage.Backup_s9_Systems`.

## What the van things were meant to be
- **CRT terminal** = VAN-OS: a shop for permanent upgrades plus a sell app. It had only ever been built as a second sell button.
- **Sell slot** = a quick "drop it all in" sell box.
- Chapter 2 and 3 vans had no Story interior at all, which is why the Chapter 2 van looked broken.

## Built
| Area | Where | What |
|---|---|---|
| Upgrade shop | `StoryServer.ShopService`, `Story.Client.TerminalUI`, `Config.Upgrades` | VAN-OS window. SHOP.EXE: Brighter Flashlight $300, Bigger Bag $350 (4 to 6 slots), Quiet Shoes $500 (Freddy hears 25% less), Better Prices $700 (+15%). SELL.EXE: list + SELL ALL. Bought with Story cash, kept in the save (`data.upgrades`), whole crew. Buy and sell only work within 12 studs of where the terminal was opened |
| Van | `ServerStorage.StoryMaps.Night2/3`, `StoryServer.VanDoor` | Interior copied from Night 1's van, bulkhead panels round the shutter, `$ SELL` plate, sticky note no longer over the screen. Door lever like Classic: doors swing 270 degrees round the outside, seal for up to 20 s, then open again; 5 s cooldown |
| Freddy, Chapter 1 | `StoryServer.FreddyBrain`, `Chapters.oldtown.freddy` | `patrol` 1.35 (wander speed on its own), chase 2.45, investigate 1.75, `hearMult` 3.2, `crouchCatch` + `crouchLunge` 7, `sight` 3 studs. Only standing still is silent |
| Balloon Boy, Chapter 2 | `StoryServer.BBAlarm`, `Chapters.ridgeway` (`lurk`, `route`) | Waits 14-26 s in one of eight corners facing the room, then runs to another. Runs off right after he tells on you. The cardboard cutout and its note moved from beside the entrance to the arcade wall |
| Clues | `ChapterService` (`clue.glowOn`) | Same gold outline as loot on every clue, including the Chapter 2 shipping label |
| Loot | `LootService`, chapter `loot` | Fills the far end first, big pieces lean to the back, at most one near the entrance |
| Sound | `StarterPlayerScripts.StoryAmbience`, `Config.Ambience` | Ids from `audio-list.md`: wind and rain outside, drone and buzz inside, music with 35-70 s gaps, far one-shots, chase bed on danger, hub pad |
| Look speed | Notebook, "Look" row | Slow 0.35, Normal 0.6 (default), Fast 1 (Roblox default) |
| Lobby save slot | `StoryMain.lobbyInfo`, `SlotService.pick` | Reads TeleportData `{storySlot, hostUserId, partySize}` from the same universe only. A valid slot from the named host skips the save picker. If a guest lands first it waits up to 25 s for the host. `partySize` is not used |

## Tested in Studio, solo, test save 3
- Terminal: all four upgrades bought ($2000 to $150), bag 6 slots, a $67 item sold for $77 with Better Prices, selling away from the terminal does nothing.
- Lever: doors close, seal, re-open by themselves. The close was measured part by part: the doors clear the van walls.
- Balloon Boy watched for 2 minutes: only stops in corners. Before the change he stopped in the middle of rooms.
- Freddy (hallway, line of sight): standing still at 6 and 12 studs, ignored. Walking at 14 and 30 studs, chased and hit. Crouch-walk at 6 studs, chased and hit; at 11 and 25 studs, ignored. Standing within about 3 studs of his face while crouched and still, hit.
- Preset save slot (through `DevStorySlot`) skips the picker and loads the save. Ambience sounds load and play.

## Not tested
- 2+ players, phone, gamepad, how the sound mix feels by ear, a real teleport from the Lobby.
- `patrol` 1.35 was set after the Freddy test (average wander was 1.0 stud/s before it); no run since has timed it.
- Quiet Shoes' effect was not measured separately (the Freddy tests above ran with it owned, so without it he hears about a third further).
- The Chapter 3 van interior and bulkhead were not looked at in play.

## Not built from the plan
`plan/09-ui-lobby-and-shop.md` section 7 also lists SHELF, R$ and SETTINGS apps for VAN-OS. Look speed lives in the notebook for now.

## Test helpers
- `workspace` attribute `DevStorySlot` = 1-3 (Edit, Studio only) skips the save picker; `DevStoryHost` is optional. Clear both before saving.
- `ServerStorage.StoryDev:Fire(cmd, player, arg)`: reset, unlock, intro, cash, dump, collect, wake, hunt, freddyTo, foxy, age.
- After a hard stop of Play the next one can sit 40-60 s on the loading card: that is the save's session lock, not a bug.
