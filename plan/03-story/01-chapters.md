# Chapters: Act 1 beats, clue chains and lines

> Act 1 = Ch1 to Ch7. Ch7 (the finale, Toby's animatronic) has its own file: `07-act1-finale.md`. Later acts: `08-saga.md`.

> Proposal, 20 Dec 2026. Read `00-story-bible.md` first. Lines are drafts: keep them short (12 words max) when editing.

## s0 Which map is which (from the live game repo, `quindejason/fnaf-company` STATE, 20 Dec 2026)
| Classic map | What it is in the live game | Classic animatronics | Story role | Story name |
|---|---|---|---|---|
| Night 1 | FNAF 1-style pizzeria (`Facility` with Walls, Solids, HideSpots, ScrapSpots), parking lot and van | Freddy (half-blind, hears well, blink teleport), Bonnie (freezes when looked at) | Where Toby was last seen | **Freddy Fazbear's Pizza** (the old one) |
| Night 2 | FNAF 2-style pizzeria | Toy Bonnie, Balloon Boy, Foxy | Where the voice sent Toby next; the old animatronics stored in Parts and Service | **Freddy Fazbear's Pizza: New and Improved** (closed after "the Bite") |
| Night 3 | Jason's own FNAF 3 map (`Night3Map`), vents crouch-only | Springtrap | Where the rabbit suit walks and the voice is proved not to be him | **Fazbear's Fright: The Horror Attraction** (closed before it opened) |
| Night 4 | FNAF 4-style haunted house (`Facility` interior + `BedroomMap2`), 8 wardrobes | Fredbear, Chica, Foxy (nightmare forms) | The Afton family house, where Toby hid and the Safe Room key is | **The old house on Sycamore Road** |

If a map lacks a room named below (for example no Parts and Service room in Night 2), add it as a story-only room (`../05-technical.md` s7, story layer). Each clue is tied to a room **type** (stage, office, kitchen, back hallway, vents, bedroom, closet) so it can move to the closest match. Check the live map in Studio before placing (P0-03) and run MapAudit after (`../../tools/map-qa/`).

## s0b Chapter list (Act 1)
| Ch | Location | New? | Active animatronics (default) | Main clues | Length (solo, first time) |
|---|---|---|---|---|---|
| 1 | Pizzeria (Night 1 map) | new | Freddy only (Bonnie sits on stage, switched off) | 3 | 10 to 14 min |
| 2 | New and Improved (Night 2 map) | new | Toy Bonnie, Balloon Boy (+ Foxy at 3+ players) | 3 | 14 to 18 min |
| 3 | Fazbear's Fright (Night 3 map) | new | Springtrap | 3 | 15 to 20 min |
| 4 | The old house (Night 4 map) | new | Fredbear, Chica (+ Foxy at 3+ players) | 3 + key | 15 to 20 min |
| 5 | Pizzeria, Safe Room (revisit) | revisit, new room | Freddy and Bonnie | 3 | 12 to 15 min |
| 6 | New and Improved, wrecked (revisit) | revisit, changed map | none roaming, then the Understudy chase | 1 key item | 8 to 10 min |
| 7 | Pizzeria, under the Safe Room: the workshop (finale) | revisit + new layer | Toby's animatronic, then Freddy and Bonnie | 3 | 15 to 20 min |
Total first playthrough about 90 to 115 minutes, spread over several sessions (each chapter ends at the van, which saves).

## s0c How every chapter runs (template)
1. **Arrival cutscene** (C2 in `05-cutscenes.md`), players spawn at the van's open back doors.
2. **Arrival monologue** (2 to 3 lines) says why we are here, using the last clue. HUD shows **Clues 0/3**.
3. **Explore, sneak, loot.** Valuables anywhere (sell at the van). Clues are in fixed story spots, each with a "notice" trigger (monologue line when a player looks at it from within 20 studs for 0.5 s).
4. **Hint ladder** if no clue is found for a while: 75 s gentle line, 150 s specific line, 225 s a soft glint on the nearest clue (Settings: Hints On, More, Off).
5. **All clues found:** monologue "That's everything. Let's get out of here." The objective becomes **Get back to the van** with a screen-edge arrow. The chapter's sneak-out beat runs (animatronic moves toward the exit).
6. **Back at the van with all clues:** clues and banked cash save; the back doors close; drive-off cutscene (C3); the players are in the **van hub** (driving interior). The notebook opens itself to the new page; the next GPS bubble unlocks with a sound.

## Ch1: Freddy Fazbear's Pizza (gentle tutorial)
**Goal for the player:** learn sneaking, looting, selling, clues and the notebook. Freddy only, slow, never more than one.
- **Arrival lines:** "This is it. Toby's walkie went quiet right here." / "Find anything of Toby's. Quietly."
- **Van tutorial (before entering):** Uncle Ray's sticky note on the terminal: "Find anything worth money, bring it here, sell it. -R". UI prompt: **[N] Notebook**. The notebook already has page 1 (see `02-notebook-and-monologue.md` s3).
- **Teach order (each a one-time prompt):** crouch to move quietly (noise meter appears), flashlight toggle, pick up a valuable (cash in the till), hide (under a party table or in a supply closet), carry to van and sell (optional mid-run; Sam: "Bag's getting heavy. The van keeps it safe.").
- **Freddy behaviour:** starts on stage. Moves only when the crew is far from him. Walks slowly toward noise. Catches only if he touches a player standing up and not hiding. First time Freddy spots a player, Sam: "He sees me. Hide! Under a table!"
- **Clue 1, stage curtain:** Toby's sticky note, crayon. "The nice man on the walkie says Freddy wants to play. Going to the back. -T", with a doodle of a bear in sunglasses ("Cool Freddy", Toby's private joke). Sam: "Toby's writing. He was here." / "Cool Freddy. Dork." (Saga seed: the joke the Understudy can never copy, `08-saga.md` s7.)
- **Clue 2, back hallway:** Toby's crayon drawing pinned under a "Celebrate!" poster: a big building with balloons and a toy bunny, labelled "the NEW Freddys". Sam: "The new Freddy's? Across town?"
- **Clue 3, security office:** a cassette in the old recorder. Plays a few seconds of a training tape ("Uh, hello, hello? Welcome to your first night...") then cuts to Toby, whispering: "Sam, if you find this, follow the balloons. Okay. Bye." Sam: "He's okay. He was okay."
- **Optional fan layer:** Pirate Cove "Out of Order" sign, a $120.50 paycheck stub for "M. Schmidt", the newspaper "Five Children Still Missing" framed in the office (no details), a faded camera printout with a purple smear. Full list: `03-easter-eggs.md` E1.
- **Sneak-out beat:** at 3/3 the stage lights go dark and Freddy steps down and walks the hallway between the office and the exit. Sam: "Freddy's off the stage. Stay low. Stay quiet."
- **Unlock:** GPS bubble "Freddy's: New and Improved". Notebook: "Toby left a tape. He said follow the balloons. Next: the new Freddy's."
- **First van hub visit (teaches the hub, once):** after C3, in the driving van: Sam: "Okay. Breathe. Let's check the notebook." The notebook glows on the bench (prompt **[N]**); it opens on the Now page. Closing it, Sam: "The new Freddy's. The map's on the dashboard." The GPS screen glows (prompt **[M]**); the new bubble flips from "?" to its icon. Sam: "Uncle Ray's computer can sell stuff too." (terminal glows once). Nothing forces the order; each glow stops once used.
- **Valuables budget (solo):** about $180 (`../04-systems/03-economy.md` s2).

## Ch2: Freddy Fazbear's Pizza, New and Improved
**Goal:** first real danger, two animatronics, first big lore hit (Afton's name).
- **Arrival lines:** "Balloons on the sign. Toby's drawing." / "The voice brought him here next."
- **Clue 1, prize counter:** Toby's sticky note stuck on a Balloon Boy cutout: "BB said HI. The voice says the scary house of Freddy is next. I don't want to go." Sam: "A scary house of Freddy? A haunted attraction?"
- **Clue 2, Parts and Service:** the four old animatronics (Freddy, Bonnie, Chica, Foxy, worn and broken) slumped against the wall, switched off. On a crate between them, a shipping label: "AFTON ROBOTICS. Spare suit parts. Ship to: Fazbear's Fright." Sam: "Afton. William Afton? The guy who owned Freddy's?" / "People say he just vanished." (Foreshadow: these four become the amalgamation in Ch6; let players walk right up to them.)
- **Clue 3, office:** a tape signed "H." on the label: "William, whatever you're teaching that thing, stop. It's learning the wrong things. It's learning *you*." Sam: "Teaching what thing?"
- **Animatronics:** Toy Bonnie roams (vent-guard kept from Classic), Balloon Boy wanders and laughs "Hi!" when he sees a player, which calls Toy Bonnie (new story behaviour, reuse BB's existing voice lines). Foxy joins at 3+ players (his Classic hold-the-light stun stays) (`../04-systems/02-save-and-scaling.md` s5).
- **Sneak-out beat:** Balloon Boy blocks the hallway to the exit, facing it. Players must sneak through the kitchen or a vent to get around him. Sam: "BB's in the way. There's a vent by the kitchen."
- **Unlock:** GPS bubble for the Night 3 map. Notebook: "A bad man named William Afton built robots. Spare parts went to Fazbear's Fright. Toby went there."

## Ch3: Fazbear's Fright (Night 3 map)
**Goal:** the fans' big moment (a rotting rabbit suit that walks) and the kids' twist: the voice is not him.
- **Arrival lines:** "A horror attraction. Built from old Freddy's junk." / "It never even opened."
- **Springtrap (Classic AI, story tuning):** silent, slow when he cannot see a player, fast once he does; vents are crouch-only (as in Classic). First sighting, Sam: "Is someone... inside that suit?" (Fans say "Afton". We never do.)
- **Clue 1, office:** a reel-to-reel deck loops a walkie recording: a calm man's voice ("Come on, kiddo, the show's starting"), glitching into the Freddy jingle, then into Toby's voice saying the same words. Sam: "That's my brother's voice. Something is copying him."
- **Clue 2, the proof (scripted, any hallway with a window or camera view):** while players can see Springtrap standing silent at the end of a hall, a walkie on a table nearby talks in the calm voice: "I'm right here, kiddo." Sam: "The rabbit didn't say that. Something else is talking." (Kids get it from the picture; nobody needs the lore.)
- **Clue 3, storage behind the arcade:** Toby's crayon drawing of a tall thin figure with no face and a smile drawn on in marker, labelled "the UNDERSTUDY", plus Toby's red cap snagged on a crate stamped "Return to: the house on Sycamore Road". Sam: "His cap. And an address."
- **Optional fan layer:** E3 in `03-easter-eggs.md` (Phantom posters that flicker, the Happiest Day cake drawing, the ventilation error panel, the audio lure device).
- **Sneak-out beat:** the walkie in the office starts calling in Toby's voice, "Sam? Come back, Sam." Springtrap turns toward it (the lure is usable by players). Sam: "That's not him. Don't listen. Go."
- **Unlock:** GPS bubble "The old house". Notebook: "The voice is NOT the rabbit suit. It is something that copies voices. Toby's cap pointed to a house."

## Ch4: The old house on Sycamore Road (Night 4 map)
**Goal:** proof Toby is alive, the villain's real name, and the key that sends you back. The house is the Afton family home (never said; fans will know from the bedroom, the plushes and the wardrobes).
- **Arrival lines:** "Someone's house. Nobody has lived here for years." / "Toby, please be here."
- **Animatronics:** Fredbear and Chica roam (Classic Night 4 AI); Foxy joins at 3+ players. The 8 wardrobes are hide spots, as in Classic.
- **Clue 1, the study:** the "PROJECT: UNDERSTUDY" blueprint, a stand-in endoskeleton that "learns any voice it hears", signed W.A., stamped DISCONTINUED. Sam: "Afton built it. Then it kept going without him."
- **Clue 2, the kid's bedroom wardrobe (crawl or crouch in):** Toby's fresh crayon note on a granola bar wrapper: "Sam I'm hiding. It can't fit in small places. I'm ok." Big moment: "He's alive. He's ALIVE. Okay. Find him." (Sound: a sting, not a scare.)
- **Clue 3, the attic or garage:** a ring of keys with a tag "SAFE ROOM - FREDDY'S" and a letter: "Seal the room behind the wall. Nobody goes in. -Fazbear Entertainment". Sam: "A safe room at the first Freddy's? We walked right past it."
- **Optional fan layer:** E4 (a Fredbear plush on the bed, "Tomorrow is another day" on a child's poster, Murray crates in the garage, the white tiger plush, a Fredbear's Family Diner photo).
- **Sneak-out beat:** the house lights die except a hallway lamp; the roamers get 15% faster for this beat. Sam: "Power's gone. Something wants us in the dark."
- **Unlock:** the Pizzeria bubble gets a "!" badge. Notebook: "Toby is ALIVE and hiding. The key opens a secret room at the first Freddy's."

## Ch5: Return to Freddy Fazbear's Pizza: the Safe Room
**Goal:** the classic "go back to an old map with a new key" beat, a big payout, and the reveal that Afton is long gone.
- **Arrival lines:** "Back where it started." / "Somewhere in here, a room behind a wall."
- **Changed map:** Freddy and Bonnie both active with their Classic rules (Freddy hears well; Bonnie freezes when looked at). The back hallway has a section of wall painted over with a "Celebrate!" poster on it; the key prompt appears there ("Use Safe Room Key").
- **The Safe Room:** small, dusty, sealed for years. Five deflated balloons tied to a pipe (memorial, no words). In the corner, an empty spot on the floor in the shape of a slumped body, scratch marks on the inside of the wall, and the plaster broken outward. Sam: "Something sat here for a long, long time." / "And someone let it out." (Fans: the rabbit suit from Fazbear's Fright.)
- **Clue 1:** Afton's last tape on a shelf: "If it learns my voice, it will never stop talking. Every show needs an understudy. I should have let the show end." Sam: "It copied him. Then it let him out, to learn his voice better."
- **Clue 2:** the **Golden Fredbear plush** (biggest single valuable in Act 1, $800; `../04-systems/03-economy.md`). Sam: "Uncle Ray could retire on this."
- **Clue 3:** Toby's walkie suddenly crackles on the shelf's old charger station: Toby's real, scared voice: "Sam? It went back to the balloon place. It's taking the old ones. Over." Sam: "The old ones. In Parts and Service."
- **Sneak-out beat:** Bonnie stands in the back hallway by the exit; she moves only when nobody is looking at her, so the crew must keep a light on her while they slip past one by one.
- **Unlock:** "New and Improved" bubble turns red with "!". Notebook: "The rabbit suit was locked in here. The voice is the machine. It went back to the new Freddy's."

## Ch6: Return to New and Improved: wrecked (the chase)
**Goal:** the set piece. Full design in `06-chase-set-piece.md`.
- **Arrival cutscene (C5):** headlights on smashed front doors, claw-like gouges up the wall, a Toy Bonnie arm on the asphalt.
- **Arrival lines:** "Something tore through here." / "Stay together. Please."
- **Changed map (story layer "Wrecked"):** toy animatronics in pieces: Toy Bonnie's head on the party-room floor, Balloon Boy on his side still saying "Hi" every 20 s (creepy-funny), tables flipped, ceiling tiles down, the Parts and Service room with four empty seats and drag marks. No roaming animatronics. Sound does the work: dragging metal far away, a low chorus of four mixed jingles.
- **Monologue as you explore:** "Their heads... who could do this?" / "The four old ones are gone. Just drag marks." / "It said it needed a body."
- **The one objective:** **Toby's sketchbook** in the office (he dropped it running). It has a drawing of "where it sleeps": the Safe Room with a hatch in the floor (sets up Ch7); several pages are torn out (found in later acts). Picking it up starts C6 (the reveal) and then the chase.
- **End:** escape through the front doors, C7 (the wall slams and cracks), run to the van, C8 (drive off), then the van scene C9: the walkie lure into Ch7 (`05-cutscenes.md`).
- **Unlock:** the Pizzeria bubble gets a second red marker, "Under Freddy's". Notebook: "It's made of the four old animatronics now. Toby's drawing shows where it sleeps."

## Ch7: Where It Sleeps (Act 1 finale)
Full design: `07-act1-finale.md` (unlock, C11 arrival with every light on, the workshop under the Safe Room, the C12 curtain reveal of Toby's animatronic, the three-phase escape, C13 the wave, C14 Act 1 end).

## s7 After Act 1
The saga (Acts 2 to 4, then Cases), the Understudy's arc and every Act 1 seed with its later payoff: `08-saga.md`. Small seed props to place in Act 1 maps: `03-easter-eggs.md` E8. Toby comes home at the end of Act 4 (Q5).
