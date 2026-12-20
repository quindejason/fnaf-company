# Story place: setup (P0 task 1)

Done 20 Dec 2026 by Stark's Claude, in Roblox Studio on Stark's PC. Nothing was published.

## The place
| | |
|---|---|
| Name | **Story** |
| Place id | **99397693698781** |
| Universe | 10775635031 (FNAF Company, group 965559933) |
| Created | 20 Dec 2026 21:39 UTC, Asset Manager > Places In Experience > Add New Place (Studio, Stark's account, by computer use); renamed to "Story" via Open Cloud `PATCH /cloud/v2/universes/10775635031/places/99397693698781` (displayName only) |
| Root place? | No (the Lobby 105872289367070 stays the start place). Nobody can reach Story unless something teleports there. |
| Saved | Team Create, place version 2. **Not published.** |
| Server size | 50 (default, unchanged) |

Creating it through Open Cloud (`POST /universes/v1/user/universes/{id}/places`) was refused with 403 (the universe is group-owned), so it was made in Studio by hand.

## Settings
- **Avatar type: R15 Only.** This is a universe-wide setting (one value for all places), so the new place inherits it; nothing was changed. The 19 Dec GAME_GUIDE audit shows the universe as MorphToR15. Not yet read from inside Studio; to confirm once: Studio > File > Game Settings > Avatar > Avatar type = R15.
- **Workspace.StreamingEnabled = true** (the new place template already had it on; verified).
- Nothing else changed (lighting, gravity, etc. are template defaults).

## Contents
- `Workspace.Baseplate`: template baseplate, resized 2048 -> **256 x 16 x 256** at (0, -8, 0).
- `Workspace.SpawnLocation`: template spawn at (0, 0.5, 0), anchored.
- `ReplicatedStorage.StoryFlags` (ModuleScript)
- `ServerScriptService.StoryGate` (Script)

## ReplicatedStorage.StoryFlags
```lua
-- StoryFlags: switches for the Story place (place 99397693698781).
-- While STORY_OPEN is false, ServerScriptService.StoryGate kicks anyone who is not a developer.
-- Studio playtests are never kicked.
return {
	STORY_OPEN = false,

	-- Developers = anyone at or above this rank in the owning group
	-- (same 254 threshold the Night places' DevTools uses).
	DEV_RANK = 254,

	-- Extra user ids allowed in while closed (e.g. testers outside the group). Numbers only.
	DEV_USER_IDS = {},
}
```

## ServerScriptService.StoryGate
```lua
-- StoryGate: keeps the Story place closed to the public until StoryFlags.STORY_OPEN = true.
-- Dev check mirrors DevTools in the Night places: group rank >= DEV_RANK in the owning group
-- (or the owner, for a user-owned place), plus the StoryFlags.DEV_USER_IDS allow list.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Flags = require(game:GetService("ReplicatedStorage"):WaitForChild("StoryFlags"))

if RunService:IsStudio() then return end -- never kick in Studio playtests
if Flags.STORY_OPEN then return end

local DEV_RANK = Flags.DEV_RANK or 254
local allow = {}
for _, id in ipairs(Flags.DEV_USER_IDS or {}) do allow[id] = true end

local function isDev(player)
	if allow[player.UserId] then return true end
	if game.CreatorType == Enum.CreatorType.User then
		return player.UserId == game.CreatorId
	end
	local ok, rank = pcall(player.GetRankInGroup, player, game.CreatorId)
	return ok and rank >= DEV_RANK
end

local function check(player)
	if not isDev(player) then
		player:Kick("Story Mode isn't open yet. Check back soon!")
	end
end

Players.PlayerAdded:Connect(check)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(check, p) end
```
Where the rank came from: Night DevTools uses `RunService:IsStudio()` -> allowed; user-owned -> `UserId == CreatorId`; group-owned -> `GetRankInGroup(game.CreatorId) >= 254`. StoryGate uses the same rule.

If `GetRankInGroup` errors (Roblox web outage), the player is treated as not a dev and kicked. That is the safe side while Story is closed.

## Not tested
- StoryGate has not run in a live server (the place is unpublished, and a Studio playtest skips it by design). First real test: after quindejason OKs publishing the Story place, join as a group rank-254+ account (should stay) and as a normal account (should be kicked).
- Avatar type not read in Studio (see above).

## Gotchas for the next Claude
- After `close_place`, the Studio MCP `studio_id` changes; call `list_roblox_studios` again.
- Asset Manager's place list only accepts clicks with full-screen computer-use control (background clicks are refused).
- Open Cloud cannot add places to this group-owned universe (403); add places in Studio.
