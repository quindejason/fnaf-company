--!strict
-- FazOS (client UI kit). quindejason, 5 Dec 2026: the in-night HUD windows (objective card, event banners) in the same
-- FAZ-OS look as the lobby's ELEVATOR.EXE (ART_DIRECTION.md, UI): grey bevelled frame, gold title bar, black CRT well with
-- green phosphor text, scanlines and a vignette. Uses the same pixel-art atlas (art/elevator_ui, packed by pack_atlas.py).
local M = {}

M.ATLAS = "rbxassetid://103142628370725"
M.P = 1   -- pixel scale for HUD windows (the lobby window uses 3). 5 Dec: 1, "the UI at the top is too big"

M.C = {
	PHOS = Color3.fromRGB(110, 255, 140), PHOS_MID = Color3.fromRGB(150, 205, 160), PHOS_DIM = Color3.fromRGB(84, 124, 92),
	LINE = Color3.fromRGB(36, 60, 42), GOLD_HI = Color3.fromRGB(255, 222, 150), GOLD = Color3.fromRGB(214, 168, 82),
	AMBER = Color3.fromRGB(255, 186, 82), RED = Color3.fromRGB(255, 92, 76), CREAM = Color3.fromRGB(236, 228, 210),
	DARK = Color3.fromRGB(30, 20, 12), BLACK = Color3.new(0, 0, 0),
}
M.F = {
	PIX = Font.new("rbxasset://fonts/families/PressStart2P.json"),
	MONO = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Bold),
	MONO_R = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Medium),
}

local SPR: { [string]: { number } } = {
	box_card = { 0, 172, 14, 14 }, box_hover = { 16, 172, 14, 14 }, box_dead = { 32, 172, 14, 14 }, box_well = { 48, 172, 14, 14 },
	box_green = { 64, 172, 14, 14 }, box_red = { 80, 172, 14, 14 }, box_violet = { 96, 172, 14, 14 }, box_amber = { 112, 172, 14, 14 },
	box_amber_hover = { 128, 172, 14, 14 }, box_amber_down = { 144, 172, 14, 14 }, box_gold = { 160, 172, 14, 14 },
	box_red_btn = { 176, 172, 14, 14 }, frame = { 192, 172, 15, 15 }, titlebar = { 210, 172, 16, 10 },
}
local SLICE: { [string]: Rect } = { frame = Rect.new(6, 6, 9, 9), titlebar = Rect.new(4, 0, 12, 10) }
local ICON = { star = 0, check = 1, lock = 2, play = 3, close = 4, minus = 5, plus = 6, elevator = 7 }
M.ROW = { GOLD = 0, GREEN = 1, INK = 2, CREAM = 3, DIM = 4, STEEL = 5 }

function M.new(class: string, props: { [string]: any }, parent: Instance?): any
	local o = Instance.new(class)
	for k, v in pairs(props) do (o :: any)[k] = v end
	o.Parent = parent
	return o
end
local new = M.new

function M.skin(img: any, name: string)
	local r = SPR[name]
	img.ImageRectOffset, img.ImageRectSize = Vector2.new(r[1], r[2]), Vector2.new(r[3], r[4])
	img.SliceCenter = SLICE[name] or Rect.new(5, 5, 9, 9)
end

function M.art(parent: Instance, pos: UDim2, size: UDim2, z: number, name: string, scale: number?): ImageLabel
	local img = new("ImageLabel", { Position = pos, Size = size, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = z, Image = M.ATLAS,
		ScaleType = Enum.ScaleType.Slice, SliceScale = scale or M.P, ResampleMode = Enum.ResamplerMode.Pixelated }, parent)
	M.skin(img, name)
	return img
end

function M.icon(parent: Instance, which: string, row: number, pos: UDim2, s: number, z: number, anchor: Vector2?): ImageLabel
	return new("ImageLabel", { Position = pos, AnchorPoint = anchor or Vector2.zero, Size = UDim2.fromOffset(8 * s, 8 * s), BackgroundTransparency = 1,
		Image = M.ATLAS, ImageRectOffset = Vector2.new(122 + ICON[which] * 8, 122 + row * 8), ImageRectSize = Vector2.new(8, 8),
		ResampleMode = Enum.ResamplerMode.Pixelated, ZIndex = z }, parent)
end

function M.text(props: { [string]: any }, parent: Instance): TextLabel
	local t = new("TextLabel", { BackgroundTransparency = 1, BorderSizePixel = 0, FontFace = M.F.MONO, TextColor3 = M.C.PHOS,
		TextXAlignment = Enum.TextXAlignment.Left, Text = "" }, parent)
	for k, v in pairs(props) do (t :: any)[k] = v end
	return t
end

-- a FAZ-OS window: frame, gold title bar with a .EXE name, and a CRT screen. Returns its pieces; put content in `glass`
-- (ZIndex z + 4 and up). Size it with root.Size; everything inside follows.
export type Window = { root: Frame, frame: ImageLabel, bar: ImageLabel, title: TextLabel, screen: ImageLabel, glass: Frame,
	flash: Frame, scale: UIScale }
function M.window(parent: Instance, title: string, size: UDim2, z: number, barIcon: string?, pscale: number?): Window
	local P = pscale or M.P
	local BAR = P >= 2 and 26 or 15
	local root = new("Frame", { Size = size, BackgroundTransparency = 1, ZIndex = z }, parent)
	local scale = new("UIScale", {}, root)
	new("Frame", { Name = "Shadow", Position = UDim2.fromOffset(2 * P, 2 * P), Size = UDim2.fromScale(1, 1), BackgroundColor3 = M.C.BLACK,
		BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = z }, root)
	local frame = M.art(root, UDim2.new(), UDim2.fromScale(1, 1), z + 1, "frame", P)
	frame.Name = "Frame"
	local bar = M.art(root, UDim2.fromOffset(5 * P, 5 * P), UDim2.new(1, -10 * P, 0, BAR), z + 2, "titlebar", P)
	bar.Name = "TitleBar"
	local tx = 5
	if barIcon then M.icon(bar, barIcon, M.ROW.INK, UDim2.fromOffset(4, (BAR - 16) // 2), 2, z + 3); tx = 22 end
	local t = M.text({ Position = UDim2.fromOffset(tx, 1), Size = UDim2.new(1, -tx - 6, 1, 0), Text = title, FontFace = M.F.PIX, TextSize = P >= 2 and 10 or 8,
		TextColor3 = M.C.DARK, ZIndex = z + 3 }, bar)
	local screen = M.art(root, UDim2.fromOffset(5 * P, 5 * P + BAR + 2), UDim2.new(1, -10 * P, 1, -10 * P - BAR - 2), z + 2, "box_well", P)
	screen.Name = "Screen"
	local glass = new("Frame", { Name = "Glass", Position = UDim2.fromOffset(2 * P, 2 * P), Size = UDim2.new(1, -4 * P, 1, -4 * P),
		BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = z + 3 }, screen)
	new("ImageLabel", { Name = "Scanlines", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = M.ATLAS,
		ImageRectOffset = Vector2.new(228, 172), ImageRectSize = Vector2.new(2, 2), ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(2 * P, 2 * P), ImageTransparency = 0.5, ResampleMode = Enum.ResamplerMode.Pixelated, ZIndex = z + 9 }, glass)
	local vig = new("Frame", { Name = "Vignette", Size = UDim2.fromScale(1, 1), BackgroundColor3 = M.C.BLACK, BorderSizePixel = 0, ZIndex = z + 9 }, glass)
	new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(0.1, 1),
		NumberSequenceKeypoint.new(0.9, 1), NumberSequenceKeypoint.new(1, 0.5) }) }, vig)
	local flash = new("Frame", { Name = "PowerOn", Size = UDim2.fromScale(1, 1), BackgroundColor3 = M.C.PHOS, BackgroundTransparency = 1,
		BorderSizePixel = 0, ZIndex = z + 10 }, glass)
	return { root = root, frame = frame, bar = bar, title = t, screen = screen, glass = glass, flash = flash, scale = scale }
end

-- the CRT "power on" blink: a phosphor flash that fades
function M.powerOn(w: Window, colour: Color3?)
	w.flash.BackgroundColor3 = colour or M.C.PHOS
	w.flash.BackgroundTransparency = 0.35
	game:GetService("TweenService"):Create(w.flash, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ BackgroundTransparency = 1 }):Play()
end

return M
