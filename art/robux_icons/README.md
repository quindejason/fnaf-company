# Robux item icons (10 Dec 2026, Stark's Claude)
`make_robux_icons.py` (Pillow) paints four 64x64 pixel-art icons scaled x8 to 512x512 into `out/`: cupcake (Cupcake Companion pass 2116830417), golden_freddy (product 3742256451), fake_jumpscare_teammates (3742291707), jumpscare_lobby (3742291736). Cartoon only, nothing graphic.
Applied through Open Cloud (universe 10775635031): game pass = `PATCH /game-passes/v1/universes/{u}/game-passes/{id}` multipart field `file`; developer product = `PATCH /developer-products/v2/universes/{u}/developer-products/{id}` multipart field `imageFile`. (The legacy `.../icons/language-codes/en` POST fails with "source language".) Game pass icons go to PendingReview. Image files must sit in an approved device folder to be uploaded.
In-game buy buttons were not changed (other threads own those scripts).

## u101 (10 Dec 2026, quindejason's Claude)
`make_robux_icons_u101.py` paints the five items that still had no art, in the same style: infinite_taser (pass 2116507116), taser_turret (pass 2117467137), friendly_animatronic (product 3742605118), skip_next_reward (3740945581), skip_all_rewards (3740945674). They were uploaded the same way as above, from a folder on quindejason's PC that he approved in Studio's Assistant Settings -> MCP Permissions.
