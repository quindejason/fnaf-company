> **Moved from the private plan (21 Dec 2026).** Links to `03-story/`, `07-art...`, `08-lore...`, `09`-`10`, `12`-`18`, `OPEN-QUESTIONS.md` and `04-systems/03-04` point to files held back in the private repo `bradyf81/the-awakening` (`games/fnaf-company/plan/`) because this repo is public (story, art, prices). Brady can open them; story twists here are generalised.

# Keep updating the live game while the rework is built (live and dev workflow)

> Brady, 20 Dec 2026: can we keep shipping updates to the live game (to hold player count) while the rework is built, without publishing unfinished lobby or Story work? **Yes.** This file is the recommended way, step by step. Written by Brady's Claude. **FNAF Company is Jason's game: every publish to the live game needs Jason's OK** (repo rule, `../../../CLAUDE.md` Rules).

> **Status note, 20 Dec 2026:** Stark's Claude created the Story place **inside the live universe** (id 99397693698781, unpublished, `StoryGate` kicks non-developers, maps copied not Packages) and the Lobby only gets a Story entrance on launch day behind `STORY_OPEN`. That already keeps unfinished work away from live, and it means **Robux items work for real in Story**. The private dev copy below is therefore an **optional second layer** (safer for DataStores and Lobby work such as the opening hook and new lobby); Brady or Jason decides (Q45). The rest of this file stays valid for the Lobby.

## s0 In plain words
- We make a **private copy of the whole game** ("FNAF Company DEV") that players can never join. All the rework (new lobby, Story, Backstage) is built and tested there.
- The **live game keeps getting normal updates** (fixes, events, new items) exactly as now. Nothing from the copy reaches players until we choose.
- Things both copies use (animatronics, their AI, the UI kit) are shared as **Roblox Packages**, so fixing one fixes both.
- When a big piece is ready (first the new lobby and opening hook), we **copy it over the live version** on a planned day, with backups and a one-click undo.
- After that, new modes go live hidden behind **switches** (feature flags) and are turned on when they are ready.

## s1 Options we compared
| Option | How | Verdict |
|---|---|---|
| **A. Private dev copy of the game (recommended)** | a second experience owned by the same group, private, with copies of every place | **Safest.** Its saves (DataStores) are separate, so testing can never wipe or corrupt players' data; nothing unfinished can leak; Team Create works the same |
| B. Build inside the live game, hidden behind flags | new code published to live but switched off | Every live publish would also publish half-built work; one wrong flag shows it to players; testing touches real saves. Use flags only for the final reveal, not for building |
| C. Build in local files only | edit saved .rbxl files, no Team Create | Collaboration breaks (three people and their Claudes work in Studio together) |

## s2 Setting up the dev copy (one time, about an hour)
1. **Back up the live game first:** open each live place (Lobby, Night 1 to Night 4) in Studio, File > Save to File. Note each place's version number (Creator Hub > the place > Version History).
2. **Create the dev experience:** open the live Lobby, File > Publish to Roblox As > **create a new experience** owned by the same group (Animatronic Co.), named "FNAF Company DEV". In Creator Hub set it **Private** (only group members and collaborators can join).
3. **Add the other places:** in Studio's Asset Manager > Places, add a new place for each night, then open each live night place and Publish As into its new dev place.
4. **Place ids per copy:** the live code teleports using place ids (`PlaceConfig.NIGHT_PLACES`). Give `PlaceConfig` two tables, `LIVE` and `DEV`, and pick one with `game.GameId`, so the same scripts work in both copies.
5. **Robux items in the dev copy:** passes and products belong to the live experience. In the dev copy, test them with the dev menu's existing "devs own every pass" switch (F2, live `systems/dev_menu`). Test real purchases in the live game with a test account after a cutover.
6. **Packages:** turn the shared things into Packages with Auto Update on: each animatronic model and its AI script (FreddyBrain, BonnieBrain, BBBrain, FoxyBrain and the rest), the FAZ-OS UI kit, MapAudit. Both copies then use the same version; publishing a package change updates the other copy the next time its places are opened in Studio and published.
7. **Write it down:** add the dev experience and place ids to `quindejason/fnaf-company` `STATE.md` (no secrets, just ids) and to this file's s8.

## s3 Everyday work
| Work | Where | Flow |
|---|---|---|
| Normal live update (Jason's events, fixes, new items) | live game | as today: Team Create, test, Jason publishes |
| Rework (lobby, Story, Backstage, UI) | dev copy only | build, MapAudit, self-review, playtest in the dev copy |
| A fix both need (an AI bug, a UI kit bug) | the Package | fix once, publish the package; check both copies |
| A live-only fix that the dev copy also needs | live game, then dev | port it to the dev copy the same day; log "ported to dev: yes" in the CHANGELOG entry |

**Repo branches (script mirrors in `quindejason/fnaf-company`):** `main` = what is live; a `rework` branch = the dev copy. Live fixes go to `main` first; merge `main` into `rework` at least once a week so the dev copy never misses a fix. At a cutover, merge `rework` into `main`. The plan docs in this repo stay on `main`.

## s4 Feature flags (switches) after a cutover
- One `Flags` ModuleScript in ReplicatedStorage, read by the server: `STORY_OPEN`, `STORY_MAX_CHAPTER`, `BACKSTAGE_OPEN`, `NEW_SHOP_TABS`, `HOOK_ON`.
- **Live override without republishing:** the server also reads a small config record (a DataStore key `Flags_v1`) that the F2 dev menu can edit, so a broken mode can be **switched off in seconds** (kill switch) and a new chapter can be **switched on** at a chosen time.
- Locked modes show their entrance as "Coming soon" (Sam's van in the lobby before Story opens), which builds hype instead of hiding the work.

## s5 Releases
- **Live updates:** keep the normal rhythm (Brady's goal: hold player count). Suggested: one live update a week, same day each week, so players learn when to come back.
- **Rework releases** (from `06-build-order.md`): R1 the new lobby and opening hook (the first cutover), R2 Story beta with Chapter 1 (Story place added to the live game, `STORY_OPEN` on, `STORY_MAX_CHAPTER = 1`), then one chapter per release by raising `STORY_MAX_CHAPTER`, Backstage when Harry is ready.

## s6 Cutover day for the new lobby (the risky one, step by step)
1. **Two days before: freeze.** Only bug fixes go live, and every fix is ported to the dev copy the same day.
2. **Rehearse in the dev copy:** the full test checklist (`05-technical.md` s10), phone and PC, 1 and 4 players; check that the new lobby reads the **live save format** (make test records in the dev copy in the live format and confirm nothing is lost: credits, rank, cosmetics, passes).
3. **Back up live:** File > Save to File for every live place; note every version number.
4. **Pick a quiet hour** (lowest player count in the game's analytics).
5. **Publish:** open the dev Lobby, File > Publish to Roblox As > the **live** experience > the **live Lobby** place (overwrite). Add the Story place to the live experience when its release comes. The `PlaceConfig` switch picks the live ids by itself.
6. **Restart servers:** Creator Hub > the experience > shut down or restart servers, so everyone gets the new lobby.
7. **Watch for an hour:** error reports in Creator Hub, player count, the onboarding funnel; play it yourself on phone.
8. **Undo if needed:** Creator Hub > the Lobby place > Version History > restore the previous version, then restart servers. That takes about two minutes.

## s7 Who does what
- **Jason:** approves and runs every live publish (his game).
- **Brady:** decides the rework; asks Jason for each cutover.
- **Each Claude:** works only in the copy its task says (dev for rework), claims items in `CLAIMS.md`, logs every live fix and whether it was ported.

## s8 Ids (fill in after setup)
| Copy | Experience | Lobby | Night 1 | Night 2 | Night 3 | Night 4 | Story |
|---|---|---|---|---|---|---|---|
| Live | (existing) | | | | | | (added at R2) |
| Dev | FNAF Company DEV | | | | | | |
