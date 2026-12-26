# Golden Freddy revive (u90)

> **Permanent pass (u259, 26 Dec 2026):** `PERMANENT_PASS.md`.

Requested by reesesbowls (Stark), built 9 to 10 Dec 2026. Installed in Night 1, Night 2 and Night 3. The Lobby is untouched.
Saved in Team Create, not published.

> **Update 23 Dec 2026 (u239):** he is in Nights 1 to 4, Story and ENDLESS, tested with two players in each. What to test in a new night or chapter, and the five bugs fixed that day: `systems/story_mode/APPLY-TO-EVERY-CHAPTER.md`. The scripts in this folder are older than the ones in the places.

## What it is

- A 149 R$ developer product, **REVIVE AS GOLDEN FREDDY** (product 3742256451, universe 10775635031).
  - The offer card shows on the death screen, under the existing Second Shift card. The existing revive is unchanged.
- The buyer comes back into the current night as Golden Freddy, a slow, quiet animatronic played in first person.
- He grabs a survivor and carries them in his right hand.
  - The victim has no escape input.
  - Only he can press [F] FINISH. That plays a jumpscare, and the victim dies at 0.62 s.
- The crew can rescue the victim. A taser, stun grenade or shovel works on him through CombatService. A stun makes him drop the victim.

## u92 (10 Dec 2026): card on every death + "Become animatronic"

- **Death card:** shows on every death in a live night (not NIGHTMARE).
  - Before u92 it stayed hidden unless another player was alive, so solo players never saw it.
  - With nobody left to hunt, its button is greyed out ("NOBODY LEFT TO HUNT") and does not prompt.
  - The mouse is freed while it is up (render step `GFOfferCursor`).
- **"Become animatronic" button** (label named by reesesbowls):
  - Right edge, 54 px above the fake-jumpscare button, while alive in a playing night. Hold ALT to click in first person.
  - It sells the same product 3742256451. The server turns the buyer into Golden Freddy where they stand and destroys the old survivor body, so there is no ragdoll, no body and no Spectating.
  - It is greyed out when no other survivor is alive, or while hiding or knocked down.
- **Survivor count:** the server publishes it as workspace attribute `GF_Survivors`. The client reads it rather than counting streamed characters.
- **Purchase rule now:** dead or alive, a purchase starts him at once if someone else is alive to hunt. Otherwise it banks a token (unchanged).
- **Backups:** `ServerStorage.Backup_u92_GFButton` in each night.

## u100 (10 Dec 2026, quindejason's Claude): revive only, his own camera, clear controls, keeps the body
quindejason asked for these changes. They are in Night 1 and Night 3, saved, not published. **Night 2 is still on u92-u99** (its Studio window could not be reached).
- **Revive only.** The u92 "Become animatronic" button is gone, and `eligible()` refuses living players unless the F2 dev menu asks (`{ dev = true }`). A purchase made while alive is banked as a token (NightProducts, unchanged) and used on death.
- **Camera and mouse** (the old one "didn't lock the mouse, very glitchy, couldn't look around"). After the revive the camera was left in Spectate's Classic / Scriptable state with a free cursor, and the old script fought the default camera every frame: its bob and shake fed back into where you were looking. `GoldenFreddyClient` now owns the camera. It is Scriptable, with yaw and pitch kept in the script from the mouse (locked to the centre every frame, ALT frees it), the right stick or a touch drag on the right side of the screen. Bob and shake go on top and are never read back. Powering on and knockouts still look out of his head. A dim warm `PointLight` that only exists on his own screen lets him see a little in the dark.
- **Nothing in his hands.** Every camera viewmodel is hidden (the torch's is a Folder) and its lights, particles and beams are switched off. `CombatClient` keeps empty hands and refuses clicks and item switches while he is played. `OtherFlashlights` draws no torch in his hand for other players.
- **Controls, FAZ-OS:** GOLDEN.EXE (bottom centre) has a 24-segment stamina bar and its state, plus key chips MOVE / SHIFT SPRINT / E GRAB / F FINISH / G DROP / H HELP. A chip turns amber when it can be used now and grey when not. A hint line says what to do next. A big amber prompt under the crosshair ("E GRAB ALEX", "F FINISH ALEX", "G DROP THE BODY"), a status pill at the top (HOLDING / STUNNED / KNOCKED OUT / POWERING ON), a gold crosshair dot, and the HUNT.EXE how-to card for about 12 s after the revive (H shows or hides it). On phones there are amber SPRINT / GRAB / FINISH / DROP keys.
- **Faster:** walk 11 (was 7), sprint 22 (was 19), about 6.5 s of sprint (drain 15/s, was 36), carrying 10, turning 360/420 deg/s, grab range 7.5 and cone 0.2, grab 0.8 s with a 1 s cooldown (the animator's grab timing is scaled to `GRAB_TIME`).
- **Grab, kill and body:** after FINISH the victim dies and spectates like after any death (`KilledBy` = Golden Freddy, the normal body and the F rank), but he **keeps holding the limp body**. The hold motor stays and CombatService's ragdoll makes it hang. Its parts are set non-colliding and massless, its CarryPrompt is turned off, and the assembly is kept owned by his player (checked every second). **G** (or pad B, or the DROP key on phones) lays it down in front of him: limbs collide again, the server owns it, the CarryPrompt is back, and it is a normal body the crew can carry to the van. While a living victim is held, G sets them down unhurt. A stun, a knockout or the end of his run also drops the body. He can't grab again or sprint while holding one.
- **Jumpscare volume:** the same as the AI Freddy's (`Audio`: 2D, 0.5, cut at 2.55 s). The victim and he himself hear it 2D at 0.5 (the victim's was 0.9 and never cut); everyone else hears it 3D at 0.5 (was 0.6).
- **Death-screen offer:** moved to the new `ReviveWindow` (REVIVE.EXE, see `systems/death_screen/README.md`).
- **Tested (Studio Play, solo, `GF_StudioTest` + `DevInvisible`):** Nights 1 and 3: revive from the death screen, walk speed 11, mouse LockCenter, Scriptable camera, no survivor lights or viewmodel parts showing, survivor HUD hidden, GOLDEN.EXE and HUNT.EXE drawn, no new errors. **Not tested (needs 2 real players):** grab, finish, holding the body, G drop, the victim's view and the volume by ear.
- Backups: `ServerStorage.Backup_u100_GFPrank` in Nights 1 and 3 (every script touched, as it was before u100).
- The repo's `GoldenFreddyService.lua` and `GoldenFreddyAnimator.lua` are older than the live scripts (no u96 / u97 / u99 / u100). The live Night 1 scripts are the source of truth.

## Files (Studio, all three nights)

| Instance | Role |
| --- | --- |
| ServerStorage.GoldenFreddyRig | The R15 Humanoid rig: 20 MeshParts, 20 Motor6D, 8 studs tall, built by `tools/build_rig.lua` from model asset 96355390192466 |
| ReplicatedStorage.GoldenFreddyConfig | Every tunable number: speeds, stamina, grab, finish, sounds |
| ReplicatedStorage.GoldenFreddyAnimator | Procedural animation. Every client writes `Motor6D.Transform` from the server attributes. States: activate, idle (walk/sprint), stun, grab, carry blend, finish |
| ServerScriptService.GoldenFreddyService | Server authority: eligibility, character swap, stamina and speed, grab, carry weld, finish kill, stun, clean-up, purchase tokens |
| StarterPlayerScripts.GoldenFreddyClient | The offer card; first-person camera (head hidden, body and hands visible, bob, FOV); minimal HUD (stamina bar, [E] GRAB / [F] FINISH, touch buttons); hides survivor GUIs and viewmodels; captive camera and jumpscare view; 3D sounds; eye glow; stun sparks |
| ServerStorage.Backup_u90_GoldenFreddy | Copies of every pre-existing script edited (taken before editing) |

The source of all four scripts is in `src_luau/`. The rig builder is in `tools/build_rig.lua`.

## Wiring

- **Purchase:** NightProducts has a u90 block before `local handled`. It invokes `ServerStorage.GoldenFreddyRevive:Invoke(plr)`.
  - If that returns false (for example, the buyer is still alive), it adds a `GoldenFreddyTokens` token.
  - The token is used the next time the buyer goes down. Tokens reset each night.
- **Character swap:** `plr.Character` is set to a clone of the rig. The Player object is never replaced, so proximity voice and chat keep working.
- **Player attributes:**
  - `GoldenFreddy` (true while he is played)
  - `GF_Captive` (on the victim, set to the captor's userId)
  - `GoldenFreddyTokens`
- **Character attributes:** `GFCharacter`, `GF_UserId`, `GF_State`, `GF_StateT`, `GF_Sprint`, `GF_Stamina`, `GF_Carrying`, `GF_Look`, `StunnedUntil`, `RootX/RootY/RootZ`.
- **Tag:** `GoldenFreddyChar`.
- **Remote:** `ReplicatedStorage.GoldenFreddyRemote`. The client sends "sprint", "look", "grab" and "finish"; the server validates each one.
- **Stun:** `ServerStorage.GFControl_<userId>` is a BindableEvent that takes `("stun", seconds)`. It is the same contract as the AI animatronics' Control events.
- **Studio test bypass:** the workspace attribute `GF_StudioTest` skips the "a survivor must be alive" check, in Studio only. Set `DevInvisible` on the solo tester so GameLoop does not end the night.

### Hooks in existing scripts (each line is marked `-- u90`)

- **CombatService:**
  - `allAnimatronics()` adds the tagged Golden Freddy characters, so the shovel, taser and grenade hit him.
  - `GF_NoTools(plr)` blocks survivor items for him and for his captive. It covers the swing, medkit, taser and throw. A carried body is dropped.
  - `onCharacter` skips his rig, so there is no ragdoll and no body.
  - The taser speaker falls back to his HumanoidRootPart.
- **AI never targets him or his captive:**
  - Night 1: FreddyBrain and BonnieBrain `shielded()`, and HuntPlanner.
  - Night 2: Foxy, Mangle and BB target checks, and BonnieBrain `shielded()`.
  - Night 3: Freddy, Bonnie and Springtrap `shielded()`, and HuntPlanner.
- **GameLoop:**
  - He counts as down for the all-dead check, so a night where only Golden Freddy is "alive" still ends.
  - `boardCount` ignores him.
- **VanSpawnGuard and AvatarRules:** skip his character.
- **Client:**
  - Movement returns early for him and for the captive.
  - Flashlight ignores F while he is played.
  - CrouchPose skips him.
  - NightShop keeps ProximityPrompts off for him and the captive.
  - ObjectiveTracker and Minimap (Night 3) are hidden while he is played.

### Clean-up

- **Round end:** any RoundState other than "playing" ends every Golden Freddy. The rig is destroyed, the player goes back to Spectating, and captives are freed.
- **Golden Freddy leaves the game:** the victim is freed and placed back on the floor.
- **The victim leaves:** the carry is cleared.
- **Safety limit:** after 90 s of carrying, the victim is dropped unhurt.

## Tuning (GoldenFreddyConfig)

- **Speeds:** walk 7, sprint 19, carrying 6 (no sprint while carrying). Survivors walk at 11.
- **Stamina:** 100. It drains at 36/s, so a full bar gives about 2.8 s of sprint. A sprint needs 25 to start. It refills 1.6 s after a sprint ends, at 14/s while walking or 30/s standing still.
- **Grab:** range 6.5 studs, cone dot 0.35, line of sight required, 1.5 s cooldown, 1.3 s to lift the victim.
- **Finish:** lasts 1.25 s; the victim dies at 0.62 s.
- **Turning:** 200 deg/s, 300 deg/s while sprinting. The head leads the torso.

## DevEx (U.S. 18+ rate) audit

Source: <https://create.roblox.com/docs/production/monetization/18-plus-devex-rate>

To qualify, player characters must spend 100% of active playtime as one of these:

- platform R15 avatars,
- custom human-form characters,
- custom non-human-form characters.

R6 must never be possible.

Golden Freddy is a **custom human-form character**:

| Rule | Golden Freddy |
| --- | --- |
| About 1 head, 2 arms and 2 legs | Yes |
| 12+ limb parts, spread evenly between the limbs | Yes. Each arm has UpperArm, LowerArm, Hand, Thumb and Fingers. Each leg has UpperLeg, LowerLeg and Foot. |
| Torso of 2+ parts | Yes: UpperTorso and LowerTorso |
| 15+ joints | Yes: 20 Motor6D |
| Every joint articulates on its own | Yes, in the procedural animator (hips, knees, ankles, shoulders, elbows, wrists, fingers, waist, neck, jaw) |
| Humanoid rig type | R15 |
| R6 at any point | Never |

Nothing in this feature should make the game ineligible.

- The product is a developer product, which is an eligible purchase type.
- Roblox's own background compliance check is the final word on eligibility. Check the Creator Dashboard after the place is published.
- One thing for the place owner to check: the Avatar Settings across the universe must stay **R15 Only**.

## Content-rating note

- The feature adds a player-triggered jumpscare and a "kill" on another player.
- There is no blood and no gore. The victim is held, then the screen cuts to static.
- This matches the AI animatronic jumpscares the game already has, so it adds no new content category.
- The universe's maturity questionnaire showed ageRating AGE_RATING_UNSPECIFIED when checked. The owner should fill in or confirm the questionnaire in the Creator Dashboard. Claude did not change it.

## Testing done (Studio, solo; GF_StudioTest + DevInvisible)

- **Night 3:**
  - Revive returns true.
  - He spawns where the survivor fell, standing on the floor (root Y 3.03), and goes from activate to idle after 2.8 s.
  - First-person camera at the eyes, with his belly and hands visible.
  - Survivor HUD and viewmodels hidden.
  - Walk speed 7. Sprint speed 19, with stamina going from 85 to 0 in about 2.6 s, then back to walk speed.
  - A stun through GFControl goes to stun and back to idle, with walk speed 0 during the stun.
  - The carry pose with a test dummy shows "HOLDING ..." and [F] FINISH.
  - Round end shows the results screen.
- **Night 2:** revive, spawn height, walk, stun and the first-person camera all work. The Arrival or Tape cutscenes hold the camera for a few seconds, then hand it back.
- **Night 1:** revive, spawn, walk, stun and the camera after the tutorial tape all work. The static texture was fixed (the old id was not an image).

### Not yet tested (needs 2 real players)

- A full grab, carry and finish on a real survivor, including the victim's captive camera and jumpscare view.
- A taser or stun grenade thrown by a real survivor at him.
- Voice chat while captive.
- A real purchase. It costs Robux, which needs quindejason's OK.

## Known small things

- Telemetry logs "Left the van" and "Watched the tutorial tape" for him. This is analytics noise only.
- The offer portrait (`C.PORTRAIT`) is empty: the card shows text only.
