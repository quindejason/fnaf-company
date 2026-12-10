# Golden Freddy revive (u90)

Requested by reesesbowls (Stark), built 9 to 10 Dec 2026. Installed in Night 1, Night 2 and Night 3. The Lobby is untouched.
Saved in Team Create, not published.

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
