--[[
    ██████╗ ██╗      █████╗ ██████╗ ███████╗    ██████╗  █████╗ ██╗     ██╗
    ██╔══██╗██║     ██╔══██╗██╔══██╗██╔════╝    ██╔══██╗██╔══██╗██║     ██║
    ██████╔╝██║     ███████║██║  ██║█████╗      ██████╔╝███████║██║     ██║
    ██╔══██╗██║     ██╔══██║██║  ██║██╔══╝      ██╔══██╗██╔══██║██║     ██║
    ██████╔╝███████╗██║  ██║██████╔╝███████╗    ██████╔╝██║  ██║███████╗███████╗
    ╚═════╝ ╚══════╝╚═╝  ╚═╝╚═════╝ ╚══════╝    ╚═════╝ ╚═╝  ╚═╝╚══════╝╚══════╝

    EAGLE HUB X — Ultimate Auto Parry
    Version: 3.0
]]

---------------------------------------------------------------------------
-- ⚙️ CONFIGURATION (TUNABLES)
---------------------------------------------------------------------------
local CONFIG = {
    AutoParry          = true,
    ParryDistance       = 15,
    PredictionEnabled  = true,
    PredictionFactor   = 0.95,
    MinReactionTime    = 0.03,
    MaxReactionTime    = 0.08,

    SpamParry          = false,
    SpamDistance        = 8,
    SpamDelay          = 0.05,

    BallESP            = true,
    DistanceESP        = true,
    TargetHighlight    = true,

    ToggleKey          = Enum.KeyCode.RightControl,
    UITitle            = "EAGLE HUB X | Blade Ball",
}

---------------------------------------------------------------------------
-- 🛡️ SERVICES & REFERENCES
---------------------------------------------------------------------------
local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace         = game:GetService("Workspace")

local LocalPlayer       = Players.LocalPlayer
local Camera            = Workspace.CurrentCamera

BallObject        = nil
PreviousBallPos   = nil
BallVelocity      = Vector3.zero
ParryCount        = 0
IsRunning         = true

---------------------------------------------------------------------------
-- 🔎 REMOTE FINDER
---------------------------------------------------------------------------
local ParryRemote = nil

local function FindParryRemote()
    local commonPaths = {
        ReplicatedStorage:FindFirstChild("Remotes"),
        ReplicatedStorage:FindFirstChild("Events"),
        ReplicatedStorage:FindFirstChild("Shared"),
        ReplicatedStorage,
    }
    for _, folder in ipairs(commonPaths) do
        if folder then
            for _, obj in ipairs(folder:GetDescendants()) do
                if obj:IsA("RemoteEvent") then
                    local name = obj.Name:lower()
                    if name:find("parry") or name:find("deflect") or name:find("hit")
                       or name:find("swing") or name:find("block") then
                        return obj
                    end
                end
            end
        end
    end
    return nil
end

ParryRemote = FindParryRemote()

-- / ─── 🪝 NAMECALL HOOK — intercepts remote if not found ─────────
local oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
    local method = getnamecallmethod()
    if not checkcaller() then
        if method == "FireServer" and not ParryRemote and typeof(self) == "Instance" then
            local name = tostring(self.Name):lower()
            if name:find("parry") or name:find("deflect") or name:find("block") then
                ParryRemote = self
            end
        end
    end
    return oldNamecall(self, ...)
end))

---------------------------------------------------------------------------
-- 🎯 FIRE PARRY — executes the parry
---------------------------------------------------------------------------
local function FireParry()
    if ParryRemote then
        pcall(function()
            if ParryRemote:IsA("RemoteEvent") then
                ParryRemote:FireServer()
            elseif ParryRemote:IsA("RemoteFunction") then
                ParryRemote:InvokeServer()
            end
        end)
    end

    -- Fallback: virtual click via firesignal or VIM
    local ok = pcall(function()
        local btn = LocalPlayer.PlayerGui.Hotbar.Block
        if btn and type(firesignal) == "function" then
            firesignal(btn.Activated)
        end
    end)

    if not ok then
        local VIM = game:GetService("VirtualInputManager")
        if VIM then
            pcall(function()
                VIM:SendMouseButtonEvent(
                    Camera.ViewportSize.X / 2,
                    Camera.ViewportSize.Y / 2,
                    0, true, game, 1
                )
                task.wait(0.04)
                VIM:SendMouseButtonEvent(
                    Camera.ViewportSize.X / 2,
                    Camera.ViewportSize.Y / 2,
                    0, false, game, 1
                )
            end)
        end
    end
end

---------------------------------------------------------------------------
-- ⚽ FIND BALL
---------------------------------------------------------------------------
local function FindBall()
    local ballFolder = Workspace:FindFirstChild("Balls")
                    or Workspace:FindFirstChild("Ball")
                    or Workspace:FindFirstChild("GameBalls")

    if ballFolder then
        for _, obj in ipairs(ballFolder:GetChildren()) do
            if obj:IsA("BasePart") then
                return obj
            end
            local sub = obj:FindFirstChildWhichIsA("BasePart")
            if sub then return sub end
        end
    end

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            local name = obj.Name:lower()
            if name:find("ball") and not name:find("player") then
                if obj:FindFirstChildWhichIsA("BodyVelocity")
                   or obj:FindFirstChildWhichIsA("LinearVelocity")
                   or obj:FindFirstChildWhichIsA("Attachment") then
                    return obj
                end
                return obj
            end
        end
    end

    return nil
end

---------------------------------------------------------------------------
-- 📐 PREDICTION ENGINE
---------------------------------------------------------------------------
local function GetBallETA(ball, character)
    if not ball or not character then return math.huge end

    local hrp = character:FindFirstChild("HumanoidRootPart")
    if not hrp then return math.huge end

    local ballPos = ball.Position
    local charPos = hrp.Position
    local distance = (ballPos - charPos).Magnitude

    if PreviousBallPos then
        BallVelocity = (ballPos - PreviousBallPos) / RunService.Heartbeat:Wait()
    end
    PreviousBallPos = ballPos

    local speed = BallVelocity.Magnitude
    if speed < 1 then return math.huge end

    local directionToBall = (charPos - ballPos).Unit
    local ballDirection = BallVelocity.Unit
    local dot = directionToBall:Dot(ballDirection)

    if dot < 0.3 then return math.huge end

    local eta = distance / speed
    return eta, distance
end

---------------------------------------------------------------------------
-- 🎯 TARGET DETECTION
---------------------------------------------------------------------------
local function GetTarget()
    if BallObject then
        local targetAttr = BallObject:GetAttribute("Target")
                        or BallObject:GetAttribute("target")
        if targetAttr then
            return Players:FindFirstChild(targetAttr)
        end
        local targetVal = BallObject:FindFirstChild("Target")
        if targetVal and targetVal:IsA("ObjectValue") and targetVal.Value then
            return targetVal.Value
        end
    end
    return nil
end

---------------------------------------------------------------------------
-- 🔄 MAIN LOOP
---------------------------------------------------------------------------
task.spawn(function()
    while IsRunning do
        task.wait(0.01)

        if CONFIG.AutoParry then
            local character = LocalPlayer.Character
            if character then
                local hrp = character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    BallObject = FindBall()
                    if BallObject then
                        local distance = (BallObject.Position - hrp.Position).Magnitude

                        local target = GetTarget()
                        local weAreTarget = (target == nil) or (target == LocalPlayer)
                            or (target:IsA("Player") and target == LocalPlayer)
                            or (target:IsA("Model") and target == character)

                        if weAreTarget or distance <= CONFIG.ParryDistance * 1.5 then
                            -- SPAM PARRY
                            if CONFIG.SpamParry and distance <= CONFIG.SpamDistance then
                                FireParry()
                                task.wait(CONFIG.SpamDelay)
                            elseif CONFIG.PredictionEnabled then
                                local eta, dist = GetBallETA(BallObject, character)
                                local triggerTime = CONFIG.PredictionFactor * 0.15
                                if eta <= triggerTime and dist <= CONFIG.ParryDistance then
                                    local delay = CONFIG.MinReactionTime +
                                        math.random() * (CONFIG.MaxReactionTime - CONFIG.MinReactionTime)
                                    task.wait(delay)
                                    FireParry()
                                    ParryCount = ParryCount + 1
                                end
                            else
                                if distance <= CONFIG.ParryDistance then
                                    local delay = CONFIG.MinReactionTime +
                                        math.random() * (CONFIG.MaxReactionTime - CONFIG.MinReactionTime)
                                    task.wait(delay)
                                    FireParry()
                                    ParryCount = ParryCount + 1
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end)

---------------------------------------------------------------------------
-- 🎨 UI SYSTEM
---------------------------------------------------------------------------
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "EagleHubX"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
if syn and syn.protect_gui then syn.protect_gui(ScreenGui) end
ScreenGui.Parent = game:GetService("CoreGui")

local COLORS = {
    Background   = Color3.fromRGB(15, 15, 25),
    TopBar       = Color3.fromRGB(85, 55, 255),
    Accent       = Color3.fromRGB(100, 70, 255),
    AccentGlow   = Color3.fromRGB(130, 100, 255),
    Text         = Color3.fromRGB(255, 255, 255),
    SubText      = Color3.fromRGB(180, 180, 200),
    Toggle_On    = Color3.fromRGB(85, 255, 130),
    Toggle_Off   = Color3.fromRGB(255, 70, 70),
    Section      = Color3.fromRGB(22, 22, 35),
    Border       = Color3.fromRGB(50, 50, 80),
}

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 420, 0, 520)
MainFrame.Position = UDim2.new(0.5, -210, 0.5, -260)
MainFrame.BackgroundColor3 = COLORS.Background
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.ClipsDescendants = true

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 10)
UICorner.Parent = MainFrame

local UIStroke = Instance.new("UIStroke")
UIStroke.Color = COLORS.Border
UIStroke.Thickness = 1.5
UIStroke.Parent = MainFrame

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 50)
TopBar.BackgroundColor3 = COLORS.TopBar
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 10)
TopCorner.Parent = TopBar

local TopFix = Instance.new("Frame")
TopFix.Size = UDim2.new(1, 0, 0, 15)
TopFix.Position = UDim2.new(0, 0, 1, -15)
TopFix.BackgroundColor3 = COLORS.TopBar
TopFix.BorderSizePixel = 0
TopFix.Parent = TopBar

local TopGradient = Instance.new("UIGradient")
TopGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(85, 55, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(130, 70, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(85, 55, 255)),
})
TopGradient.Parent = TopBar

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -20, 1, 0)
Title.Position = UDim2.new(0, 15, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "⚡ EAGLE HUB X — Blade Ball"
Title.TextColor3 = COLORS.Text
Title.TextSize = 18
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TopBar

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -20, 0, 20)
StatusLabel.Position = UDim2.new(0, 15, 0, 55)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "🟢 Active  |  Parries: 0  |  Remote: Searching..."
StatusLabel.TextColor3 = COLORS.SubText
StatusLabel.TextSize = 12
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.Parent = MainFrame

local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.Size = UDim2.new(1, -30, 1, -90)
ScrollFrame.Position = UDim2.new(0, 15, 0, 80)
ScrollFrame.BackgroundTransparency = 1
ScrollFrame.BorderSizePixel = 0
ScrollFrame.ScrollBarThickness = 3
ScrollFrame.ScrollBarImageColor3 = COLORS.Accent
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
ScrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
ScrollFrame.Parent = MainFrame

local ListLayout = Instance.new("UIListLayout")
ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
ListLayout.Padding = UDim.new(0, 8)
ListLayout.Parent = ScrollFrame

---------------------------------------------------------------------------
-- 🔘 UI BUILDERS
---------------------------------------------------------------------------
local function CreateSection(name)
    local section = Instance.new("TextLabel")
    section.Size = UDim2.new(1, 0, 0, 25)
    section.BackgroundTransparency = 1
    section.Text = "━━ " .. name .. " ━━"
    section.TextColor3 = COLORS.Accent
    section.TextSize = 13
    section.Font = Enum.Font.GothamBold
    section.Parent = ScrollFrame
    return section
end

local function CreateToggle(name, default, callback)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 38)
    holder.BackgroundColor3 = COLORS.Section
    holder.BorderSizePixel = 0
    holder.Parent = ScrollFrame

    local hCorner = Instance.new("UICorner")
    hCorner.CornerRadius = UDim.new(0, 8)
    hCorner.Parent = holder

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -70, 1, 0)
    label.Position = UDim2.new(0, 12, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = COLORS.Text
    label.TextSize = 14
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = holder

    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(0, 50, 0, 24)
    toggleBtn.Position = UDim2.new(1, -60, 0.5, -12)
    toggleBtn.BackgroundColor3 = default and COLORS.Toggle_On or COLORS.Toggle_Off
    toggleBtn.Text = default and "ON" or "OFF"
    toggleBtn.TextColor3 = COLORS.Text
    toggleBtn.TextSize = 12
    toggleBtn.Font = Enum.Font.GothamBold
    toggleBtn.BorderSizePixel = 0
    toggleBtn.Parent = holder

    local tCorner = Instance.new("UICorner")
    tCorner.CornerRadius = UDim.new(0, 6)
    tCorner.Parent = toggleBtn

    local state = default
    toggleBtn.MouseButton1Click:Connect(function()
        state = not state
        toggleBtn.BackgroundColor3 = state and COLORS.Toggle_On or COLORS.Toggle_Off
        toggleBtn.Text = state and "ON" or "OFF"
        callback(state)
    end)

    return holder, function() return state end
end

local function CreateSlider(name, min, max, default, callback)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 55)
    holder.BackgroundColor3 = COLORS.Section
    holder.BorderSizePixel = 0
    holder.Parent = ScrollFrame

    local hCorner = Instance.new("UICorner")
    hCorner.CornerRadius = UDim.new(0, 8)
    hCorner.Parent = holder

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -70, 0, 20)
    label.Position = UDim2.new(0, 12, 0, 4)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = COLORS.Text
    label.TextSize = 13
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = holder

    local valueLabel = Instance.new("TextLabel")
    valueLabel.Size = UDim2.new(0, 50, 0, 20)
    valueLabel.Position = UDim2.new(1, -62, 0, 4)
    valueLabel.BackgroundTransparency = 1
    valueLabel.Text = tostring(default)
    valueLabel.TextColor3 = COLORS.AccentGlow
    valueLabel.TextSize = 13
    valueLabel.Font = Enum.Font.GothamBold
    valueLabel.Parent = holder

    local sliderBg = Instance.new("Frame")
    sliderBg.Size = UDim2.new(1, -24, 0, 8)
    sliderBg.Position = UDim2.new(0, 12, 0, 34)
    sliderBg.BackgroundColor3 = COLORS.Border
    sliderBg.BorderSizePixel = 0
    sliderBg.Parent = holder

    local sBgCorner = Instance.new("UICorner")
    sBgCorner.CornerRadius = UDim.new(0, 4)
    sBgCorner.Parent = sliderBg

    local fillPct = (default - min) / (max - min)

    local sliderFill = Instance.new("Frame")
    sliderFill.Size = UDim2.new(fillPct, 0, 1, 0)
    sliderFill.BackgroundColor3 = COLORS.Accent
    sliderFill.BorderSizePixel = 0
    sliderFill.Parent = sliderBg

    local sFillCorner = Instance.new("UICorner")
    sFillCorner.CornerRadius = UDim.new(0, 4)
    sFillCorner.Parent = sliderFill

    local dragging = false

    sliderBg.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
            local absPos = sliderBg.AbsolutePosition.X
            local absSize = sliderBg.AbsoluteSize.X
            local mouseX = input.Position.X
            local pct = math.clamp((mouseX - absPos) / absSize, 0, 1)

            sliderFill.Size = UDim2.new(pct, 0, 1, 0)
            local value = math.floor(min + (max - min) * pct * 100) / 100
            valueLabel.Text = tostring(value)
            callback(value)
        end
    end)

    return holder
end

---------------------------------------------------------------------------
-- 🎛️ BUILD UI ELEMENTS
---------------------------------------------------------------------------
CreateSection("⚔️ AUTO PARRY")

CreateToggle("Auto Parry", CONFIG.AutoParry, function(v) CONFIG.AutoParry = v end)
CreateToggle("Prediction Mode", CONFIG.PredictionEnabled, function(v) CONFIG.PredictionEnabled = v end)
CreateToggle("Spam Parry (Close Range)", CONFIG.SpamParry, function(v) CONFIG.SpamParry = v end)

CreateSlider("Parry Distance", 5, 35, CONFIG.ParryDistance, function(v) CONFIG.ParryDistance = v end)
CreateSlider("Spam Distance", 3, 20, CONFIG.SpamDistance, function(v) CONFIG.SpamDistance = v end)
CreateSlider("Prediction Factor", 0.5, 1.0, CONFIG.PredictionFactor, function(v) CONFIG.PredictionFactor = v end)
CreateSlider("Min Reaction (s)", 0.01, 0.15, CONFIG.MinReactionTime, function(v) CONFIG.MinReactionTime = v end)
CreateSlider("Max Reaction (s)", 0.03, 0.2, CONFIG.MaxReactionTime, function(v) CONFIG.MaxReactionTime = v end)

CreateSection("👁️ VISUALS")

CreateToggle("Ball ESP", CONFIG.BallESP, function(v) CONFIG.BallESP = v end)
CreateToggle("Distance Indicator", CONFIG.DistanceESP, function(v) CONFIG.DistanceESP = v end)
CreateToggle("Target Highlight", CONFIG.TargetHighlight, function(v) CONFIG.TargetHighlight = v end)

---------------------------------------------------------------------------
-- 🌐 BALL ESP
---------------------------------------------------------------------------
local BallCircle = Drawing.new("Circle")
BallCircle.Color = Color3.fromRGB(255, 85, 85)
BallCircle.Thickness = 2
BallCircle.Filled = false
BallCircle.Radius = 20
BallCircle.Visible = false

local BallText = Drawing.new("Text")
BallText.Color = Color3.fromRGB(255, 255, 255)
BallText.Size = 16
BallText.Center = true
BallText.Outline = true
BallText.Visible = false

RunService.RenderStepped:Connect(function()
    if BallObject and CONFIG.BallESP then
        local pos, onScreen = Camera:WorldToViewportPoint(BallObject.Position)
        if onScreen then
            BallCircle.Position = Vector2.new(pos.X, pos.Y)
            BallCircle.Visible = true

            if CONFIG.DistanceESP then
                local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                local dist = hrp and math.floor((hrp.Position - BallObject.Position).Magnitude) or 0
                BallText.Position = Vector2.new(pos.X, pos.Y + 28)
                BallText.Text = "⚡ " .. tostring(dist) .. " studs"
                BallText.Visible = true
            else
                BallText.Visible = false
            end
        else
            BallCircle.Visible = false
            BallText.Visible = false
        end
    else
        BallCircle.Visible = false
        BallText.Visible = false
    end

    local remoteStatus = ParryRemote and ("✅ " .. ParryRemote.Name) or "🔍 Searching..."
    local activeStatus = CONFIG.AutoParry and "🟢 Active" or "🔴 Paused"
    StatusLabel.Text = activeStatus .. "  |  Parries: " .. ParryCount .. "  |  Remote: " .. remoteStatus
end)

---------------------------------------------------------------------------
-- 🎹 TOGGLE KEY
---------------------------------------------------------------------------
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == CONFIG.ToggleKey then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

---------------------------------------------------------------------------
-- 🔄 BALL WATCHER
---------------------------------------------------------------------------
task.spawn(function()
    while IsRunning do
        if not BallObject or not BallObject.Parent then
            BallObject = FindBall()
            PreviousBallPos = nil
        end
        task.wait(0.5)
    end
end)

---------------------------------------------------------------------------
-- 🧹 CLEANUP
---------------------------------------------------------------------------
local function Cleanup()
    IsRunning = false
    pcall(function() BallCircle:Remove() end)
    pcall(function() BallText:Remove() end)
    pcall(function() ScreenGui:Destroy() end)
end

-- Bind cleanup via _G
_G.__EAGLE_DESTROY = Cleanup

game:GetService("CoreGui").ChildRemoved:Connect(function(child)
    if child == ScreenGui then Cleanup() end
end)

---------------------------------------------------------------------------
-- ✅ LOADED
---------------------------------------------------------------------------
print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
print("  ⚡ EAGLE HUB X — Blade Ball Loaded!")
print("  🎯 Auto Parry: ON")
print("  🪝 Remote Hook: ACTIVE")
print("  🎹 Toggle UI: Right Control")
print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
