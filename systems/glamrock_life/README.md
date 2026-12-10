# Glamrock Freddy in the lobby: position, idle and talking (u98)

Stark's Claude (Glamrock idle/talk thread), 10 Dec 2026. Lobby only (place 105872289367070). Saved in Team Create (v446 move, v448 animation). Not published.

## What Stark asked (10 Dec 2026)
"shift glamrock freddy in the lobby over so hes next to fazbear outfitters, fully remove the sign over his head, get rid of the mini glamrock fredy next to him on the ground. Also make sure he has idle animations that give him a bit of life when hes in the lobby, and if you talk to him he should have animations of like talking when someone has his shop menu open."

## Where he stands
- `Workspace.Lobby.GlamrockShop` moved as one piece: Freddy's pivot is at **(46, 0.025, 7.5)**, on the ground at the front-south corner of Fazbear Outfitters (`Workspace.Lobby.Outfitters`, storefront facing -X, spans z 11..33), turned to face (0, y, 16) (the lot / spawn side). Size and prompt unchanged (`GlamrockFreddy.Head.GlamrockShopPrompt`).
- Removed: `SignBoard`, `SignTrim`, `SignPostL`, `SignPostR`, `SignLamp`, `SignLampArm`, and the overhead `SpotPole` / `SpotRig` that hung from the sign.
- `Blocker` shrunk to his body (4.5 x 6 x 3, centred 3 studs above his pivot).
- New `KeyLight`: invisible, no-collide part 12 up / 7 in front of him with a warm SpotLight (angle 50, range 18, brightness 1.6, no shadows) so he stays lit without the sign rig.
- The "mini Glamrock on the ground" was not in the saved place: it was a client-side test copy the Friendly Animatronic thread made during a Play session. Nothing to remove; `ReplicatedStorage.FriendlyFreddyFigure` (the GLAMROCK.EXE card preview) stays.
- Backup: `ServerStorage.Backup_u98_GlamrockShop` (model before the move), `ServerStorage.Backup_u98_CupcakeShopClient` (disabled copy).

## How the animation works
No animation assets: `Bone.Transform` offsets on the skinned rig (bones under `GlamrockFreddy.RootPart.C_World_jnt`), every frame, on each client.
- `ReplicatedStorage.GlamrockPoses` (ModuleScript): maps pose numbers (radians) to bones. `P.bones(model)`, `P.apply(B, pivot, params)`, `P.reset(B)`, gesture tables `idleGestures`, `talkGestures`. Rotations are about Freddy's own axes (side = his right, forward, up) converted into each bone's rest frame.
- `StarterPlayerScripts.GlamrockLife` (LocalScript): builds the pose each RenderStepped (skips when the camera is over 150 studs away).
  - Idle: breathing (spine + shoulders, 1.7 rad/s), arm sway, a 9 s weight shift, blinks (~every 3.3 s), ear flicks, head tracks the focus player (yaw +-1.1, pitch -0.5..0.3) or glances around when nobody is near. Every 11 s slot has a 60% chance of a 3.2 s gesture: lookHand (checks his claws), stretch, taDa, lookBack, shrug.
  - Wave: when the server sets `WaveT`, the right arm waves for 2.6 s.
  - Talking (Talkers > 0, eased in/out over ~0.5 s): jaw in phrases (~2 s of syllables, short pause), nods and head tilts, ears perk, and one of six hand gestures every 2.8 s with 0.6 s blends (explain right/left, open arms, point at you, hand on chest, relaxed). He faces the newest customer.
- `ServerScriptService.GlamrockLifeServer` (Script): makes `ReplicatedStorage.LobbyRemotes.GlamrockTalk` (RemoteEvent) and sets attributes on `GlamrockFreddy`: `Talkers`, `TalkTo`, `Focus`, `WaveAt`, `WaveT`. Open is accepted only within 30 studs; an open menu stops counting past 26 studs, on leave, or on close.
- **Same for everyone:** every timed choice uses `workspace:GetServerTimeNow()` with a deterministic hash, and who he looks at / talks to / waves at comes from the server attributes, so all players see the same Freddy.
- `StarterPlayerScripts.CupcakeShopClient`: the old u87 local animation block was removed (it reset the same bones; its jaw and blink signs were reversed so the mouth never visibly opened, and talking stopped after 1.5 s). Now `open()` fires `GlamrockTalk(true)` and `close()` fires `GlamrockTalk(false)` (lines marked u98).

## Bone signs on this rig (measured with screenshots in Studio)
- About his side (right) axis: positive swings an arm or forearm forward-up, tilts the head up, leans the spine back. The **jaw opens with a negative angle** and the **upper eyelids close with a negative angle**.
- About his forward axis: positive raises the left arm out to his left; the right arm goes out with a negative angle.
- About up: positive turns the head to his left.
- Edit mode renders `Bone.Transform`, so poses can be checked with `screen_capture` without Play. Reset them to identity afterwards.

## Tested (Studio Play, solo, 10 Dec)
- Server attributes: Focus picks the player, the wave fires on walking up, Talkers 1 while the menu is open and 0 after close.
- Screenshots: mouth moving and hand gestures while the menu is open; relaxed idle with mouth closed after closing.
- Not tested: two players at once (different menus open/closed), phones.

## Files here
`GlamrockPoses.luau`, `GlamrockLife.client.luau`, `GlamrockLifeServer.server.luau`: exact copies of the Studio scripts.
