-- N5DevMenu (client): test menu for developers, F2 or the DEV button. N5Dev on the server decides who gets it and checks every press.
local Players, RS, UIS = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("UserInputService")
local me = Players.LocalPlayer
while me:GetAttribute("IsDev") ~= true do me:GetAttributeChangedSignal("IsDev"):Wait() end
local Faz = require(RS:WaitForChild("FazOS")); local cmd = RS:WaitForChild("DevCommand"); local W = workspace
local gui = Faz.new("ScreenGui", { Name = "N5DevMenu", ResetOnSpawn = false, DisplayOrder = 60 }, me:WaitForChild("PlayerGui"))
local win = Faz.window(gui, "DEV.EXE", UDim2.fromOffset(330, 312), 5); win.root.Position = UDim2.fromOffset(8, 44); win.root.Visible = false
local function button(text, pos, size, parent, fn, colour)
	local b = Faz.new("TextButton", { Position = pos, Size = size, Text = text, FontFace = Faz.F.MONO, TextSize = 13, TextColor3 = colour or Faz.C.PHOS, BackgroundColor3 = Color3.fromRGB(12, 24, 14), BorderSizePixel = 0, ZIndex = 12 }, parent)
	Faz.new("UIStroke", { Color = Faz.C.LINE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b); b.Activated:Connect(function() fn(b) end); return b
end
local note = Faz.text({ Position = UDim2.new(0, 8, 1, -22), Size = UDim2.new(1, -16, 0, 16), TextSize = 12, TextColor3 = Faz.C.AMBER, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 12 }, win.glass)
note.Text = "TEST BUILD v" .. game.PlaceVersion
local function send(k, v) note.Text = "..."; local ok, msg = pcall(cmd.InvokeServer, cmd, k, v); note.Text = ok and tostring(msg) or "NO ANSWER" end
local N = { "Ballora", "Foxy", "Baby", "Freddy" }; local next_ = 0
local ROWS = {
	{ "FLOOR", { "1", "go", 1 }, { "2", "go", 2 }, { "3", "go", 3 } },
	{ "RUN", { "FILL QUOTA", "fill" }, { "WAY OUT", "go", "out" }, { "RESTART", "restart" } },
	{ "TIME", { "7 MIN", "left", 420 }, { "10 SEC", "left", 10 }, { "CALL FREDDY", "freddy" } },
	{ "SCARES", { "BALLORA", "catch", "Ballora" }, { "FOXY", "catch", "Foxy" }, { "BABY", "catch", "Baby" }, { "FREDDY", "catch", "Freddy" } },
	{ "ME", { "NO CATCH", "safe" }, { "SWAP CLIMBER", function() next_ = next_ % 4 + 1; if N[next_] == W:GetAttribute("Chaser") then next_ = next_ % 4 + 1 end; send("chaser", N[next_]) end }, { "LOBBY", "lobby" } },
}
for i, row in ROWS do
	local y = 4 + (i - 1) * 48; Faz.text({ Position = UDim2.fromOffset(8, y), Size = UDim2.new(1, -16, 0, 12), Text = row[1], TextSize = 10, TextColor3 = Faz.C.PHOS_DIM, ZIndex = 12 }, win.glass)
	local n = #row - 1
	for k = 1, n do local q = row[k + 1]; button(q[1], UDim2.new((k - 1) / n, k == 1 and 8 or 4, 0, y + 13), UDim2.new(1 / n, (k == 1 or k == n) and -10 or -6, 0, 30), win.glass, type(q[2]) == "function" and q[2] or function() send(q[2], q[3]) end) end
end
for _, b in win.glass:GetChildren() do if b:IsA("TextButton") and b.Text == "NO CATCH" then me:GetAttributeChangedSignal("Safe"):Connect(function() b.TextColor3 = me:GetAttribute("Safe") and Faz.C.AMBER or Faz.C.PHOS end) end end
local function toggle() win.root.Visible = not win.root.Visible end
button(UIS.TouchEnabled and "DEV" or "F2 DEV", UDim2.fromOffset(8, 4), UDim2.fromOffset(64, 34), gui, toggle, Faz.C.AMBER)
Faz.new("TextButton", { Size = UDim2.new(), Text = "", BackgroundTransparency = 1, Modal = true }, win.root)   -- frees the mouse while the menu is open
UIS.InputBegan:Connect(function(i) if i.KeyCode == Enum.KeyCode.F2 then toggle() end end)
local function fit() win.scale.Scale = math.min(1, (gui.AbsoluteSize.Y - 48) / 312) end   -- short phone screens
fit(); gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
