# Temu Flashlight (u95, Stark's Claude, 10 Dec 2026)
89 R$ game pass, id **2118421132** (universe 10775635031), created through Open Cloud (`POST /game-passes/v1/universes/{u}/game-passes`, multipart: name, description, price, isForSale, isRegionalPricingEnabled, file = icon). Icon replaced with `PATCH .../game-passes/{id}` multipart `file` (204). Icon source: `make_temu_icon.py` -> `out/temu_flashlight.png` (64x64 pixel art x8, the lantern torch with beam).
Ownership: `ReplicatedStorage.Monetization.Passes.temu_flashlight`. Always check it with `Monetization.owns(plr, "temu_flashlight")` (attribute `Pass_temu_flashlight`), never `UserOwnsGamePassAsync` directly, so devs given every pass get it.

## Files here
- `build_temu_flashlight.lua`: builds `ReplicatedStorage.FlashlightTemplateTemu` (46 anchored Parts, Body = PrimaryPart at the origin, front = -Z; `Lens`/`Led` have a `Z` attribute like the default torch; `Cell1..5` are battery bars; model attribute `Muzzle` = Z of the light source). Run once per place (Edit mode, Studio MCP execute_luau).
- `patch_flashlight_scripts.lua`: patches `StarterPlayerScripts.Flashlight` + `OtherFlashlights` and adds the key to `Monetization`; plain-text anchors that must match once (fails loudly, changes nothing in that script if not). Re-running is a no-op (checks for "TEMU (u95").
- `make_temu_icon.py`, `out/temu_flashlight.png`.

## Behaviour (Temu owners; non-owners are unchanged)
- First person: the big torch (scaled 0.5, `TEMU_VM`) replaces the default model; swaps live if the pass attribute arrives or changes. Teammates see it at scale 1.1 in the hand with a longer dust cone.
- Spot light: brightness x1.5, range x1.5 (cap 120; Roblox allows >60 now), angle x1.3 (cap 120), fill light x1.6 with range 34. Colour beams (Red/Green/...) still apply. Default torch for comparison: 15 brightness, range 80 cap, angle 72.
- Battery: capacity x2.5 (180 s -> 450 s), recharge unchanged. Five battery bars on the torch show the charge (green; red under 25%). The four small gold lights go out when the torch is off.
- Screenshots (Night 3 lot, 10 Dec): Temu lights the car, forest and ground in a wide warm pool, not washed out; the default torch lights a narrow pool.
