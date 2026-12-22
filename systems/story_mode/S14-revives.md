# S14: revives in Story, the same three as Classic (22 Dec 2026, 00:10 ET, Brady's Claude)

Asked by Brady: "make sure the same revive options as classic mode are implemented across all modes". Same products, no
new monetization. Saved in the Story place (v121), **not published**. Backup `ServerStorage.Backup_s16_Revives` (scripts
off; the raw Classic copies are inside it as `GF_FromClassic`).

## What the player gets
After the jumpscare, `SHIFT.EXE` opens. The free restart is the big button and happens by itself after 10 seconds.
| Button | Product | Shown when |
|---|---|---|
| SECOND SHIFT, up where you fell with your bag | `revive` | always |
| TEAM REVIVE, everyone who is down gets up | `team_revive2`, `team_revive3`, `team_revive` by number down (Classic's tiers) | 2 or more are down |
| GOLDEN FREDDY, hunt your crew until the van leaves | `GoldenFreddyConfig.PRODUCT_ID` | in a crew; greyed when nobody is standing |

- Players still standing get a REVIVE CREW button (key R) while someone is down.
- Prices are read live. If you already have one saved, the button says USE (n) and costs nothing.
- Max 3 paid revives per player per trip (`Config.REVIVES_PER_TRIP`). Then the paid buttons hide.
- The clock waits while Roblox's purchase window is open (75 seconds at most).

## How it works
- `StoryServer.StoryProducts`: `ProcessReceipt`. A bought revive goes into the **buyer's own record**, DataStore
  `StoryRevives_v1`, key `u<userId>` (`StoryRevives_dev_v1` in Studio), in one write with the receipt id, and only then is
  the purchase confirmed. Never in the host's save. It is used at once when it can work, otherwise it stays saved.
  An unknown product answers "not processed yet", so another mode's purchase is not swallowed.
- `ChapterService`: who is down, the restart clock, and the three hooks (`StoryProducts.hooks`).
- **`Players.CharacterAutoLoads` is off in Story.** `StoryMain` loads the first character, `ChapterService` every later
  one. Turning it back on would pull a revived player or Golden Freddy back to the van.
- `StoryServer.GoldenFreddy`, `StarterPlayerScripts.GoldenFreddyClient`: Classic's version, adapted. He counts as nobody
  in the story: hunters, clues, loot, votes and checkpoints ignore him. He turns back into himself when the van leaves.
  Every location map needs a part named `GoldenFreddySpawn` (Night 3's was added; Night 4 already has one).
- Attributes: player `Saved_<key>`, `RevivesLeft`, `RestartAt`, `RestartHeld`; workspace `CrewDown`, `GF_Survivors`.
- Not built yet, needed later: hide the paid revives in the Chapter 6 chase and Chapter 7 escape.

## Tested in Studio (one player, test grants, no real purchase)
Passed: self revive where you fell; free restart by itself and by the button; team revive with one player down; a revive
that arrives when nobody is down is kept; Golden Freddy appears at his marker, walks, can't enter the van, turns back when
he dies and when the van leaves; death screen and crew button at PC and phone size; no script errors.

**Not tested:** a real purchase, 2+ players (Golden Freddy grabbing and finishing someone, tasers on him, team revive of
others), the purchase window pausing the clock, spending a saved Golden Freddy from the button, the cap of 3 hiding the buttons,
gamepad, real phone.

To test: workspace attributes `DevStorySlot` = 3 and `GF_StudioTest` = true (lets Golden Freddy work alone), play, travel, then on the server
`ServerStorage.StoryDev:Fire("kill", player)` and `:Fire("grant", player, "revive" | "team_revive2" | "golden")`;
`:Fire("leave", player)` drives off. Clear the attributes before saving.
