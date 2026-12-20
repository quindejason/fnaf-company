local SS = game.ServerStorage
local f = SS:FindFirstChild("Backup_u135_Shop") or Instance.new("Folder")
f.Name = "Backup_u135_Shop"; f.Parent = SS
local names = { "Monetization", "N4Shop", "GlamrockCatalog", "MonetizationService", "CupcakeService", "FriendlyFigureStore",
	"FriendlyFreddyService", "ShopService", "LobbyComputer", "CupcakeShopClient", "DevPanel", "N4LaunchPopup", "SupplyTerminal", "CodeList", "FlashlightService" }
local done = {}
for _, n in ipairs(names) do
	if not f:FindFirstChild(n) then
		for _, root in ipairs({ game.ReplicatedStorage, game.ServerScriptService, game.StarterPlayer.StarterPlayerScripts, SS }) do
			local x = root:FindFirstChild(n)
			if x and x ~= f and x:IsA("LuaSourceContainer") then
				local c = x:Clone(); if c:IsA("Script") or c:IsA("LocalScript") then c.Disabled = true end
				c.Parent = f; table.insert(done, n); break
			end
		end
	end
end
return "backed up: " .. table.concat(done, ",")
