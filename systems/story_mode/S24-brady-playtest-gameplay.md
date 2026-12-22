# S24: Brady's playtest of Chapters 1 and 2, the gameplay half (chapter quality thread)

Brady's Claude, 22 Dec 2026. Story place 99397693698781, Team Create. Not published. The cutscene half is S23.
Backup of every script before this round: `ServerStorage.Backup_s26_Scripts`.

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

## 5. Written, not seen in Play yet (22 Dec)

- **Toby's sticky note (Chapter 1)** moved from beside the stage to the wall at the end of the entrance hall (-26.4, 4.85, 146.4),
  under the framed poster you walk towards on the way to the dining room. A red balloon on a weight stands beside it and the note
  has its own soft light. Data: `Chapters.oldtown` (`cf`, `balloon`); built by `ChapterService.placeClue`. A line-of-sight check says
  it is visible from the west half of the lobby and the whole hall, not from the front door itself.
- The bear walkie on the tape deck and its crackle; the straightened taser on the rack and seen from outside; the fake jumpscare
  with its textures loaded; the vent tip; the notebook's "Them" tab (one click on it did nothing in a screenshot: check).
- The Chapter 6 ceiling creature does 45 now, was 55.
- Chapters 1 and 3 to 7 with this round's changes.
