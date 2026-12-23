-- Jobs (server): work you do with your own hands while the noise brings them closer (Brady, 22 Dec: "small events ... click whenever a
-- lever lands in a green zone"). The hands, the camera and the timing are on the client (Story.Client.JobHands), after Jason's
-- EndlessWork. The server keeps the count, so progress stays when you let go to hide.
--   kinds   spin   a handle turns, push while it is in the green. A push too early kicks it out of your hand
--           wind   hold to wind the spring, let go in the green. Too far and it snaps back
-- Jobs.new({ model, kind, turns, action, title, may(player), onHit(player, n), onBad(player), onDone(player) })
--   model needs the attributes Eye and Axle (CFrames in the model's own space) and a "Crank" model; "Led1".."LedN" are optional
-- job.enable(on), job.set(n), job.kick() (throws everybody off), job.destroy()
local Net = require(script.Parent.Net)
local Jobs = {}
local at = {} -- [player] = the job they are doing
local OFF, LIT, DONE = Color3.fromRGB(64, 34, 20), Color3.fromRGB(255, 150, 40), Color3.fromRGB(56, 196, 84)
local REACH = 13

local function rootOf(p) return p.Character and not p.Character:GetAttribute("GFCharacter") and p.Character:FindFirstChild("HumanoidRootPart") or nil end
local function healthOf(p) local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid") return h and h.Health or 0 end

local function letGo(p)
	local job = at[p]
	if not job then return end
	at[p], job.who = nil, nil
	if p.Parent then
		p:SetAttribute("Working", nil)
		p:SetAttribute("IntroSpeed", nil)
		Net.send(p, "job", { k = "off" })
	end
	if job.on and not job.over and job.prompt.Parent then job.prompt.Enabled = true end
end
Jobs.letGo = letGo
function Jobs.of(p) return at[p] end

function Jobs.new(o)
	local job = { model = o.model, kind = o.kind or "spin", turns = o.turns or 6, count = 0, on = false, over = false, last = 0 }
	local hub = Instance.new("Part")
	hub.Name, hub.Size, hub.Transparency = "JobHub", Vector3.new(0.4, 0.4, 0.4), 1
	hub.CFrame = o.model:GetPivot() * (o.model:GetAttribute("Hub") or CFrame.new(0, 3, -3.4))
	hub.Anchored, hub.CanCollide, hub.CanQuery, hub.CanTouch = true, false, false, false
	hub.Parent = o.model
	local pp = Instance.new("ProximityPrompt")
	pp.ActionText, pp.ObjectText, pp.HoldDuration, pp.MaxActivationDistance, pp.RequiresLineOfSight, pp.Enabled = o.action, o.title, 0.15, 9, false, false
	pp.Parent = hub
	job.prompt, job.hub = pp, hub

	local function paint()
		for i = 1, 12 do
			local l = o.model:FindFirstChild("Led" .. i, true)
			if l then
				l.Color = job.over and DONE or i <= job.count and LIT or OFF
				l.Material = (job.over or i <= job.count) and Enum.Material.Neon or Enum.Material.SmoothPlastic
			end
		end
	end
	function job.set(n) job.count = math.clamp(n, 0, job.turns) paint() if job.who then Net.send(job.who, "job", { k = "data", count = job.count, turns = job.turns }) end end
	function job.enable(on)
		job.on = on
		if on then job.over = false end
		pp.Enabled = on and job.who == nil
		if not on and job.who then letGo(job.who) end
		paint()
	end
	function job.kick() if job.who then letGo(job.who) end end
	function job.finish()
		job.over = true
		paint()
		local p = job.who
		Net.all("job", { k = "fx", what = "done", model = o.model })
		task.delay(0.7, function() if p and at[p] == job then letGo(p) end end)
		pp.Enabled = false
	end
	function job.destroy() if job.who then letGo(job.who) end job.on = false hub:Destroy() end
	function job.act(p, op)
		local now = os.clock()
		if job.over or not job.on or now - job.last < 0.3 then return end
		job.last = now
		if op == "hit" then
			job.set(job.count + 1)
			Net.all("job", { k = "fx", what = "hit", model = o.model, who = p.UserId, n = job.count })
			if o.onHit then o.onHit(p, job.count) end
			if job.on and not job.over and job.count >= job.turns then
				job.finish()
				if o.onDone then task.spawn(o.onDone, p) end
			end
		elseif op == "bad" then
			job.set(job.count - 1)
			Net.all("job", { k = "fx", what = "bad", model = o.model, who = p.UserId })
			if o.onBad then o.onBad(p) end
		end
	end
	pp.Triggered:Connect(function(p)
		local r = rootOf(p)
		if not job.on or job.over or job.who or at[p] or not r or healthOf(p) <= 0 or p:GetAttribute("Hiding") or o.may and not o.may(p) then return end
		job.who, at[p], job.hp = p, job, healthOf(p)
		pp.Enabled = false
		p:SetAttribute("Working", true)
		p:SetAttribute("IntroSpeed", 0) -- Movement: no walking, and the phone's run buttons go away
		Net.send(p, "job", { k = "on", model = o.model, kind = job.kind, count = job.count, turns = job.turns })
	end)
	paint()
	return job
end

Net.Request.OnServerEvent:Connect(function(p, kind, op)
	if kind ~= "job" then return end
	if op == "off" then letGo(p) return end
	local job = at[p]
	if job then job.act(p, op) end
end)
-- hit, dragged off or gone: the hands come off
task.spawn(function()
	while true do
		task.wait(0.1)
		for p, job in table.clone(at) do
			local r, hp = rootOf(p), healthOf(p)
			if not p.Parent or not r or hp <= 0 or hp < job.hp - 1 or not job.model:IsDescendantOf(workspace) or (r.Position - job.hub.Position).Magnitude > REACH then letGo(p) else job.hp = hp end
		end
	end
end)
return Jobs
