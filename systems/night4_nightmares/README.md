# Night 4 nightmares (place 111983232059145)
Status 17 Dec 2026: playable in Studio (place version 56+), NOT published. Needs quindejason's OK to publish.

## Map
House from the old Night 4 place, shifted (0, +4, +151). Van parked on the street at its Night 3 coordinates, so ArrivalCine, VanRamp and VanZone are unchanged. All house doors removed (only hiding-place doors remain). 37 curated ScrapSpots on furniture. 8 wardrobe HideSpots. ServerStorage.MapReachable regenerated for the house (1.875 grid, 3,346 cells).

## Animatronics (16 rigid MeshParts + Motor6Ds each, built by ServerStorage.N4Builder from ServerStorage.N4_Animatronics)
- Nightmare Fredbear: workspace.Freddy, FreddyBrain with Night 4 route/home. Hears, cannot see. Same AI as Nights 1-2.
- Nightmare Chica: workspace.Springtrap, SpringtrapBrain + ChicaRules. Ignores anyone carrying 0-1 scrap (CarryCount). Players carrying 2+ who see her drop everything (ServerStorage.N4DropScrap).
- Nightmare Foxy: workspace.Foxy, FoxyBrain. Spawns in a dark corner (ServerStorage.N4FoxyCorners) 28-60 studs from a player. 8 s of line of sight -> charge. Flashlight on him 2 s -> he vanishes. 20-35 s cooldown.
- Freddles: client only. FreddleService (server meter, 25 s to fill) + FreddleView (client swarm). The swarm anchor trails the player; flashlight on it ~1 s clears it.

Animation: ReplicatedStorage.N4Gait (symmetric copy of SpringtrapGait) + SpringtrapStyle, run by FreddyView.addN4. Foxy hides while Active=false.
Jumpscares: FreddyJumpscare variants (Freddy = slow loom, Springtrap/Chica = lunge, Foxy = pounce). Freddles = FreddleView.
Models uploaded via Studio import (creator group 965559933), converted from Brady's Sketchfab models.

## Not done yet
Lobby NIGHTS[4] card, PlaceConfig.NIGHT_PLACES[4] in lobby and Nights 1-3, badge, ScaredexModels. Balance pass. Phone layout check. 2-player test.
