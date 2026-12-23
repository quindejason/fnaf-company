# New player path, Story launch switch, lobby dev menu (u227)

22 Dec 2026, Brady's Claude. Lobby **v614**, Story v240, both saved, **NOT published**. A new chat can continue from this file.
Asked by Brady: a new player is only asked to start a Classic run (lightly: with friends) and can only play Night 1; after the first run the other
nights open and Story, the shop and daily rewards are introduced lightly; Story can be published but only played from the dev menu; chapters are released
one at a time; a tidy dev menu with "reset me to a new player".

## The path
1. **First join:** START.EXE says "START YOUR FIRST NIGHT ... more fun with friends". No dock, no shop or reward prompts, no pop-ups. (`LobbyRework.Newcomer`)
2. **PLAY, or walking into an empty elevator:** Night 1, NORMAL, leaves in 10 s, no menu. 25 s if a friend is in the lobby, and the friend is told. A friend's waiting Night 1 crew is joined instead. (`QueueService.firstShift`)
3. **Nights 2+ are locked** until the first run, on the server too (`NightAccess.isNew`, `state` = "locked"). If a crew picks another night, the new player steps out and both sides are told why. Trucks refuse new players too.
4. **First visit after a run, win or lose:** one window, WELCOME_BACK.EXE (`LobbyRework.FirstRunCard`): big button to the next night, then Story (only while Story is open), daily reward, and the costume shop. Closing it puts NEW on those dock tiles. The Robux Story card does not auto-open for these players.

"First run" = `NightProgress_v1` tried or best >= 1, which the night places write when a night starts. So existing players keep everything.

## Pieces
| Where | What |
|---|---|
| `ServerScriptService.NewPlayer` (module) | attributes `NewPlayer`, `FirstRunBack`; DataStore `NewPlayer_v1` (`u<id>`: "new", then "done"); preview, reset, restore. An unreadable save never locks anyone out |
| `ServerScriptService.StoryRelease` (module) | DataStore `StoryRelease_v1` key `live` = `{open, chapters, by, at}`, read every 60 s; attributes `LobbyStoryOpen`, `LobbyChapters`. The Story place reads the same key (`StoryServer.Release`) |
| `ReplicatedStorage.DevUI` | the dev menu window. The same module is in the Story place: change both |
| `DevTools`, `DevPanel` | new commands `story`, `release`, `np`; tabs STORY, NEW PLAYER, NIGHTS, LAUNCH, GIVE, ROBUX, LOOKS, ME |

Backup: Lobby `ServerStorage.Backup_u227_NewPlayer`, Story `ServerStorage.Backup_u228_StoryRelease`.

## Launching (needs Jason's OK)
1. Publish Lobby and Story. Set `ReplicatedStorage.LobbyRework` attribute `Enabled` = true first if the new lobby should go live (trucks and the welcome-back window need it; the Night 1 lock and the dev menu work in the old lobby too).
2. Story stays closed: only developers get in (F2 > STORY; the Story place kicks everyone else). `Config.StoryOpen` stays false.
3. Launch: F2 > LAUNCH > OPEN STORY (press twice). Next chapter: "1 to 3" (press twice). No publish needed, every server follows within a minute. The release card's chapter list (`C.Card.Chapters`) is still text you edit by hand.

## Reset me to a new player
F2 > NEW PLAYER. The real one clears only the keys in `NewPlayer.KEYS` (nights played, tutorial, intro and pop-up flags) for the person who presses, after a backup in `DevResetBackup_v1`, then loads a fresh lobby with free passes off. "Give me my progress back" merges the backup. **Never add anything bought, earned or given to `KEYS`.** "First join" and "After Night 1" only change this visit.
In Studio nothing is saved. Studio start-ups: workspace attribute `DevNewPlayer` = "new" or "back" together with `DevLobby`; clear it after.

## Tested in Studio (one player, PC)
First join; PLAY and walk-in to Night 1; a request for Night 3 on HARD as a new player is refused; truck refused; menu shows only Night 1; welcome-back after a win and after a loss; PLAY NIGHT 2 opens Night 2; shop button; dev menu tabs; launch switch on this session.
**Not tested:** real reset and restore, the teleport into Story from the dev menu and the live switch (Studio can't teleport and never writes saves); two or more players (friend countdown, stepping out of a Night 2 crew); phones.

## Art still needed
Three small pictures for WELCOME_BACK.EXE; it borrows existing dock icons until then. Put the ids in `ART` at the top of `FirstRunCard`. Prompt: `art-welcome-back-prompt.md`.
