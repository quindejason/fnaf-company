> **Moved from the private plan (21 Dec 2026).** Links to `03-story/`, `07-art...`, `08-lore...`, `09`-`10`, `12`-`18`, `OPEN-QUESTIONS.md` and `04-systems/03-04` point to files held back in the private repo `bradyf81/the-awakening` (`games/fnaf-company/plan/`) because this repo is public (story, art, prices). Brady can open them; story twists here are generalised.

# Technical plan (Roblox)

> Proposal, 20 Dec 2026. Check the live game before building: script names below are new and suggested; the existing scripts (AI, terminal, ledger, van) must be read in Studio first and reused.

## s0 Read the live game first
The game's own repo is **`quindejason/fnaf-company`** (public; Jason's notes, `STATE.md` about 100 KB, `systems/` script mirrors). The `games/fnaf-company/` folder in `bradyf81/the-awakening` holds this plan and older notes. Before building, read the live `STATE.md`, `GAME_GUIDE.md` and the `systems/` folder you touch. Things that already exist and must be reused, not rebuilt:
| Exists | Where (live repo names) | Story use |
|---|---|---|
| Night map layout | `workspace.Facility` with `Walls`, `Solids` (one Model per room), `HideSpots`, `ScrapSpots`; Night 3 `Night3Map`; Night 4 adds `BedroomMap2` | story layers sit beside these, never inside |
| Reachability data | `ServerStorage.MapReachable` per place | check new clue and valuable spots are reachable |
| Animatronic brains | `BonnieBrain`, `FoxyBrain`, `BBBrain`, Freddy's hearing/blink rules, Springtrap's states, Night 4's Fredbear/Chica/Foxy | add the `AIProfile` layer (s6) |
| Van, ramp, drive-off cutscene | `VanDriveOff` (all nights), the van ramp panel | C3 reuses VanDriveOff |
| Intro tapes / films with skip votes | each night's tape | cassette playback and skip votes |
| Crouch, sprint, stamina, health, blink | all nights; touch layout `ReplicatedStorage.TouchLayout` | Story uses them as they are |
| Credits ledger | `ServerStorage.CreditGrant` and the safe ledger | Story CR rewards only through it |
| Place routing | `PlaceConfig.NIGHT_PLACES` | add the Story and Backstage places |
| Map QA tool | `systems/map_qa/MapAudit.luau` (copied to `tools/map-qa/` in this repo) | run after every map change |

## s1 Places (one universe)
| Place | Status | Holds |
|---|---|---|
| Lobby | exists | parking-lot lobby, mode entrances, Play menu, opening hook set, save-slot screen, Join friend |
| Night 1 to Night 4 | exist | Classic nights (unchanged except the shared modules) |
| **Story** | new | the van hub set, all Story location maps (as packages), story layers, chase corridor |
| **Backstage** | new (Harry) | Harry's generated backrooms |
All places R15 only (`../GAME_GUIDE.md` s5).

**Why one Story place, not a teleport per location:** teleports are where players drop and friends get split. In one place, travel is a cutscene (C4) while the next map loads behind it. Only one location map is in the Workspace at a time.

## s2 The opening hook (in the Lobby place)
- `HookController` (LocalScript): on join, asks the server for `seenHook`. If false, clones `ReplicatedStorage.Hook.Set` far from the lobby (or uses a pre-built area under the map), puts the camera and character there, runs the beat sheet (`03-story/04-opening-hook.md` s2) with tweens and sounds, then returns the character to the lobby spawn and shows the card. Server sets `seenHook = true` after `hook_title` fires (not at start, so a crash replays it).
- The custom loading screen: `ReplicatedFirst` LocalScript removes the default loading screen (`ReplicatedFirst:RemoveDefaultLoadingScreen()`), shows black with walkie static until the hook set is loaded (`ContentProvider:PreloadAsync` on the hook assets only, 4 s timeout).

## s3 Teleports, parties, joining a friend
- Lobby to Story: `TeleportService:TeleportAsync(storyPlaceId, partyPlayers, options)` with `options.ShouldReserveServer = true` and `options:SetTeleportData({mode="story", host=userId, slot=n})`. Client calls `TeleportService:SetTeleportGui()` with the van-driving loading GUI.
- **Join friend:** reserved servers cannot be joined through the Roblox friends list. On creating a Story server, store `{accessCode, jobId, players}` in a `MemoryStoreService` hash map `ActiveStory` keyed by host userId (TTL 10 min, refreshed every 60 s). The lobby's "Join friend" lists friends found in that map; joining teleports with `options.ReservedServerAccessCode`. The Story server rejects joins past 4 players. Same pattern for Backstage.
- `SocialService:PromptGameInvite` from the hub, so invites land in the lobby with a "Join Name's story" prompt.

## s4 Data
- **Library:** ProfileStore (loleris, the successor to ProfileService) for session locking and safe saves. Two stores: `Account_v1` (per player) and `StorySave_v1` (per host and slot, key `<hostUserId>_<slot>`). Fields: `04-systems/02-save-and-scaling.md` s2.
- **Credits rule (do not break):** CR is granted and spent **only through the existing safe ledger** (`../STATE.md` hazards). Story and Backstage CR rewards call the ledger; they never write CR directly. Story cash is a separate number in `StorySave_v1` and never touches the ledger.
- The Story server opens the host's save with a session lock at server start, keeps it open while the server runs (even if the host leaves), and releases it at shutdown.
- Writes: on bank events and every 60 s in the hub (ProfileStore autosaves; force a save on bank events with its save call).

## s5 New modules (Story place unless noted)
| Module | Side | Job |
|---|---|---|
| `StoryService` | server | chapter state machine, flags, which location loads, chapter start and end, unlocks |
| `SaveService` | server | wraps ProfileStore for the host save and guests' account data |
| `ClueService` | server | clue ids per chapter, pickup, carried vs saved, broadcasts to notebooks |
| `HintDirector` | server | no-progress timers, hint ladder, glint |
| `MonologueUI` | client | the bottom box, queue, triggers (zone, notice, pickup, danger) |
| `NotebookUI` | client | the notebook pages from saved data |
| `PromptUI` | client | one-time key prompts per device |
| `CutsceneService` | client, server-triggered | plays a cutscene by id from a folder of camera keyframe parts and an event list (sounds, model tweens, text), letterbox, skip vote |
| `VanHub` | client + server | the driving set, scenery tiles loop, radio, hub interactions |
| `GPSMapUI` | client | the map screen, bubbles, location cards, GO vote |
| `TravelService` | server | runs C3/C4/C2, unloads and loads location maps, positions players |
| `LocationLoader` | server | clones the location package and its active story layer from ServerStorage, sets up valuables, clues and AI |
| `LootService` | server | valuable spawns, restock fractions, sell slot, cash banking |
| `ScalingService` | server | player-count multipliers (`04-systems/02-save-and-scaling.md` s5) |
| `ChaseService` | server | the Ch6 Understudy path, hazards, bumps, retries |
| `FinaleService` | server | Ch7 escape phases (fuses, lift, pizzeria, parking-lot ignition), phase checkpoints, Freddy and Bonnie switch-on (`03-story/07-act1-finale.md`) |
| `FinaleBotBrain` | server | the finale animatronic: sound hunt, bursts, opens hide spots, vents, flashlight flinch, voice callouts; reused as the Act 2 roamer |
| `WalkieLog` | client + server | records every walkie message per save; real / fake marks marks (`03-story/08-saga.md` s8) |
| `StoryShop` | server | VAN-OS shop items and upgrades (no vote; host lock option), the van's supply shelf |
| `VoiceService` | client | voice lines: uploaded audio or text-to-speech fallback, effect chains, subtitles (`10-voices.md` s4) |
| `PassBridge` | server, every place | one place that answers "what does this pass do in this mode" (`04-systems/04-currencies-and-robux.md` s3), reading the live `ReplicatedStorage.Monetization` |
| `HookController` | client, Lobby | the opening hook (s2) |
| `ModeSelect` | client + server, Lobby | entrance zones, Play menu, parties, teleports, Join friend |

## s6 Animatronic AI
- Reuse the existing AI per animatronic. Add a small profile layer every AI script reads: `AIProfile.get(animatronicName)` returns `{speedMul, hearingMul, giveUpTime, canLeaveBuilding, activeInStory}`. Story's `ScalingService` sets the multipliers; chapters set which animatronics are active.
- New Story behaviours (small): Freddy "tutorial mode" (moves only when no player is within 25 studs, slow); Balloon Boy "alarm" (sees a player, says "Hi!", nearest roamer gets the player's position); "sneak-out" scripts that move an animatronic to a chosen spot at 3/3 clues; the Ch3 walkie lure (roamers path to a sound).
- Keep Classic rules: Foxy hold-to-stun, bodies pass-through, return-to-building rule outside.

## s7 Reusing the night maps
> **Update 20 Dec 2026 (live decision by Stark's Claude, `quindejason/fnaf-company` `systems/story_mode/README.md` and `maps.md`):** the four maps are **copied** into the Story place (`ServerStorage.StoryMaps.Night1..4` with their dependencies), **not turned into Packages**, so live places are never edited. A fix a live map needs for Story as well is ported by hand. The story-layer rules below still apply unchanged.
- Turn each Night map into a **Package** (if it is not one already) so Classic and Story share one source: an edit to the Night 1 map updates both.
- Story additions never go inside the package. Each location gets a sibling folder per **story layer**: `StoryLayers/<Location>/Base` (clue spots, notice tags, monologue zones, valuables spawn points, the Safe Room wall), `.../SafeRoom` (Ch5), `.../Wrecked` (Ch6 dressing, broken toys, the chase corridor). `LocationLoader` loads the package plus the layers the save's flags call for.
- If a map lacks a room the story needs (Parts and Service, the Safe Room), build it in the story layer behind a door that is locked in Classic.
- **After placing any story layer, run MapAudit** (`../../../tools/map-qa/README.md`) on the location's roots plus the layer, fix to zero, screenshot the worst offenders. Re-check every clue, valuable and hide spot that sits on a moved prop.

## s8 Performance
- One location in the Workspace at a time; the hub set is small and stays loaded. `StreamingEnabled` on.
- Targets: 60 fps on a mid-range phone in the hub, 45+ in locations; the chase corridor under 15k parts and with baked lighting look (Future lighting with few shadow-casting lights).
- Loading a map during C4 (5 s): pre-clone in chunks over several frames to avoid a hitch.

## s9 Analytics (AnalyticsService funnels and custom events; the funnel system from Phase 1 exists)
- **Onboarding funnel:** `join`, `hook_start`, `hook_reached_van`, `hook_title`, `lobby_card_choice`, `first_mode_start`, `first_mode_end`.
- **Story funnel:** `story_start(slot, new)`, `chapter_start(ch)`, `clue_found(ch, id, seconds)`, `hint_shown(ch, level)`, `death(ch, by)`, `chapter_end(ch, minutes, deaths)`, `chase_*` (`03-story/06-chase-set-piece.md` s5), `shop_buy(item)`.
- **Modes:** `mode_start(mode, partySize)`, `mode_end(mode, minutes, result)`.
- Weekly look: where players drop in the hook, which clue takes longest, chase fail segment, cash at each chapter start.

## s10 Testing checklist (per chapter)
MapAudit clean (zero zfight, clip, float, sunk, pinch, unreach, or each listed as intended); solo and 4-player runs; host leaves mid-location; a guest joins mid-location; whole-crew wipe resets the location; clue carried then the carrier dies; save and reload in the hub; mobile controls in the chase; every monologue line under 12 words; every clue findable without hints in under 5 minutes by a new tester.
