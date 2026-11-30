-- AimAssist + UI (LocalScript)
-- حطه في: StarterPlayer > StarterPlayerScripts

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- ===== الإعدادات (تتغير من الـ UI) =====
local S = {
	Enabled = true,
	TeamCheck = true,
	WallCheck = true,
	ShowFOV = true,
	FOVRadius = 150,     -- بكسل
	Smoothness = 0.2,    -- 0.05 ناعم / 1 قفل فوري
	MaxDistance = 300,   -- ستدز
	Prediction = 0,      -- توقع حركة الراس (ثواني)
	HoldButton = Enum.UserInputType.MouseButton2, -- كليك يمين
	ToggleKey = Enum.KeyCode.Q,
	MenuKey = Enum.KeyCode.RightShift,
	NPCTag = "Targetable",
}

local holding = false
local lockedChar = nil

local C = {
	bg = Color3.fromRGB(22, 22, 28),
	row = Color3.fromRGB(36, 36, 44),
	accent = Color3.fromRGB(0, 170, 255),
	on = Color3.fromRGB(40, 180, 90),
	off = Color3.fromRGB(170, 50, 50),
	text = Color3.new(1, 1, 1),
}

-- ===== أدوات UI =====
local function corner(p, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 8)
	c.Parent = p
end

local function label(parent, text, size, pos)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = C.text
	l.Font = Enum.Font.GothamMedium
	l.TextSize = 14
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Size = size
	l.Position = pos or UDim2.new()
	l.Parent = parent
	return l
end

local function isPress(i)
	return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
local function isMove(i)
	return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
end

local gui = Instance.new("ScreenGui")
gui.Name = "AimAssistGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

-- دائرة الـ FOV
local circle = Instance.new("Frame")
circle.AnchorPoint = Vector2.new(0.5, 0.5)
circle.BackgroundTransparency = 1
circle.Parent = gui
corner(circle, 9999)
local stroke = Instance.new("UIStroke")
stroke.Color = C.text
stroke.Transparency = 0.5
stroke.Thickness = 1.5
stroke.Parent = circle

-- اللوحة
local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(240, 0)
panel.AutomaticSize = Enum.AutomaticSize.Y
panel.Position = UDim2.fromOffset(20, 80)
panel.BackgroundColor3 = C.bg
panel.Parent = gui
corner(panel, 10)
local pad = Instance.new("UIPadding")
pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8)
pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 8), UDim.new(0, 8)
pad.Parent = panel
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = panel

local order = 0
local function row(h)
	order += 1
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, 0, 0, h)
	f.BackgroundColor3 = C.row
	f.LayoutOrder = order
	f.Parent = panel
	corner(f, 6)
	return f
end

-- العنوان (اسحب منه)
local title = row(30)
title.BackgroundColor3 = C.accent
label(title, "  Aim Assist", UDim2.fromScale(1, 1)).Font = Enum.Font.GothamBold

do
	local dragging, startInput, startPos
	title.InputBegan:Connect(function(i)
		if isPress(i) then
			dragging, startInput, startPos = true, i.Position, panel.Position
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if dragging and isMove(i) then
			local d = i.Position - startInput
			panel.Position = UDim2.fromOffset(startPos.X.Offset + d.X, startPos.Y.Offset + d.Y)
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if isPress(i) then dragging = false end
	end)
end

local function toggle(text, key)
	local f = row(30)
	label(f, "  " .. text, UDim2.new(1, -70, 1, 0))
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(56, 22)
	b.Position = UDim2.new(1, -62, 0.5, -11)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.TextColor3 = C.text
	b.Parent = f
	corner(b, 6)
	local function refresh()
		b.Text = S[key] and "ON" or "OFF"
		b.BackgroundColor3 = S[key] and C.on or C.off
	end
	b.Activated:Connect(function()
		S[key] = not S[key]
		refresh()
	end)
	refresh()
	return refresh
end

local function slider(text, key, min, max, decimals)
	local f = row(46)
	local l = label(f, "", UDim2.new(1, -12, 0, 20), UDim2.fromOffset(8, 2))
	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, -16, 0, 10)
	bar.Position = UDim2.fromOffset(8, 28)
	bar.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
	bar.Parent = f
	corner(bar, 5)
	local fill = Instance.new("Frame")
	fill.BackgroundColor3 = C.accent
	fill.BorderSizePixel = 0
	fill.Parent = bar
	corner(fill, 5)

	local mult = 10 ^ decimals
	local function set(v)
		v = math.clamp(math.round(v * mult) / mult, min, max)
		S[key] = v
		fill.Size = UDim2.fromScale((v - min) / (max - min), 1)
		l.Text = text .. ": " .. v
	end
	local function fromX(x)
		local t = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		set(min + (max - min) * t)
	end

	local dragging = false
	bar.InputBegan:Connect(function(i)
		if isPress(i) then dragging = true; fromX(i.Position.X) end
	end)
	UIS.InputChanged:Connect(function(i)
		if dragging and isMove(i) then fromX(i.Position.X) end
	end)
	UIS.InputEnded:Connect(function(i)
		if isPress(i) then dragging = false end
	end)
	set(S[key])
end

local refreshEnabled = toggle("Enabled", "Enabled")
toggle("Team Check", "TeamCheck")
toggle("Wall Check", "WallCheck")
toggle("Show FOV", "ShowFOV")
slider("FOV", "FOVRadius", 50, 400, 0)
slider("Smoothness", "Smoothness", 0.05, 1, 2)
slider("Distance", "MaxDistance", 50, 1000, 0)
slider("Prediction", "Prediction", 0, 0.3, 2)

local status = label(row(26), "  Target: None", UDim2.fromScale(1, 1))
local hint = label(row(22), "  RMB lock | Q toggle | RShift menu", UDim2.fromScale(1, 1))
hint.TextSize = 11
hint.TextTransparency = 0.3

-- زر AIM للموبايل
if UIS.TouchEnabled then
	local aimBtn = Instance.new("TextButton")
	aimBtn.Size = UDim2.fromOffset(80, 80)
	aimBtn.Position = UDim2.new(1, -110, 1, -220)
	aimBtn.BackgroundColor3 = C.accent
	aimBtn.BackgroundTransparency = 0.3
	aimBtn.Text = "AIM"
	aimBtn.Font = Enum.Font.GothamBold
	aimBtn.TextSize = 18
	aimBtn.TextColor3 = C.text
	aimBtn.Parent = gui
	corner(aimBtn, 9999)
	aimBtn.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch then holding = true end
	end)
	aimBtn.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch then holding = false end
	end)
end

-- إطار حول الهدف
local highlight = Instance.new("Highlight")
highlight.FillTransparency = 1
highlight.OutlineColor = C.accent
highlight.Enabled = false
highlight.Parent = camera

-- ===== منطق الاستهداف =====
local function getCenter()
	if UIS.TouchEnabled and not UIS.MouseEnabled then
		return camera.ViewportSize / 2
	end
	return UIS:GetMouseLocation()
end

local function getHead(char)
	if not char or not char.Parent then return nil end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local head = char:FindFirstChild("Head")
	if hum and hum.Health > 0 and head and head:IsA("BasePart") then
		return head
	end
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function canSee(head, char)
	if not S.WallCheck then return true end
	rayParams.FilterDescendantsInstances = { player.Character, char }
	local origin = camera.CFrame.Position
	return workspace:Raycast(origin, head.Position - origin, rayParams) == nil
end

local function inRange(head)
	return (head.Position - camera.CFrame.Position).Magnitude <= S.MaxDistance
end

local function getCandidates()
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player and p.Character then
			local sameTeam = S.TeamCheck and p.Team ~= nil and p.Team == player.Team
			if not sameTeam then table.insert(list, p.Character) end
		end
	end
	for _, m in ipairs(CollectionService:GetTagged(S.NPCTag)) do
		table.insert(list, m)
	end
	return list
end

local function findTarget(center)
	local best, bestDist = nil, S.FOVRadius
	for _, char in ipairs(getCandidates()) do
		local head = getHead(char)
		if head and inRange(head) then
			local pos, onScreen = camera:WorldToViewportPoint(head.Position)
			if onScreen then
				local d = (Vector2.new(pos.X, pos.Y) - center).Magnitude
				if d < bestDist and canSee(head, char) then
					best, bestDist = char, d
				end
			end
		end
	end
	return best
end

local function setLock(char)
	if char == lockedChar then return end
	lockedChar = char
	highlight.Adornee = char
	highlight.Enabled = char ~= nil
	if char then
		local p = Players:GetPlayerFromCharacter(char)
		status.Text = "  Target: " .. (p and p.DisplayName or char.Name)
	else
		status.Text = "  Target: None"
	end
end

-- ===== الإدخال =====
UIS.InputBegan:Connect(function(i, gp)
	if i.UserInputType == S.HoldButton then holding = true end
	if gp then return end
	if i.KeyCode == S.ToggleKey then
		S.Enabled = not S.Enabled
		refreshEnabled()
	elseif i.KeyCode == S.MenuKey then
		panel.Visible = not panel.Visible
	end
end)

UIS.InputEnded:Connect(function(i)
	if i.UserInputType == S.HoldButton then holding = false end
end)

-- ===== التصويب على الراس =====
RunService:BindToRenderStep("AimAssist", Enum.RenderPriority.Camera.Value + 1, function(dt)
	local center = getCenter()
	circle.Position = UDim2.fromOffset(center.X, center.Y)
	circle.Size = UDim2.fromOffset(S.FOVRadius * 2, S.FOVRadius * 2)
	circle.Visible = S.Enabled and S.ShowFOV

	if not (S.Enabled and holding) then
		setLock(nil)
		return
	end

	-- إذا الهدف الحالي مات أو ابتعد أو صار ورا حايط، نفكه
	if lockedChar then
		local head = getHead(lockedChar)
		if not head or not inRange(head) or not canSee(head, lockedChar) then
			setLock(nil)
		end
	end

	-- نلوك على هدف جديد بس إذا ماكو هدف حالي (يبقى ثابت على نفس الشخص)
	if not lockedChar then
		setLock(findTarget(center))
	end

	local head = getHead(lockedChar)
	if head then
		local aimPos = head.Position + head.AssemblyLinearVelocity * S.Prediction
		local goal = CFrame.lookAt(camera.CFrame.Position, aimPos)
		local alpha = 1 - (1 - S.Smoothness) ^ (dt * 60)
		camera.CFrame = camera.CFrame:Lerp(goal, alpha)
	end
end)
