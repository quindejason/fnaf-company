# S27 Fun pass: Chapters 1 to 3

> Claude (chapters 1-3 fun pass thread), 22 Dec 2026, asked by Brady. Status: **plan, nothing built yet.** Studio work starts when the two running claims in the Story place are released. This file is updated as things are built and played.

## s1 What Brady asked for
- Go over all of Chapters 1 to 3 and be honest about whether they are fun. If not, change whatever it takes, plot and mechanics included. Studio quality.
- Small events inside chapters and across the story, for example restarting a generator, with a game like Jason's in Endless: something spins and you click in the green zone. You need them to find a clue or move on. Not "find three clues" every time.
- Every chapter feels unique and exciting, also perilous and scary, always on edge.
- Hiding in lockers has to be needed. More dangerous animatronics.

## s2 Honest assessment (from reading the scripts; **not yet from playing**)
Scores are out of 5 and provisional until I have played each chapter.

| | Tension | Variety | Agency | Clarity | Pacing | Co-op | In one line |
|---|---|---|---|---|---|---|---|
| 1 Old town | 2 | 1 | 1 | 4 | 2 | 1 | Walk to three fixed spots, pick up three things, leave |
| 2 Ridgeway | 3 | 3 | 2 | 3 | 2 | 1 | Best enemies, same errand as Chapter 1 |
| 3 Fairground | 4 | 3 | 3 | 3 | 3 | 2 | Real stages, but the jobs are "hold E" |

What is not fun, plainly:
1. **Chapters 1 and 2 have no middle and no end.** No stage script. The last clue is picked up like the first one, then you walk to the van.
2. **The clues never move.** The second visit is the first visit with nothing to find.
3. **You are never made to choose.** No job keeps you in a bad place, so you just walk away from every threat.
4. **Hiding is optional and boring.** It is always 100 % safe, nothing forces it, and nothing happens while you are inside.
5. **Freddy is polite.** He stops and stares when you are close, and three hits is a long time.
6. **Ridgeway's rules never clash.** Look at Bonnie, light Foxy, avoid Balloon Boy: each is easy alone and they come alone.
7. **Co-op is the same game with more people.** No job needs a second person.

What is good and stays: the enemy rules in Chapter 2, Chapter 3's stages, one new rule per stage, noise that costs, losing only what you found tonight, short dialogue, the notebook and its clues.

## s3 What the research says (details and links in s8)
- A horror game needs something fun to do that would still be fun without the monster. The monster then interrupts it.
- Fear is a wave: quiet, build, peak, relief. Alien: Isolation backs the alien off on purpose after a peak.
- Each enemy needs one cue and one answer you can learn. Dying has to teach.
- Upkeep makes tension without a jumpscare (the generator in Amnesia: The Bunker).
- Things that change per visit, and different jobs per player, are what bring co-op groups back.
- These are design articles and interviews. None gives measured numbers, so timings below are my guesses to be tuned by playing.

## s4 The new shape: one chapter, one fear, one job, one finale
Clue ids, the notebook and saves stay the same. What changes is **how you get** each clue.

### Chapter 1: "Keep the lights on"
| Stage | What you do | What is after you |
|---|---|---|
| Look | Find Toby's note. It lies in one of several places | Freddy is on the stage, then he isn't |
| First hide | The lights die room by room towards you. Get in a locker or under a table | Freddy walks through. This is where hiding is taught, once |
| Generator | Restart it: the handle spins, press in the green. Every push is loud. Progress stays when you let go | He comes to the noise. Push once more, or hide? |
| Power on | The shutter opens, the drawing is behind it | Quiet. Bonnie has left the stage |
| **Office** | Toby's tape has to run to its end. Two doors, two door lights, one battery | Freddy on one side, Bonnie on the other. A closed door eats power |
| Run | The power goes. Dark, Freddy's tune, run for the van | Freddy |
Co-op: one on the handle and one on watch; in the office one at each door.

### Chapter 2: "Don't let the music stop"
| Stage | What you do | What is after you |
|---|---|---|
| Look | First clue, moved per visit | Toy Bonnie: stands still while you look at him |
| Music box | Wind it at the prize counter. Both hands, your back to the room. It runs down all night, you hear it slow | While you wind you cannot watch Bonnie |
| When it stops | Everybody hides. Looking no longer stops him until it has been wound again | This is what makes the lockers necessary |
| Fuse box | Second clue is behind a dead gate. A short spin game, further from the box than you would like | Balloon Boy tells on you, the box runs down meanwhile |
| **Foxy's cage** | The last clue is in it. Opening it lets him out. Light him, turn, run, light him | Foxy, and the music is dying |
Co-op: somebody has to stay near the music box.

### Chapter 3: "The one that doesn't stop"
Stages stay (look, alarm, quiet, cage, guard, show). Changes: the ventilation is a spin game that fails loudly; cutters lie in one of several places; Springtrap checks a hiding place you were seen entering; one forced hide in the middle; the ride finale gets a last sprint.
Co-op: one lures with the party speaker while the other works.

## s5 Shared pieces to build
1. **Spin game** (`StoryServer.Jobs` + one client script). Learned from Jason's `Endless.Work` / `EndlessWork`: the camera leans in, the handle turns in the world and not in a menu, a good push speeds it up, a miss costs one, pushing far too early kicks back, and you can look over your shoulder while you work. Rules: server keeps the count, progress stays when you let go, being hit lets go. Mouse, gamepad and phone.
2. **Hiding that is a scene.** Not seen getting in: safe. Seen getting in: he opens it and drags you out (a hit, never a kill at full health). While he stands outside, a short "hold your breath" spin game; a miss makes a noise. `HideSpots` already knows how to rip a locker open, Story never uses it. It only works for lockers, so tables need their own version.
3. **Sweeps.** A clear cue (lights die in a row, his tune), about 6 s to hide, he walks through, then real quiet.
4. **Director.** Counts how long it has been calm. Brings a hunter near after a quiet stretch, sends him off after a chase. Never two peaks in a row.
5. **More danger, still fair.** Two hits from full health should put you in trouble. No one-shots (Brady's rule). Every attack has a sound first. Losing him takes a corner or a hiding place, not just distance. Exact speeds wait for the running claim, which is changing them now.
6. **Different every visit.** Clues and tools pick from checked places. The server picks, once per visit.
7. **A reason to come back.** Later, only if the above is fun: a full replay with a rank (time, hits, noise).

Not touched: Robux items, prices, revives, anything of Jason's Claude's monetization. Revives must still be worth it: they keep tonight's clues, as now.

## s6 Order of work
1. Play all three as they are and correct s2.
2. Spin game + hiding (every chapter uses them).
3. Chapter 1 stages. It is the first thing a new player sees and the weakest.
4. Chapter 2 music box, Foxy finale.
5. Chapter 3 changes.
6. Sweeps, director, moving clues. Replay everything, screenshots, then the notes.

## s7 Risks
- **Chapter 5** already has a wind-up lamp and a loud/quiet show. Chapter 2's box must feel different: it runs all night and it changes the enemy's rule.
- The office defence must not become Classic Night 1. Short, once, ends in a run.
- Three hunters' worth of danger on a phone. Test with touch.
- Night 1's `OfficeDoors` exist in the Story map, but whether they still work there is not checked.
- Two-player jobs can't be tested by one Claude in Studio beyond a simulated second player.

## s8 Sources
- Room, cue and pacing design: https://endsights.com/horror-game-design
- "Horror games don't have a retention problem, they have a loop problem": rowatcher.com
- Alien: Isolation, the director: https://www.gamedeveloper.com/design/the-perfect-organism-the-ai-of-alien-isolation
- Amnesia: The Bunker, generator upkeep: developer interviews on store.epicgames.com and godisageek.com
- Into play fast, play with friends: https://create.roblox.com/docs/production/game-design/design-for-roblox
- 99 Nights: https://devforum.roblox.com/t/creator-spotlight-the-story-behind-99-nights-in-the-forest/4036940
- Our own growth research: `plan/12-research-roblox-horror-growth.md`; stage research: `S18-longer-chapters.md`
- Jason's machines (read only, ENDLESS 108053267105742): `ServerScriptService.Endless.Work`, `ReplicatedStorage.EndlessRig`, `StarterPlayerScripts.EndlessWork`
