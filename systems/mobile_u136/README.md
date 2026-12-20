# u136-mobile: Freddle Buddy phone button, phone layout pass, flashlight skins in the Lobby (20 Dec 2026, Hannah's Claude)

Hannah (20 Dec 2026 03:35 ET): "Fix the pick up of freddle on mobile rn it gets in the middle of ur screen and even after
clicking it the fucking button stays in the middle of ur screen its mad annoying, honestly do a full check of mobile UI menus
and the layout and look of things to touch it up. Additionally make sure that flashlight skins show in the lobby."

Same day as, but separate from, the u136 skin-glow change (`systems/skin_glow_u136/`). Code comments say `u136`.

Saved in Team Create, NOT published: **Lobby v532, Night 1 v412, Night 2 v349, Night 3 v229, Night 4 v216.**
Backups: `ServerStorage.Backup_u136_Mobile` in Lobby, N1, N2, N4 (originals of every script changed there). Night 3 has no
backup folder (edited before the backup was made): its originals are in place history at v228.

## 1. Freddle Buddy pickup on phones (all five places)
**Cause.** `N4ItemsClient` gave your own Buddy a `ProximityPrompt` ("Pick up", key B). On a phone a prompt is a tap
target drawn on top of the Buddy. While you held the Buddy the code deliberately kept the prompt ON as "Put down"
(`b.prompt.Enabled = not on or UIS.TouchEnabled`), and the held Buddy sits right in front of the first-person camera,
so the button sat in the middle of the screen until you put it down. Also its reach (8 studs) was inside the Buddy's
own 8-24 stud "donut" (u126), so it usually trotted away before you could reach it.

**Fix (`StarterPlayer.StarterPlayerScripts.N4ItemsClient`, search `u136`).**
- `buddyTouch` = `ReplicatedStorage.TouchLayout.touch` (touch-only device, or workspace attribute `DevTouchUI = true` in
  Studio); in the Lobby (no TouchLayout) the same test inline.
- Touch-only: the prompt is created disabled and stays disabled. A new `ScreenGui BuddyTouch` (IgnoreGuiInset, DisplayOrder 4)
  holds a round `BuddyButton` in the night buttons' style (dark 0.25 glass, round, cream text + stroke 255,232,190, GothamBold 10):
  "PICK UP / BUDDY" or "PUT / DOWN". Tap = `setHeld(not held)` (same path as the prompt).
- Shown only when your Buddy exists, you are alive, not spectating, and either it is in your arm or (not hiding and) it is
  within `BUDDY_REACH = 26` studs (the whole donut; picking up scoops it into your arm with the normal 0.38 s lift).
- **Where:** nights: new TouchLayout slot `buddy = { x = -4.3, y = -3.3, d = 1.4 }` (jump-button radii: above SWITCH,
  up-left of USE; 49 px on a 667x375 phone, 84 px on a big screen). Lobby: re-placed every frame level with, and 48 px to
  the left of, LobbyHUD's round flashlight button (above it is the PRANK.EXE tile).
- Keyboard / gamepad: prompt unchanged except reach 12 (was 8) and it hides while held (left click / R2 sets it down).

## 2. Phone layout pass
Method (no device emulator from the MCP; computer use would need an approval card): in a Studio playtest with
`workspace.DevTouchUI = true`, move every ScreenGui's children into a 667x375 `PhoneBox` frame (top-left of the viewport,
red outline), set each UIScale to what its script computes for 667x375 (formulas in each script, e.g. HUD
`clamp(min(x/1440, y/810), 0.7, 1.2)`, max 0.8 on touch), place the TouchLayout buttons with the 70 px small-screen jump
maths, then screenshot. Checked: night HUD (quota, vitals, inventory, carry slots, minimap, TASK.EXE, all touch buttons),
the Lobby HUD and FAZ-OS SHOP.EXE window. Also computed every Lobby window's scale at 667x375 and 844x390.

Found and fixed:
- **Night HUD carry slots under CROUCH and WHISTLE** (667x375: slots 192-477 px, CROUCH 434-479, WHISTLE 365-407;
  844x390 also hit WHISTLE). `HUD` (N1-N4): on touch `fitCarry()` puts the slot row's right edge 10 px left of WHISTLE
  (`TouchLayout.rect("whistle")`), scale `clamp((right - 0.27*width)/352, 0.55, S)`. 667x375: 0.55 (slots 162-355);
  844x390: 0.8 (251-532). Re-runs on resize and in `relayout()`. Checked live at 1433x643 (slots end at 898, WHISTLE starts 909).
- **Lobby FAZ-OS windows tiny on phones.** `LobbyComputer.fitWindows` sized every window by the room under Roblox's top
  bar: 667x375 gave SHOP 0.58, REWARDS 0.50, SCAREDEX 0.54 (7-8 px text). On touch with a viewport under 600 px tall a
  window may now use the full height (8 px margins) while staying 70 px from each side (the top-bar buttons only sit in the
  corners): `k = min(1, (x-140)/w, (y-16)/h)`, used when bigger; window attribute `PhoneFull` makes `winCentre(f)` centre it
  on the whole screen. 667x375: SHOP 0.69, NIGHTS 0.82, CODES 0.98, STYLE 0.66, LOCKER 0.66, SCAREDEX 0.65, REWARDS 0.59.
  Screenshots before/after compared (SHOP: text clearly bigger, nothing cut, clear of the corners).
- **Outfitters, Staffing (RoleShop), GLAMROCK shop, Donate:** same rule added after their own `rescale()` line
  (`StoreClient`, `RoleShopClient`, `CupcakeShopClient`, `DonateClient`). 667x375: RoleShop 0.40 -> 0.59, Glamrock 0.49 -> 0.56,
  Donate 0.48 -> 0.69, Outfitters 0.42 -> 0.45 (width-bound; it is 1180 wide).
- Already fine from earlier mobile passes (u48, u61, u86, u101), not changed: Lobby dock (top-right row, hides while a
  window is open, tap outside closes), elevator/shift window (two-column on short screens), night touch-button arc,
  REVIVE.EXE, SPECTATE, results screen scale floor 0.5.
- Left as is (judgement): tiny title-bar labels on TASK.EXE / MAP.EXE (6 px at 0.62) are decoration; the content text is
  larger. Night results screen at 0.586 on 667x375 is small but fits.

## 3. Flashlight skins in the Lobby
**Cause.** The Lobby torch is a server Tool (`ServerStorage.FlashlightTool`, given by `ServerScriptService.FlashlightService`)
and never looked at the player's `FlashSkin` attribute; skins only existed in the nights' client scripts.

**Fix (`ServerScriptService.FlashlightService`, mirror `Lobby_FlashlightService.lua` here).** On give and whenever
`FlashSkin` or `Beam` changes, the server clones `ReplicatedStorage[M.FlashSkins[key].template]` into the tool as `Skin`,
grip = the template's `Handle` part if any (lantern hangs from its ring) else its `Body`, same orientation as the basic
torch, every part welded to the tool Handle (unanchored, massless, no collide/touch/query). The basic Handle/Lens/Led go
transparent (their lights stay, so the beam still comes out of the hand). Because it is on the server, everyone sees it.
Skin glow follows the beam like the nights (u136 skin glow): Lobby templates now carry the same `BeamGlow`, `OffColor`,
`OffMaterial`, `OffT`, `OnT` attributes (Lantern Glass/Glow/Runes, Xmas Star/StarCore): Neon in the beam colour when on,
off look when off. The ViewportFrame previews (STYLE.EXE, N4 popup, SCAREDEX) are unchanged.

Tested (Studio Lobby, solo): Xmas tree (green star with beam #22ff66) and Haunted Lantern (red glass with #ff2a2a) in
hand, close-up screenshots; skin applied on spawn from saved data; swaps live when FlashSkin changes.

## Not tested
- A real phone (only the Studio DevTouchUI + PhoneBox simulation). Please try: Buddy button in Night 4 and the Lobby,
  carry slots vs CROUCH/WHISTLE, FAZ-OS windows.
- Two players (another player's skin in the Lobby; Buddy button is per-player and local).
- Night 1 and Night 2 in play (patch applied by the same find/replace as N3/N4, all anchors found).
- Temu skin in the Lobby (should work the same way; not screenshotted).

## Files
- `nights_patch.lua`: the exact find/replace for TouchLayout, N4ItemsClient, HUD (run in Edit; idempotent).
- `Lobby_FlashlightService.lua`: mirror of the Lobby server script.
