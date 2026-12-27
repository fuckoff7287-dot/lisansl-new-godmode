-- GODNODE // ANTI-KICK — ON/OFF butonlu
-- Delta / Roblox Luau.
-- Yöntem: hookmetamethod __namecall üzerinden LocalPlayer:Kick() yutulur.

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer      = Players.LocalPlayer

local state = {
    enabled = true,
    blocked = 0,
}

local hookmetamethod    = hookmetamethod or (syn and syn.hookmetamethod)
local getnamecallmethod = getnamecallmethod or (syn and syn.getnamecallmethod)

-- ====================== HOOK ======================

local installed = false

local function installHook()
    if installed or not hookmetamethod or not getnamecallmethod then return end
    installed = true

    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
        if state.enabled and getnamecallmethod() == "Kick" then
            if self == LocalPlayer then
                state.blocked += 1
                return
            end
        end
        return oldNamecall(self, ...)
    end)
end

installHook()

-- ====================== UI ======================

local pg = LocalPlayer:WaitForChild("PlayerGui")
local old = pg:FindFirstChild("AntiKickUI")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "AntiKickUI"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.IgnoreGuiInset = true
gui.Parent = pg
if syn and syn.protect_gui then pcall(function() syn.protect_gui(gui) end) end

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.Size = UDim2.new(0, 240, 0, 140)
panel.Position = UDim2.new(0, 20, 0, 90)
panel.BackgroundColor3 = Color3.fromRGB(10, 12, 18)
panel.BorderSizePixel = 0
panel.Active = true
panel.ClipsDescendants = true
panel.Parent = gui

local pc = Instance.new("UICorner"); pc.CornerRadius = UDim.new(0, 14); pc.Parent = panel
local ps = Instance.new("UIStroke")
ps.Color = Color3.fromRGB(120, 220, 255)
ps.Thickness = 1.5
ps.Transparency = 0.25
ps.Parent = panel

local grad = Instance.new("UIGradient")
grad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 36, 52)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(6, 8, 14)),
})
grad.Rotation = 90
grad.Parent = panel

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 40)
header.BackgroundTransparency = 1
header.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -60, 0, 20)
title.Position = UDim2.new(0, 14, 0, 6)
title.BackgroundTransparency = 1
title.Text = "ANTI-KICK"
title.TextColor3 = Color3.fromRGB(120, 220, 255)
title.Font = Enum.Font.GothamBlack
title.TextSize = 16
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local sub = Instance.new("TextLabel")
sub.Size = UDim2.new(1, -60, 0, 12)
sub.Position = UDim2.new(0, 14, 0, 24)
sub.BackgroundTransparency = 1
sub.Text = "player kick block"
sub.TextColor3 = Color3.fromRGB(140, 160, 180)
sub.Font = Enum.Font.Gotham
sub.TextSize = 9
sub.TextXAlignment = Enum.TextXAlignment.Left
sub.Parent = header

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 28, 0, 28)
minBtn.Position = UDim2.new(1, -38, 0, 6)
minBtn.BackgroundColor3 = Color3.fromRGB(24, 32, 46)
minBtn.Text = "—"
minBtn.TextColor3 = Color3.fromRGB(120, 220, 255)
minBtn.Font = Enum.Font.GothamBlack
minBtn.TextSize = 16
minBtn.AutoButtonColor = false
minBtn.Parent = header
local mbc = Instance.new("UICorner"); mbc.CornerRadius = UDim.new(0, 8); mbc.Parent = minBtn

-- sürükleme
local dragging, dragStart, startPos
header.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = i.Position
        startPos = panel.Position
        i.Changed:Connect(function()
            if i.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement
        or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dragStart
        panel.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + d.X,
            startPos.Y.Scale, startPos.Y.Offset + d.Y
        )
    end
end)

-- Toggle
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(1, -24, 0, 50)
toggleBtn.Position = UDim2.new(0, 12, 0, 46)
toggleBtn.BackgroundColor3 = Color3.fromRGB(30, 150, 90)
toggleBtn.Text = "AÇIK"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Font = Enum.Font.GothamBlack
toggleBtn.TextSize = 18
toggleBtn.AutoButtonColor = false
toggleBtn.Parent = panel

local tbc = Instance.new("UICorner"); tbc.CornerRadius = UDim.new(0, 12); tbc.Parent = toggleBtn
local tbs = Instance.new("UIStroke")
tbs.Color = Color3.fromRGB(140, 255, 190)
tbs.Thickness = 1.4
tbs.Transparency = 0.35
tbs.Parent = toggleBtn

-- Block sayacı
local countLabel = Instance.new("TextLabel")
countLabel.Size = UDim2.new(1, -24, 0, 16)
countLabel.Position = UDim2.new(0, 12, 0, 104)
countLabel.BackgroundTransparency = 1
countLabel.Text = "Engellenen kick: 0"
countLabel.TextColor3 = Color3.fromRGB(200, 220, 240)
countLabel.Font = Enum.Font.Gotham
countLabel.TextSize = 10
countLabel.TextXAlignment = Enum.TextXAlignment.Left
countLabel.Parent = panel

-- Mini
local mini = Instance.new("TextButton")
mini.Size = UDim2.new(0, 50, 0, 50)
mini.Position = UDim2.new(0, 20, 0, 90)
mini.BackgroundColor3 = Color3.fromRGB(10, 12, 18)
mini.Text = "K"
mini.TextColor3 = Color3.fromRGB(120, 220, 255)
mini.Font = Enum.Font.GothamBlack
mini.TextSize = 22
mini.Visible = false
mini.Parent = gui
local minc = Instance.new("UICorner"); minc.CornerRadius = UDim.new(1, 0); minc.Parent = mini
local mins = Instance.new("UIStroke"); mins.Color = Color3.fromRGB(120, 220, 255); mins.Thickness = 1.5; mins.Parent = mini

local function refresh()
    if state.enabled then
        toggleBtn.Text = "AÇIK"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(30, 150, 90)
        tbs.Color = Color3.fromRGB(140, 255, 190)
        countLabel.TextColor3 = Color3.fromRGB(140, 255, 180)
    else
        toggleBtn.Text = "KAPALI"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(170, 25, 40)
        tbs.Color = Color3.fromRGB(255, 120, 120)
        countLabel.TextColor3 = Color3.fromRGB(190, 190, 210)
    end
    countLabel.Text = "Engellenen kick: " .. tostring(state.blocked)
end

toggleBtn.MouseButton1Click:Connect(function()
    state.enabled = not state.enabled
    refresh()
end)

minBtn.MouseButton1Click:Connect(function()
    panel.Visible = false
    mini.Visible = true
end)

mini.MouseButton1Click:Connect(function()
    panel.Visible = true
    mini.Visible = false
end)

task.spawn(function()
    while true do
        task.wait(0.3)
        countLabel.Text = "Engellenen kick: " .. tostring(state.blocked)
    end
end)

refresh()

getgenv().AntiKick = {
    state = state,
    set = function(v)
        state.enabled = v and true or false
        refresh()
    end,
}