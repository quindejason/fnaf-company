--!nocheck
-- MapAudit (FNAF Company, systems/map_qa/MapAudit.luau). Docs: systems/map_qa/README.md in the repo.
-- Install as ServerStorage.MapQA.MapAudit (ModuleScript). Night 4 config: systems/map_qa/Night4Config.luau.
-- local A = require(game.ServerStorage.MapQA.MapAudit); local r = A.run({roots={...}}); print(A.summary(r))
-- A.fix(r, {dup=true, zfight=true, clip=true, float=true, sunk=true}) then run again until clean.
local CollectionService = game:GetService("CollectionService")
local PathfindingService = game:GetService("PathfindingService")
local HttpService = game:GetService("HttpService")
local A = {}
A.DEFAULTS = {
	roots = nil, -- { Instance } required
	structRoots = nil, -- { Instance }: everything under these is structure (walls, floors, colliders)
	unitDepth = nil, -- { [root] = n }: a part's "unit" (one prop) is its ancestor n levels below root; 0 = whole root is one unit
	allowSinkNames = nil, -- name patterns that may be set into what they stand on (bushes, rugs)
	planeTol = 0.02, -- faces closer than this to the same plane z-fight
	minFaceOverlap = 0.04, -- studs^2 of shared face before a coplanar pair counts
	contactTol = 0.12, -- interpenetration below this is resting contact
	meshContactTol = 0.4, -- same when a MeshPart/Union is involved (judged by its bounding box)
	floatTol = 0.25, sinkTol = 0.25,
	propMaxDiag = 34, structMinLen = 9, structMaxThin = 2.5, -- fallback grouping when unitDepth is not given
	agentRadius = 2.25, agentHeight = 8.75, -- Fredbear/Chica; Foxy is 1.75 / 11
	navHub = nil, navPoints = nil, -- nav checks need PathfindingService: run them on the Server in a playtest
	skipNames = { "Zone", "Spot", "Marker", "Trigger", "Hitbox", "Collider", "Region", "Spawn", "Waypoint", "Node", "Light$" },
	yieldEvery = 150,
}
local function cfgWith(cfg) local c = table.clone(A.DEFAULTS) for k, v in pairs(cfg or {}) do c[k] = v end return c end
local function nameSkipped(c, inst) for _, pat in ipairs(c.skipNames) do if string.find(inst.Name, pat) then return true end end return false end
local function tagged(inst, tag) local x = inst while x and x ~= workspace do if CollectionService:HasTag(x, tag) then return true end x = x.Parent end return false end
local function isVisible(p) return p.Transparency < 0.95 and not p:IsA("Terrain") end
local function hasTexture(p)
	if p:IsA("MeshPart") and p.TextureID ~= "" then return true end
	for _, d in ipairs(p:GetChildren()) do if d:IsA("Decal") or d:IsA("Texture") or d:IsA("SurfaceAppearance") then return true end end
	return p.MaterialVariant ~= ""
end
local FLAT = { [Enum.Material.SmoothPlastic] = true, [Enum.Material.Plastic] = true, [Enum.Material.Neon] = true, [Enum.Material.Glass] = true }
local function unitOf(c, part, root)
	local depth = c.unitDepth and c.unitDepth[root]
	if depth == 0 then return root end
	if depth then
		local chain = {} local x = part
		while x and x ~= root do table.insert(chain, 1, x) x = x.Parent end
		return chain[depth] or part
	end
	local best = nil local x = part.Parent
	while x and x ~= root and x ~= workspace do
		if x:IsA("Model") then local _, size = x:GetBoundingBox() if size.Magnitude <= c.propMaxDiag then best = x end end
		x = x.Parent
	end
	return best or part
end
local function isStructurePart(c, p)
	local s = p.Size local mx = math.max(s.X, s.Y, s.Z) local mn = math.min(s.X, s.Y, s.Z)
	return (mx >= c.structMinLen and mn <= c.structMaxThin) or mx >= c.structMinLen * 2.5
end
local function fullName(i) return (i:GetFullName():gsub("^Workspace%.", "")) end
local function v3s(v) return string.format("(%.1f, %.1f, %.1f)", v.X, v.Y, v.Z) end
local function obb(p) local cf = p.CFrame return cf.Position, { cf.RightVector, cf.UpVector, -cf.LookVector }, p.Size / 2 end
-- 15-axis separating-axis test: penetration depth (<= 0 when apart) and the axis pointing from a to b
local function obbPenetration(pa, pb)
	local ca, ax, ha = obb(pa) local cb, bx, hb = obb(pb) local d = cb - ca
	local hA = { ha.X, ha.Y, ha.Z } local hB = { hb.X, hb.Y, hb.Z } local axes = {}
	for i = 1, 3 do table.insert(axes, ax[i]) table.insert(axes, bx[i]) end
	for i = 1, 3 do for j = 1, 3 do local cr = ax[i]:Cross(bx[j]) if cr.Magnitude > 1e-4 then table.insert(axes, cr.Unit) end end end
	local best, bestAxis = math.huge, nil
	for _, n in ipairs(axes) do
		local ra, rb = 0, 0
		for k = 1, 3 do ra += hA[k] * math.abs(ax[k]:Dot(n)) rb += hB[k] * math.abs(bx[k]:Dot(n)) end
		local pen = ra + rb - math.abs(d:Dot(n))
		if pen <= 0 then return pen, n end
		if pen < best then best = pen bestAxis = (d:Dot(n) >= 0) and n or -n end
	end
	return best, bestAxis
end
local function faces(p)
	local c, ax, h = obb(p) local hs = { h.X, h.Y, h.Z } local out = {}
	for i = 1, 3 do
		local u = ax[(i % 3) + 1] local v = ax[((i + 1) % 3) + 1] local hu = hs[(i % 3) + 1] local hv = hs[((i + 1) % 3) + 1]
		for _, s in ipairs({ 1, -1 }) do
			local n = ax[i] * s local fc = c + n * hs[i]
			table.insert(out, { n = n, d = n:Dot(fc), u = u, v = v, hu = hu, hv = hv, c = fc, axis = i, sign = s })
		end
	end
	return out
end
local function interval(f, axis) local m = f.c:Dot(axis) local r = f.hu * math.abs(f.u:Dot(axis)) + f.hv * math.abs(f.v:Dot(axis)) return m - r, m + r end
-- shared area of two coplanar face rectangles, and the centre of the shared patch
local function faceOverlapArea(fa, fb)
	local au0, au1 = interval(fa, fa.u) local bu0, bu1 = interval(fb, fa.u) local ou = math.min(au1, bu1) - math.max(au0, bu0)
	if ou <= 0 then return 0 end
	local av0, av1 = interval(fa, fa.v) local bv0, bv1 = interval(fb, fa.v) local ov = math.min(av1, bv1) - math.max(av0, bv0)
	if ov <= 0 then return 0 end
	local cu = (math.max(au0, bu0) + math.min(au1, bu1)) / 2
	local cv = (math.max(av0, bv0) + math.min(av1, bv1)) / 2
	local centre = fa.c + fa.u * (cu - fa.c:Dot(fa.u)) + fa.v * (cv - fa.c:Dot(fa.v))
	return ou * ov, centre
end
-- centre, true lowest Y, and world half-extents of a part or model (rotation included)
local function bottomOf(inst)
	local cf, size
	if inst:IsA("Model") then cf, size = inst:GetBoundingBox() else cf, size = inst.CFrame, inst.Size end
	local r = cf.RightVector * size.X / 2 local u = cf.UpVector * size.Y / 2 local l = cf.LookVector * size.Z / 2
	local hy = math.abs(r.Y) + math.abs(u.Y) + math.abs(l.Y) local hx = math.abs(r.X) + math.abs(u.X) + math.abs(l.X) local hz = math.abs(r.Z) + math.abs(u.Z) + math.abs(l.Z)
	return cf.Position, cf.Position.Y - hy, Vector3.new(hx, hy, hz)
end
A.bottomOf = bottomOf
function A.isStructRoot(c, d)
	for _, sr in ipairs(c.structRoots or {}) do if d == sr or d:IsDescendantOf(sr) then return true end end
	return false
end
local function collect(c)
	local parts, meta = {}, {}
	for _, root in ipairs(c.roots) do
		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("BasePart") and not tagged(d, "MapQA_Ignore") and not nameSkipped(c, d) then
				local unit = unitOf(c, d, root)
				if not nameSkipped(c, unit) then
					table.insert(parts, d)
					local mn = math.min(d.Size.X, d.Size.Y, d.Size.Z)
					meta[d] = {
						unit = unit,
						root = root,
						struct = A.isStructRoot(c, d) or ((unit == d) and not c.unitDepth and isStructurePart(c, d)),
						-- a big non-colliding MeshPart is a hollow visual shell (BedroomMap2.Room): its box is not its surface
						shell = d:IsA("MeshPart") and not d.CanCollide and d.Size.Magnitude > 20 and mn > 0.5,
						-- only true boxes (block Parts, flat meshes) have the six faces the z-fight maths assumes
						boxy = (d.ClassName == "Part" and d.Shape == Enum.PartType.Block) or (d:IsA("MeshPart") and mn < 0.3),
						mesh = d:IsA("MeshPart") or d:IsA("UnionOperation"),
					}
				end
			end
		end
	end
	return parts, meta
end
local function inside(p, pt)
	local l = p.CFrame:PointToObjectSpace(pt) local h = p.Size / 2
	return math.abs(l.X) <= h.X and math.abs(l.Y) <= h.Y and math.abs(l.Z) <= h.Z
end
-- is the point inside some other opaque block (so a face there can't be seen)?
local function covered(pt, a, b, params)
	for _, p in ipairs(workspace:GetPartBoundsInRadius(pt, 0.02, params)) do
		if p ~= a and p ~= b and p.Transparency < 0.05 and p.ClassName == "Part" and p.Shape == Enum.PartType.Block and inside(p, pt) then return true end
	end
	return false
end
local function same(a, b)
	return (a.Size - b.Size).Magnitude < 0.01 and (a.Position - b.Position).Magnitude < 0.01 and a.CFrame.LookVector:Dot(b.CFrame.LookVector) > 0.999
end
local function pairKey(a, b) local x, y = a:GetDebugId(), b:GetDebugId() if x < y then return x .. y end return y .. x end
local function checkZFight(c, parts, meta, out)
	local params = OverlapParams.new() params.FilterType = Enum.RaycastFilterType.Include params.FilterDescendantsInstances = c.roots
	local seen = {}
	for i, a in ipairs(parts) do
		if isVisible(a) and meta[a].boxy then
			local near = workspace:GetPartBoundsInBox(a.CFrame, a.Size + Vector3.one * (c.planeTol * 4), params)
			local fa = nil
			for _, b in ipairs(near) do
				if b ~= a and meta[b] and meta[b].boxy and isVisible(b) then
					local key = pairKey(a, b)
					if not seen[key] then
						seen[key] = true
						local sameLook = a.Color == b.Color and a.Material == b.Material and FLAT[a.Material] and not hasTexture(a) and not hasTexture(b)
						if same(a, b) then
							table.insert(out, { kind = "dup", a = a, b = b, pos = a.Position, area = a.Size.Magnitude, text = fullName(a) .. " duplicated by " .. fullName(b) })
						elseif not sameLook then
							fa = fa or faces(a) local fb = faces(b)
							for _, x in ipairs(fa) do for _, y in ipairs(fb) do
								if x.n:Dot(y.n) > 0.999 and math.abs(x.d - y.d) < c.planeTol then
									local area, oc = faceOverlapArea(x, y)
									if area >= c.minFaceOverlap and not covered(oc + x.n * 0.06, a, b, params) then
										table.insert(out, { kind = "zfight", a = a, b = b, faceA = x, faceB = y, area = area, pos = oc,
											text = string.format("%s <> %s  area %.2f", fullName(a), fullName(b), area) })
									end
								end
							end end
						end
					end
				end
			end
		end
		if i % c.yieldEvery == 0 then task.wait() end
	end
end
local function checkClip(c, parts, meta, out)
	local params = OverlapParams.new() params.FilterType = Enum.RaycastFilterType.Include params.FilterDescendantsInstances = c.roots
	local seen = {}
	for i, a in ipairs(parts) do
		local ma = meta[a]
		if (a.CanCollide or isVisible(a)) and not ma.shell then
			for _, b in ipairs(workspace:GetPartBoundsInBox(a.CFrame, a.Size, params)) do
				local mb = meta[b]
				if b ~= a and mb and not mb.shell and mb.unit ~= ma.unit and (b.CanCollide or isVisible(b)) then
					-- structure against structure is how walls join: never reported
					if not (ma.struct and mb.struct) and not tagged(a, "MapQA_AllowOverlap") and not tagged(b, "MapQA_AllowOverlap") then
						local ua, ub = ma.unit, mb.unit
						local key = pairKey(ua, ub)
						local pen, axis = obbPenetration(a, b)
						-- set slightly into what it stands on (rug in floor, book in shelf) is deliberate: vertical < 0.5 is fine
						local vertical = axis and math.abs(axis.Y) > 0.7
						local tol = (ma.mesh or mb.mesh) and c.meshContactTol or c.contactTol
						if pen > tol and not (vertical and pen < 0.5) then
							local prev = seen[key]
							if not prev or prev.depth < pen then
								local f = prev or { kind = "clip" }
								f.a, f.b, f.ua, f.ub, f.depth, f.axis = a, b, ua, ub, pen, axis
								f.pos = (a.Position + b.Position) / 2
								f.aStruct, f.bStruct = ma.struct, mb.struct
								f.text = string.format("%s  in  %s  depth %.2f", fullName(ua), fullName(ub), pen)
								if not prev then seen[key] = f table.insert(out, f) end
							end
						end
					end
				end
			end
		end
		if i % c.yieldEvery == 0 then task.wait() end
	end
end
local function propUnits(c, parts, meta)
	local units, list = {}, {}
	for _, p in ipairs(parts) do local m = meta[p] if not m.struct and not units[m.unit] then units[m.unit] = true table.insert(list, m.unit) end end
	return list
end
-- a prop touching something beside or above it (wall art, ceiling lamp, curtain, porch roof) is mounted, not floating
local function mounted(c, u)
	local cf, size
	if u:IsA("Model") then cf, size = u:GetBoundingBox() else cf, size = u.CFrame, u.Size end
	local params = OverlapParams.new() params.FilterType = Enum.RaycastFilterType.Include params.FilterDescendantsInstances = c.roots
	local own = u:IsA("Model") and u:GetDescendants() or {}
	local mine = {} for _, d in ipairs(own) do mine[d] = true end mine[u] = true
	local myParts = {} for _, d in ipairs(own) do if d:IsA("BasePart") then table.insert(myParts, d) end end
	if u:IsA("BasePart") then myParts = { u } end
	for _, p in ipairs(workspace:GetPartBoundsInBox(cf, size + Vector3.one * 0.4, params)) do
		if not mine[p] and (p.CanCollide or p.Transparency < 0.95) then
			for _, q in ipairs(myParts) do
				if obbPenetration(q, p) > -0.2 then return true end
			end
		end
	end
	return false
end
local function checkSupport(c, units, out)
	for i, u in ipairs(units) do
		local centre, bottom, half = bottomOf(u)
		local excl = { u } local topHit = -math.huge local topInst = nil
		local insetX, insetZ = half.X * 0.6, half.Z * 0.6
		-- 5 rays down (centre + inset corners) from just above the prop's true lowest point; highest visible hit = support
		for _, o in ipairs({ Vector3.zero, Vector3.new(insetX, 0, insetZ), Vector3.new(-insetX, 0, insetZ), Vector3.new(insetX, 0, -insetZ), Vector3.new(-insetX, 0, -insetZ) }) do
			local origin = Vector3.new(centre.X + o.X, bottom + 1.5, centre.Z + o.Z)
			local p2 = RaycastParams.new() p2.FilterType = Enum.RaycastFilterType.Exclude p2.FilterDescendantsInstances = excl
			local hit = workspace:Raycast(origin, Vector3.new(0, -60, 0), p2)
			while hit and (hit.Instance.Transparency > 0.9 or (hit.Instance:IsA("MeshPart") and not hit.Instance.CanCollide and hit.Instance.Size.Magnitude > 20)) do
				table.insert(excl, hit.Instance) p2.FilterDescendantsInstances = excl
				hit = workspace:Raycast(origin, Vector3.new(0, -60, 0), p2)
			end
			if hit and hit.Position.Y > topHit then topHit = hit.Position.Y topInst = hit.Instance end
		end
		if topHit > -math.huge then
			local gap = bottom - topHit
			if gap > c.floatTol and half.Y < 6 and not mounted(c, u) then
				table.insert(out, { kind = "float", unit = u, gap = gap, pos = centre, text = string.format("%s floats %.2f", fullName(u), gap) })
			-- sunk only if the bottom really is inside the support (not a shelf above the ray start)
			elseif gap < -c.sinkTol and gap > -1.5 and topInst and inside(topInst, Vector3.new(centre.X, bottom + 0.05, centre.Z))
				and not nameSkipped({ skipNames = c.allowSinkNames or {} }, u) then
				table.insert(out, { kind = "sunk", unit = u, gap = gap, pos = centre, text = string.format("%s sunk %.2f", fullName(u), -gap) })
			end
		end
		if i % c.yieldEvery == 0 then task.wait() end
	end
end
local function navPointsDefault()
	local pts = {} local gm = workspace:FindFirstChild("GameplayMarkers")
	if gm then for _, d in ipairs(gm:GetDescendants()) do if d:IsA("BasePart") then table.insert(pts, { pos = d.Position, name = fullName(d) }) end end end
	return pts
end
-- PathfindingService returns NoPath in the Edit datamodel: call with nav = true on the Server during a playtest
local function checkNav(c, parts, meta, out)
	local pts = c.navPoints or navPointsDefault()
	if #pts == 0 then return end
	local hub = c.navHub or pts[1].pos
	local path = PathfindingService:CreatePath({ AgentRadius = c.agentRadius, AgentHeight = c.agentHeight, AgentCanJump = false, WaypointSpacing = 3 })
	local params = OverlapParams.new() params.FilterType = Enum.RaycastFilterType.Include params.FilterDescendantsInstances = c.roots
	local pinch = {}
	for _, pt in ipairs(pts) do
		local ok = pcall(function() path:ComputeAsync(hub, pt.pos) end)
		if not ok or path.Status ~= Enum.PathStatus.Success then
			table.insert(out, { kind = "unreach", pos = pt.pos, text = pt.name .. " unreachable (" .. (ok and path.Status.Name or "error") .. ")" })
		else
			for _, wp in ipairs(path:GetWaypoints()) do
				for _, p in ipairs(workspace:GetPartBoundsInRadius(wp.Position + Vector3.new(0, 2.5, 0), c.agentRadius, params)) do
					local m = meta[p]
					if m and not m.struct and p.CanCollide and (p.Position.Y + p.Size.Y / 2) > wp.Position.Y + 0.6 then
						local u = m.unit
						pinch[u] = pinch[u] or { kind = "pinch", unit = u, hits = 0, pos = wp.Position }
						pinch[u].hits += 1
					end
				end
			end
		end
		task.wait()
	end
	for u, f in pairs(pinch) do f.text = string.format("%s pinches routes at %d waypoints", fullName(u), f.hits) table.insert(out, f) end
end
local function checkOutside(c, parts, meta, units, out)
	local mn, mx = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, p in ipairs(parts) do
		if meta[p].struct and p.Size.Y < 3 and p.Size.X > 8 and p.Size.Z > 8 then mn = mn:Min(p.Position - p.Size / 2) mx = mx:Max(p.Position + p.Size / 2) end
	end
	if mn.X == math.huge then return end
	for _, u in ipairs(units) do
		local centre = bottomOf(u)
		if centre.X < mn.X or centre.X > mx.X or centre.Z < mn.Z or centre.Z > mx.Z then
			table.insert(out, { kind = "outside", unit = u, pos = centre, text = fullName(u) .. " outside floor footprint " .. v3s(centre) })
		end
	end
end
function A.run(cfg)
	local c = cfgWith(cfg)
	assert(c.roots and #c.roots > 0, "MapAudit.run: pass roots")
	local t0 = os.clock()
	local parts, meta = collect(c)
	local units = propUnits(c, parts, meta)
	local findings = {}
	if c.zfight ~= false then checkZFight(c, parts, meta, findings) end
	if c.clip ~= false then checkClip(c, parts, meta, findings) end
	if c.support ~= false then checkSupport(c, units, findings) end
	if c.nav ~= false then checkNav(c, parts, meta, findings) end
	checkOutside(c, parts, meta, units, findings)
	local counts = {}
	for _, f in ipairs(findings) do counts[f.kind] = (counts[f.kind] or 0) + 1 end
	return { findings = findings, counts = counts, parts = #parts, units = #units, seconds = os.clock() - t0, cfg = c, meta = meta }
end
function A.summary(report, maxPerKind)
	maxPerKind = maxPerKind or 15
	local lines = { string.format("MapAudit: %d parts, %d prop units, %.1fs", report.parts, report.units, report.seconds) }
	local kinds = { "dup", "zfight", "clip", "float", "sunk", "pinch", "unreach", "outside" }
	for _, k in ipairs(kinds) do table.insert(lines, string.format("  %-8s %d", k, report.counts[k] or 0)) end
	local function sev(f) return f.depth or f.area or f.hits or math.abs(f.gap or 0) end
	for _, k in ipairs(kinds) do
		local list = {}
		for _, f in ipairs(report.findings) do if f.kind == k then table.insert(list, f) end end
		table.sort(list, function(x, y) return sev(x) > sev(y) end)
		for n, f in ipairs(list) do
			if n > maxPerKind then table.insert(lines, "    ...") break end
			table.insert(lines, "  [" .. k .. "] " .. f.text .. "  @" .. v3s(f.pos))
		end
	end
	return table.concat(lines, "\n")
end
-- JSON copy of a report in ServerStorage.MapQA.<name> (first 600 rows; StringValue max is 200k chars)
function A.store(report, name)
	local rows = {}
	for i, f in ipairs(report.findings) do if i > 600 then break end table.insert(rows, { kind = f.kind, text = f.text, pos = { f.pos.X, f.pos.Y, f.pos.Z } }) end
	local folder = game.ServerStorage:FindFirstChild("MapQA") or Instance.new("Folder", game.ServerStorage)
	folder.Name = "MapQA"
	local sv = folder:FindFirstChild(name or "LastReport") or Instance.new("StringValue")
	sv.Name = name or "LastReport" sv.Value = HttpService:JSONEncode({ counts = report.counts, rows = rows }) sv.Parent = folder
	return sv
end
-- every change stores the old CFrame/Size (or pivot) so A.revert(root) can undo it
local function remember(inst)
	if inst:IsA("Model") then
		if inst:GetAttribute("MapQA_OldPivot") == nil then inst:SetAttribute("MapQA_OldPivot", inst:GetPivot()) end
	elseif inst:GetAttribute("MapQA_OldCF") == nil then
		inst:SetAttribute("MapQA_OldCF", inst.CFrame) inst:SetAttribute("MapQA_OldSize", inst.Size)
	end
end
A.remember = remember
local function moveUnit(u, delta)
	remember(u)
	if u:IsA("Model") then u:PivotTo(u:GetPivot() + delta) else u.CFrame = u.CFrame + delta end
end
A.moveUnit = moveUnit
-- grow the part outward by eps on one face only (its opposite face stays put)
local function nudgeFace(part, face, eps)
	remember(part)
	part.Size = part.Size + Vector3.new(face.axis == 1 and eps or 0, face.axis == 2 and eps or 0, face.axis == 3 and eps or 0)
	part.CFrame = part.CFrame + face.n * (eps / 2)
end
function A.fix(report, kinds, opts)
	opts = opts or {}
	local eps = opts.zEps or 0.03
	local log, moved = {}, {}
	for _, f in ipairs(report.findings) do
		if kinds[f.kind] then
			if f.kind == "dup" then
				-- exact duplicate: park the copy in ServerStorage (never destroy)
				if f.b.Parent and f.a.Parent and not moved[f.a] then
					moved[f.b] = true
					local bk = game.ServerStorage:FindFirstChild("Backup_MapQA") or Instance.new("Folder", game.ServerStorage)
					bk.Name = "Backup_MapQA"
					local rm = bk:FindFirstChild("RemovedDuplicates") or Instance.new("Folder", bk) rm.Name = "RemovedDuplicates"
					f.b:SetAttribute("MapQA_From", f.b:GetFullName()) f.b.Parent = rm
					table.insert(log, "dup: removed " .. f.text)
				end
			elseif f.kind == "zfight" then
				-- keep the bigger face still, grow the smaller part 0.03 outward on that face
				local part, face = f.a, f.faceA
				if f.faceB.hu * f.faceB.hv < f.faceA.hu * f.faceA.hv then part, face = f.b, f.faceB end
				if not part.Anchored or tagged(part, "MapQA_NoMove") or moved[part] then
					table.insert(log, "skip zfight " .. fullName(part))
				else
					moved[part] = true
					nudgeFace(part, face, eps)
					table.insert(log, "zfight: grew " .. fullName(part))
				end
			elseif (f.kind == "float" or f.kind == "sunk") and not moved[f.unit] and not tagged(f.unit, "MapQA_NoMove") then
				moved[f.unit] = true
				moveUnit(f.unit, Vector3.new(0, -f.gap, 0))
				table.insert(log, string.format("%s: moved %s by %.2f", f.kind, fullName(f.unit), -f.gap))
			elseif f.kind == "clip" then
				-- move the prop (never structure; if both are props, the smaller) horizontally out along the separating axis
				local _, _, halfA = bottomOf(f.ua) local _, _, halfB = bottomOf(f.ub)
				local mover, sign = f.ub, 1
				if f.bStruct or (not f.aStruct and halfA.Magnitude < halfB.Magnitude) then mover, sign = f.ua, -1 end
				local axis = f.axis * sign
				local horiz = Vector3.new(axis.X, 0, axis.Z)
				if horiz.Magnitude > 0.7 and not moved[mover] and not tagged(mover, "MapQA_NoMove") then
					local push = horiz.Unit * (f.depth / horiz.Magnitude + 0.05)
					if push.Magnitude <= (opts.maxPush or 3) then
						moved[mover] = true
						moveUnit(mover, push)
						table.insert(log, string.format("clip: pushed %s by %s", fullName(mover), v3s(push)))
					else
						table.insert(log, "clip too deep, hand fix: " .. f.text)
					end
				elseif horiz.Magnitude <= 0.7 then
					table.insert(log, "clip vertical, hand fix: " .. f.text)
				end
			end
		end
	end
	return log
end
-- move a wall-hung prop sideways until it touches the nearest visible surface within maxGap
function A.snapToWall(u, roots, maxGap)
	maxGap = maxGap or 2.5
	local cf if u:IsA("Model") then cf = u:GetBoundingBox() else cf = u.CFrame end
	local _, _, half = bottomOf(u)
	local best, bestDir = math.huge, nil
	for _, d in ipairs({ Vector3.xAxis, -Vector3.xAxis, Vector3.zAxis, -Vector3.zAxis }) do
		local h = math.abs(d.X) * half.X + math.abs(d.Z) * half.Z
		local rp2 = RaycastParams.new() rp2.FilterType = Enum.RaycastFilterType.Exclude rp2.FilterDescendantsInstances = { u }
		local hit = workspace:Raycast(cf.Position, d * (h + maxGap), rp2)
		while hit and hit.Instance.Transparency > 0.9 do
			local ex = rp2.FilterDescendantsInstances table.insert(ex, hit.Instance) rp2.FilterDescendantsInstances = ex
			hit = workspace:Raycast(cf.Position, d * (h + maxGap), rp2)
		end
		if hit and hit.Distance - h < best then best, bestDir = hit.Distance - h, d end
	end
	if bestDir and math.abs(best) <= maxGap then moveUnit(u, bestDir * best) return best end
	return nil
end
function A.revert(root)
	local n = 0
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("Model") and d:GetAttribute("MapQA_OldPivot") then
			d:PivotTo(d:GetAttribute("MapQA_OldPivot")) d:SetAttribute("MapQA_OldPivot", nil) n += 1
		elseif d:IsA("BasePart") and d:GetAttribute("MapQA_OldCF") then
			d.Size = d:GetAttribute("MapQA_OldSize") d.CFrame = d:GetAttribute("MapQA_OldCF")
			d:SetAttribute("MapQA_OldCF", nil) d:SetAttribute("MapQA_OldSize", nil) n += 1
		end
	end
	return n
end
-- debug view: neon balls at each finding (workspace.MapQA_Markers); delete the folder before saving
function A.mark(report)
	local f = workspace:FindFirstChild("MapQA_Markers") if f then f:Destroy() end
	f = Instance.new("Folder") f.Name = "MapQA_Markers"
	local col = { dup = Color3.fromRGB(255, 255, 255), zfight = Color3.fromRGB(255, 0, 255), clip = Color3.fromRGB(255, 40, 40), float = Color3.fromRGB(40, 160, 255), sunk = Color3.fromRGB(255, 150, 0), pinch = Color3.fromRGB(255, 255, 0), unreach = Color3.fromRGB(0, 0, 0), outside = Color3.fromRGB(120, 120, 120) }
	for _, x in ipairs(report.findings) do
		local p = Instance.new("Part") p.Shape = Enum.PartType.Ball p.Size = Vector3.one * 1.2
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.Material = Enum.Material.Neon p.Color = col[x.kind] p.Position = x.pos p.Name = x.kind p.Parent = f
	end
	f.Parent = workspace
	return f
end
return A
