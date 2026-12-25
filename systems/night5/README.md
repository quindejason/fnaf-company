# Night 5: Sister Location (25 Dec 2026)

**Status: test build, live as a developers-only place since 30 Dec 2026, played solo in Studio only.** Asked by Brady (25 Dec 2026): Night 5 based off FNAF 5, harder and more fun than the earlier nights. He then ruled: the real FNAF 5 animatronics and map, no animatronic of our own, the same jumpscare scripts as the other nights, and replayable with no plot. Built on the live 22 Dec version (`../revert_dec22/README.md`). Never publish without quindejason.

Open `Night5_greybox.rbxlx` in Studio and press Play. Sources are in `src/`; `pack.py` writes them into the place file (close the place first).
Map, rigs and props are rebuilt in Edit by `ServerStorage.N5Map` (`light`, `kit`, `rigs`, `map`).
Models and textures were uploaded to the group. IDs are in `pack.py`.

## The loop (replayable, no story)
The lift is the van. Ride to any of the 3 floors and load scrap into it to fill the quota. 3 quotas, then GET TO THE LIFT, then wind it up to the top while one of the four comes up the shaft (light holds them, 3 pull-downs or no time left fails). It restarts by itself.
- Cast: Ballora, Funtime Foxy, Circus Baby, Funtime Freddy. All scares use Night 4's `FreddyJumpscare` script with only the lookups changed.
- Funtime Freddy stalks whoever carries the most. A light within 40 studs stops him, 1.5 s of it sends him away.
- Keys: E down / crank / grab / load, Q up, G drop, F light, Z X C on the switchboards.

## Things that bite
- Scrap is never moved, always swapped for a fresh copy that already sits (and is already welded) in its new place: `copy` and `attach` in N5Loop. Moving the same piece sends "new place" and "weld" apart; with 50 ms delay each way and a cold start the lift jumped 50 to 100 studs on the player's screen and dropped them down the shaft (2 of 2 cold starts before, 0 of 3 after).
- The hold is a `Weld` with an explicit C0, never a `WeldConstraint`, and the server keeps ownership of the lift.
- Test with delay before every publish: `settings().Network` Inbound/OutboundNetworkMinDelayMs = 50 and jitter 15, right after opening the place, then set them back to 0 (Studio remembers them).
- On the way out the light counts only through the floor grate, and nobody can crank while lighting. Before that, looking at the crank counted as light and mashing it won.
- Studio only: workspace attributes `TestFrom` (first floor) and `TestGuest` (true = be a normal player). Leave both nil when saving.

## Testing on a live server (developers only)
- `N5Dev` (server) lets in group rank 254+ only and kicks everyone else before they spawn. `OPEN = true` in it opens the night.
- `N5DevMenu`: F2, or the DEV button on phones. Floors, fill quota, way out, restart, time, call Freddy, the four scares, no catch, swap climber, lobby. Every press is checked on the server and goes to `ServerStorage.N5Test`.
- **NIGHT 5 is a live place since 30 Dec 2026, 00:09 ET: id 95821207388768, version 2, 6 players a server, developers only.** Asked by Brady, quindejason's yes passed on by Brady: dev menu access only, not for players.
- The gate lets the two owners in by account id first (like u260), then group rank 254+: a private group role is invisible to the rank check.
- Studio names a new place after the account and the date. The name and the server size were set afterwards with Open Cloud (`displayName`, `serverSize`).
- Lobby dev menu (u261, first made as u258; live since 30 Dec 2026, 00:15 ET, Lobby v691): PLAY NIGHT 5 finds the place by its name, so it must be called NIGHT 5. Devs who press within 45 s of each other share a private server. `PlaceConfig.NIGHT_PLACES[5]` stays empty: filling it opens Night 5 to everyone.

## Not tested yet
More than one player, tapping prompts on a real phone, Baby hunting a player, the teleport from the lobby and back.

## Credits owed
Funtime Freddy V4 by Banty3D, Ballora V.2 by Descrox, Funtime Foxy V2 by katamas, Circus Baby by jonas_rains_models, Scooping Room by spinofan.10, Elevator by superskyphoenix (all CC Attribution). The full map by Arayaentertainment is not used and needs their yes first.

## Numbers
`BASE` 260 (live Night 4: 220), +45% a quota, 3 quotas, clock 7:00 / 6:40 / 6:20, 2:00 to get out, the other nights' crew scaling. One player: 205 + 300 + 395 = 900. Two: 260 + 375 + 490 = 1,125. About 31% over the live Night 4.

## Uploaded to the group and unused
Model 121647598283675 and texture 94948256293569, from a character of our own that Brady ruled out.

## Needs
A Night 5 place in the group, `PlaceConfig.NIGHT_PLACES[5]`, lobby card, badge, passes: all wait for quindejason's OK. Then move this loop onto the real game's systems (death, revives, van results).
