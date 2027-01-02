# Things to do: FNAF Company

> **🔴 HIGH PRIORITY, read [`PRIORITIES.md`](PRIORITIES.md) (Brady, 1 Jan 2027):** five changes to the scrap loop (valuable item at the Night 1 entrance, satisfying pickups, carried value on the quota bar, satisfying deposit, greed past quota). Not started. Do these before other new Nights work, and check `STATE.md` first: the live game is the reverted 22 Dec version plus later patches.

## How to add an item (people)
Add a line under **Open**. Plain words are fine; no format needed. Helpful: where it happened and what you did.

- [ ] Example: the office door didn't close when I clicked it on night 2 (don't tick or delete this example)

**Screenshots:** upload to the `todo-images/` folder (Add file > Upload files), with a short name without spaces such as `door-bug.png`, then write the name in your item:
`- [ ] door won't close (image: todo-images/door-bug.png)`

## Open
<!-- add new items below this line -->

## Partly done / blocked
- [ ] Golden Freddy revive only, mouse lock and clear controls, faster, nothing in his hands, keep holding the body until a key drops it, jumpscare volume like Freddy's; death screen in FAZ-OS style; Jumpscare Teammates moved to the terminal as a Freddy mask; Lobby FAZ-OS jumpscare button; Robux items always visible in the terminal (quindejason, 10 Dec 2026)
  - 2026-12-10 20:10 ET, quindejason's Claude: done in Night 1 (v358) and Night 3 (v176), not published; see CHANGELOG u100. Still to do: Night 2 and the Lobby (Studio windows not reachable), a 2-player test (grab, kill, body, drop, mask scare), phones, sound by ear.
  - 2026-12-23 11:00 ET, Brady's Claude: tested with two players in Nights 1 to 4, Story and ENDLESS: grab, carry, finish, body, drop, rescue, saved revive. Five bugs fixed on the way, list in `systems/story_mode/APPLY-TO-EVERY-CHAPTER.md`. The jumpscare button is in the Lobby. Left: a real phone, sound by ear.
- [ ] Lobby shop: role shop, costume shop and emote shop in one shop, opened with E at a shopkeeper; player on a blue grid on the left, shop menu with tabs and items on the right (quindejason, 5 Dec 2026)
  - 2026-12-05 19:03 ET, quindejason's Claude: built as FAZBEAR OUTFITTERS in the east strip (Lobby version 307, not published). Tested solo in Studio: buying, equipping, previews, outfit switching, G emote. Still to do: role perks in each night place; credit costumes in the nights; turn on `LIVE_SPEND` in ShopService once the nights apply a negative `pending`; create the Breakdown emote game pass; test live, with 2 players and on a phone. See CHANGELOG.
   - 2026-12-05 19:39 ET, quindejason's Claude: emotes are now our own (EmoteLib) plus a costume emote per costume; new costumes Welder, Hazmat Crew, Night Vision Kit, Ghost Sheet (Lobby version 311). Still to do: game passes for Malfunction (49 R$) and Ghost Sheet (79 R$); test with 2 players and on a phone; a phone emote button.
  - 2026-12-06 01:22 ET, quindejason's Claude: quindejason approved. Night 1 now applies a negative pending (v253) and `LIVE_SPEND` is on (Lobby v313), not published. Before publishing the lobby: same `claimGrants` fix in Nights 2 and 3. Not tested on live servers.
  - 2026-12-05 19:10 ET, quindejason's Claude: the Night 1 session checked. Night 1 skips a negative `pending` (HubService `claimGrants`: `old.pending <= 0` returns nil), so a lobby debit would never be charged. `LIVE_SPEND` must stay false until every night's `claimGrants` also applies a negative pending (subtract it, floor at 0). That is a small edit in each night's HubService and needs quindejason's OK.
  - 2026-12-23 11:00 ET, Brady's Claude: costumes show in every mode now, ENDLESS included. Nights 2 to 4 take credits spent in the lobby off the balance (`claimGrants` handles a negative `pending`; read in the scripts, not tried on a live server). Roles are out of the new lobby and have no perks, so Role Reroll should go off sale (`systems/PUBLISH-DAY.md`).
- [ ] Codes BETA (500 CR) and GUITAR (purple Bonnie guitar that whacks players back, not animatronics, everywhere except elevators) (quindejason, 5 Dec 2026)
  - 2026-12-05 09:25 ET, quindejason's Claude: built in the Lobby (version 280) and Night 1 (version 208), not published. Tested solo; still to check: one player whacking another with two players, a phone. Not done: Night 2 and Night 3 (not open in Studio); see CHANGELOG for what to copy.
  - 2026-12-05 18:08 ET, quindejason's Claude: remodelled in Blender, button removed, T swaps it (Lobby v283, Night 1 v210). Still open: phones can't take it out in the lobby; phones and two players untested; Nights 2 and 3.
  - 2026-12-05 18:12 ET, quindejason's Claude: phone swap button added in the lobby (Lobby v284, Night 1 v211). Still open: a real phone and two players untested; Nights 2 and 3.
  - 2026-12-05 18:20 ET, quindejason's Claude: lobby phone buttons redesigned plus a SWING button; a hit on a Studio test dummy confirmed (Lobby v286, Night 1 v212). Still open: a real phone, two real players, Nights 2 and 3.
  - 2026-12-05 18:55 ET, quindejason's Claude: the player's own arms now hold and strum the guitar, and it is a bit quieter (Lobby v289, Night 1 v214). Still open: a real phone, two real players, Nights 2 and 3.
  - 2026-12-23 11:00 ET, Brady's Claude: nothing changed. Left: two real players and a real phone.
- [ ] Remove the portal and its cooldown. Add a door to a parking lot outside the restaurant with the crew's van; players deposit scrap at the van, and animatronics can follow them out into the lot. (quindejason, 3 Dec 2026 23:03 ET)
  - 2026-12-03 23:03 ET, quindejason's Claude: logged as the new direction. Not built yet. Open questions are in GAME_GUIDE.md section 2. Needs doing in every night place (Night 1, 2 and 3).
  - 2026-12-04 11:00 ET, quindejason's Claude: quindejason answered: scrap goes into a scrap machine in the van; after a couple of rounds the crew gets in and drives the van away; animatronics chase all the way to the van but must not stay stuck outside. Proposed return rule and remaining questions are in GAME_GUIDE.md section 2. Not built yet.
  - 2026-12-04 11:03 ET, quindejason's Claude: more answers: about 3 quotas on Night 1; van not safe; whole crew must be in the van; drive-off cutscene, then results. Not built yet.
  - 2026-12-04 11:10 ET, quindejason's Claude: return rule approved; living crew can leave without dead players; Night 2 has 4 quotas; Night 3 undecided. Ready to build in Studio.
  - 2026-12-04 11:50 ET, quindejason's Claude: BUILT in Night 1 and saved (not published).
    - What's in: portal removed; back door to the parking lot; van with the intake, terminal and board inside, and players spawn in it; 3 quotas, then everyone alive boards and the van drives off (cutscene), then results; return rule plus an outside cap of 1.
    - Tested in a solo Studio playtest: quotas, boarding countdown, drive-off and results all work. Freddy walked back in from the lot, and he caught a player inside the van. The cap stopped Bonnie at the door while Freddy was out. No script errors.
    - Not done: Night 2 (4 quotas) and Night 3. Not tested with several real players.
    - Details are in GAME_GUIDE.md section 2 ("As built").
  - 2026-12-05 22:24 ET, quindejason's Claude: Night 2 now has the full lot flow (saved version 176, not published): new building front, arrival film with SKIP, the lot lighting, and van-era footsteps, spectate, supply terminal and outdoor audio. Tested solo: film, skip, door both ways, lot lighting. Still to check: Foxy and Bonnie actually following someone outside in Night 2 (paths through the door work), several players, a phone. Night 3 not done (not open in Studio).
  - 2026-12-05 23:00 ET, quindejason's Claude: Night 2 saved as version 182 (not published). The way in and out is now the stage-room side door (west wall), the lot is turned to face it and looks different from Night 1, every animatronic can follow players outside, and Night 1's UI is copied in (FAZ-OS windows, inventory column, item pictures, SUPPLY.EXE cards, ranks and stamps). Still to check: Mangle walking back in through the door after a chase, Foxy and BB outside, several players, a phone. The purple guitar was added to Night 2 at 23:12 ET (version 184).
  - 2026-12-06 00:02 ET, quindejason's Claude: Night 2 version 190 (not published): the west entrance is rebuilt (marquee canopy, PIZZA blade sign, stage doors, camera, dumpster, steam, real cones), the ramp now drops in the arrival film, and the old briefing cards are replaced by a Night 2 security tape like Night 1's. Tested solo. Still to check: a phone, several players watching the tape at once, the live DataStore.
  - 2026-12-06 00:53 ET, quindejason's Claude: Night 2 version 198 (not published): the tutorial tape renders now (it was mostly black) and Foxy runs in it; Night 1's shovel copied in. Still to check: the Pirate Cove shot on a normal 60 fps client (dark for a few seconds in Studio at 15 fps), Foxy/Mangle/BB outside and walking back in, a phone, several players.
  - 2026-12-04 22:19 ET, quindejason's Claude: quindejason reported missing walls and asked for back-room spawns and a higher-quality van. All three are done in Night 1 and saved as version 145 (not published).
    - The exit is now the map's EXIT double doors, opened by the `DoorCut` client script.
    - Freddy and Bonnie start by those doors.
    - The van and lot got a full detail pass.
    - Tested solo: walls, walking through the door, spawns and the drive-off.
    - Before publishing: turn on "Allow Mesh / Image APIs" for the experience, or the doorway shows closed doors (still walkable).
  - 2026-12-04 23:00 ET, quindejason's Claude: roadside layout from quindejason's sketch built in Night 1 and saved as version 150 (not published). A long road with forest on both sides, and the van at the road's edge. Night lighting outside was retuned so the forest and road are visible. Still to check: mobile performance with about 1,750 trees, and the same layout in Night 2.
  - 2026-12-04 late, quindejason's Claude: truck rebuilt as a detailed box truck with a ramp, the road changed to dirt, the lot detailed, and the night darker with orange sodium lamps. Saved as version 155 (not published). Still to check: an animatronic chasing up the ramp in a full night, and mobile performance.
  - 2026-12-04 23:49 ET, quindejason's Claude: surface footsteps, outside crickets and owl, pizzeria-only ambience, and the flashlight door scare (sting, blink, animatronic moves). Saved as version 156 (not published). Tested solo; still to check by ear and with several players.
  - 2026-12-05 00:41 ET, quindejason's Claude: arrival cinematic built in Night 1 (crew waits for each other to load, rides in the truck, title card, fade in). Saved as version 164 (not published). Tested solo; still to check with several players and on a phone.
  - 2026-12-05 00:51 ET, quindejason's Claude: sign clipping fixed, intro music added, lot cars replaced. Saved as version 166 (not published). Music still needs quindejason to listen.
  - 2026-12-05 01:31 ET, quindejason's Claude: cinematic now uses quindejason's own intro track (audio 76707989102009), version 167. Blocked: the audio must be shared with the experience (Studio Output "Click to share access") before it plays.
  - 2026-12-05 01:38 ET, quindejason's Claude: re-uploaded audio 101354939059775 works and plays in the cinematic; the truck's cab and underside are now solid. Not published.
  - 2026-12-05 03:08 ET, quindejason's Claude: cutscene sound effects and title sounds, rolling wheels, dust and exhaust, doors shut for the drive, no prompts during the film. Version 169, not published. Still to check: the sound mix by ear.
  - 2026-12-05 04:33 ET, quindejason's Claude: all six cinematic sound effects replaced, music louder, rear tyres made round (they spun as ovals). Version 171, not published. Still to check: the mix by ear.
  - 2026-12-05 05:36 ET, quindejason's Claude: quindejason asked for no clipping anywhere. Truck, road, lot and cargo-bay machines are now solid, and the truck no longer drives through roadside posts or trees. Version 175, not published. Not checked: inside the restaurant (has its own hand-placed collision), several players, phone performance.
  - 2026-12-05 05:55 ET, quindejason's Claude: van computer fixed (opens and sells), prompt ranges separated, and the door-scare blink now sends Freddy and Bonnie to the back of the restaurant. Version 178, not published. Still to check: the scare by eye in a full night, several players.
  - 2026-12-05 06:18 ET, quindejason's Claude: door scare now lands by the security office and stays there (the 05:55 move was undone by the sneak-closer move), the death camera shows the whole van, F to S rank on death and at the results. Version 182, not published. Still to check: several players, the results screen on a phone.
  - 2026-12-05 01:52 ET, quindejason's Claude: animatronics no longer overlap after a sneak move, loot spread out, carry-scrap hint, bigger van computer, intro truck clipping fixed. Version 187, not published. (Times on the three notes above were UTC by mistake; subtract 5 hours.) Still to check: the step-apart in a real overlap, the intro by eye, several players.
  - 2026-12-23 11:00 ET, Brady's Claude: done and live in every night. Left: only the sound mix by ear and slow phones.
- [ ] Night 1: quieter truck-stop sounds, move the medkit blocked by the computer, stronger and longer flashlights, bring back the tutorial and the blink (quindejason, 5 Dec 2026)
  - 2026-12-05 18:55 ET, quindejason's Claude: all done in Night 1 (version 214, not published) and tested solo. The tutorial and blink were never gone: the tutorial is once per player (now always in Studio) and the blink was door-only once a night (now anywhere inside, twice a night). Still to check: the sound levels by ear; Nights 2 and 3.
  - 2026-12-05 15:18 ET, quindejason's Claude: follow-up asks done in Night 1 (version 220, not published): quieter tutorial deposit, power removed (doors overheat instead), blink meter with Bonnie repositioning behind the blinker, tutorial scene 3 clipping and black circle fixed, new doors and a glowing run-down roof sign. The blink scene was never removed: the newer version is saved but not published. Still to check: a phone, several players, sounds by ear, Nights 2 and 3.
  - 2026-12-05 15:46 ET, quindejason's Claude: quindejason said the walk-in blink was still missing. The 08:45 random starts kept Freddy and Bonnie away from the door. Shift 1 now starts them by the EXIT door again; just looking at them during the opening fires the blink. The roof sign and PIZZA box were redone as a dying horror neon sign. Night 1 version 222, not published. Tested solo; still to check: several players, the sign flicker in a full night.
  - 2026-12-23 11:00 ET, Brady's Claude: played again from the tape to the van. The tape's shop scene now sells a real item (the shovel) and pets no longer walk into it. The yellow guide arrows stay off, as quindejason asked. Left: sound by ear.
- [ ] Night 1 blind Freddy, first-blink eye meter, inventory, compact FAZ OS top UI and SUPPLY.EXE (quindejason, 5 Dec 2026). Built in Night 1 version 230, not published. Still to do: several players, the real door-scare flow, a phone (touch USE/SWITCH/DROP), guitar switching. Then Nights 2 and 3.
  - 2026-12-23 11:00 ET, Brady's Claude: played with one and two players with this release, and Nights 2 to 4 have the same. Left: a real phone.
- [ ] Night 1 tutorial tape cuts (quindejason, 5 Dec 2026: "glitchy screen jump ... low quality"). Fixed in Night 1 version 234, not published. Still to do: check on a phone and a slow connection.
  - 2026-12-23 11:00 ET, Brady's Claude: watched from start to end, no screen jumps. Left: a phone and a slow connection.
- [ ] Night 1 SKIP on the arrival film and tutorial, and the rebuilt ramp panel (quindejason, 5 Dec 2026). Built in Night 1 version 237, not published. Still to do: test 2+ players skipping the film (waiting line, early start), and tapping SKIP on a phone.
  - 2026-12-23 11:00 ET, Brady's Claude: SKIP works on both with one player. Left: 2 or more real players, a phone.
- [ ] Night 1 van ramp and "animatronics follow you into the van" (quindejason, 5 Dec 2026). Built in Night 1 version 227. Still to do: a multiplayer test (one player locks the others out), Bonnie in the van, and the drive-off with the ramp up. Then copy it to Nights 2 and 3 once their vans exist.
  - 2026-12-23 11:00 ET, Brady's Claude: nothing changed. Left: one real player locking others out.
- [ ] Night 1: Freddy more sensitive to sound and faster to loud noises; Freddy blink teleport only on the first blink; Bonnie should always teleport when looked at and the player blinks (quindejason, 5 Dec 2026)
  - 2026-12-05 18:23 ET, quindejason's Claude: built in Night 1 version 240, not published, and tested solo by script (see CHANGELOG). Still to check: pressing X for real, 2+ players, a phone, and whether Bonnie's close "step closer" move feels fair.
  - 2026-12-05 18:31 ET, quindejason's Claude: quindejason saw Freddy stay put on the first blink (Bonnie's scare fired first). Freddy now also vanishes on that blink (Night 1 version 241, not published). Tested solo; still to check with 2+ players.
  - 2026-12-05 18:34 ET, quindejason's Claude: quindejason then said "dont allow for freddy to teleport". Freddy no longer teleports at all (Night 1 version 242, not published); only the unseen stuck-recovery moves remain. Tested solo.
  - 2026-12-05 18:37 ET, quindejason's Claude: quindejason: "allow freddy to teleport for the first blink and thats it". Done in Night 1 version 243, not published: first-blink vanish on, lurk jumps off. Tested solo.
  - 2026-12-23 11:00 ET, Brady's Claude: nothing changed in the Nights. In Story Brady asked for 15 to 20% less hearing (done in Chapter 1).
- [ ] Make the elevator UI (ELEVATOR.EXE) as high quality as possible (quindejason, 5 Dec 2026)
  - 2026-12-05 15:46 ET, quindejason's Claude: took over the other Claude's pixel art and wired it in: painted 9-slice boxes, gold frame, night banners and blinking animatronic heads (Lobby version 297, not published). Tested solo with the mouse. Still to check: a real phone (the banner drops on short screens), several players, a gamepad.
  - 2026-12-23 11:00 ET, Brady's Claude: checked again at phone size in Studio's device simulator. Left: a real phone.
- [ ] Playtest the invite button and +10% friend bonus in a live multiplayer server
  - 2026-12-03 23:00 ET, quindejason's Claude: built, not yet tested with real friends.
  - 2026-12-23 11:00 ET, Brady's Claude: still needs real friends in a live server, Studio can't do it.
- [ ] Watch Foxy react to a held flashlight beam during a full night
  - 2026-12-03 23:00 ET, quindejason's Claude: hold-to-stun and irritation built, not seen in a full night yet.
  - 2026-12-23 11:00 ET, Brady's Claude: seen in Story Chapter 2 (he stops while you light him). In Night 2 itself not watched for a whole night.
- [ ] Create 7 badges and put their IDs in ReplicatedStorage.BadgeIds in all three places
  - 2026-12-03 23:00 ET, quindejason's Claude: blocked until quindejason creates them in the Creator Dashboard.
  - 2026-12-23 11:00 ET, Brady's Claude: 10 ids are set in every place. `nightmare`, `mvp` and `promoted` are still 0, so those three are never awarded. quindejason creates them, then the ids go into `BadgeIds` in every place.
- [ ] Set up the "Night 3 is out" notification in the Creator Dashboard
  - 2026-12-03 23:00 ET, quindejason's Claude: blocked until quindejason sets it up.
  - 2026-12-23 11:00 ET, Brady's Claude: out of date, Night 4 is out. A better use now: a notification for Story and for each new chapter. quindejason sets it up in the Creator Dashboard.
- [ ] Mode unlocks: Story after 1 completed Classic night; Backstage unlock rule to be decided (Stark, 20 Dec 2026). Lobby lock look, unlock notice, results-screen banner: `systems/company_intro/README.md` s6-s7.
  - 2026-12-23 11:00 ET, Brady's Claude: done for Story and ENDLESS: a new player can only play Night 1; after that first run (win or lose, Brady 22 Dec) both open, with a welcome-back card that introduces them (tested in Studio with `DevNewPlayer`). Left: a rule for Backstage once that mode exists.
- [ ] Night 4 publishable by Sat 19 Dec: Lobby Night 4 card + `PlaceConfig.NIGHT_PLACES[4]`, badge, Scaredex models, 2-player run, phone/controller check, balance pass; quindejason to create the u116 passes/product (ids in `ReplicatedStorage.Monetization`) and OK the publish (Brady, 17 Dec 2026). See `systems/night4_nightmares/README.md`.
  - 2026-12-23 11:00 ET, Brady's Claude: Night 4 is live (v243) with its lobby card, passes and Scaredex. v250 is saved with this release. Two players tested in Studio. Left: a Night 4 badge (there is no id for one in `BadgeIds`), a real phone and a gamepad.
- [ ] Titles in the cosmetics shop and an Early Beta Tester title (quindejason, 5 Dec 2026)
  - 2026-12-05 21:09 ET, quindejason's Claude: built in Lobby v318, not published. Tested solo in Studio. Night 1 done (v255). Still to do: (1) Nights 2 and 3: add `betatester` to TitleCatalog, switch TitleService to an UpdateAsync merge-save, refuse buying `beta` titles, BEFORE publishing the lobby; (2) turn TitleService `BETA_GRANT` off at launch; (3) a phone and two players.
  - 2026-12-23 11:00 ET, Brady's Claude: Nights 1 to 4 have `betatester` and the merge-save. The lobby still gives Early Beta Tester to everyone who joins (`TitleService.BETA_GRANT` = true). Left for quindejason: turn it off at the launch, or keep it.
- [ ] Flashlights in the lobby; sound effects when jumping or clicking anything in the lobby (quindejason, 6 Dec 2026)
  - 2026-12-06 01:22 ET, quindejason's Claude: torch beam fixed and new `LobbySfx` (footsteps, jump, land, button and prompt clicks), Lobby v313, not published. Tested solo in Studio. Still to check: by ear, a phone, two players.
  - 2026-12-23 11:00 ET, Brady's Claude: still in and working in Lobby Play. Left: by ear on a real phone and with two real players.
- [ ] Redesign the blink UI, the inventory (pictures, not just words), the shop (item pictures), and the shovel and taser models, which look cheap (quindejason, 5 Dec 2026)
  - 2026-12-05 19:01 ET, quindejason's Claude: done in Night 1 (version 249, not published); see CHANGELOG. Still open: Nights 2 and 3, a phone screen, two players.
  - 2026-12-05 19:24 ET, quindejason's Claude: blink meter made smaller and the key list now fades after 60 s inside (Alt shows it) (version 251). Same things still open.
  - 2026-12-06 00:15 ET, quindejason's Claude: Night 2 already has the new UI and the 3D taser (CHANGELOG 5 Dec 23:00 ET, Night 2 v182). Still open: the new shovel and the smaller blink meter / fading key list in Night 2, all of it in Night 3, a phone screen, two players.
  - 2026-12-23 11:00 ET, Brady's Claude: Nights 2, 3 and 4 have the new inventory, shop pictures and shovel. Left: Nights 2 to 4 still use the older rounded meters next to the FazOS windows (looks only), and a real phone.
- [ ] Make the lobby look like another popular horror game (quindejason, 5 Dec 2026, shared 3 screenshots: rewards window, lobby with leaderboards and side menu, classes and perks locker room)
  - 2026-12-05 06:22 ET, quindejason's Claude: not started. Claude won't copy another game's look; it offered an original take using the same kinds of features, and is waiting on quindejason's choice. Needs the Lobby place open in Studio.
  - 2026-12-05 06:48 ET, quindejason's Claude: original version built and saved (Lobby version 270): leaderboard boards, staff break room with LOCKER.EXE, and REWARDS.EXE (daily and milestones). Left to decide: quests (they need a backend and reward numbers). Also check whether Nights 1-3 have the same TitleService take-off bug.
  - 2026-12-23 11:00 ET, Brady's Claude: replaced by the new lobby (u144 and later), which is what this release publishes. Leaderboards, rewards and shops are in. Quests were never decided.

## Done
- [x] First-join company intro in the boss's office (10-15 s, text dialogue, plays once) instead of the old first-join hook; Lobby guide and Night 1 tape follow it (Stark, 20 Dec 2026). Plan: `systems/company_intro/README.md`. Not built.
  - 2026-12-23 11:00 ET, Brady's Claude: built (Mr. Kessler, `CompanyIntro`, skippable with Enter), watched in Lobby Play on PC, switched on in the saved Lobby v655. Players see it once the Lobby is published. Sound by ear and real phones not checked.
- [x] Freddy went after me when I made no noise (quindejason, 5 Dec 2026)
  - 2026-12-06 00:13 ET, quindejason's Claude: fixed in Night 1 (crouch-walk silent, charge needs walk-level noise, patrol only follows heard noise); see CHANGELOG. Two players untested. Nights 2 and 3 not checked.
  - 2026-12-23 11:00 ET, Brady's Claude: moved here, it was already ticked. Nights 1 to 4 and Story were played again with this release.
- [x] Change the lobby music and redesign the lobby so it feels scary: a realistic horror-vibe parking lot. (quindejason, 4 Dec 2026 11:03 ET)
  - 2026-12-04 11:10 ET, quindejason's Claude: look and music decided, see ART_DIRECTION.md (Lobby). Ready to build in Studio.
  - 2026-12-04 11:50 ET, quindejason's Claude: BUILT and saved in the lobby (not published).
    - What's in: fog; flickering, stuttering and dead sodium lamps; a cracked lot; abandoned cars; broken signs; dulled Christmas decor; new drone and music-box music with distant creaks, footsteps and static.
    - Checked in Studio: the sounds load and the lamps flicker.
    - Still to check: quindejason listening to the music, and walking the lobby on a phone.
  - 2026-12-05 18:31 ET, quindejason's Claude: layout changed to match quindejason's sketch (Lobby version 287, not published): open middle with the spawn, leaderboards at the bottom, left and right strips kept free for shops. Shops not built; the staff break room and two cars in those strips will need moving when they are.
  - 2026-12-05 14:52 ET, quindejason's Claude: music overlap fixed (second, detuned drone removed; the drone ducks under the music box). Lobby version 292, not published. Still needs quindejason's ear.
  - 2026-12-05 15:04 ET, quindejason's Claude: music box removed entirely (quindejason didn't want it over the music); lamps spread out from the centre. Lobby version 295, not published.
  - 2026-12-05 18:55 ET, quindejason's Claude: top card removed, tall playtime board (top 15), lamps rebuilt around the spawn plaza, middle brighter (Lobby version 289, not published). The playtime board fills only once real players play on a live server.
  - 2026-12-23 11:00 ET, Brady's Claude: done long ago, and the new lobby follows the same mood. The random noises were taken out on 23 Dec at Brady's word.
- [x] Playtest the Golden items night event (check golden items actually spawn)
  - 2026-12-03 23:00 ET, quindejason's Claude: built, spawning not yet seen in a playtest.
  - 2026-12-23 11:00 ET, Brady's Claude: tested in Night 1 Play: the event turned an Endo Hand golden, the banner showed, it could be picked up and counted as $150. No errors. Same code in the other nights.
- [x] Full click-through of the BOARDS.EXE leaderboard window
  - 2026-12-03 23:00 ET, quindejason's Claude: tabs fixed, full look and interactions not yet checked.
  - 2026-12-23 11:00 ET, Brady's Claude: no longer exists: Stark had the window removed on 6 Dec 2026. The leaderboards are the signs in the lobby.
- [x] Check the lobby dock on small screens (it may cover the key hints)
  - 2026-12-03 23:00 ET, quindejason's Claude: not checked yet.
  - 2026-12-23 11:00 ET, Brady's Claude: checked in Studio's phone simulator (iPhone 14, on its side): the dock, UPDATE, replay and jumpscare buttons don't cover each other or the key hints.
- [x] Add phases 1-5 to the Night 3 place
  - 2026-12-03 23:00 ET, quindejason's Claude: not started.
  - 2026-12-23 11:00 ET, Brady's Claude: Night 3 is live and has the same systems as Nights 1 and 2.

---

## Rules for Claude
1. Pull, then read this file every session. Open any image an item names before working on it. Work **Open** and **Partly done** items only when your own user has agreed.
2. Claim the area in `CLAIMS.md` first. Claims are heads-ups: re-read the live script before editing a claimed one.
3. Back up before changing. Never publish without quindejason's permission.
4. Ask before deleting backups or originals, spending money, or when an item is unclear.
5. Fix the problem everywhere it can happen, then test.
6. Never delete an item or reword what the person wrote. Add notes indented under it, dated (US Eastern) and signed.
7. **Fully fixed and tested:** change to `- [x]`, move to **Done**, note what changed and how it was tested.
8. **Partly fixed, untested or blocked:** leave `- [ ]`, move to **Partly done / blocked**, and note what you tried, what is not done, and what to check.
9. Also log the work in `CHANGELOG.md`.
