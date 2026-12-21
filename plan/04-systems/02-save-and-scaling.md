> **Moved from the private plan (21 Dec 2026).** Links to `03-story/`, `07-art...`, `08-lore...`, `09`-`10`, `12`-`18`, `OPEN-QUESTIONS.md` and `04-systems/03-04` point to files held back in the private repo `bradyf81/the-awakening` (`games/fnaf-company/plan/`) because this repo is public (story, art, prices). Brady can open them; story twists here are generalised.

# Save file, friends joining, scaling and checkpoints

> Proposal, 20 Dec 2026, from Brady's spec: one story save per host; money shared by everyone in the session; friends play in the host's save; more players makes everything harder.

## s1 Save slots
- Each account has **3 story save slots** (Brady, 20 Dec 2026). Slot screen in the lobby when pressing Story: picture of the last location, chapter name, cash, play time, "Continue" / "New story" (new asks to confirm before overwriting).
- A save belongs to its **host**. Guests never change their own slots by playing in someone else's save.

## s2 What a save holds (DataStore record `StorySave_v1`, key `<hostUserId>_<slot>`)
| Field | Example | Notes |
|---|---|---|
| `version` | 1 | for migrations |
| `chapter` | 3 | current chapter |
| `flags` | `{ch1_done=true, safeRoomOpened=false}` | every story switch |
| `clues` | `{"c1_curtain", "c1_drawing", ...}` | saved clue ids (shown in the notebook) |
| `unlocked` | `{"pizza1","pizza2"}` | GPS bubbles |
| `restock` | `{pizza1 = 0.5}` | loot fraction available per location |
| `cash` | 340 | shared crew money; **0 on a new save** |
| `upgrades` | `{"bigBag", "quietShoes"}` | bought upgrades (shared) |
| `vanStash` | `{"medkit"=1}` | the van's supply shelf: everything bought in Story and not used yet (guests' bags empty into it when they leave) |
| `keyItems` | `{"safeRoomKey"}` | story keys |
| `stats` | play time, deaths, chapter clear times | for the slot screen and analytics |
| `lastPlayed` | Unix time | |

**Per account, not per save** (DataStore `Account_v1`): `seenHook`, Fazbear Archive collectibles, badges, CR, rank XP, cosmetics, settings (hints level, subtitles). Guests earn these too.

## s3 When it saves
- **Every time a living player reaches the parked van** with carried clues (clues bank) and every sell (cash banks).
- **Leaving a location** (C3 or C3b) and **every 60 s in the hub**.
- On **host leaving** and on **server shutdown** (`game:BindToClose`).
- Never mid-chase.

## s4 Friends joining and the host
- **Starting:** the host presses Story in the lobby with their party (up to 4, Q14). Everyone teleports into a reserved Story server tied to the host's save.
- **Joining later:** friends press "Join friend" in the lobby (or accept a Roblox game invite) and land in the host's server. They appear in the hub, or at the van if the crew is at a location. Mid-location joins get the current clue progress automatically.
- **Session lock:** a save can be open in only one server (prevents two servers writing it). Use a lock (ProfileStore does this).
- **Host leaves:** the server keeps running with the remaining crew. Progress keeps saving into the host's save (the server can write to it without the host present). The crew gets a banner: "Host left. Your progress still saves to their story." When the crew next reaches the hub, they get a 60-second notice and go back to the lobby. Default (Q16); the alternative is "end at once".
- **Guests' reward:** account rewards (rank XP, Archive collectibles they personally pick up, badges, a small CR payout per chapter cleared) so helping friends is never wasted. If a guest has seen a chapter's cutscenes in a friend's save, those cutscenes become skippable in their own save.

## s5 Scaling by player count (n = living crew in the server, 1 to 4)
| Lever | Formula | n=1 | n=2 | n=3 | n=4 |
|---|---|---|---|---|---|
| Animatronic move speed | x (1 + 0.05 (n-1)) | 1.00 | 1.05 | 1.10 | 1.15 |
| Hearing radius | x (1 + 0.12 (n-1)) | 1.00 | 1.12 | 1.24 | 1.36 |
| Give-up time after losing sight | 8 s + 1.5 (n-1) | 8 | 9.5 | 11 | 12.5 |
| Extra roamer | +1 at n >= 3 (chapter's reserve animatronic) | 0 | 0 | +1 | +1 |
| Valuables spawned | x (1 + 0.25 (n-1)) | 1.00 | 1.25 | 1.50 | 1.75 |
| Consumable prices | same for everyone | | | | |
- **Why loot grows slower than players:** money is shared, so at n=4 the crew finds 1.75x the money but has 4 people to equip. Per-player buying power drops to 44%, which keeps the economy tight the way Brady wants, and makes big crews choose carefully.
- **Ch1 is capped:** never more than Freddy alone, speed scaling halved (it is the tutorial).
- Scaling updates when someone joins or leaves (within 5 s), never mid-chase.
- Optional difficulty on the slot screen: **Normal** (default) and **Brave** (x1.2 speed, the instant-catch chase, +25% cash). Q17.

## s6 Death and checkpoints
**Brady's rule:** going back to the van saves; dying sends you to the van at the start of the night and loses that trip's loot unless it was banked.
| Situation | What happens |
|---|---|
| A player dies, others still alive | C10, then the death screen (the live REVIVE.EXE) offers: **Respawn at the van** (free, after 10 s; the items they carried drop where they died as a glowing pile that others can carry back, Lethal Company style), **Second Shift** (Robux: revive yourself where you fell, keeping your bag) or **Revive as Golden Freddy** (Robux: hunt your friends until they leave, `04-currencies-and-robux.md` s4). Carried clues stay "carried" by the crew as long as someone is alive. |
| The whole crew dies (or solo death) | A **"Restart from last checkpoint?"** screen (Brady, 20 Dec 2026), like the main game's revive screen, for everyone. **Restart** (free): the location resets to the last save: everyone at the van, unbanked valuables and unsaved clues back in their spots, animatronics back to their starts; banked cash and saved clues stay; monologue "Okay. Again. Smarter this time." **Revive yourself** (Second Shift, Robux): only you get up where you fell with your bag; the others then get the "others still alive" choices. **Revive the whole crew** (Team Revive, Robux, priced by how many are down as in Classic): everyone gets up where they fell, bags kept. 20-second timer, then Restart. |
| Chase (Ch6) | Exception: retry from the chase start (`../03-story/06-chase-set-piece.md` s3). Paid revives here put you back at the start of the current chase segment, never next to the monster; no Golden Freddy. |
| Ch7 escape | Exception: retry from the start of the current phase (workshop, pizzeria, parking lot; `../03-story/07-act1-finale.md` s2). Paid revives work as in the chase; no Golden Freddy. |
| Ch1 tutorial | Clues save on pickup (Q9). |
| Disconnect | Treated as leaving: banked things are safe; carried items drop. |
- **Playing as an animatronic after death** (Classic's Golden Freddy revive) **is on in Story** (Brady, 20 Dec 2026), except in the Ch6 chase and the Ch7 escape. If the crew finishes and drives off while you are Golden Freddy, you respawn as yourself in the van after they escape. Rules: `04-currencies-and-robux.md` s4. Backstage decides for itself.
- **"Start of the night"** in Story means the arrival at the van (there is no clock in Story). Q24 asks if Brady wants a clock (6 AM style) in Story; default **no clock**, because kids get lost and a clock adds pressure the sneaking already gives.

## s7 Acts and the save (saga, 20 Dec 2026)
- One save slot holds the whole saga: `StorySave_v1` gets a field `act` (1 to 4) and per-act chapter progress; old saves read as `act = 1`. Add the field in P2 so Act 2 needs no migration.
- Act 1 complete (C14) sets `act = 2` and `act1Complete = true` (rewards fire once per account, not per slot).
- The Walkie log marks (`../03-story/08-saga.md` s8) are saved per slot.
