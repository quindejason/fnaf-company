# Punch Box, Shutdown Remote and Friendly Freddy's stand (u250, Blender)
`build.py` builds everything in `knockout_items.blend`: the jack-in-the-box with lid, spring and glove, the remote, and the stand in the van. Previews: `preview_*.png`.

**In the game now:** stand-ins built from the same shapes (`ServerStorage.u250_kit.KnockoutModels`), because the meshes can't be uploaded yet: Studio's Assistant needs this repo's `art` folder under Assistant Settings > MCP Permissions > Local file access.

**To swap in the Blender meshes:** `systems/monetization/u250_kit/pack.sh`, upload the file as a Model to the group, load it in a FNAF place, `BuildModels.run(meshes, groupId)`, put the result in the kit as `KnockoutModels`, run `Install` again in every place. Not tried yet: whether the vertex colours survive the upload.
