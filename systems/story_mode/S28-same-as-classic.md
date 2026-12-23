# Same mechanics in Story as in Classic (u237, 23 Dec 2026, for Brady)
Brady: "make sure all mechanics like throwing plushy, and whatnot is in story mode same as it is the classic mode ... things shared between modes like that should work the same in every mode". Saved in Story v266, **not published**. Backup: `ServerStorage.Backup_u237_SharedMechanics`.

| Thing | Before | Now |
|---|---|---|
| Fredbear Plush | squeak only | click = squeak, hold and let go = throw (further the longer you hold), anyone can pick it up, back with its owner after 15 s, squashes in the hand |
| Squeaks | nobody heard them | roaming animatronics walk over and look, as in Classic |
| Whistle (H) | played and filled the noise meter, no animatronic heard it | they hear it as in Classic |

- `ServerScriptService.StoryPlush` (new) is the server side: the throw, landing and return are copied from the Nights' `N4Items`. Change both together. It also makes `ReplicatedStorage.Whistle`.
- `LURES = false` at the top of `StoryPlush` makes the plush a toy nobody hears. S27 had it that way ("no pay to win"); Brady's newer words above win.
- Hearing: `StoryServer.Ears` (`whistle`, `spike`, `emit`, `noises`), read by `FreddyBrain.hear`, Balloon Boy and Foxy (whistle only).
- Client: `InventoryUI` (press and release), `HeldItems` (squash, wind-up, flick), `N4ItemsClient` (flight and landing, unchanged).

Tested in Play, one player, Chapter 2 map: squeak, throw (27 studs), E to pick up, back after 15 s, Toy Bonnie goes to a squeak, a whistle from behind a wall brings him.
Not tested: two players passing the plush, phone and gamepad buttons.

**Left different on purpose:** Classic's own supplies (shovel, stun grenade, glow stick, adrenaline) and the guitar from the code; Story sells its own (noise maker, flare, medkit, battery).
