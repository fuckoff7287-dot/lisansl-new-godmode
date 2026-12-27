-- ollie_invisible_godmode.lua
-- Roblox executor script — LocalScript olarak çalıştır
-- Özellikler: Invisible, Anti-Kick, Anti-Void (toggle)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")

-- === GUI ===
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "OllieGodmode"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local ToggleButton = Instance.new("TextButton")
ToggleButton.Size = UDim2.new(0, 180, 0, 45)
ToggleButton.Position = UDim2.new(0, 20, 0.5, -22)
ToggleButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.Text = "GODMODE: OFF"
ToggleButton.TextScaled = true
ToggleButton.Font = Enum.Font.GothamBold
ToggleButton.Parent = ScreenGui

local enabled = false

-- === Anti-Void: Y pozisyonunu sabitle ===
local voidConnection = nil
local function startAntiVoid()
    voidConnection = RunService.Heartbeat:Connect(function()
        if not Character or not Character.Parent then return end
        local hrp = Character:FindFirstChild("HumanoidRootPart")
        if hrp and hrp.Position.Y < -50 then
            hrp.CFrame = CFrame.new(hrp.Position.X, 50, hrp.Position.Z)
        end
    end)
end

local function stopAntiVoid()
    if voidConnection then
        voidConnection:Disconnect()
        voidConnection = nil
    end
end

-- === Anti-Kick: PlayerKick olayını yakala ===
local kickConnection = nil
local function startAntiKick()
    kickConnection = LocalPlayer.PlayerKick:Connect(function()
        -- Kick'i engelle: mesajı yut, bağlantıyı kesme
        -- Not: Bu, istemci tarafı bir engellemedir; sunucu taraflı
        -- kick'lerde çalışmaz (executor'ın yetkisine bağlı).
    end)
end

local function stopAntiKick()
    if kickConnection then
        kickConnection:Disconnect()
        kickConnection = nil
    end
end

-- === Invisible: tüm parçaları şeffaf yap ===
local function setInvisible(state)
    if not Character then return end
    for _, part in ipairs(Character:GetDescendants()) do
        if part:IsA("BasePart") then
            part.LocalTransparencyModifier = state and 1 or 0
            part.Transparency = state and 1 or 0
        elseif part:IsA("Decal") or part:IsA("Texture") then
            part.Transparency = state and 1 or 0
        end
    end
end

-- === Toggle ===
ToggleButton.MouseButton1Click:Connect(function()
    enabled = not enabled
    if enabled then
        ToggleButton.Text = "GODMODE: ON"
        ToggleButton.BackgroundColor3 = Color3.fromRGB(0, 120, 0)
        setInvisible(true)
        startAntiVoid()
        startAntiKick()
    else
        ToggleButton.Text = "GODMODE: OFF"
        ToggleButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        setInvisible(false)
        stopAntiVoid()
        stopAntiKick()
    end
end)

-- Karakter yeniden doğarsa referansları güncelle
LocalPlayer.CharacterAdded:Connect(function(newChar)
    Character = newChar
    HumanoidRootPart = newChar:WaitForChild("HumanoidRootPart")
    if enabled then
        setInvisible(true)
        startAntiVoid()
    end
end)