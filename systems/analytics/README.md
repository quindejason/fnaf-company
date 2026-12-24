# Player tracking (u232, 22 Dec 2026)

Asked by Brady: *"Can you create something that tracks when players are leaving, and what mode they are playing most so we can see if the cutscene is working and if they like story mode?"*
Built by Claude (player tracking thread). Analytics only: no gameplay change, no personal data. **Studio sends nothing and nothing arrives until the places are published.** After publishing, charts take up to 24 hours; **View events** at the top of Explore shows new events within minutes.

## Where to look
All on the Creator Dashboard: FNAF Company > Analytics. Base link: `https://create.roblox.com/dashboard/creations/experiences/10775635031/analytics/`

| Question | Page | Setting |
|---|---|---|
| Do people sit through the opening cutscene? | Explore, `CutsceneWatched` | Count, breakdown Custom field 2 (finished / skipped / left / stopped), filter Custom field 1 = opening |
| At what second do they quit it? | Explore, `CutsceneWatched` | Count, breakdown Custom field 3 (5 s bands), filters field 1 = opening, field 2 = left (or skipped) |
| Where do new players drop off? | Explore, `NewPlayer` | Count Unique Users, breakdown Custom field 1 (steps 01 to 09) |
| Which mode do most people play? | Explore, `ModeStarted` | Count Unique Users, breakdown Custom field 1 (classic / story) |
| Which mode gets the most time? | Explore, `ModeTime` | Sum, breakdown Custom field 1 (seconds; divide by 3,600 for hours). Average = one visit |
| Where do Story players stop? | Explore, `StoryPath` | Count Unique Users, breakdown Custom field 1 |
| Do they clear or quit a chapter? | Explore, `StoryChapterEnded` | Count, breakdown Custom field 2, filter Custom field 1 = chapter1 |
| What was the last thing they saw before quitting? | Explore, `SessionEnded` | Count, breakdown Custom field 1 (lobby, cutscene_opening, night1.., story_van, story_chapter1..) |
| Did first sessions and day 1 get better? | Engagement ("New user first session retention"), Retention | Roblox's own; compare before and after the publish date |

Links open with everything set except filters: `.../explore?metric=CustomEventsV2&filter_CustomEventName=NewPlayer&filter_AggregationType=Count&breakdown=CustomField1&chartType=Table` (seen working: `Sum`, `Count`; pick the others on the page).

## What is sent
| Event | Value | Field 1 | Field 2 | Field 3 |
|---|---|---|---|---|
| `NewPlayer` | 1 | step | intro / control | |
| `CutsceneWatched` | seconds | opening / story_intro | finished / skipped / left / stopped | 5 s band |
| `ModeStarted` | 1 | classic / story | night1.. | |
| `ModeTime` | seconds | classic / story / lobby | night1.. | |
| `StoryPath` | 1 | step | | |
| `StoryChapterStarted` | 1 | chapter1.. | first / replay | |
| `StoryChapterEnded` | seconds | chapter1.. | cleared / drove_off / quit / host_left / replay | deaths 0 / 1 / 2 / 3+ |

`NewPlayer` steps: 01 First join, 02 Cutscene started (or No cutscene), 03 Cutscene watched / skipped, 04 Queued for Classic / Story, 05 First night started, 06 First night cleared / failed, 07 Back in the lobby, 08 Story started, 09 Story chapter 1 cleared. Only players who are new since the cutscene was switched on. Carried between places in the teleport data (`tele`: np, nv, ns); a player who comes back another day is recognised by `CompanyIntroSeen`.
`StoryPath` steps: 01 Opened Story, 02 Intro started, 03 Intro watched / skipped, 04 Chapter 1 started, 05 Chapter 1 cleared, then two per chapter.

## Where the code is
- `ServerStorage.Telemetry` (Lobby, Nights 1 and 2): the module that was already live, plus small lines marked u232. `ServerStorage.Telemetry.Tracking`: the new part, same source in every place.
- Nights 3 and 4 run the older `JourneyService` (funnels `Night3`, `Night4`) and never tracked quitting or play time. They now have the small module (`Telemetry.small.luau`), `Tracking` and `ServerScriptService.NightTelemetry`, which watches the round from outside. Session numbers restart after those nights because their teleports carry nothing.
- Story had no Telemetry. It now has the same small module, the same `Tracking`, and `ServerScriptService.StoryTelemetry`, which watches the crew's state from outside. The dev menu's test save is not counted.
- Hooks in other scripts, all marked u232: `CompanyIntro.Server` (3 lines), `LobbyReworkServer.depart` (1 line), `IntroService`.
- Backups: `ServerStorage.Backup_u232_Tracking` where an existing script changed (Lobby, Nights 1 and 2, Story).

## Things to know
- **The 10-funnel limit is full.** The dashboard shows Onboarding, Lobby, Night1Run, Night2Run, Night1to2, Night2to3 and Night1 to Night4 (older `JourneyService`). LobbyOnboarding is sent by the code but not shown there. So nothing new here is a funnel; do not add one before another is retired.
- **Journeys:** `NewPlayer` and `StoryPath` are also sent as Journey events (Analytics > Journeys, a picture of the paths). They only show once a journey with exactly that name and those steps is created there. Not created yet.
- Before u232 a truck leaving for Story was counted in the Lobby as the player quitting. Fixed.
- Players have no way from Story back to the Lobby (only the dev menu has one), so Story visits end in a quit. If a button is added, put `tele = Telemetry.carryMap({ player })` in its teleport data.
- Endless is not tracked (developers only). When it opens: add Telemetry and Tracking there and call `modeStart(player, "endless")`.
- Limits: 100 custom event names (about 45 used), 120 + 20 per player events a minute per server.

## Tested in Studio, 22 Dec 2026 (one player; events read in the log, nothing reached Roblox)
- **Lobby:** first join, cutscene watched to the end (36 s) and quit at 8 s, queued for Classic and for Story (attributes set by script), a truck leaving is not a quit.
- **Nights 1 to 4:** night start, play time, quitting mid night. Night 3: leaving after the results is not a quit. Round states were set by script. NewPlayer steps 05 to 07, the control group and a skipped cutscene were checked by calling the module directly.
- **Story:** opened, intro started, finished (sent by script) and skipped, chapter 1 started, a death, quitting; and on 23 Dec: chapter 1 driven off early, cleared, replayed (clues and the drive home by dev command).
- **Not tested:** the host leaving a crew mid chapter, NewPlayer steps 08 and 09 in Story, real teleports between places (Studio cannot), two or more players, the live dashboard.

## u241 (23 Dec 2026): Endless, four new funnels, what follows a night, shop
Asked by Brady: who leaves in the cutscene, who leaves in the lobby before a first night, what follows the first night, share and time per mode, *"anything else u think is important"*. Published 24 Dec 2026, 03:07 ET. This section wins over older lines above (Endless is tracked now, the journeys exist now).
- **Funnels (limit 10):** stopped `LobbyOnboarding`, `Night1to2`, `Night2to3`. New `FirstVisit`, `Shop`, `StoryRun`, `EndlessRun`. Kept `Onboarding`, `Lobby`, `Night1Run`, `Night2Run`, `Night3`, `Night4`. A stopped one must not be sent again, or the limit blocks a new one.
- **New events (value; fields):**
  - `LeftBeforeFirstNight` (seconds; where, time band, cutscene)
  - `AfterFirstNight` (1; what came next, how the night went)
  - `NextAfterRun` (1; the run, what came next, result)
  - `VisitModes` (runs; modes mix, new / returning)
  - `KilledBy` (1; place, animatronic)
  - `ShopOpened`, `PurchasePrompt` (1; item, bought / closed, where)
  - `ChapterRestarted` (seconds; chapter, deaths)
  - `EndlessEnded`, `ReviveUsed`
  - Nights 3 and 4 also send `PlayerDied`, `NightCompleted`, `NightFailed`.
- **In Chrome:** journeys `NewPlayer`, `StoryPath`, `Runs`; custom dashboard "Where players go". Add the new events to it about a day after the publish: they can't be picked before Roblox has seen them.
- **Links that open a finished chart:** `explore?metric=CustomEventsV2&filter_CustomEventName=X&filter_AggregationType=CountUser&breakdown=CustomField1&chartType=pie&granularity=Cumulative`, plus `&filter_CustomField1=value` for a filter. Funnels: `funnels?tab=Name`. An event Roblox has not seen yet gives an endless loading page.
- **Teleports:** every teleport between places must send `tele = Telemetry.carryMap(players)`, or the player counts as having quit.
- `Tracking.luau` is the same in every place. `StoryTelemetry.server.luau` is the live copy. `NightTelemetry.server.luau` here is still the u232 copy; the live one is in Nights 3 and 4.
- **Tested in Studio:** each place in Play (event names read in the log), Endless with two players, Story Chapter 1 with two players and a third joining late, a wipe, and five made-up visits for the first-night events. **Not tested:** real teleports, the live dashboard, a real purchase, Chapter 2.
- **Don't read wins from the night funnels.** `Telemetry.nightEnded` sends step 8 "Results shown" after a loss too, and the funnel then shows the skipped steps (first scrap, first deposit, quota, completed) as done. Night 2 shows 64 % "Night completed", but the event `NightCompleted` says 280 of about 5,150 players (28 days to 24 Dec 2026). Use the events `NightCompleted`, `NightFailed` (field 3 = why) and `QuotaReached`. The onboarding steps 7 to 10 have the same problem.
