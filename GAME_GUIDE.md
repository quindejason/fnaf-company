# FNAF Company: full game guide

Started 3 Dec 2026 by quindejason's Claude. **Mostly empty so far.** The owner (quindejason) fills in the pitch and design; any Claude updates this file as the game takes shape.

## 1. Pitch
_To be written by quindejason: what the game is, who it's for, what makes it fun._

## 2. Core loop
**New direction (quindejason, 3 Dec 2026 23:03 ET), replacing the portal with its cooldown:**
- **Story:** your crew rides a van to the pizzeria. The van is parked in the parking lot outside the restaurant.
- **Getting out:** a door in the restaurant opens onto the parking lot. The portal and its cooldown are removed.
- **Depositing:** players carry scrap out to the van and deposit it there. The van is where deposits and van-related actions happen.
- **Not safe outside:** animatronics can follow players out of the restaurant into the parking lot, so trips to the van are a risk.

**Answers (quindejason, 4 Dec 2026 11:00 ET):**
- **Scrap machine:** scrap is deposited in a scrap machine inside the van.
- **Leaving:** after a couple of rounds, the crew gets into the van and actually drives it away. Driving the van is how the run ends.
- **Chasing:** animatronics can chase players all the way to the van.
- **Must not happen:** animatronics staying stuck outside the whole time. They need a way back into the restaurant.

**Fix for animatronics stuck outside (approved by quindejason, 4 Dec 2026 11:10 ET; numbers adjustable):**
- **Give up:** an animatronic outside stops chasing when it loses sight of every player for about 8 seconds, or when its target gets into the van.
- **Time limit:** each animatronic may stay outside for at most about 40 seconds per trip. After that it heads back whatever it is doing.
- **Going back:** it walks back through the restaurant door to a spot just inside, then returns to its normal patrol or route.
- **Stuck check:** if it hasn't moved for about 5 seconds while heading back, it is teleported to the spot just inside the door, out of every player's view.
- **Limit:** at most 1 or 2 animatronics outside at the same time, so the restaurant never empties.

**More answers (quindejason, 4 Dec 2026 11:03 ET):**
- **Rounds:** Nights 1 and 2 have 1 quota, Night 3 has 2, Night 4 has 3 (Brady, 24 Dec 2026; saved in Studio, live once Night 1 v491, Night 2 v395 and Night 3 v265 or later are published; before: 2, 3, 3, 3). The crew deposits scrap to meet each quota in turn; after the second, they can leave in the van.
- **Van not safe:** animatronics can reach and attack players inside the van.
- **Leaving:** the whole crew must be in the van before it can leave.
- **Drive-off cutscene:** when the van leaves, a cutscene shows it driving off into the distance, then the results screen appears.

**Final answers (quindejason, 4 Dec 2026 11:10 ET):**
- **Return rule:** approved as written above.
- **Dead players:** the living crew can drive off without them. "Whole crew in the van" means every player still alive.
- **Quotas per night:** Night 1 has 3, Night 2 has 4, Night 3 is still being worked out.

**As built in Night 1 (quindejason's Claude, 4 Dec 2026 11:50 ET; choices Claude made are marked "Claude's choice", easy to change):**
- **Door and lot:** the back door is at the north wall of the restaurant (x 5.4 to 13.4). It leads to a fenced parking lot with the van; a road runs north from the lot's gate into the fog.
- **Van:** the scrap intake, supply terminal and quota board sit inside the van's cargo bay. Players spawn in the van. Being in the van is the "base" (Zone "Hub") for shop and upgrade purchases and body recovery.
- **Quotas:** quotas are met in turn (`QUOTAS_BY_NIGHT` in GameLoop: 1, 1, 2, 3). Base for a 2-player crew: 160, 340, 220, 200; x0.65 solo, +20% per extra player; each later quota +25% in Night 3, +20% in Night 4 (Brady, 24 Dec 2026; was x0.8 solo and +30%). On NORMAL the animatronics get a little faster and sharper each Night (`Difficulty`). Each new quota brings fresh scrap, a timer reset and a credit bonus, as Endless shifts did. The Endless keep-going/clock-out vote no longer runs.
- **After the last quota:** "GET TO THE VAN". Once every living player is in the cargo bay for 4 seconds, the van leaves (Claude's choice). There is a 120-second dawn timer (Claude's choice): at 0 the van leaves with whoever is aboard, and if nobody is aboard the night is lost. This stops one idle player from holding everyone hostage.
- **Van not safe:** (changed by quindejason, 5 Dec 2026) animatronics follow their target into the van and can attack inside. The counter is the van's rear ramp: anyone inside can fold it up from the panel on the left wall. While it is up, an animatronic outside gives up on a target in the van; one already inside stays. It holds for 20 s, then drops and needs 15 s to cool, and it won't lift onto someone standing on it. Closing it can shut crewmates out, which is the intended risk. Built: `ServerScriptService.VanRamp`, `VanRampFx`, `OutsideRule.sealedOut`.
- **Freddy is blind** (quindejason, 5 Dec 2026): he finds players only by sound and catches by touch. Standing still and quiet near him is safe; noise within 16 studs makes him charge.
- **Blink meter** appears only after the first forced blink (door scare). Items: one held from a left-side inventory, T / wheel switches, LMB uses.
- **Outside limit:** with 2 animatronics (Freddy, Bonnie), only 1 may be outside at a time. The formula is the count minus 1, capped at 2.
- **Drive-off:** rear doors slam, then the van drives up the road into the fog with the camera watching from the lot. It fades to black and the results screen follows (about 9 seconds). The results screen shows the whole night's scrap against the sum of all quotas.
- **Night 2 doors (8 Dec 2026):** three ways in and out: the front door in the stage room's west wall (facing the van), the back (deliveries) door on the north side, and the side door in the west wall near the south-west corner (ENTRANCE blade sign), which opens into a short hall that leads into the party room next to it (then the main hall). The outside area is fenced: the lot, the road and the path round the back door.

Still to decide:
- Night 3 quota count.

## 3. Places and server modes
_To be written._

**Lobby layout (quindejason's sketch, 5 Dec 2026):** the restaurant and elevator queues are at the north end of the lot. The middle is open ground for spawning. The west and east strips (`Lobby.ShopSlots`, x about ±66) are reserved for shops that are not built yet. The leaderboards stand along the south end.
- 5 Dec 2026: the east strip now holds FAZBEAR OUTFITTERS (roles, costumes, emotes; see STATE.md). The west strip is still free.

## 4. Systems
_To be written: night/shift structure, enemies, cameras/doors/power, progression, monetization if any._

### Monetization: revives
- Revive as Golden Freddy (149 R$, dev product 3742256451): see `systems/golden_freddy/GOLDEN_FREDDY.md` for the attributes other systems must respect: player GoldenFreddy / GF_Captive, the tag GoldenFreddyChar, and the stun event GFControl_<userId>.

## 5. Roblox details
- Place ID / universe ID: _not recorded yet_
- Team Create: _unknown_

### Avatar rule: R15 only, for the 18+ DevEx rate (quindejason, 9 Dec 2026)
Goal: qualify for Roblox's U.S. 18+ DevEx rate (higher payout on Robux spent by age-verified U.S. adults; Roblox started it 8 Jun 2026). Source: create.roblox.com/docs/production/monetization/18-plus-devex-rate. reesesbowls (10 Dec 2026): "its very important that everything follows the devex 18+rate rules".
- How: Game Settings > Avatar > set the avatar type to **R15 Only**, in Lobby, Night 1, Night 2 and Night 3. If a player can spawn as or switch to R6 at any point during active playtime, the game does not qualify. Mixed R15/R6 games do not qualify either.
- Player characters must be one of these 100% of active playtime: a normal R15 avatar, a custom human-form character, or a custom non-human character.
- Animation packs on player characters must be R15, not R6.
- Custom human-form player characters need about 1 head, 2 arms, 2 legs; 12 limb parts or joints split evenly across limbs; a torso of at least 2 parts or joints; full bipedal motion with each joint moving separately (Roblox's FAQ also accepts 15 or more parts or joints). Custom non-human player characters are also allowed.
- NPCs (the AI animatronics, shopkeepers, stand avatars, Emote Lab dummies) are not checked, so they can use any rig.
- Only Robux from developer products, passes, subscriptions and private servers count, and everything must follow Roblox's Terms of Use and Community Standards. Roblox re-checks games in the background and removes eligibility if a game stops qualifying.
- Never add R6 code to this game. `roblox/lessons.md` has R6 lessons from The Awakening (`lesson-r6-combat-u47`, `lesson-r6-motion-u48`): they do not apply here.
- Status: set to R15 Only in Studio (quindejason, 9 Dec 2026 09:57 ET). Any new place must also be set to R15 Only.
- **Audit, 19 Dec 2026 12:55 ET (Hannah's Claude), all five places checked, nothing needed changing:**
  - The avatar type is one setting for the whole universe 10775635031, so it covers the Lobby (105872289367070) and Nights 1-4 (139034145196316, 123299741456715, 133237505331886, 111983232059145). Roblox's public games API (`games.roblox.com/v1/games?universeIds=10775635031`, field `universeAvatarType`) returns `MorphToR15`, which is R15 Only. Open Cloud `GET /cloud/v2/universes/<id>` does not show this field, and Studio's Game Settings dialog can't be opened from the MCP, so use the games API to re-check.
  - No place has a `StarterPlayer.StarterCharacter`. Every place has `ServerScriptService.AvatarRules`, a safety net that rebuilds any R6 body as R15 (`Players:CreateHumanoidModelFromDescription(desc, R15)`) and resets body scales on R15 bodies. The only other character swap is `GoldenFreddyService`, whose `ServerStorage.GoldenFreddyRig` is a custom R15 Humanoid (20 MeshParts, 20 Motor6D), which counts as a custom human-form character.
  - Every script that touches player limbs (HeldItemsWorld, ViewmodelHands, OtherFlashlights, N4ItemsClient, CosmeticFx, CrouchPose, UniformGear, CostumeGear, EmoteLib, GuitarService) looks for the R15 part first (`RightHand`, `LeftLowerArm`, `UpperTorso`, `RightShoulder` joint and so on). The few R6 lines left (`"Left Arm"`, `Torso`/`Left Shoulder`, CrouchPose's R6 table) are only fallbacks that never run on R15, so they were left in place. Don't add new ones. `Torso` hits in CombatClient, FoxyView, PrankJumpscareClient and N4Builder are animatronic (NPC) rigs, which Roblox doesn't check.
  - Playtest (Night 4, solo, Studio): the player spawned R15, 16 body parts, `RightHand` present, `AvatarReady` true.
  - Roblox's 18+ DevEx page, re-read 19 Dec: rate 0.0054 per eligible Robux from age-verified U.S. 18+ players; player characters must be R15 (or a qualifying custom character) 100% of active playtime; project avatar settings must be R15 Only; R15 animation packs only; NPCs not checked; Roblox keeps checking in the background. No new avatar requirement since 9 Dec.


## Glamrock Goods and Chica's Cupcake (u87)
**Lobby shop.** Glamrock Freddy (about 10.17 studs tall, u91) stands on the ground next to Fazbear Outfitters, with no sign and no stage, and has idle and talking animations (u98; see `systems/glamrock_life/README.md` and STATE.md for his exact spot). Press E ("Animatronic Items") to open GLAMROCK.EXE.
- GLAMROCK.EXE is a multi-item catalog (`ReplicatedStorage.GlamrockCatalog`, u97). Items: Chica's Cupcake (1,000 CR one use, or the 50 R$ Cupcake Companion pass), Friendly Animatronic (59 R$ developer product since u135, or the 199 R$ Permanent Glamrock Freddy pass 2130226617: one free set-down every night run), Taser Turret (149 R$, game pass), Infinite Taser (99 R$, game pass), Temu Flashlight (89 R$, game pass). Ids are in STATE.md's store tables and `ReplicatedStorage.Monetization`.
- Server: ServerScriptService.CupcakeShop. RemoteFunction LobbyRemotes.CupcakeShop takes "buy_credit" or "buy_pass".
  - buy_credit debits 1,000 credits with ServerStorage.CreditDebit (receipt "cupcake-<guid>"), then adds a charge to CupcakeCharges_v1. If that save fails, it refunds via CreditGrant ("refund-<receipt>"). In Studio, charges are session-only.
  - buy_pass prompts game pass 2116830417.
- Client: CupcakeShopClient draws the window and animates Freddy's bones every frame. His rest pose is baked in edit (arms down).

**In a night.** The cupcake is an inventory item: Tool_cupcake = 1, CombatClient slot "cupcake".
- You get one at night start if you own the pass (Pass_cupcake), own VIP (u135: mode `vip`, one free use per night run), or have charges (attribute CupcakeCharges). `modeOf` order: pass, then vip, then charge.
- **u135 VIP cupcake:** `vipUsed[UserId]` is set when the cupcake is released and cleared when `RoundState` turns to `playing` from any other state, so each run re-grants exactly one (a boolean, never stacks; re-buying VIP mid-run doesn't refill it). Attribute `CupcakeVipFree` shows whether it is still unused. Like `charge`, the cupcake vanishes after its one trip.
- **Credit cupcake check (u135, code read):** `spend()` takes the charge with UpdateAsync before the trip starts; at trip end mode `charge` vanishes and refreshes, so `Tool_cupcake` drops to 0 when no charges are left (one use per charge).
- Hold it (T cycles) and left-click (pad R2 / USE). CombatClient fires CupcakeRemotes.Release. CupcakeService then:
  1. Picks the target: scrap within flat range of the van→front-door distance (workspace attribute CupcakeRange) and within 14 studs of your height. Sorted by distance, it takes item ceil(n/2). If that one has no path, it tries the next nearest to the middle, closer side first, with at most 5 path checks.
  2. In charge mode it spends one charge (UpdateAsync) before release. No charge, no trip.
  3. Paths there with PathfindingService and sends hop points (6 studs each) to all clients on CupcakeRemotes.Fx.
  4. "Eats" the scrap: it is parked in ServerStorage.CupcakeHeldScrap while carried.
  5. Re-paths to your CURRENT position every 7 hops (6.5 studs each) until within 5 studs, then does the final jump into your hand.
  6. Hands the loot over via ServerStorage.CupcakeTakeScrap (GameLoop), using the normal pick-up rules. With full hands, or while carrying a body, it drops at your feet.
  7. Pass: ready again at once. One-use: it vanishes after delivering. More charges give the next one.
  8. If you die or leave, or the night ends, the loot drops where the cupcake is (or is removed if the night ended).
- The server owns the timing: hopTime in CupcakeService mirrors CupcakeAnimator's hop durations. CupcakeClient only draws, running steps in order and skipping ahead if behind.
- Fx messages: release, hops, collect, final, vanish.
- Hand: others see it at your left hand. In first person it shows low-left while it's your held item (local attribute HeldItem). Hidden during CineCam, HideHeld, Hiding and WatchingTape.
- Studio testing: workspace attribute DevCupcakeCharges = n gives test charges. Admin/owner passes (AdminPasses_v1) give the pass.
- If you change hop timings in CupcakeAnimator, update hopTime in all three nights' CupcakeService.

## Modes, unlocks and first join (Stark, 20 Dec 2026)
- **Modes:** Classic ("Night Shift", Nights 1-4), **Story ("Missing")**, built in its own place 99397693698781 (`systems/story_mode/`), and Harry's **Backstage** (infinite backrooms, not started).
- **First join:** a 10-15 s company intro in the boss's office (Mr. Kessler, Fazbear Asset Recovery) plays once per account, then the Lobby points to Night 1. Plan: `systems/company_intro/README.md`. Not built yet.
- **Unlocks:** Classic nights are all open from the first join (u137). **Story unlocks after completing 1 Classic night.** Backstage will have an unlock too (rule to be decided).
- **Story's own intro** (Sam's walkie scene) plays when a player starts a new Story save, not on first join.
