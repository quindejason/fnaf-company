# u263 client patches (see patches_server.py)
from patches_server import patch,SSS,RS,SP
patch(SP+"GoldenFreddyClient",
("""local Animator = require(RS:WaitForChild("GoldenFreddyAnimator"))
""","""local Animator = require(RS:WaitForChild("GoldenFreddyAnimator"))
-- u263 (Brady): he can also be Glamrock Freddy, on the crew's side. Same first-person camera, mouse, touch look and HUD; his own keys
-- (E / click punch, F wave), window and help. GlamrockPlayerClient draws his body.
local K = require(RS:WaitForChild("GlamrockReviveConfig"))
local function kindOf(char: Instance?): string return (char and char:GetAttribute("GF_Kind")) or "golden" end
"""),
("for i, ln in ipairs(HELP_LINES) do\n","""-- u263: Glamrock's card (the same five rows)
local HELP_GLAM = {
	{ "1", "Follow the marker to the nearest animatronic." },
	{ touchOnly and "2" or "E", touchOnly and "Tap PUNCH up close: it's out for 5 s." or "PUNCH it up close: it's out for 5 s." },
	{ touchOnly and "3" or "F", touchOnly and "Tap WAVE to say hi." or "WAVE to say hi." },
	{ touchOnly and "4" or "2", "They can't hurt you. They can hurt your crew." },
	{ "!", "You can't carry scrap. Keep the crew safe." },
}
local helpRows = {}
for i, ln in ipairs(HELP_LINES) do
"""),
("""	Faz.text({ Size = UDim2.fromScale(1, 1), Text = ln[1], FontFace = FF.PIX, TextSize = 8, TextColor3 = FC.DARK,
		TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 26 }, cap)
	Faz.text({""","""	local capL = Faz.text({ Size = UDim2.fromScale(1, 1), Text = ln[1], FontFace = FF.PIX, TextSize = 8, TextColor3 = FC.DARK,
		TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 26 }, cap)
	helpRows[i] = { cap = capL }
	helpRows[i].txt = Faz.text({"""),
("local helpUntil = 0\n","""local helpUntil = 0
local function setKindUI(kind: string)   -- u263: names, keys and help for the one he is
	local ally = kind == "glamrock"
	win.title.Text = K.KINDS[kind].exe
	helpWin.title.Text = ally and "PROTECT.EXE" or "HUNT.EXE"
	for i, ln in ipairs(ally and HELP_GLAM or HELP_LINES) do helpRows[i].cap.Text = ln[1]; helpRows[i].txt.Text = ln[2] end
	chips.drop.box.Visible = not ally
	chips.grab.txt.Text = ally and "PUNCH" or "GRAB"
	chips.finish.txt.Text = ally and "WAVE" or "FINISH"
end
"""),
("""local function doGrab() if grabTarget then remote:FireServer("grab", grabTarget) end end
local function doFinish() remote:FireServer("finish") end
""","""local function doGrab()
	if kindOf(player.Character) == "glamrock" then remote:FireServer("punch"); return end   -- u263
	if grabTarget then remote:FireServer("grab", grabTarget) end
end
local function doFinish() remote:FireServer(kindOf(player.Character) == "glamrock" and "wave" or "finish") end
"""),
("""	bigTitle.Text = "GOLDEN FREDDY"; bigSub.Text = "You came back wrong. Hunt the survivors."
""","""	local info = K.KINDS[kindOf(char)]   -- u263
	setKindUI(kindOf(char))
	bigTitle.Text = info.title; bigSub.Text = info.sub; bigTitle.TextColor3 = info.color
"""),
("""	if state == "activate" or state == "knockout" then""","""	local ally = kindOf(char) == "glamrock"   -- u263
	if (state == "activate" or state == "knockout") and not ally then"""),
("""	local pos = camAtt and camAtt.WorldPosition or (head.Position + head.CFrame.LookVector * 0.6)
""","""	local pos = camAtt and camAtt.WorldPosition or (head.Position + head.CFrame.LookVector * 0.6)
	if ally then   -- u263: Glamrock's own eyes, over the feet of the body he walks with; leaning into the punch
		local hum = char:FindFirstChildOfClass("Humanoid")
		pos = hrp.Position + Vector3.new(0, K.EYE - (hum and hum.HipHeight or 0) - hrp.Size.Y / 2, 0)
		local k = state == "strike" and math.clamp(t / 0.16, 0, 1) * (1 - math.clamp((t - 0.3) / 0.35, 0, 1)) or 0
		pos += view.LookVector * 0.5 * k
		if state == "strike" and char:GetAttribute("GF_Hit") and t < 0.4 then
			sh = sh * CFrame.Angles((math.random() - 0.5) * 0.05, (math.random() - 0.5) * 0.05, 0)
		end
	end
"""),
("""	-- HUD
	local carrying = char:GetAttribute("GF_Carrying")
""","""	-- HUD
	if ally then   -- u263
		local wait = math.ceil(((char:GetAttribute("GF_PunchReady") :: number?) or 0) - now())
		local can = (state == "idle" or state == "wave") and wait <= 0 and char:GetAttribute("GF_CanPunch") == true
		tint.BackgroundTransparency = 1
		if state == "activate" then setStatus("POWERING ON...", FC.GOLD); setPrompt(nil)
		elseif wait > 1 then setStatus("PUNCH READY IN " .. wait, FC.GOLD_HI); setPrompt(nil)
		else
			setStatus("", nil)
			if can and not char:GetAttribute("GF_HelpCut") then char:SetAttribute("GF_HelpCut", true); helpUntil = 0 end   -- the first one in reach: the help card gets out of the way
			if can then setPrompt("E", "PUNCH " .. string.upper(tostring(char:GetAttribute("GF_NearName") or ""))) else setPrompt(nil) end
		end
		local pst = can and "ready" or (wait <= 0 and state ~= "activate" and "on" or "off")
		setChip("move", "on"); setChip("grab", pst); setChip("finish", state == "idle" and "on" or "off")
		setChip("help", helpGroup.Visible and "ready" or "on")
		hint.Text = touchOnly and "Drag the right side to look. Protect your crew." or "Protect your crew. Hold ALT for a cursor."
		if helpGroup.Visible and os.clock() > helpUntil and helpGroup.GroupTransparency < 0.01 then
			TweenService:Create(helpGroup, TweenInfo.new(0.6), { GroupTransparency = 1 }):Play()
			task.delay(0.65, function() if os.clock() > helpUntil then helpGroup.Visible = false end end)
		end
		if touchOnly then
			for _, b in ipairs(touchBtns) do b.Visible = b ~= tDrop end
			tGrab.L.Text = wait > 1 and tostring(wait) or "PUNCH"; tFinish.L.Text = "WAVE"
			touchSkin(tGrab, pst); touchSkin(tFinish, state == "idle" and "on" or "off")
			touchSkin(tHelp, helpGroup.Visible and "ready" or "on")
		end
		return
	end
	local carrying = char:GetAttribute("GF_Carrying")
"""),
("		for _, b in ipairs(touchBtns) do b.Visible = true end\n","		for _, b in ipairs(touchBtns) do b.Visible = true end\n		tGrab.L.Text = \"GRAB\"; tFinish.L.Text = \"FINISH\"   -- u263\n"),
)
patch(SP+"OldCamera",
("	k += (want - k) * (1 - math.exp(-6 * dt))","	if player:GetAttribute(\"GF_Kind\") == \"glamrock\" then want = 0 end   -- u263: he works right next to them: no static on his picture\n	k += (want - k) * (1 - math.exp(-6 * dt))"))
patch(SP+"FriendlyFreddyClient",
("	local from = if v then v.pos + Vector3.new(0, 8.6, 0) else nil","	local from = if v then v.pos + Vector3.new(0, 8.6, 0) elseif fm and fm:IsA(\"Model\") then fm:GetPivot().Position + Vector3.new(0, 4, 0) else nil   -- u263: or a Glamrock player's punch"),
("(if v and v.owner == player then 1.1 else 0.8)","(if (v and v.owner == player) or (fm ~= nil and fm == player.Character) then 1.1 else 0.8)"),
('	local ally = not player:GetAttribute("GoldenFreddy")','	local ally = not player:GetAttribute("GoldenFreddy") or player:GetAttribute("GF_Kind") == "glamrock"'),
)

# the death screen
from patches_revive import REVIVE_REST
patch(SP+"ReviveWindow",
("""-- Golden Freddy button says FREE and asks the server (GoldenFreddyRemote "passrevive") instead of opening a purchase.
""","""-- Golden Freddy button says FREE and asks the server (GoldenFreddyRemote "passrevive") instead of opening a purchase.
-- u263 (Brady): REVIVE AS GLAMROCK FREDDY next to it, with its own permanent pass (glamrock_revive_perm). ANIM below holds both, and every
-- card and row is drawn from it: Golden hunts the crew, Glamrock protects it, and the card says so first. A revive saved on the account
-- (Saved_<kind>, ReviveBank) shows as USE 1 and is used free (UseSavedRevive) before anything is sold.
"""),
("""	if m then pcall(function() GFC = require(m) end) end
end
""","""	if m then pcall(function() GFC = require(m) end) end
end
local KR = require(RS:WaitForChild("GlamrockReviveConfig")) :: any   -- u263
type Anim = { kind: string, name: string, role: string, roleCol: Color3, desc: string, sub: string, id: number, fallback: number, passKey: string,
	icon: string, onSale: boolean, permOnSale: boolean, card: any, col: any, ad: any, row: any, perm: any, can: boolean, canPerm: boolean }
local ANIM: { Anim } = {
	{ kind = "golden", name = "GOLDEN FREDDY", role = "HUNT YOUR CREW", roleCol = Color3.fromRGB(255, 96, 80), desc = "Come back and catch survivors.",
		sub = "Come back and hunt them", id = GFC and GFC.PRODUCT_ID or 0, fallback = 149, passKey = "golden_perm", icon = "rbxassetid://104189881452075", onSale = true, permOnSale = true } :: any,
	{ kind = "glamrock", name = "GLAMROCK FREDDY", role = "PROTECT YOUR CREW", roleCol = Color3.fromRGB(120, 230, 130), desc = "Punch the animatronics out.",
		sub = "Come back and protect them", id = KR.PRODUCT_ID, fallback = KR.PRICE_FALLBACK, passKey = "glamrock_revive_perm", icon = "rbxassetid://122329878126733", onSale = false, permOnSale = false } :: any,
}
"""),
("""	if GFC then fetch(GFC.PRODUCT_ID) end
end)
-- u259: the permanent pass
local PERM_ID: number = M.Passes.golden_perm or 0
local PERM_ICON = "rbxassetid://104189881452075"   -- the Golden Freddy picture of the one-time revive
local permOnSale = PERM_ID ~= 0
task.spawn(function()
	if PERM_ID == 0 then return end
	local ok, info = pcall(MPS.GetProductInfo, MPS, PERM_ID, Enum.InfoType.GamePass)
	if ok and info then
		if info.PriceInRobux then prices[PERM_ID] = info.PriceInRobux end
		permOnSale = info.IsForSale ~= false or RunService:IsStudio()   -- off sale on the dashboard hides the advert in live games; owners keep their revive
	end
end)
local function ownsPerm(): boolean return PERM_ID ~= 0 and M.owns(player, "golden_perm") end
""","""end)
-- u259, u263: each animatronic's one-time revive and permanent pass. Off sale on the dashboard hides the offer in live games; what a
-- player already owns or has saved keeps working
local studio = RunService:IsStudio()
for _, a in ipairs(ANIM) do
	task.spawn(function()
		if a.id ~= 0 then
			local ok, info = pcall(MPS.GetProductInfo, MPS, a.id, Enum.InfoType.Product)
			if ok and info then prices[a.id] = info.PriceInRobux; a.onSale = info.IsForSale == true or studio end
		end
		local pid = M.Passes[a.passKey] or 0
		if pid == 0 then a.permOnSale = false; return end
		local ok, info = pcall(MPS.GetProductInfo, MPS, pid, Enum.InfoType.GamePass)
		if ok and info then prices[pid] = info.PriceInRobux; a.permOnSale = info.IsForSale == true or studio end
	end)
end
local function owns(a: Anim): boolean return M.owns(player, a.passKey) end
local function saved(kind: string): number return (player:GetAttribute("Saved_" .. kind) :: number?) or 0 end
local function useSaved(kind: string)
	local r = RS:FindFirstChild("UseSavedRevive")
	if r then (r :: RemoteEvent):FireServer(kind) end
end
"""),
("""local function buyPerm()
	if PERM_ID ~= 0 and not ownsPerm() then MPS:PromptGamePassPurchase(player, PERM_ID) end
end
""","""local function buyPerm(a: Anim)
	local pid = M.Passes[a.passKey] or 0
	if pid ~= 0 and not owns(a) then MPS:PromptGamePassPurchase(player, pid) end
end
"""),
("""local gfRow = row(3, "GOLDEN FREDDY", "box_gold")
gfRow.title.TextColor3 = FC.GOLD_HI
local permRow = row(4, "PERMANENT PASS", "box_gold")   -- u259
permRow.title.TextColor3 = FC.GOLD_HI
permRow.sub.Text = "Be him free, every death"
""","""for i, a in ipairs(ANIM) do
	a.row = row(2 + i, a.name, "box_gold")
	a.row.title.TextColor3 = a.roleCol
	a.perm = row(4 + i, "PERMANENT", "box_gold")   -- u259
	a.perm.title.TextColor3 = FC.GOLD_HI
	a.perm.sub.Text = (a.kind == "golden" and "Golden" or "Glamrock") .. " revive, always free"
end
"""),
("""-- u259: owners of the pass come back free; everyone else buys the one-time revive as before
local function reviveAsGF()
	if ownsPerm() then
		local r = GFC and RS:FindFirstChild(GFC.REMOTE)
		if r then (r :: RemoteEvent):FireServer("passrevive") end
	elseif GFC then
		buy(GFC.PRODUCT_ID)
	end
end
""","""-- owners of the pass come back free, then a saved one is used, then the one-time revive is sold
local function reviveAs(a: Anim)
	if owns(a) then
		local r = GFC and RS:FindFirstChild(GFC.REMOTE)
		if r then (r :: RemoteEvent):FireServer("passrevive", a.kind) end
	elseif saved(a.kind) > 0 then
		useSaved(a.kind)
	else
		buy(a.id)
	end
end
local function reviveSelf()
	if saved("revive") > 0 then useSaved("revive") else buy(M.Products.revive) end
end
"""),
("selfRow.btn.Activated:Connect(function() if selfRow.ready then buy(M.Products.revive) end end)","selfRow.btn.Activated:Connect(function() if selfRow.ready then reviveSelf() end end)"),
("""gfRow.btn.Activated:Connect(function() if gfRow.ready then reviveAsGF() end end)
permRow.btn.Activated:Connect(buyPerm)
""","""for _, a in ipairs(ANIM) do
	a.row.btn.Activated:Connect(function() if a.row.ready then reviveAs(a) end end)
	a.perm.btn.Activated:Connect(function() buyPerm(a) end)
end
"""),
("local SW, SH = 760, 330","local SW, SH = 940, 330   -- u263: three cards"),
("Padding = UDim.new(0, 20), SortOrder = Enum.SortOrder.LayoutOrder }, cardsF)","Padding = UDim.new(0, 14), SortOrder = Enum.SortOrder.LayoutOrder }, cardsF)"),
("""local function card(order: number, title: string, sub: string, chipSkin: string, titleCol: Color3): Card
	local b = new("ImageButton", { Size = UDim2.fromOffset(370, 150),""","""local function card(order: number, title: string, sub: string, chipSkin: string, titleCol: Color3, icon: string?, role: string?): Card
	local b = new("ImageButton", { Size = UDim2.fromOffset(300, 150),"""),
("""	Faz.text({ Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 18), Text = title, FontFace = FF.PIX, TextSize = 16,
		TextColor3 = titleCol, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 23 }, b)
	local s = Faz.text({ Position = UDim2.fromOffset(16, 46), Size = UDim2.new(1, -32, 0, 38), Text = sub,""","""	if icon then   -- u263: his picture, his name, and what he does to the crew
		new("ImageLabel", { Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(44, 44), BackgroundTransparency = 1, Image = icon, ZIndex = 23 }, b)
		Faz.text({ Position = UDim2.fromOffset(66, 17), Size = UDim2.new(1, -74, 0, 14), Text = title, FontFace = FF.PIX, TextSize = 13,
			TextColor3 = FC.GOLD_HI, ZIndex = 23 }, b)
		Faz.text({ Position = UDim2.fromOffset(66, 38), Size = UDim2.new(1, -74, 0, 12), Text = role or "", FontFace = FF.PIX, TextSize = 10,
			TextColor3 = titleCol, ZIndex = 23 }, b)
	else
		Faz.text({ Position = UDim2.fromOffset(0, 22), Size = UDim2.new(1, 0, 0, 18), Text = title, FontFace = FF.PIX, TextSize = 16,
			TextColor3 = titleCol, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 23 }, b)
	end
	local s = Faz.text({ Position = UDim2.fromOffset(12, 62), Size = UDim2.new(1, -24, 0, 34), Text = sub,"""),
("FontFace = FF.MONO_R, TextSize = 15,\n","FontFace = FF.MONO_R, TextSize = 14,\n"),
*REVIVE_REST)
