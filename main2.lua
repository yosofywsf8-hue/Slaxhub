-- LocalScript: StarterPlayer > StarterPlayerScripts
-- Clown Hub v5.2 + Oxy Auto Parry Integration

local Players = game:GetService("Players")
local TS = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")
local Stats = game:GetService("Stats")
local Lighting = game:GetService("Lighting")

local lp = Players.LocalPlayer

local CONFIG = {
	Title = "Clown Hub",
	Version = "v5.2 Parry",
	ToggleKey = Enum.KeyCode.RightShift,
	ShowIntro = true,
	Blur = 0,
}

local C = {
	Bg = Color3.fromRGB(13, 13, 15),
	Side = Color3.fromRGB(10, 10, 12),
	Card = Color3.fromRGB(20, 20, 23),
	Field = Color3.fromRGB(15, 15, 18),
	Accent = Color3.fromRGB(232, 194, 58),
	Accent2 = Color3.fromRGB(255, 222, 110),
	Text = Color3.fromRGB(240, 236, 224),
	Muted = Color3.fromRGB(140, 136, 124),
	Line = Color3.fromRGB(46, 44, 38),
	Green = Color3.fromRGB(80, 220, 130),
	Yellow = Color3.fromRGB(250, 200, 70),
	Red = Color3.fromRGB(235, 80, 70),
}
local THEMES = {
	{ Name = "Crown Gold", A = Color3.fromRGB(232, 194, 58), B = Color3.fromRGB(255, 222, 110) },
	{ Name = "Royal Purple", A = Color3.fromRGB(160, 95, 255), B = Color3.fromRGB(226, 130, 255) },
	{ Name = "Ocean", A = Color3.fromRGB(50, 150, 255), B = Color3.fromRGB(80, 225, 235) },
	{ Name = "Emerald", A = Color3.fromRGB(45, 200, 140), B = Color3.fromRGB(150, 240, 100) },
	{ Name = "Ruby", A = Color3.fromRGB(230, 55, 70), B = Color3.fromRGB(255, 120, 95) },
	{ Name = "Silver", A = Color3.fromRGB(200, 205, 215), B = Color3.fromRGB(250, 250, 255) },
}
local FONT, FONT_B, FONT_K = Enum.Font.Gotham, Enum.Font.GothamBold, Enum.Font.GothamBlack
local BACK = Enum.EasingStyle.Back
local EXPO = Enum.EasingStyle.Expo
local W, H, SIDEBAR, TABS_Y = 880, 480, 196, 136
local TINY = 0.001

-- ========== Helpers ==========
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function corner(o, r) return new("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o) end
local function circle(parent, props) local f = new("Frame", props, parent); new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, f); return f end
local function stroke(o, color, transparency, thickness) return new("UIStroke", { Color = color or C.Line, Transparency = transparency or 0, Thickness = thickness or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o) end
local function pad(o, l, t, r, b) return new("UIPadding", { PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t), PaddingRight = UDim.new(0, r or l), PaddingBottom = UDim.new(0, b or t) }, o) end
local function text(parent, props) local p = { BackgroundTransparency = 1, Font = FONT, TextSize = 12, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 14) }; for k, v in pairs(props) do p[k] = v end; return new("TextLabel", p, parent) end
local function tw(o, t, props, style, dir) local tween = TS:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props); tween:Play(); return tween end
local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function isMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end

-- ========== Theme system ==========
local themed, grads, hooks = {}, {}, {}
local function acc(obj, prop, key) key = key or "Accent"; obj[prop] = C[key]; table.insert(themed, { obj = obj, prop = prop, key = key }); return obj end
local function accGrad(g) g.Color = ColorSequence.new(C.Accent, C.Accent2); table.insert(grads, g); return g end
local function onTheme(fn) table.insert(hooks, fn); fn() end

-- ========== Icons ==========
local function crossIcon(parent, size, color)
	local holder = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1 }, parent)
	local bars = {}
	for _, r in ipairs({ 45, -45 }) do
		local b = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = color, Rotation = r, BorderSizePixel = 0 }, holder)
		table.insert(bars, b)
	end
	return bars
end
local function chevronIcon(parent)
	local holder = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 1 }, parent)
	for _, d in ipairs({ { 0.28, 40 }, { 0.72, -40 } }) do
		local b = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(d[1], 0.5), Size = UDim2.fromOffset(7, 2), Rotation = d[2], BorderSizePixel = 0 }, holder)
		acc(b, "BackgroundColor3")
	end
	return holder
end
local function searchIcon(parent)
	local holder = new("Frame", { Position = UDim2.fromOffset(14, 10), Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1 }, parent)
	local ring = new("Frame", { Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 1 }, holder)
	corner(ring, 5); acc(stroke(ring, C.Accent, 0, 2), "Color")
	local handle = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(6, 2), Rotation = 45, BorderSizePixel = 0 }, holder)
	acc(handle, "BackgroundColor3")
end

local function tabIcon(parent, kind)
	local h = new("Frame", { Position = UDim2.fromOffset(14, 10), Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1 }, parent)
	local parts = {}
	local function bar(x, y, w, hh, rot, r)
		local b = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, hh), Rotation = rot or 0, BackgroundColor3 = C.Muted, BorderSizePixel = 0 }, h)
		if r and r > 0 then corner(b, r) end
		table.insert(parts, { obj = b, prop = "BackgroundColor3" })
		return b
	end
	if kind == "home" then bar(9, 6, 9, 9, 45, 0); bar(9, 12, 11, 8, 0, 0)
	elseif kind == "sword" then bar(9, 9, 18, 2.5, 45, 0); bar(9, 9, 18, 2.5, -45, 0); bar(9, 9, 5, 5, 45, 0)
	elseif kind == "eye" then
		local e = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(9, 9), Size = UDim2.fromOffset(18, 11), BackgroundTransparency = 1 }, h); corner(e, 6); table.insert(parts, { obj = stroke(e, C.Muted, 0, 2), prop = "Color" })
		local p = circle(h, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(9, 9), Size = UDim2.fromOffset(5, 5), BackgroundColor3 = C.Muted, BorderSizePixel = 0 }); table.insert(parts, { obj = p, prop = "BackgroundColor3" })
	elseif kind == "gear" then
		for _, r in ipairs({ 0, 45, 90, 135 }) do bar(9, 9, 17, 3, r, 0) end
		local ring = circle(h, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(9, 9), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = C.Side }); table.insert(parts, { obj = stroke(ring, C.Muted, 0, 2.5), prop = "Color" })
	else for _, p in ipairs({ { 4, 4 }, { 14, 4 }, { 4, 14 }, { 14, 14 } }) do bar(p[1], p[2], 6, 6, 0, 0) end end
	return parts
end
local function setIcon(parts, color, t) for _, p in ipairs(parts) do tw(p.obj, t or 0.2, { [p.prop] = color }) end end

-- ========== Gui ==========
local gui = new("ScreenGui", { Name = "ClownHub", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 50 }, lp:WaitForChild("PlayerGui"))
local blur = Lighting:FindFirstChild("ClownHubBlur") or new("BlurEffect", { Name = "ClownHubBlur", Size = 0 }, Lighting)
local blurAmount = CONFIG.Blur
local vpX = workspace.CurrentCamera.ViewportSize.X
local base = vpX >= 1150 and 1 or math.clamp((vpX - 40) / W, 0.6, 1)

local isOpen, ready, notificationsOn, rainbow, anyListening, chatter = false, false, true, false, false, true
local spinners, t0 = {}, 0
local function spin(g, speed) table.insert(spinners, { g = g, speed = speed }) end
local UI = { Tabs = {}, Modules = {} }

-- ========== Crown ==========
local CROWN_LINES = {
	{ 0, 11, 13, 19 }, { 13, 19, 25, 8 }, { 25, 8, 37.9, 24 }, { 100, 11, 87, 19 }, { 87, 19, 75, 8 }, { 75, 8, 62.1, 24 },
	{ 50, 0.6, 31, 37.4 }, { 50, 0.6, 69, 37.4 }, { 0, 11, 50, 53.6 }, { 100, 11, 50, 53.6 }, { 13.6, 59.5, 86.7, 59.5, 1.2 },
}
local SPARK_POINTS = { { 0, 11 }, { 25, 8 }, { 50, 0.6 }, { 75, 8 }, { 100, 11 }, { 50, 30 }, { 50, 53.6 } }
local WHITE = Color3.fromRGB(255, 248, 215)
local crowns = {}

local function newCrown(parent, width, gate, pos)
	local k = width / 100
	local c = { w = width, k = k, Gate = gate, segs = {}, phase = math.random() * 6.28, flash = 0, pop = 0, dim = 0, dimTarget = 0, sparkRate = 1.4, nextSpark = 1, nextBlink = 2, blinkStart = -1 }
	c.root = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = pos or UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(width, width * 0.64), BackgroundTransparency = 1 }, parent)
	c.jumper = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, c.root)
	c.bob = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, c.jumper)
	local baseTh = math.max(1.6, width * 0.026)
	for _, ln in ipairs(CROWN_LINES) do
		local ax, ay, bx, by = ln[1] * k, ln[2] * k, ln[3] * k, ln[4] * k
		local th = baseTh * (ln[5] or 1)
		local dx, dy = bx - ax, by - ay
		local len = math.sqrt(dx * dx + dy * dy) + th * 0.7
		local f = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset((ax + bx) / 2, (ay + by) / 2), Size = UDim2.fromOffset(len, th), Rotation = math.deg(math.atan2(dy, dx)), BackgroundColor3 = C.Accent, BorderSizePixel = 0 }, c.bob)
		table.insert(c.segs, { f = f, len = len, th = th, fx = ((ax + bx) / 2) / (100 * k) })
	end
	c.jd = 8.8 * k
	c.jewel = circle(c.bob, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 30 * k), Size = UDim2.fromOffset(c.jd, c.jd), BackgroundColor3 = C.Accent, BorderSizePixel = 0 })

	function c:Sparkle(px, py, size)
		size = size or width * 0.16
		local s = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(px, py), Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, ZIndex = 6 }, c.bob)
		for _, sz in ipairs({ UDim2.fromScale(1, 0.14), UDim2.fromScale(0.14, 1) }) do
			local b = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = sz, BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 6 }, s)
			corner(b, 3)
		end
		tw(s, 0.3, { Size = UDim2.fromOffset(size, size), Rotation = 45 }, BACK)
		task.delay(0.3, function() tw(s, 0.45, { Size = UDim2.fromOffset(0, 0), Rotation = 110 }) end)
		task.delay(0.9, function() s:Destroy() end)
	end
	function c:Burst(n)
		for i = 1, n do task.delay(i * 0.06, function() local p = SPARK_POINTS[math.random(#SPARK_POINTS)]; c:Sparkle(p[1] * k + math.random(-4, 4), p[2] * k + math.random(-4, 4), width * (0.1 + math.random() * 0.1)) end) end
	end
	function c:Jump(h)
		h = h or 0.25
		tw(c.jumper, 0.16, { Position = UDim2.fromScale(0, -h) }, Enum.EasingStyle.Quad)
		task.delay(0.16, function() tw(c.jumper, 0.5, { Position = UDim2.fromScale(0, 0) }, Enum.EasingStyle.Bounce) end)
	end
	function c:Wiggle()
		tw(c.jumper, 0.12, { Rotation = 9 }, BACK)
		task.delay(0.12, function() tw(c.jumper, 0.14, { Rotation = -7 }, BACK) end)
		task.delay(0.26, function() tw(c.jumper, 0.25, { Rotation = 0 }, BACK) end)
		c.flash = 0.8; c:Burst(3)
	end
	function c:SetMood(name)
		if name == "happy" then c.dimTarget, c.sparkRate = 0, 0.45; c.flash, c.pop = 0.6, 0.5; tw(c.jumper, 0.3, { Rotation = 0 }, BACK)
		elseif name == "surprised" then c.dimTarget, c.sparkRate = 0, 0.6; c.flash, c.pop = 1, 1; c:Burst(6)
		elseif name == "sad" then c.dimTarget, c.sparkRate = 0.7, 1e9; tw(c.jumper, 0.4, { Rotation = -9 }, BACK)
		else c.dimTarget, c.sparkRate = 0, 1.4; tw(c.jumper, 0.4, { Rotation = 0 }, BACK) end
	end
	function c:Draw(total)
		c.drawing = true; c.jewel.Visible = false
		for _, s in ipairs(c.segs) do s.f.Size = UDim2.fromOffset(0, s.th) end
		local n = #c.segs; local step = total / (n + 1)
		for i, s in ipairs(c.segs) do task.delay((i - 1) * step, function() tw(s.f, step * 1.7, { Size = UDim2.fromOffset(s.len, s.th) }) end) end
		task.delay(total, function() c.drawing = false; c.jewel.Visible = true; c.pop, c.flash = 1, 1; c:Burst(6) end)
	end
	function c:Update(t, dt)
		c.bob.Position = UDim2.fromOffset(0, math.sin(t * 2 + c.phase) * width * 0.025)
		c.bob.Rotation = math.sin(t * 1.2 + c.phase) * 2
		c.flash = math.max(0, c.flash - dt * 2); c.pop = math.max(0, c.pop - dt * 2.5); c.dim += (c.dimTarget - c.dim) * math.min(1, dt * 6)
		local col = C.Accent:Lerp(C.Muted, c.dim)
		local sweep = (t * 0.45) % 2.6 - 0.8
		for _, s in ipairs(c.segs) do local w = math.clamp(1 - math.abs(sweep - s.fx) * 4.5, 0, 1); s.f.BackgroundColor3 = col:Lerp(WHITE, math.clamp(w * 0.75 + c.flash, 0, 1)) end
		if t > c.nextBlink then c.blinkStart = t; c.nextBlink = t + 2.5 + math.random() * 3 end
		local bk = 1; local ph = (t - c.blinkStart) / 0.2
		if ph >= 0 and ph <= 1 then bk = math.max(0.08, 1 - math.sin(ph * math.pi)) end
		local mouse = UIS:GetMouseLocation(); local v = mouse - (c.root.AbsolutePosition + c.root.AbsoluteSize / 2)
		local mag = v.Magnitude; local d = mag > 0 and v / mag or Vector2.zero; local amt = math.clamp(mag / 260, 0, 1) * width * 0.035
		local pulse = 1 + 0.08 * math.sin(t * 3.2 + c.phase) + c.pop * 0.7
		c.jewel.Size = UDim2.fromOffset(c.jd * pulse, c.jd * pulse * bk)
		c.jewel.Position = UDim2.new(0.5, d.X * amt, 0, 30 * k + d.Y * amt)
		c.jewel.BackgroundColor3 = col:Lerp(WHITE, math.clamp(c.flash * 0.8, 0, 1))
		if t > c.nextSpark and not c.drawing then local p = SPARK_POINTS[math.random(#SPARK_POINTS)]; c:Sparkle(p[1] * k, p[2] * k); c.nextSpark = t + c.sparkRate * (0.6 + math.random() * 0.8) end
	end
	table.insert(crowns, c)
	return c
end

local function wordmark(parent, size, pos)
	local row = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = pos, Size = UDim2.fromOffset(0, size * 1.6), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1 }, parent)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, math.floor(size * 0.5)), VerticalAlignment = Enum.VerticalAlignment.Center }, row)
	local a = text(row, { Text = "CLOWN", Font = FONT_K, TextSize = size, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, size * 1.6) })
	acc(a, "TextColor3")
	local pill = new("Frame", { Size = UDim2.fromOffset(0, size * 1.45), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1 }, row); corner(pill, 999)
	local ps = stroke(pill, C.Accent, 0, math.max(1, size / 11)); acc(ps, "Color")
	pad(pill, math.floor(size * 0.7), 0)
	local h = text(pill, { Text = "HUB", Font = FONT, TextSize = math.floor(size * 0.95), AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, size * 1.45) })
	acc(h, "TextColor3")
	return row, a, ps, h
end

local shell = new("Frame", { Name = "Shell", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W, H), BackgroundTransparency = 1, Visible = false }, gui)
local scale = new("UIScale", { Scale = base }, shell)
local root = new("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.Bg, GroupTransparency = 1, ZIndex = 1 }, shell); corner(root, 10)
local border = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 5 }, shell); corner(border, 10)
local borderStroke = stroke(border, Color3.new(1, 1, 1), 1, 1.5)
local borderGrad = new("UIGradient", {}, borderStroke)
local function setBorder(color) borderGrad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, C.Line), ColorSequenceKeypoint.new(0.35, C.Line), ColorSequenceKeypoint.new(0.5, color), ColorSequenceKeypoint.new(0.65, C.Line), ColorSequenceKeypoint.new(1, C.Line) }) end
onTheme(function() if not rainbow then setBorder(C.Accent) end end)
spin(borderGrad, 60)

local brackets = {}
for _, a in ipairs({ { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } }) do
	local px = a[1] == 0 and -6 or W + 6; local py = a[2] == 0 and -6 or H + 6
	for _, sz in ipairs({ UDim2.fromOffset(24, 2), UDim2.fromOffset(2, 24) }) do
		local b = new("Frame", { AnchorPoint = Vector2.new(a[1], a[2]), Position = UDim2.fromOffset(px, py), Size = sz, BorderSizePixel = 0, BackgroundTransparency = 1 }, shell)
		acc(b, "BackgroundColor3"); table.insert(brackets, b)
	end
end

local sidebar = new("Frame", { Size = UDim2.fromOffset(SIDEBAR, H), BackgroundColor3 = C.Side, BorderSizePixel = 0 }, root)
new("Frame", { Position = UDim2.fromOffset(SIDEBAR - 1, 0), Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = C.Line, BorderSizePixel = 0 }, sidebar)
local brand = new("Frame", { Size = UDim2.fromOffset(SIDEBAR, 124), BackgroundTransparency = 1 }, sidebar)
local mainCrown = newCrown(brand, 74, function() return isOpen end, UDim2.fromOffset(SIDEBAR / 2, 44))
local crownBtn = new("TextButton", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(SIDEBAR / 2, 44), Size = UDim2.fromOffset(90, 60), BackgroundTransparency = 1, Text = "", ZIndex = 5 }, brand)
wordmark(brand, 15, UDim2.fromOffset(SIDEBAR / 2, 76))
text(brand, { Text = "PRIVATE  •  " .. CONFIG.Version, Font = FONT_B, TextSize = 9, TextColor3 = C.Muted, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(0, 104), Size = UDim2.fromOffset(SIDEBAR, 12) })
new("Frame", { Position = UDim2.fromOffset(16, 124), Size = UDim2.fromOffset(SIDEBAR - 32, 1), BackgroundColor3 = C.Line, BorderSizePixel = 0 }, sidebar)

local selector = new("Frame", { Position = UDim2.fromOffset(14, TABS_Y), Size = UDim2.fromOffset(SIDEBAR - 28, 38), BackgroundTransparency = 0.88 }, sidebar); acc(selector, "BackgroundColor3"); corner(selector, 6)
local selBar = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(0, 3, 0.6, 0), BorderSizePixel = 0 }, selector); acc(selBar, "BackgroundColor3")

local tabList = new("Frame", { Position = UDim2.fromOffset(14, TABS_Y), Size = UDim2.fromOffset(SIDEBAR - 28, 220), BackgroundTransparency = 1 }, sidebar)
new("UIListLayout", { Padding = UDim.new(0, 4) }, tabList)

local statCard = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -82), Size = UDim2.fromOffset(SIDEBAR - 28, 36), BackgroundColor3 = C.Card }, sidebar); corner(statCard, 8); stroke(statCard)
local pingDot = circle(statCard, { Position = UDim2.fromOffset(12, 14), Size = UDim2.fromOffset(8, 8), BackgroundColor3 = C.Green })
local fpsLabel = text(statCard, { Text = "0 fps", Font = FONT_B, TextSize = 11, Position = UDim2.fromOffset(28, 11), Size = UDim2.fromOffset(64, 14) })
new("Frame", { Position = UDim2.fromOffset(94, 9), Size = UDim2.fromOffset(1, 18), BackgroundColor3 = C.Line, BorderSizePixel = 0 }, statCard)
local pingLabel = text(statCard, { Text = "0 ms", Font = FONT_B, TextSize = 11, Position = UDim2.fromOffset(106, 11), Size = UDim2.fromOffset(60, 14) })

local userCard = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -14), Size = UDim2.fromOffset(SIDEBAR - 28, 56), BackgroundColor3 = C.Card }, sidebar); corner(userCard, 8); stroke(userCard)
local avatar = new("ImageLabel", { Position = UDim2.fromOffset(10, 11), Size = UDim2.fromOffset(34, 34), BackgroundColor3 = C.Field }, userCard); corner(avatar, 17); acc(stroke(avatar, C.Accent, 0.2), "Color")
task.spawn(function() local ok, img = pcall(Players.GetUserThumbnailAsync, Players, lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100); if ok then avatar.Image = img end end)
local onlineDot = circle(userCard, { Position = UDim2.fromOffset(36, 38), Size = UDim2.fromOffset(9, 9), BackgroundColor3 = C.Green }); stroke(onlineDot, C.Card, 0, 2)
text(userCard, { Text = lp.DisplayName, Font = FONT_B, Position = UDim2.fromOffset(54, 13), Size = UDim2.new(1, -62, 0, 14) })
acc(text(userCard, { Text = "PREMIUM", TextSize = 9, Font = FONT_B, Position = UDim2.fromOffset(54, 29), Size = UDim2.new(1, -62, 0, 12) }), "TextColor3")

local header = new("Frame", { Position = UDim2.fromOffset(SIDEBAR, 0), Size = UDim2.fromOffset(W - SIDEBAR, 64), BackgroundTransparency = 1 }, root)
local searchBox = new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -60, 0, 14), Size = UDim2.fromOffset(230, 36), BackgroundColor3 = C.Card }, header); corner(searchBox, 8)
local searchStroke = stroke(searchBox)
searchIcon(searchBox)
local search = new("TextBox", { BackgroundTransparency = 1, Position = UDim2.fromOffset(38, 0), Size = UDim2.new(1, -48, 1, 0), Text = "", PlaceholderText = "Search modules...", PlaceholderColor3 = C.Muted, Font = FONT, TextSize = 12, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false }, searchBox)
search.Focused:Connect(function() tw(searchStroke, 0.25, { Color = C.Accent }) end)
search.FocusLost:Connect(function() tw(searchStroke, 0.25, { Color = C.Line }) end)

local closeBtn = new("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 17), Size = UDim2.fromOffset(30, 30), BackgroundColor3 = C.Card, Text = "", AutoButtonColor = false }, header); corner(closeBtn, 8); stroke(closeBtn)
local xBars = crossIcon(closeBtn, 12, C.Muted)
closeBtn.MouseEnter:Connect(function() tw(closeBtn, 0.2, { BackgroundColor3 = C.Accent }); for _, b in ipairs(xBars) do tw(b, 0.2, { BackgroundColor3 = C.Bg }) end end)
closeBtn.MouseLeave:Connect(function() tw(closeBtn, 0.2, { BackgroundColor3 = C.Card }); for _, b in ipairs(xBars) do tw(b, 0.2, { BackgroundColor3 = C.Muted }) end end)

local line = new("Frame", { Position = UDim2.new(0, 16, 1, -1), Size = UDim2.new(1, -32, 0, 1), BackgroundColor3 = C.Line, BorderSizePixel = 0, ClipsDescendants = true }, header)
local shimmer = new("Frame", { Size = UDim2.fromScale(0.3, 1), BorderSizePixel = 0 }, line); acc(shimmer, "BackgroundColor3")
new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }) }, shimmer)

local bubble = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(18, 32), Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1 }, header)
local bScale = new("UIScale", { Scale = TINY }, bubble)
local bColor = Color3.fromRGB(30, 29, 26)
new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(0, 15), Size = UDim2.fromOffset(10, 10), Rotation = 45, BackgroundColor3 = bColor, BorderSizePixel = 0 }, bubble)
local bBody = new("Frame", { Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = bColor }, bubble); corner(bBody, 8); stroke(bBody, C.Line); pad(bBody, 12, 0)
local bText = text(bBody, { Text = "", Font = FONT_B, TextSize = 12, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 30) })

local sayToken, lastTalk = 0, os.clock()
function UI:Say(msg, dur, force)
	if not chatter and not force then return end
	sayToken += 1; lastTalk = os.clock(); local tok = sayToken
	bText.Text = msg; tw(bScale, 0.4, { Scale = 1 }, BACK)
	task.delay(dur or 2.4, function() if tok == sayToken then tw(bScale, 0.25, { Scale = TINY }, BACK, Enum.EasingDirection.In) end end)
end

local moodToken = 0
function UI:React(mood, msg, jump)
	moodToken += 1; local tok = moodToken; lastTalk = os.clock()
	mainCrown:SetMood(mood); if jump then mainCrown:Jump() end; if msg then UI:Say(msg) end
	task.delay(2.4, function() if tok == moodToken then mainCrown:SetMood("idle") end end)
end

local CLICK_LINES = { "Long live the clown!", "Careful, it's shiny.", "Honk honk!", "Stop poking the crown!", "Boop!", "All hail Clown Hub!" }
local clicks = 0
crownBtn.Activated:Connect(function()
	clicks += 1; mainCrown:Wiggle()
	if clicks % 6 == 0 then
		UI:React("surprised", "ROYAL PARTY!", true)
		local p = mainCrown.root.AbsolutePosition + mainCrown.root.AbsoluteSize / 2
		UI:Confetti(p.X, p.Y, 45)
	else UI:React("happy", CLICK_LINES[math.random(#CLICK_LINES)], true) end
end)

do
	local dragging, startPos, startInput
	local function begin(i) if isPress(i) then dragging, startPos, startInput = true, shell.Position, i.Position end end
	header.InputBegan:Connect(begin); brand.InputBegan:Connect(begin)
	UIS.InputChanged:Connect(function(i) if dragging and isMove(i) then local d = i.Position - startInput; shell.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y) end end)
	UIS.InputEnded:Connect(function(i) if isPress(i) then dragging = false end end)
end

local content = new("Frame", { Position = UDim2.fromOffset(SIDEBAR + 16, 78), Size = UDim2.fromOffset(W - SIDEBAR - 32, H - 94), BackgroundTransparency = 1 }, root)
local overlay = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 20 }, root)
local blocker = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Visible = false, ZIndex = 20 }, overlay)

local currentPopup
local function closePopup()
	if not currentPopup then return end
	local p = currentPopup; currentPopup = nil; blocker.Visible = false
	tw(p.frame, 0.18, { Size = UDim2.fromOffset(p.w, 0), GroupTransparency = 1 })
	tw(p.chev, 0.2, { Rotation = 0 })
	task.delay(0.2, function() p.frame:Destroy() end)
end
blocker.Activated:Connect(closePopup)

local function openPopup(btn, chev, options, current, onSelect)
	closePopup()
	local ratio = root.AbsoluteSize.X / W
	local abs = (btn.AbsolutePosition - root.AbsolutePosition) / ratio
	local w, h = btn.AbsoluteSize.X / ratio, btn.AbsoluteSize.Y / ratio
	local full = #options * 28 + 8; local up = abs.Y + h + full + 8 > H
	local frame = new("CanvasGroup", { AnchorPoint = Vector2.new(0, up and 1 or 0), Position = UDim2.fromOffset(abs.X, up and (abs.Y - 4) or (abs.Y + h + 4)), Size = UDim2.fromOffset(w, 0), BackgroundColor3 = C.Field, GroupTransparency = 1, ZIndex = 21 }, overlay)
	corner(frame, 6); pad(frame, 4, 4); new("UIListLayout", {}, frame)
	for _, opt in ipairs(options) do
		local item = new("TextButton", { Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.Accent, BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 22 }, frame)
		corner(item, 5); local sel = opt == current
		text(item, { Text = opt, TextColor3 = sel and C.Accent or C.Text, Font = sel and FONT_B or FONT, Position = UDim2.fromOffset(10, 7), Size = UDim2.new(1, -20, 0, 14), ZIndex = 23 })
		item.MouseEnter:Connect(function() tw(item, 0.15, { BackgroundTransparency = 0.88 }) end)
		item.MouseLeave:Connect(function() tw(item, 0.15, { BackgroundTransparency = 1 }) end)
		item.Activated:Connect(function() onSelect(opt); closePopup() end)
	end
	blocker.Visible = true; currentPopup = { frame = frame, w = w, chev = chev }
	tw(frame, 0.3, { Size = UDim2.fromOffset(w, full), GroupTransparency = 0 }, BACK)
	tw(chev, 0.25, { Rotation = 180 })
end

local confettiLayer = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 100 }, gui)
local CONF = { Color3.fromRGB(232, 194, 58), Color3.fromRGB(255, 226, 120), Color3.fromRGB(255, 248, 215), Color3.fromRGB(200, 160, 40), Color3.fromRGB(255, 255, 255) }
function UI:Confetti(x, y, count)
	local vp = gui.AbsoluteSize; x, y = x or vp.X / 2, y or vp.Y / 2
	for _ = 1, count or 40 do
		local p = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(math.random(6, 10), math.random(9, 15)), BackgroundColor3 = CONF[math.random(#CONF)], BorderSizePixel = 0, Rotation = math.random(0, 360) }, confettiLayer)
		local ang, spd = math.rad(math.random(215, 325)), math.random(200, 520)
		local ux, uy = x + math.cos(ang) * spd * 0.55, y + math.sin(ang) * spd * 0.55
		tw(p, 0.45, { Position = UDim2.fromOffset(ux, uy), Rotation = p.Rotation + math.random(-200, 200) }, Enum.EasingStyle.Quad)
		task.delay(0.45, function() tw(p, 1.3, { Position = UDim2.fromOffset(ux + math.random(-80, 80), uy + math.random(260, 520)), Rotation = p.Rotation + math.random(-400, 400), BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In) end)
		task.delay(1.9, function() p:Destroy() end)
	end
end

local toastHolder = new("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -20, 1, -20), Size = UDim2.fromOffset(280, 420), BackgroundTransparency = 1 }, gui)
new("UIListLayout", { Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Bottom, SortOrder = Enum.SortOrder.LayoutOrder }, toastHolder)
local toastN = 0

function UI:Notify(title, desc, duration, color, force)
	if not notificationsOn and not force then return end
	duration = duration or 2.5; color = color or C.Accent; toastN += 1
	local wrap = new("Frame", { Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1, LayoutOrder = toastN }, toastHolder)
	local card = new("CanvasGroup", { Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(300, 0), BackgroundColor3 = C.Card, GroupTransparency = 1 }, wrap)
	corner(card, 8)
	local accentLine = new("Frame", { Size = UDim2.new(0, 3, 1, 0), BackgroundColor3 = color, BorderSizePixel = 0 }, card)
	accGrad(new("UIGradient", { Rotation = 90 }, accentLine))
	text(card, { Text = title, Font = FONT_B, Position = UDim2.fromOffset(16, 10), Size = UDim2.new(1, -26, 0, 14) })
	text(card, { Text = desc, TextSize = 11, TextColor3 = C.Muted, Position = UDim2.fromOffset(16, 27), Size = UDim2.new(1, -26, 0, 12) })
	local prog = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = color, BackgroundTransparency = 0.3, BorderSizePixel = 0 }, card)
	local wScale = new("UIScale", { Scale = 0.88 }, card)
	tw(card, 0.5, { Position = UDim2.fromOffset(0, 0), GroupTransparency = 0 }, BACK)
	tw(wScale, 0.5, { Scale = 1 }, BACK)
	tw(prog, duration, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)
	task.delay(duration, function()
		tw(card, 0.3, { Position = UDim2.fromOffset(300, 0), GroupTransparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		tw(wScale, 0.3, { Scale = 0.9 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		task.wait(0.3); tw(wrap, 0.2, { Size = UDim2.new(1, 0, 0, 0) }); task.wait(0.2); wrap:Destroy()
	end)
end

local function applyTheme(th)
	C.Accent, C.Accent2 = th.A, th.B
	for i = #themed, 1, -1 do local t = themed[i]; if t.obj:IsDescendantOf(gui) then tw(t.obj, 0.45, { [t.prop] = C[t.key] }) else table.remove(themed, i) end end
	for i = #grads, 1, -1 do local g = grads[i]; if g:IsDescendantOf(gui) then g.Color = ColorSequence.new(C.Accent, C.Accent2) else table.remove(grads, i) end end
	for _, fn in ipairs(hooks) do fn() end
end

local function keyChip(parent, keyName, onChange)
	local current
	if keyName then local ok, kc = pcall(function() return Enum.KeyCode[keyName] end); current = ok and kc or nil end
	local c = new("TextButton", { Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 0.85, Text = keyName or "None", Font = FONT_B, TextSize = 10, AutoButtonColor = false }, parent); acc(c, "BackgroundColor3"); acc(c, "TextColor3"); corner(c, 4); pad(c, 8, 0)
	c.Activated:Connect(function()
		if anyListening then return end
		anyListening = true; c.Text = "..."
		local conn
		conn = UIS.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.Keyboard then
				if i.KeyCode ~= Enum.KeyCode.Escape then current = i.KeyCode; onChange(current) end
				c.Text = current and current.Name or "None"; conn:Disconnect(); task.defer(function() anyListening = false end)
			end
		end)
	end)
	return c, current
end

local activeTab
local function selectTab(tab, instant)
	if activeTab == tab then return end
	local old = activeTab; activeTab = tab; closePopup()
	for i, t in ipairs(UI.Tabs) do
		local on = t == tab
		tw(t.Label, 0.2, { TextColor3 = on and C.Text or C.Muted })
		setIcon(t.Icon, on and C.Accent or C.Muted)
		if on then tw(selector, instant and 0 or 0.5, { Position = UDim2.fromOffset(14, TABS_Y + (i - 1) * 42) }, BACK, Enum.EasingDirection.Out) end
	end
	if old then
		tw(old.Wrap, 0.18, { GroupTransparency = 1, Position = UDim2.fromOffset(18, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.delay(0.18, function() if activeTab ~= old then old.Wrap.Visible = false; old.Wrap.Position = UDim2.fromOffset(0, 0) end end)
		mainCrown:Jump(0.12)
	end
	tab.Wrap.Visible = true
	tab.Wrap.GroupTransparency = instant and 0 or 1
	tab.Wrap.Position = instant and UDim2.fromOffset(0, 0) or UDim2.fromOffset(-22, 0)
	tw(tab.Wrap, instant and 0 or 0.45, { GroupTransparency = 0, Position = UDim2.fromOffset(0, 0) }, EXPO)
	for i, m in ipairs(tab.Modules) do
		m.Scale.Scale = instant and 1 or 0.88
		if not instant then
			task.delay((i - 1) * 0.045, function() tw(m.Scale, 0.55, { Scale = 1 }, BACK, Enum.EasingDirection.Out) end)
		end
	end
end
onTheme(function() for _, t in ipairs(UI.Tabs) do setIcon(t.Icon, t == activeTab and C.Accent or C.Muted, 0.4) end end)

search:GetPropertyChangedSignal("Text"):Connect(function()
	local q = search.Text:lower(); local any = false
	for _, m in ipairs(UI.Modules) do
		local vis = q == "" or m.Search:find(q, 1, true) ~= nil
		m.Card.Visible = vis
		if vis and activeTab and m.Card:IsDescendantOf(activeTab.Wrap) then any = true end
	end
	if q ~= "" and not any then UI:React("sad", "Nothing found...", false) end
end)

function UI:AddTab(name, icon)
	local tab = { _n = 0, Modules = {} }
	local index = #UI.Tabs + 1
	local btn = new("TextButton", { Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 2 }, tabList)
	tab.Icon = tabIcon(btn, icon or "grid")
	tab.Label = text(btn, { Text = name, Font = FONT_B, TextColor3 = C.Muted, Position = UDim2.fromOffset(44, 12) })
	btn.MouseEnter:Connect(function() if activeTab ~= tab then tw(tab.Label, 0.15, { TextColor3 = C.Text }); setIcon(tab.Icon, C.Text, 0.15) end end)
	btn.MouseLeave:Connect(function() if activeTab ~= tab then tw(tab.Label, 0.15, { TextColor3 = C.Muted }); setIcon(tab.Icon, C.Muted, 0.15) end end)
	tab.Wrap = new("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, content)
	local page = new("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, tab.Wrap); acc(page, "ScrollBarImageColor3"); pad(page, 2, 2, 8, 2)
	local function column(x) local f = new("Frame", { Position = UDim2.new(x, x == 0 and 0 or 6, 0, 0), Size = UDim2.new(0.5, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, page); new("UIListLayout", { Padding = UDim.new(0, 12) }, f); return f end
	tab.Left, tab.Right = column(0), column(0.5)
	btn.Activated:Connect(function() selectTab(tab) end)
	table.insert(UI.Tabs, tab); if index == 1 then selectTab(tab, true) end

	function tab:AddModule(o)
		local col = (self._n % 2 == 0) and self.Left or self.Right
		self._n += 1
		local card = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.Card }, col); corner(card, 8)
		local cardStroke = stroke(card); local cardScale = new("UIScale", { Scale = 1 }, card)
		local glow = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0 }, card); acc(glow, "BackgroundColor3"); corner(glow, 8)
		new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }) }, glow)
		local bar = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(0, 3, 0.55, 0), BackgroundTransparency = 1, BorderSizePixel = 0 }, card); acc(bar, "BackgroundColor3")
		card.MouseEnter:Connect(function() tw(cardStroke, 0.25, { Color = C.Accent, Transparency = 0.55 }); tw(cardScale, 0.3, { Scale = 1.015 }, BACK) end)
		card.MouseLeave:Connect(function() tw(cardStroke, 0.25, { Color = C.Line, Transparency = 0 }); tw(cardScale, 0.25, { Scale = 1 }, Enum.EasingStyle.Quad) end)
		local body = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, card); pad(body, 14, 12); new("UIListLayout", { Padding = UDim.new(0, 10) }, body)
		local head = new("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1 }, body)
		text(head, { Text = o.Name, Font = FONT_B, TextSize = 13 })
		text(head, { Text = o.Desc or "", TextSize = 10, TextColor3 = C.Muted, Position = UDim2.fromOffset(0, 17) })
		local mod = { Card = card, Scale = cardScale, State = false, Body = body, Search = (o.Name .. " " .. (o.Desc or "")):lower() }
		if not o.NoToggle then
			local row = new("Frame", { Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1 }, body)
			if o.Key then local kc, cur = keyChip(row, o.Key, function(key) mod.KeyCode = key end); kc.Position = UDim2.fromOffset(0, 2); mod.KeyCode = cur end
			local sw = new("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(36, 18), BackgroundColor3 = C.Line, Text = "", AutoButtonColor = false }, row); corner(sw, 9)
			local knob = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = C.Text }, sw); corner(knob, 6)
			local HAPPY = { "All hail!", "Enabled!", "Shiny!", "Nice choice!", "Royal move!" }
			local SAD = { "Aww...", "Off it goes.", "Disabled.", "Bye bye!" }
			function mod:Set(v, silent)
				mod.State = v
				tw(sw, 0.25, { BackgroundColor3 = v and C.Accent or C.Line })
				tw(knob, 0.12, { Size = UDim2.fromOffset(17, 12) })
				task.delay(0.12, function() tw(knob, 0.3, { Size = UDim2.fromOffset(12, 12), Position = UDim2.new(0, v and 21 or 3, 0.5, 0) }, BACK) end)
				if v then
					local ring = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(36, 18), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = (sw.ZIndex or 1) + 1 }, sw.Parent)
					corner(ring, 9); local rs = stroke(ring, C.Accent, 0.3, 2)
					tw(ring, 0.55, { Size = UDim2.fromOffset(60, 32) }); tw(rs, 0.55, { Transparency = 1 }); task.delay(0.6, function() ring:Destroy() end)
				end
				tw(glow, 0.35, { BackgroundTransparency = v and 0.88 or 1 }); tw(bar, 0.35, { BackgroundTransparency = v and 0 or 1 })
				if not silent then
					UI:Notify(o.Name, v and "Enabled" or "Disabled", 2, v and C.Accent or C.Muted)
					local list = v and HAPPY or SAD; UI:React(v and "happy" or "sad", list[math.random(#list)], v)
					if o.Callback then task.spawn(o.Callback, v) end
				end
			end
			sw.Activated:Connect(function() mod:Set(not mod.State) end)
			onTheme(function() tw(sw, 0.4, { BackgroundColor3 = mod.State and C.Accent or C.Line }) end)
			if o.Default then mod:Set(true, true) end
		end

		function mod:AddSlider(s)
			local min, max, dec = s.Min or 0, s.Max or 100, s.Decimals or 0
			local f = new("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1 }, body)
			text(f, { Text = s.Name, TextSize = 11, TextColor3 = C.Muted, Size = UDim2.new(0.7, 0, 0, 14) })
			local val = text(f, { Text = "", Font = FONT_B, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right, Size = UDim2.new(0.3, 0, 0, 14), Position = UDim2.fromScale(0.7, 0) })
			local track = new("Frame", { Position = UDim2.fromOffset(0, 25), Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = C.Line }, f); corner(track, 2)
			local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1) }, track); corner(fill, 2); accGrad(new("UIGradient", {}, fill))
			local dot = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(10, 10), BackgroundColor3 = C.Text }, fill); corner(dot, 6)
			local function set(v, animate)
				local m = 10 ^ dec; v = math.clamp(math.floor(v * m + 0.5) / m, min, max)
				tw(fill, animate and 0.08 or 0, { Size = UDim2.fromScale((v - min) / (max - min), 1) })
				val.Text = tostring(v); if s.Callback then s.Callback(v) end
			end
			set(s.Default or min, false)
			local hit = new("TextButton", { Position = UDim2.fromOffset(0, 16), Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, Text = "" }, f)
			local drag = false
			local function fromX(x) set(min + (max - min) * math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1), true) end
			hit.InputBegan:Connect(function(i) if isPress(i) then drag = true; tw(dot, 0.2, { Size = UDim2.fromOffset(14, 14) }, BACK); fromX(i.Position.X) end end)
			UIS.InputChanged:Connect(function(i) if drag and isMove(i) then fromX(i.Position.X) end end)
			UIS.InputEnded:Connect(function(i) if isPress(i) and drag then drag = false; tw(dot, 0.2, { Size = UDim2.fromOffset(10, 10) }) end end)
			return mod
		end

		function mod:AddDropdown(d)
			local f = new("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1 }, body)
			text(f, { Text = d.Name, TextSize = 11, TextColor3 = C.Muted })
			local b = new("TextButton", { Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.Field, Text = "", AutoButtonColor = false }, f); corner(b, 6); local bs = stroke(b)
			local lbl = text(b, { Text = "", Position = UDim2.fromOffset(10, 7), Size = UDim2.new(1, -34, 0, 14) }); local chev = chevronIcon(b)
			local current = d.Default or d.Options[1]; lbl.Text = current
			b.MouseEnter:Connect(function() tw(bs, 0.2, { Color = C.Accent, Transparency = 0.5 }) end)
			b.MouseLeave:Connect(function() tw(bs, 0.2, { Color = C.Line, Transparency = 0 }) end)
			if d.Callback then d.Callback(current) end
			b.Activated:Connect(function() openPopup(b, chev, d.Options, current, function(opt) current = opt; lbl.Text = opt; if d.Callback then d.Callback(opt) end end) end)
			return mod
		end

		function mod:AddCheckbox(c)
			local f = new("TextButton", { Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, body)
			text(f, { Text = c.Name, TextSize = 11, TextColor3 = C.Muted, Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, -30, 0, 14) })
			local box = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = C.Field }, f); corner(box, 4); local bs = stroke(box)
			local fillBox = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0, 0), BorderSizePixel = 0 }, box); acc(fillBox, "BackgroundColor3"); corner(fillBox, 2)
			local state = false
			local function set(v, silent) state = v; tw(fillBox, 0.3, { Size = v and UDim2.fromScale(0.58, 0.58) or UDim2.fromScale(0, 0) }, BACK); tw(bs, 0.2, { Color = v and C.Accent or C.Line }); if not silent and c.Callback then c.Callback(v) end end
			f.Activated:Connect(function() set(not state) end); onTheme(function() tw(bs, 0.4, { Color = state and C.Accent or C.Line }) end); if c.Default then set(true, true) end
			return mod
		end

		function mod:AddButton(b)
			local cont = new("CanvasGroup", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = Color3.fromRGB(30, 29, 26) }, body); corner(cont, 6)
			text(cont, { Text = b.Name, Font = FONT_B, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1), ZIndex = 3 })
			local hit = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 4 }, cont)
			hit.MouseEnter:Connect(function() tw(cont, 0.2, { BackgroundColor3 = C.Accent:Lerp(C.Field, 0.75) }) end)
			hit.MouseLeave:Connect(function() tw(cont, 0.2, { BackgroundColor3 = Color3.fromRGB(30, 29, 26) }) end)
			hit.Activated:Connect(function()
				local r = circle(cont, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 0.6, ZIndex = 2 }); acc(r, "BackgroundColor3")
				tw(r, 0.55, { Size = UDim2.fromOffset(340, 340), BackgroundTransparency = 1 }); task.delay(0.6, function() r:Destroy() end)
				if b.Callback then task.spawn(b.Callback) end
			end)
			return mod
		end

		function mod:AddKeybind(k)
			local f = new("Frame", { Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1 }, body)
			text(f, { Text = k.Name, TextSize = 11, TextColor3 = C.Muted, Position = UDim2.fromOffset(0, 4), Size = UDim2.new(0.6, 0, 0, 14) })
			local kc = keyChip(f, k.Default, function(key) if k.Callback then k.Callback(key) end end)
			kc.AnchorPoint = Vector2.new(1, 0.5); kc.Position = UDim2.new(1, 0, 0.5, 0)
			return mod
		end

		function mod:AddThemePicker()
			local f = new("Frame", { Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1 }, body)
			text(f, { Text = "Color Theme", TextSize = 11, TextColor3 = C.Muted, Size = UDim2.new(1, 0, 0, 14) })
			local row = new("Frame", { Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1 }, f)
			new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8) }, row)
			for _, th in ipairs(THEMES) do
				local btn = new("TextButton", { Size = UDim2.fromOffset(32, 32), BackgroundColor3 = th.A, Text = "", AutoButtonColor = false }, row); corner(btn, 6)
				local sel = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, btn); corner(sel, 6)
				local ss = stroke(sel, Color3.new(1, 1, 1), 1, 2)
				btn.MouseEnter:Connect(function() tw(btn, 0.2, { Size = UDim2.fromOffset(36, 36) }, BACK) end)
				btn.MouseLeave:Connect(function() tw(btn, 0.2, { Size = UDim2.fromOffset(32, 32) }) end)
				btn.Activated:Connect(function()
					applyTheme(th)
					tw(ss, 0.25, { Transparency = 0.2 })
					task.delay(0.8, function() tw(ss, 0.3, { Transparency = 1 }) end)
					UI:React("happy", th.Name .. "!", true)
				end)
			end
			return mod
		end

		table.insert(UI.Modules, mod); table.insert(tab.Modules, mod)
		return mod
	end
	return tab
end

local FS = 68
local float = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(44, workspace.CurrentCamera.ViewportSize.Y * 0.5), Size = UDim2.fromOffset(FS, FS), BackgroundTransparency = 1, Visible = false }, gui)
local floatScale = new("UIScale", { Scale = TINY }, float)
local halo = circle(float, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(FS, FS), BackgroundTransparency = 0.85 }); acc(halo, "BackgroundColor3")
local visual = circle(float, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(56, 56), BackgroundColor3 = C.Side })
local vStroke = stroke(visual, Color3.new(1, 1, 1), 0, 2.5)
local vGrad = new("UIGradient", {}, vStroke)
onTheme(function() vGrad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, C.Accent), ColorSequenceKeypoint.new(0.5, C.Accent2), ColorSequenceKeypoint.new(1, C.Accent) }) end); spin(vGrad, 140)
newCrown(visual, 36, function() return float.Visible end, UDim2.fromScale(0.5, 0.52))
local floatHit = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 5 }, float)
local tip = new("CanvasGroup", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(1, 6, 0.5, 0), Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = C.Card, GroupTransparency = 1 }, float); corner(tip, 6); pad(tip, 12, 0)
text(tip, { Text = "Open " .. CONFIG.Title, Font = FONT_B, TextSize = 11, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 28) })

local fp = { pressing = false, dragging = false }
floatHit.MouseEnter:Connect(function() if fp.dragging then return end; local vp = gui.AbsoluteSize; local right = float.Position.X.Offset > vp.X / 2; tip.AnchorPoint = Vector2.new(right and 1 or 0, 0.5); tip.Position = right and UDim2.new(0, -6, 0.5, 0) or UDim2.new(1, 6, 0.5, 0); tw(tip, 0.25, { GroupTransparency = 0 }); tw(floatScale, 0.2, { Scale = 1.1 }, BACK) end)
floatHit.MouseLeave:Connect(function() tw(tip, 0.2, { GroupTransparency = 1 }); if not fp.dragging then tw(floatScale, 0.2, { Scale = 1 }) end end)
floatHit.InputBegan:Connect(function(i) if isPress(i) then fp.pressing, fp.dragging = true, false; fp.start, fp.origin = i.Position, float.Position; tw(floatScale, 0.12, { Scale = 0.9 }) end end)
UIS.InputChanged:Connect(function(i)
	if fp.pressing and isMove(i) then
		local d = i.Position - fp.start
		if not fp.dragging and d.Magnitude > 8 then fp.dragging = true; tw(tip, 0.15, { GroupTransparency = 1 }); tw(floatScale, 0.25, { Scale = 1.2 }, BACK) end
		if fp.dragging then local vp = gui.AbsoluteSize; float.Position = UDim2.fromOffset(math.clamp(fp.origin.X.Offset + d.X, 40, vp.X - 40), math.clamp(fp.origin.Y.Offset + d.Y, 40, vp.Y - 40)) end
	end
end)
UIS.InputEnded:Connect(function(i)
	if isPress(i) and fp.pressing then
		fp.pressing = false
		if fp.dragging then
			fp.dragging = false; local vp = gui.AbsoluteSize; local tx = float.Position.X.Offset < vp.X / 2 and 44 or (vp.X - 44)
			tw(float, 0.55, { Position = UDim2.fromOffset(tx, float.Position.Y.Offset) }, BACK); tw(floatScale, 0.35, { Scale = 1 }, BACK)
		else tw(floatScale, 0.15, { Scale = 1 }); UI:Open() end
	end
end)

task.spawn(function()
	while gui.Parent do
		task.wait(2.2)
		if float.Visible and not isOpen and not fp.dragging then
			local r = circle(float, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(56, 56), BackgroundTransparency = 1 })
			local rs = stroke(r, C.Accent, 0.1, 2); tw(r, 1.1, { Size = UDim2.fromOffset(120, 120) }); tw(rs, 1.1, { Transparency = 1 }); task.delay(1.2, function() r:Destroy() end)
		end
	end
end)

local function showFloat() float.Visible = true; floatScale.Scale = TINY; tw(floatScale, 0.55, { Scale = 1 }, BACK) end
local function hideFloat() tw(floatScale, 0.2, { Scale = TINY }); task.delay(0.2, function() if isOpen then float.Visible = false end end) end

function UI:Open()
	if isOpen or not ready then return end
	isOpen = true; closePopup()
	shell.Visible = true
	scale.Scale = base * 0.88
	root.GroupTransparency = 1
	borderStroke.Transparency = 1
	tw(scale, 0.65, { Scale = base }, BACK)
	tw(root, 0.42, { GroupTransparency = 0 }, EXPO)
	tw(borderStroke, 0.6, { Transparency = 0 })
	for _, b in ipairs(brackets) do b.BackgroundTransparency = 1; tw(b, 0.75, { BackgroundTransparency = 0.1 }, BACK) end
	if blurAmount > 0 then tw(blur, 0.45, { Size = blurAmount }) end
	hideFloat()
	for i, t in ipairs(UI.Tabs) do
		t.Label.Position = UDim2.fromOffset(28, 12); t.Label.TextTransparency = 1
		task.delay(0.1 + i * 0.065, function() tw(t.Label, 0.5, { Position = UDim2.fromOffset(44, 12), TextTransparency = 0 }, EXPO) end)
	end
	if activeTab then for i, m in ipairs(activeTab.Modules) do m.Scale.Scale = 0.9; task.delay(0.18 + (i - 1) * 0.05, function() tw(m.Scale, 0.55, { Scale = 1 }, BACK) end) end end
	task.delay(0.55, function() if isOpen then UI:React("happy", "Hi, " .. lp.DisplayName .. "!", true) end end)
end
function UI:Close()
	if not isOpen then return end
	isOpen = false; closePopup()
	sayToken += 1; tw(bScale, 0.15, { Scale = TINY }); tw(scale, 0.3, { Scale = base * 0.9 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In); tw(root, 0.26, { GroupTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In); tw(borderStroke, 0.22, { Transparency = 1 })
	for _, b in ipairs(brackets) do tw(b, 0.22, { BackgroundTransparency = 1 }) end
	tw(blur, 0.35, { Size = 0 }); task.delay(0.32, function() if not isOpen then shell.Visible = false; showFloat() end end)
end
function UI:Toggle() if not ready then return end; if isOpen then UI:Close() else UI:Open() end end
function UI:SetScale(s) base = math.clamp(s, 0.5, 1.3); if isOpen then tw(scale, 0.25, { Scale = base }) end end
function UI:SetBlur(v) blurAmount = v; if isOpen then tw(blur, 0.3, { Size = v }) end end
function UI:ResetPosition() tw(shell, 0.5, { Position = UDim2.fromScale(0.5, 0.5) }, BACK) end
closeBtn.Activated:Connect(function() UI:Close() end)

UIS.InputBegan:Connect(function(i, processed)
	if processed or anyListening or i.UserInputType ~= Enum.UserInputType.Keyboard then return end
	if i.KeyCode == CONFIG.ToggleKey then UI:Toggle(); return end
	for _, m in ipairs(UI.Modules) do if m.Set and m.KeyCode and m.KeyCode == i.KeyCode then m:Set(not m.State) end end
end)

task.spawn(function()
	local quips = { "Need anything?", "The crown is shining today.", "Try the themes in Settings!", "Poke me, I dare you.", "Clowns have the best ping." }
	while gui.Parent do
		task.wait(math.random(22, 40))
		if isOpen and chatter and os.clock() - lastTalk > 18 then mainCrown:Wiggle(); UI:Say(quips[math.random(#quips)], 3) end
	end
end)

local function runIntro()
	local splash = new("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1 }, gui)
	new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(12, 12, 14), BackgroundTransparency = 0.05 }, splash)
	local box = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(360, 300), BackgroundTransparency = 1 }, splash)
	local crown = newCrown(box, 200, function() return true end, UDim2.fromOffset(180, 78))
	local _, word, pillStroke, hubLabel = wordmark(box, 34, UDim2.fromOffset(180, 168))
	word.TextTransparency = 1; pillStroke.Transparency = 1; hubLabel.TextTransparency = 1
	local status = text(box, { Text = "Starting...", TextSize = 11, TextColor3 = C.Muted, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(0, 236), Size = UDim2.new(1, 0, 0, 14) })
	local track = new("Frame", { Position = UDim2.fromOffset(70, 262), Size = UDim2.fromOffset(220, 2), BackgroundColor3 = C.Line, BorderSizePixel = 0 }, box)
	local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, track); accGrad(new("UIGradient", {}, fill))
	tw(splash, 0.3, { GroupTransparency = 0 }, EXPO); crown:Draw(1.1); task.wait(1.0)
	tw(word, 0.55, { TextTransparency = 0 }, EXPO); tw(hubLabel, 0.55, { TextTransparency = 0 }, EXPO); tw(pillStroke, 0.55, { Transparency = 0 }, EXPO); task.wait(0.45)
	for idx, step in ipairs({ { "Loading modules...", 0.38 }, { "Polishing the crown...", 0.72 }, { "Waking the clown...", 0.93 }, { "Ready!", 1 } }) do
		status.Text = step[1]; tw(fill, 0.35, { Size = UDim2.fromScale(step[2], 1) }); if idx == 2 then crown:Wiggle() end; task.wait(0.36)
	end
	crown:SetMood("happy"); crown:Jump(0.2); task.wait(0.3)
	UI:Confetti(nil, nil, 55); tw(splash, 0.45, { GroupTransparency = 1 }, EXPO, Enum.EasingDirection.In)
	task.wait(0.45); splash:Destroy()
end

function UI:Start()
	task.spawn(function()
		if CONFIG.ShowIntro then runIntro() end
		ready = true; UI:Open(); UI:Notify("Welcome, " .. lp.DisplayName, "Press " .. CONFIG.ToggleKey.Name .. " to toggle", 3.5, nil, true)
	end)
end

RS.Heartbeat:Connect(function(dt)
	t0 += dt
	for i = #spinners, 1, -1 do local s = spinners[i]; if s.g:IsDescendantOf(gui) then s.g.Rotation = (t0 * s.speed) % 360 else table.remove(spinners, i) end end
	for i = #crowns, 1, -1 do local c = crowns[i]; if not c.root:IsDescendantOf(gui) then table.remove(crowns, i) elseif not c.Gate or c.Gate() then c:Update(t0, dt) end end
	if rainbow then setBorder(Color3.fromHSV((t0 * 0.15) % 1, 0.75, 1)) end
	shimmer.Position = UDim2.fromScale((t0 * 0.35) % 1.4 - 0.3, 0); onlineDot.BackgroundTransparency = 0.25 + 0.25 * math.sin(t0 * 3)
	if float.Visible then local s = FS - 2 + 6 * (0.5 + 0.5 * math.sin(t0 * 2.4)); halo.Size = UDim2.fromOffset(s, s) end
end)

local frames, acc2 = 0, 0
RS.RenderStepped:Connect(function(dt)
	frames += 1; acc2 += dt
	if acc2 >= 0.5 then
		local fps = math.floor(frames / acc2); fpsLabel.Text = fps .. " fps"
		local ok, ping = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end); ping = ok and math.floor(ping) or 0
		pingLabel.Text = ping .. " ms"; tw(pingDot, 0.3, { BackgroundColor3 = ping < 90 and C.Green or (ping < 160 and C.Yellow or C.Red) })
		if UI.Sample then UI.Sample(fps, ping) end
		frames, acc2 = 0, 0
	end
end)

-- =====================================================
-- OXY AUTO PARRY INTEGRATION
-- =====================================================

local OxyParry = {
	enabled = false,
	accuracy = 100,
	randomTarget = false,
	curveMethod = "camera",
	connections = {},
}

local cloneref = cloneref or function(x) return x end
local RS2 = cloneref(game:GetService("ReplicatedStorage"))
local WS2 = cloneref(game:GetService("Workspace"))
local Stats2 = cloneref(game:GetService("Stats"))
local dataPing = Stats2.Network.ServerStatsItem["Data Ping"]
local balls = WS2:FindFirstChild("Balls")
local alive = WS2:FindFirstChild("Alive")
local runtime = WS2:FindFirstChild("Runtime")

local ballPositions = {}
local currentTarget = nil
local visited = {}
local parryCount = 0
local eventCapture = { captured = {}, hooked = {}, originals = {}, tokenFn = nil }

if getgc then
	for _, fn in getgc(true) do
		if type(fn) ~= "function" then continue end
		if not debug.info(fn, "s"):find("PRY", 1, true) then continue end
		for _, up in debug.getupvalues(fn) do
			if type(up) == "function" then eventCapture.tokenFn = up break end
		end
		if eventCapture.tokenFn then break end
	end
end

local function tokenize(raw)
	if not eventCapture.tokenFn then return raw end
	local n = tostring(math.floor(WS2:GetServerTimeNow() * 100))
	local xorKey = eventCapture.tokenFn(n, "TIME")
	local out = table.create(#n)
	for i = 1, #n do out[i] = string.char(bit32.bxor((string.byte(n, i) + i) % 256, string.byte(xorKey, (i - 1) % #xorKey + 1))) end
	return table.concat(out)
end

local function unhookAll()
	for obj, idx in eventCapture.originals do pcall(function() setreadonly(obj, false); obj.__index = idx; setreadonly(obj, true) end) end
	table.clear(eventCapture.hooked); table.clear(eventCapture.originals)
end

local function validArgs(a)
	return #a == 8 and type(a[2]) == "string" and type(a[3]) == "string" and type(a[4]) == "number" and typeof(a[5]) == "CFrame" and type(a[6]) == "table" and type(a[7]) == "table" and type(a[8]) == "boolean"
end

local function hookRemote(obj)
	if next(eventCapture.captured) ~= nil then return end
	local mt = getrawmetatable(obj)
	if eventCapture.hooked[mt] then return end
	eventCapture.hooked[mt] = true; setreadonly(mt, false)
	local oldIdx = mt.__index; eventCapture.originals[mt] = oldIdx
	mt.__index = function(self, key)
		if (key == "FireServer" and self:IsA("RemoteEvent")) or (key == "InvokeServer" and self:IsA("RemoteFunction")) then
			return function(_, ...)
				local args = { ... }
				if validArgs(args) then eventCapture.captured[self] = args; unhookAll() end
				return oldIdx(self, key)(_, table.unpack(args))
			end
		end
		return oldIdx(self, key)
	end
	setreadonly(mt, true)
end

local function enableHooks()
	if RS2 and not next(eventCapture.hooked) then
		for _, obj in RS2:GetDescendants() do if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then hookRemote(obj) end end
	end
end

local function getBall() if not balls then return nil end; for _, b in balls:GetChildren() do if b:GetAttribute("realBall") then return b end end; return nil end
local function getAllBalls() local out = {}; if not balls then return out end; for _, b in balls:GetChildren() do if b:GetAttribute("realBall") then table.insert(out, b) end end; return out end
local function ballPos(b) b = b or getBall(); if b then return ballPositions[b] or b.Position end; return Vector3.zero end

if RS2 then
	local netIdx = RS2:FindFirstChild("Packages") and RS2.Packages:FindFirstChild("_Index") and RS2.Packages._Index:FindFirstChild("sleitnick_net@0.1.0") and RS2.Packages._Index["sleitnick_net@0.1.0"]:FindFirstChild("net")
	if netIdx then
		for _, c in netIdx:GetChildren() do
			if c:IsA("UnreliableRemoteEvent") and c.Name ~= "URE/ReplicateBallPosition" then
				c.OnClientEvent:Connect(function(ball, pos) if ball and ball.Parent == balls and ball:GetAttribute("realBall") == true then ballPositions[ball] = pos end end)
				break
			end
		end
	end
end

local function pickRandomTarget()
	if not alive then return end
	local list = {}
	for _, e in alive:GetChildren() do if e.Name ~= lp.Name and e.PrimaryPart then table.insert(list, e) end end
	if #list == 0 then currentTarget = nil return end
	if #list == 1 then currentTarget = list[1] return end
	local fresh = {}
	for _, e in list do if not visited[e.Name] then table.insert(fresh, e) end end
	if #fresh == 0 then visited = {}; for _, e in list do if not currentTarget or e.Name ~= currentTarget.Name then table.insert(fresh, e) end end; if #fresh == 0 then fresh = list end end
	local pick = fresh[math.random(1, #fresh)]; visited[pick.Name] = true; currentTarget = pick
end

local function pickByMouse()
	if not alive then return nil end
	local list = {}
	for _, e in alive:GetChildren() do if e.Name ~= lp.Name and e.PrimaryPart then table.insert(list, e) end end
	if #list == 0 then currentTarget = nil return nil end
	local cam = WS2.CurrentCamera; local camPos = cam.CFrame.Position; local camLook = cam.CFrame.LookVector
	local mouseEnabled = UIS.MouseEnabled; local dir
	if mouseEnabled then local ml = UIS:GetMouseLocation(); dir = cam:ScreenPointToRay(ml.X, ml.Y).Direction else local vp = cam.ViewportSize; dir = cam:ViewportPointToRay(vp.X * 0.5, vp.Y * 0.5).Direction end
	local best, bestDot = nil, -math.huge
	for _, e in list do
		local d = e.PrimaryPart.Position - camPos
		if d.Magnitude > 0 then local u = d.Unit; if camLook:Dot(u) > 0 then local dot = dir:Dot(u); if dot > bestDot then bestDot = dot; best = e end end end
	end
	best = best or list[1]; currentTarget = best; return best
end

local function curveCFrame()
	local cam = WS2.CurrentCamera; local cf = cam.CFrame; local char = lp.Character; local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return cf end
	local targetPos = currentTarget and currentTarget.PrimaryPart and currentTarget.PrimaryPart.Position or (hrp.Position + cf.LookVector * 1000)
	local method = OxyParry.curveMethod
	if method == "dot" then return CFrame.lookAt(hrp.Position, targetPos + Vector3.new(0, 1.75, 0))
	elseif method == "backwards" then local u = (targetPos - hrp.Position).Unit; return CFrame.new(hrp.Position, hrp.Position + -u * 1000)
	elseif method == "slow" then return CFrame.new(hrp.Position, hrp.Position + Vector3.new(0, -350, 0))
	elseif method == "random" then local p = hrp.Position; return CFrame.new(p, targetPos + Vector3.new(math.random(-1000, 1000), math.random(-350, 1000), math.random(-1000, 1000))) end
	return cf
end

local function fireParry()
	if OxyParry.randomTarget == false then pickByMouse() end
	local cf = curveCFrame(); local cam = WS2.CurrentCamera; local mouseEnabled = UIS.MouseEnabled
	local viewPos; local targetPart = currentTarget and currentTarget.PrimaryPart
	if targetPart then local wp = cam:WorldToViewportPoint(targetPart.Position); viewPos = { wp.X, wp.Y }
	elseif mouseEnabled then local ml = UIS:GetMouseLocation(); viewPos = { ml.X, ml.Y }
	else local vp = cam.ViewportSize; viewPos = { vp.X * 0.5, vp.Y * 0.5 } end
	local screenMap = {}
	if alive then for _, e in alive:GetChildren() do if e.PrimaryPart then local sp = cam:WorldToScreenPoint(e.PrimaryPart.Position); if sp and sp.Z > 0 then screenMap[e.Name] = sp end end end end
	if next(eventCapture.captured) == nil then
		local packages = RS2:FindFirstChild("Packages"); local controllers = RS2:FindFirstChild("Controllers")
		if packages and controllers then
			local ok1, signalMod = pcall(function() return require(packages.Signal) end); local ok2, prMod = pcall(function() return require(controllers["SwordsController \12"].PRY) end)
			if ok1 and ok2 then local sig = signalMod.new(); sig:Connect(prMod); sig:Fire(0.5, cf, screenMap, viewPos, false) end
		end
	else
		for remote, args in eventCapture.captured do
			local token = tokenize(args[2])
			local payload = { args[1], args[2], token, 0.5, cf, screenMap, viewPos, false }
			if remote:IsA("RemoteEvent") then pcall(function() remote:FireServer(table.unpack(payload)) end)
			elseif remote:IsA("RemoteFunction") then pcall(function() remote:InvokeServer(table.unpack(payload)) end) end
		end
	end
	if parryCount > 7 then return false end
	parryCount = parryCount + 1; task.delay(0.5, function() if parryCount > 0 then parryCount = parryCount - 1 end end)
end

local function parryCheck()
	if not OxyParry.enabled then return end
	local char = lp.Character; local myPart = char and char.PrimaryPart; if not myPart then return end
	local myPos = myPart.Position; local pingScalar = math.clamp(dataPing:GetValue() / 10 / 10, 5, 17)
	for _, b in getAllBalls() do
		if not b then continue end
		local zoomies = b:FindFirstChild("zoomies"); if not zoomies then continue end
		local target = b:GetAttribute("target"); local speed = zoomies.VectorVelocity.Magnitude; local dist = (myPos - ballPos(b)).Magnitude
		local accuracy = (OxyParry.accuracy - 1) * 0.015151515151515152
		local threshold = (2.4 + math.min(math.max(speed - 9.5, 0), 650) * 0.002) * accuracy
		if target == lp.Name and dist <= pingScalar + math.max(speed / threshold, 9.5) and accuracy * 0.8 then
			fireParry()
		end
	end
end

-- ========== Tabs ==========
local home = UI:AddTab("Home", "home")
home:AddModule({ Name = "Welcome, " .. lp.DisplayName, Desc = "Oxy Parry Integrated", NoToggle = true })

local combat = UI:AddTab("Combat", "sword")
local autoParryMod = combat:AddModule({
	Name = "Auto Parry [ BALL ]",
	Desc = "Blocks when necessary",
	Key = "E",
	Default = false,
	Callback = function(on)
		OxyParry.enabled = on
		if on then
			enableHooks()
			OxyParry.connections.main = RS.PostSimulation:Connect(parryCheck)
		else
			if OxyParry.connections.main then OxyParry.connections.main:Disconnect(); OxyParry.connections.main = nil end
		end
	end
})
autoParryMod:AddSlider({ Name = "Parry Accuracy [ VALUE ]", Min = 1, Max = 100, Default = 100, Callback = function(v) OxyParry.accuracy = v end })
autoParryMod:AddCheckbox({ Name = "Random Target", Callback = function(v) OxyParry.randomTarget = v; if v then pickRandomTarget() end end })
autoParryMod:AddDropdown({ Name = "Parry Mode [ TYPE ]", Options = { "RemoteEvent [BEST]", "Keypress" }, Default = "RemoteEvent [BEST]", Callback = function(v) print("Mode", v) end })
autoParryMod:AddDropdown({ Name = "Curve Type [ BALL ]", Options = { "camera", "dot", "backwards", "slow", "random" }, Default = "camera", Callback = function(v) OxyParry.curveMethod = v end })

local settings = UI:AddTab("Settings", "gear")
settings:AddModule({ Name = "Theme", Desc = "Pick your accent color", NoToggle = true }):AddThemePicker()
settings:AddModule({ Name = "Rainbow Border", Callback = function(on) rainbow = on; if not on then setBorder(C.Accent) end end })
settings:AddModule({ Name = "Crown Chatter", Default = true, Callback = function(on) chatter = on end })
settings:AddModule({ Name = "Backdrop Blur", NoToggle = true }):AddSlider({ Name = "Amount", Min = 0, Max = 24, Default = CONFIG.Blur, Callback = function(v) UI:SetBlur(v) end })
settings:AddModule({ Name = "Interface Scale", NoToggle = true }):AddSlider({ Name = "Scale", Min = 0.5, Max = 1.2, Decimals = 2, Default = base, Callback = function(v) UI:SetScale(v) end })
settings:AddModule({ Name = "Menu Key", NoToggle = true }):AddKeybind({ Name = "Toggle menu", Default = CONFIG.ToggleKey.Name, Callback = function(kc) CONFIG.ToggleKey = kc end })

UI:Start()
