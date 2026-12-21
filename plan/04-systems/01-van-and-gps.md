> **Moved from the private plan (21 Dec 2026).** Links to `03-story/`, `07-art...`, `08-lore...`, `09`-`10`, `12`-`18`, `OPEN-QUESTIONS.md` and `04-systems/03-04` point to files held back in the private repo `bradyf81/the-awakening` (`games/fnaf-company/plan/`) because this repo is public (story, art, prices). Brady can open them; story twists here are generalised.

# The van hub and the GPS map

> Proposal, 20 Dec 2026, from Brady's spec: arrive by van, play, return; the van closes, a drive-off cutscene, then first person inside the closed van with scenery out the front window; terminal, notebook and map inside; the map is a GPS grid of the town with location bubbles.

## s1 The van's two states
| State | Where | What players can do |
|---|---|---|
| **Parked** | In each location's parking lot (same model as Classic's van) | Back doors open. **Sell slot** (drop valuables in, money banks instantly), terminal (buy only items usable on this trip), notebook. Walk in and out freely. Not safe: animatronics may follow players out (Classic's return rule applies). Pressing **Leave** (any player starts a vote; every living player must be inside, Classic rule) plays C3 or C3b. |
| **Driving (the hub)** | A separate small set: the van interior on a looping road | Safe. Doors closed. Terminal (buy and sell), GPS map, notebook, tape deck, cork board, Uncle Ray's notes, the dashboard radio. Players can stay as long as they like. This is where the game saves and where every session starts (C1). |

## s2 The driving interior
- **Layout (about 8 x 16 studs inside):** cab at the front (two seats, dashboard with the **GPS screen** and radio), back area with a bench (**notebook** lies on it), the **terminal** on the left wall (old CRT computer bolted to a shelf; it is the existing Classic terminal UI reskinned), **tape deck** and **cork board** on the right wall, the sell slot by the back doors. Players can walk around, sit on the bench, look out of the windshield.
- **Scenery out the windshield:** a looping road built as 4 tiles of 400 studs (road, verge, trees, poles, signs) moved backwards at 45 studs/s on the client and recycled, under a night sky with fog 120 studs out. Three scenery sets: **forest road** (default), **town street** (streetlights, closed shops, a Freddy's billboard), **bridge over a river**. The set matches the district the van is "in" on the GPS. Rain on in some chapters. Interior lamp sways slightly; engine hum and road noise.
- **Small life:** the radio plays news blurbs between songs (`../03-story/03-easter-eggs.md` E7); headlights of a passing car every 40 to 90 s; Toby's walkie on the dashboard crackles once per visit.

## s3 The terminal (buy and sell)
- Reuse Classic's terminal app look (the retro OS that already hosts BOARDS.EXE). Story adds two apps: **SHOP.EXE** (story items, prices in story cash, see `03-economy.md` s3) and **SELL.EXE** (sells valuables carried into the hub; same as the parked sell slot).
- Shows the crew's shared cash big at the top. Everything bought stays in the save: upgrades are shared, supplies go on the van's supply shelf for anyone to take. **Any player buys at once, no vote** (Brady, 20 Dec 2026); every purchase prints in chat "Name bought Medkit (-$75)" so friends see where the money went.
- **Host lock option:** the host can switch "Only host can buy upgrades" in the terminal's settings (default off) for crews where a friend keeps spending everything.

## s4 The GPS map
- **Opened** from the dashboard screen ([E] near it, or [M] anywhere in the hub). Full-screen, styled as a green-on-black 90s car navigation screen with a scanline effect.
- **The town grid:** Hurricane drawn as streets on a dot grid, a river, the highway, a forest edge. Districts: Old Town (Ch1 pizzeria), Ridgeway (Ch2), the Fairground edge (Ch3 Fazbear's Fright), Sycamore Hill (Ch4 the old house), plus blank areas for later acts. After C14 (the Act 1 end) the screen can zoom out to the **county map**: Hurricane becomes one small town and each act adds districts and towns around it (`../03-story/08-saga.md` s9). The van shows as a blinking arrow.
- **Bubbles** (icon sheet FC-03):
  | Bubble state | Look | Click does |
  |---|---|---|
  | Locked | Grey circle, "?" , padlock; tooltip "Find more clues" plus "1/3" progress | nothing |
  | Next story stop | Pulsing gold ring, location icon, name | opens the location card |
  | Unlocked, done | White icon, name; a "$" if valuables have restocked | opens the card |
  | New event | Red "!" on an unlocked bubble (Ch5, Ch6), or a second red marker inside a bubble (Ch7 "Under Freddy's") | opens the card |
  | Later act | Faint "?" on the county map, "Act 2" (and so on), with a torn sketchbook page icon | nothing until that act is released |
- **Location card:** picture of the building, name, danger (1 to 3 skulls, rising with player count), "Loot: Full / Some / Picked clean" restock state, the story goal if any ("Story: find the Safe Room"), and **GO**.
- **Choosing a destination (crew):** any player can press GO; it becomes a 10-second "Ready?" vote. Everyone pressing Ready (or the timer ending with more than half Ready) starts C4 then C2. The host can always start instantly (kids' crews get stuck otherwise).
- **Unlocks:** a bubble unlocks when its chapter's previous clue set is saved. The unlock plays a ping and a small animation (the "?" flips into the icon), and the monologue reads the clue reason: "The tape said follow the balloons. The new Freddy's is in Ridgeway."

## s5 Travel flow (all timings)
1. Location, all clues found, everyone in the van: **Leave** vote, C3 (6 s), save, hub.
2. Hub: as long as players want.
3. GO on a bubble: vote (up to 10 s), **C4** (5 s, the map loads behind it), **C2** (6 to 8 s), players at the van doors.
Total travel time about 12 to 15 s, all of it covered by cutscenes. Leaving a location without finishing: **C3b** (3 s), save banked cash and items, hub.

## s6 Revisiting for money
- Any unlocked location can be revisited. Story clues already found are gone, valuables restock (`03-economy.md` s2), animatronics stay at the chapter's roster (scaled by player count).
- No timer, but after 8 minutes in a location the animatronics get 10% faster every 2 minutes (max +30%) so farming stays tense and sessions keep moving.
