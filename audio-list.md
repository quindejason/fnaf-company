# Story mode audio list

Curated for the code side to wire up. All ids are Roblox-licensed Creator Store audio (Pro Sound Effects or APM) or already in the Story scripts. **Picked by name and description, not by ear: listen to each before keeping it.**

## In the game since 23 Dec 2026 (u239, this wins over the suggestions below)
Brady: *"Remove the lobby music from story mode, make sure there is very little background music and only intense music when being chased or pursued"*. All of it sits in `Story.Config` `Ambience`; `StoryAmbience` plays it.
- Van: its own hum 9114572239 (0.08), and rarely 96727522170625 (0.05), every 70 to 140 s. No calm songs.
- Inside: drone 99895453377463 (0.04) and buzz 104588137862268 (0.03); once in a while a creepy track, 96727522170625 (0.07) or 139053896078359 (0.035).
- Danger, in layers: 1843867553 when one is near, 1839260411 when it is after you, 9038867563 when you have to run.
- No random creaks or robot sounds: what you hear is really there. **The volumes are set by measured loudness, so don't compare the numbers of two sounds.**

## Background beds (to wire: loop, quiet, per location)

| Where | Id | What | Suggested volume |
|---|---|---|---|
| Every location, outside | 81404060588532 | wind | 0.25 |
| Old town and Ridgeway, outside | 9112854469 | rain loop | 0.3 |
| Inside any pizzeria | 99895453377463 | low drone (already in the scripts) | 0.2 |
| Inside, under the drone | 104588137862268 | electric buzz (already in the scripts) | 0.1 |
| Ridgeway inside, before anything wakes | 139053896078359 | eerie music box (APM) | 0.12, long silent gaps between plays |
| Ridgeway inside, after wake | 9112863181 | deep rumbling breath loop | 0.15 |
| Van / hub | 9114572239 | soft eerie hiss pad | 0.1 |

## One-shots (random, 25 to 60 s apart, inside only, from a point 25 to 60 studs from the player)

| Id | What |
|---|---|
| 9125666044 | metal creak and groan |
| 9114036511 | heavy footstep, far off |
| 9118317154 | short servo twitch |
| 9118335058 | slow servo |
| 9116822961 | metal scrape |

## Used by the new cutscenes (already in the scripts)

| Id | Where |
|---|---|
| 9120016037 | intro thunder |
| 9114203990 | bangs on the van door |
| 9116887564 | door slam, lights slamming on |
| 9114036511 | footsteps |
| 9045489028 | music box sting |
| 82419747706887 | tape hiss and "signal lost" static |
| 9119632069 | van door |
| 6202853067 | heartbeat |

## Small extras worth adding

- Toy Bonnie wakes: 9118317154, then silence for 1.5 s, then the "He only moves when nobody is looking" line.
- Balloon Boy leaves his corner: a quiet 9125666044.
