# Glamrock Freddy revive, his permanent pass and the Freddy Pack (u263)

Live since 30 Dec 2026, 19:25 ET. Asked for by Brady, OK'd by quindejason (told to us by Brady).

| Item | Id | Price | What it gives |
|---|---|---|---|
| Revive as Glamrock Freddy (product) | 3751268976 | 149 | One revive AS him, in first person: wave, punch, 5 s knockout like the Glamrock item |
| Permanent Glamrock Revive (pass) | 2135339653 | 599 | The same revive, free, every time |
| Freddy Pack (pass) | 2135784441 | 1199 | Permanent Golden Freddy + Permanent Glamrock Revive + Permanent Glamrock Freddy (the companion) |

**Not the same as Permanent Glamrock Freddy (349, 2130226617):** that one is the companion who follows you.

## Rules
- A pass owner comes back the moment they die as a normal player. It needs a living teammate. Never on NIGHTMARE.
- The 15 s wait (`FREE_COOLDOWN` in `GoldenFreddyService`) starts only when a run AS the animatronic ends, and only blocks the next FREE revive. Paid revives never wait. Both passes share it.
- The death screen shows both animatronics together. Offers that are off sale are hidden in live games.
- The lobby shop reads price, on-sale state and icon of the two new passes from Roblox. Off sale shows COMING SOON. A new icon needs no publish.

## Scripts
- New in Nights 1 to 4: `ReplicatedStorage.GlamrockReviveConfig`, `ServerScriptService.ReviveBank`, `ServerStorage.KnockoutKit`, `StarterPlayerScripts.GlamrockPlayerClient`.
- Changed: 12 scripts in Nights 1 to 3, 13 in Night 4, 8 in the lobby. The list is what is in the backup folder.
- `src/` here has the new scripts and the exact-text patches for the old ones.

## Undo
- Originals: `ServerStorage.Backup_u263_GlamrockRevive` in each place (attribute `New` lists the scripts to delete).
- Rollback versions: Night 1 v510, Night 2 v413, Night 3 v283, Night 4 v291, Lobby v691. Take the three items off sale first.

## Not tested
Real purchases, saving across a real rejoin, a real crew.
