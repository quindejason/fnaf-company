# Punch Box, Shutdown Remote and Friendly Freddy's stand (u250, Blender)
`build.py` builds everything in `knockout_items.blend`: the jack-in-the-box with lid, spring and glove, the remote, and the stand in the van. Previews: `preview_*.png`.

**In the game since 24 Dec 2026 (saved, not published):** group model 73422579896303, a folder `KnockoutModels` with the three models. In every place: `ServerStorage.u250_kit.KnockoutModels` and copies in ReplicatedStorage (Lobby and ENDLESS: only the remote). The old stand-ins: `ServerStorage.Backup_u250_Shop.KnockoutModels_StandIn`.

**To upload a changed mesh:** put `out/*.lua` and `BuildModels.lua` in one Model (`upload/knockout_meshes.rbxmx`), upload it with Open Cloud as asset type Model with content type `model/x-rbxm` (`model/x-rbxmx` is refused, the XML file itself is fine), load it in a FNAF place and run `BuildModels.run(meshes, groupId)`. The vertex colours survive.
