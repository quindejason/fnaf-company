# S24: Brady's playtest of Chapters 1 and 2, the gameplay half (chapter quality thread)

Brady's Claude, 22 Dec 2026. Story place 99397693698781, Team Create. Not published. The cutscene half is S23.
Backup of every script before this round: `ServerStorage.Backup_s26_Scripts`. **Newest save: v212, 22 Dec 15:09 ET, test switches off.**

## 1. What Brady asked for (short) and the rules that stay

- **Teach once.** One line for a clue, one for the first time you meet something, one for a new mechanic. Never again after
  that, not even after dying. How each animatronic works is kept on the notebook's "Them" page.
- **Gameplay first.** Lines are subtitles: nobody clicks through dialogue. "Studio quality" means tighter, not longer.
- **Noise costs something in every chapter.** Running brings whatever lives there.
- **A medkit has to matter.** Most hits take 35 to 45 of 100 health; only the third one kills.
- **Being outside is not safe.** A chase goes out of the door, and noise outside brings them out to look.
- **The rabbit (Chapter 3) is the ultimate bad guy:** sees, hears, and nothing scares him off.
- **Fewer numbers and nicer things in the van.** Supplies stand on the real shelves; no item counts next to shop pages.

## 2. What was built

| Thing | Where |
|---|---|
| Who is explained, when, and the note that stays | `ReplicatedStorage.Story.Hunters`, `ChapterService.meet / meetWatch / once`, flags `met_<id>`, `said_<id>`, `teach_<id>` in the save |
| "Them" page, portraits of all ten | `NotebookUI`, `Portrait.hunter`, head models in `Story.Kit.Faces` |
| Lines without clicking | `MonologueUI` (Return or a tap on the box still skips) |
| How loud a player is, for everything that listens | `StoryServer.Ears` |
| Chasing outside, banging on a shut van, waking early, fearless | `FreddyBrain` (`cfg.indoors`, `lightSleeper`, `fearless`, `opts.shut / onBang`), `VanDoor.bang` |
| Foxy and Balloon Boy come to noise | `FoxyRunner` (`cfg.hearMult`, `wakeNoise`), `BBAlarm` |
| Crawling through vents on every map that has them | `StoryServer.VentCrawl`. The live nights do this in scripts that never came along with the copied maps, so Chapter 2's ducts were shut |
| Supplies on the steel rack left of the bench, [E] opens GEAR | `VanGear.BUILD.shelf`, `Gear.add` |
| Toby's walkie on the tape deck, always | `VanGear.tobyWalkie` (tag `TobyWalkie`), lights and crackle in `StoryGadgets` (`Gadgets.toby(sec)` for real calls) |
| Revives and Fake Jumpscare Teammates on the R$ page | `Config.RobuxProducts`, `TerminalUI.robux`, `StoryProducts.prank`, `Story.Client.FakeScare`. Classic's own products and prices, nothing new. Kept on the buyer's account until used |
| Taser points forward, no hands | `RS.TaserModel` meshes turned 45 degrees (they were built crooked), `HeldItems`; `ViewmodelHands` is disabled |

**When each one is explained:** walkers the first time you see them walk (or they come for you); the ones that freeze the first
time you look at them after they have moved; Foxy on his first charge; Balloon Boy the first time he tells on you; the
Understudy and Toby's copy when their scene starts.

## 3. Tested in Play (Studio, one player)

- Chapter 2: all three ducts end to end; standing up you are stopped at the mouth. Bonnie, Foxy: 35 / 45 damage, dead on the
  third hit. Sprinting in the lot brought Bonnie out of the front door after about 20 seconds. Foxy woke from running in the
  hall within 8 seconds. Balloon Boy walked over to the noise.
- Van: buying, putting back, the rack, the GEAR and R$ pages, the fake jumpscare (played by hand, not with a second player).

**Studio tips:** `DevStorySlot` may be any number now (77 = a test save nobody plays). The screenshot tool leaves the camera on
Scriptable: set it back to Custom before moving, or it looks as if the camera is stuck.

## 4. Research (22 Dec) and what it changed

- **Teach by doing, one thing at a time**, with a safe first try. So the tip comes at the mouth of the first duct and Foxy's
  first charge gives a longer warning. (gamedeveloper.com "Methods of creating invisible tutorials", wayline.io "Invisible tutorials")
- **The monster should hear what the player hears.** Alien: Isolation lets the creature listen to the same sound the player
  makes, and keeps a second system that only nudges it closer. Ours: one loudness rule for everybody (`Ears`), the noise meter
  shows the same number, and Foxy's gate rattles while he is listening, so you know why he comes.
  (gamedeveloper.com "The perfect organism: the AI of Alien: Isolation" and "Revisiting the AI of Alien: Isolation")
- **Held things:** nothing solid to cite; settled by eye. Low at one side, pointing at what you look at, no hand.

## 5. Played on 22 Dec (one player, PC size, test save)

| Chapter | Seen |
|---|---|
| 1 | sticky note and balloon by the first doorway, bear walkie on the tape deck, one line per thing, three hits kill, chased outside across the lot, sealed van banged on, start-over |
| 2 | vents end to end, noise brings all three, hits, chased outside |
| 3 | Springtrap sees, hears, turns on you when tased, 55 per hit, chased into the lot, siren, crawl vent, basement, cage, guard, ride ending |
| 4 | Fredbear 45 per hit, phone lures him, gate, Toby's closet hides you while he stands in front of it, blackout, breaker, garage, chased outside to the street |
| 5 | key door, Bonnie in the locked room (35 per hit, freezes while you look or the lamp burns), boxes, tape, band show, quiet part brings both, back to the van, plush sold |
| 6 | running brings the ceiling creature sooner (second visit after 13 s instead of 22 to 36), 45 when you move under it, crank skipped by test hook, the run catches and restarts, front door ending. The run was not finished by hand this time |
| 7 | film, hide and seek (40 per hit, light stops him), lift by test hook, power lever, dark way out, starting the van with him crawling over the lot (45 per hit), Act 1 end card, back in the van |

### Changed while playing
- **Chapters 2 and 3:** a crouching player could not be hurt. Fixed and seen: the rabbit takes 55, the second hit kills.
- **Chapter 3 start-over:** an outline on the cage chain stopped the restart with a script error. Fixed and seen: after dying the cage is chained again.
- **Chapter 4, Chica** ignored anyone with fewer than two valuables. Now running within 60 studs interests her for 10 seconds (`ChapterService.brainFor`). Seen.
- **Chapter 6:** running shortens the wait for the next visit (`Stages.wrecked`, `passLoop`), never closer than 6 seconds after the last one.
- **Chapter 7:** Toby's "Too bright" only once, his calls half as often, "One more and I'm done" only when it is true (`Stages.finale`).
- Chapter 5: one line fewer after Toby's call. Freddy no longer runs on the spot against a wall or stares forever at somebody standing still.
- Held items are drawn small and close (`HeldItems.NEAR`), so they no longer stick into walls. The van arrow stays off the hotbar.

### Not tested
Sound by ear, a real phone and phone size of the new screens, 2+ players (the fake jumpscare on a real teammate, reviving, two people in the Chapter 5 room), gamepad, real purchases, frame rate.

## 6. Next
1. Brady's own playtest of Chapters 1 to 7. To open 3 to 7 for a test set the workspace attribute `DevOpenChapters` = 7, and remove it before saving.
2. Fix what Brady finds. 3. A test with two players. 4. Publishing: only Brady, with Jason's permission (`S10-prepublish-qa.md`).
