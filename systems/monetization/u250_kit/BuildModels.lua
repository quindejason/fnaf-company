-- BuildModels (run once in a scratch place, Edit): turns art/knockout_items/out/*.lua into uploaded meshes and three Models.
-- require(this).run(folderOfMeshData, groupId) -> Folder of Models. Vertex colours carry the paint; the materials are set here.
local AS = game:GetService("AssetService")
local LOOK = {   -- part -> material, reflectance
	Metal = { Enum.Material.Metal, 0.05 }, Spring = { Enum.Material.Metal, 0.1 }, Glove = { Enum.Material.SmoothPlastic, 0.04 }, Button = { Enum.Material.SmoothPlastic, 0.05 },
	Screen = { Enum.Material.Neon, 0 }, Bulbs = { Enum.Material.Neon, 0 }, Box = { Enum.Material.SmoothPlastic, 0 }, Lid = { Enum.Material.SmoothPlastic, 0 }, Body = { Enum.Material.SmoothPlastic, 0 },
}
local B = {}
function B.mesh(d)
	local em = AS:CreateEditableMesh()
	local lo, hi = Vector3.one * 1e5, Vector3.one * -1e5
	for i = 1, #d.v, 3 do local p = Vector3.new(d.v[i], d.v[i + 1], d.v[i + 2]); lo, hi = lo:Min(p), hi:Max(p) end
	local mid = (lo + hi) / 2
	local V, N, C = {}, {}, {}
	for i = 1, #d.v, 3 do V[#V + 1] = em:AddVertex(Vector3.new(d.v[i], d.v[i + 1], d.v[i + 2]) - mid) end
	for i = 1, #d.n, 3 do N[#N + 1] = em:AddNormal(Vector3.new(d.n[i], d.n[i + 1], d.n[i + 2]).Unit) end
	for i = 1, #d.c, 3 do C[#C + 1] = em:AddColor(Color3.fromRGB(d.c[i], d.c[i + 1], d.c[i + 2]), 1) end
	for i = 1, #d.t, 9 do
		local t = d.t
		local f = em:AddTriangle(V[t[i]], V[t[i + 3]], V[t[i + 6]])
		if f then em:SetFaceNormals(f, { N[t[i + 1]], N[t[i + 4]], N[t[i + 7]] }); em:SetFaceColors(f, { C[t[i + 2]], C[t[i + 5]], C[t[i + 8]] }) end
	end
	return em, mid, hi - lo
end
function B.run(src, group)
	local out = Instance.new("Folder"); out.Name = "KnockoutModels"
	local log = {}
	for _, ms in ipairs(src:GetChildren()) do
		local d = require(ms)
		local em, mid, size = B.mesh(d)
		local ok, res, id = pcall(function()
			return AS:CreateAssetAsync(em, Enum.AssetType.Mesh, { Name = d.model .. " " .. d.part, Description = "FNAF Company u250", CreatorId = group, CreatorType = Enum.AssetCreatorType.Group })
		end)
		table.insert(log, ms.Name .. " " .. tostring(ok) .. " " .. tostring(res) .. " " .. tostring(id))
		local content = if ok and res == Enum.CreateAssetResult.Success then Content.fromUri("rbxassetid://" .. id) else nil
		if content then
			local mp
			for _ = 1, 8 do local k, r = pcall(function() return AS:CreateMeshPartAsync(content, { CollisionFidelity = Enum.CollisionFidelity.Box }) end); if k then mp = r break end task.wait(3) end
			if mp then
				local m = out:FindFirstChild(d.model)
				if not m then m = Instance.new("Model"); m.Name = d.model; m.Parent = out end
				mp.Name = d.part; mp.Size = size; mp.Material = LOOK[d.part][1]; mp.Reflectance = LOOK[d.part][2]
				mp.Color = Color3.new(1, 1, 1); mp.Anchored = true; mp.CanCollide = false; mp.CanTouch = false; mp.CanQuery = false
				local piv = Vector3.new(d.pivot[1], d.pivot[2], d.pivot[3])
				mp.CFrame = CFrame.new(piv + mid)
				mp.PivotOffset = CFrame.new(-mid)      -- the hinge / wrist / model origin
				mp.Parent = m
				m.WorldPivot = CFrame.new()
			else table.insert(log, "NO MESHPART " .. ms.Name) end
		end
	end
	return out, table.concat(log, "\n")
end
return B
