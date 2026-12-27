-- GODNODE // AERO — uçma, blok/oyuncu itme, anti-kick
-- Delta / Roblox Luau. UI yok, tuşlarla çalışır.
-- Tuşlar: F = Fly | G = Push (blok/oyuncu iter) | R = Noclip | T = Speed | RightShift = Anti-Kick aç/kapa

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace        = game:GetService("Workspace")
local LocalPlayer      = Players.LocalPlayer
local Camera           = Workspace.CurrentCamera

local state = {
    fly        = false,
    noclip     = false,
    speed      = false,
    antiKick   = true,
    flySpeed   = 75,
    walkSpeed  = 90,
    pushRange  = 30,
    pushForce  = 800,
    flyBV      = nil,
    flyBG      = nil,
}

-- ====================== ANTI-KICK ======================

local hookmetamethod    = hookmetamethod or (syn and syn.hookmetamethod)
local getnamecallmethod = getnamecallmethod or (syn and syn.getnamecallmethod)

if hookmetamethod and getnamecallmethod then
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
        if state.antiKick and getnamecallmethod() == "Kick" and self == LocalPlayer then
            return
        end
        return oldNamecall(self, ...)
    end)
end

-- ====================== YARDIMCILAR ======================

local function getChar() return LocalPlayer.Character end
local function getHRP()
    local c = getChar()
    return c and c:FindFirstChild("HumanoidRootPart")
end
local function getHum()
    local c = getChar()
    return c and c:FindFirstChildOfClass("Humanoid")
end

-- ====================== FLY ======================

local function stopFly()
    if state.flyBV then state.flyBV:Destroy(); state.flyBV = nil end
    if state.flyBG then state.flyBG:Destroy(); state.flyBG = nil end
    local hum = getHum()
    if hum then pcall(function() hum.PlatformStand = false end) end
end

local function startFly()
    local hrp, hum = getHRP(), getHum()
    if not hrp or not hum then return end
    stopFly()
    hum.PlatformStand = true

    local bv = Instance.new("BodyVelocity")
    bv.Name = "AeroFlyBV"
    bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
    bv.P = 1e5
    bv.Velocity = Vector3.zero
    bv.Parent = hrp

    local bg = Instance.new("BodyGyro")
    bg.Name = "AeroFlyBG"
    bg.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
    bg.P = 1e5
    bg.D = 1e5
    bg.Parent = hrp

    state.flyBV, state.flyBG = bv, bg
end

RunService.RenderStepped:Connect(function()
    if not state.fly then return end
    local hrp = getHRP()
    if not hrp or not state.flyBV or not state.flyBG then return end

    local dir = Vector3.zero
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += Camera.CFrame.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= Camera.CFrame.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= Camera.CFrame.RightVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += Camera.CFrame.RightVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir -= Vector3.new(0, 1, 0) end
    if dir.Magnitude > 0 then dir = dir.Unit end

    state.flyBV.Velocity = dir * state.flySpeed
    state.flyBG.CFrame = Camera.CFrame
end)

-- ====================== PUSH (BLOK / OYUNCU İTME) ======================

local function pushTarget(targetPart, fromPart)
    if not targetPart or not fromPart then return end

    local origin = fromPart.Position
    local targetPos = targetPart.Position
    local dir = targetPos - origin
    if dir.Magnitude < 0.1 then
        dir = Vector3.new(math.random(-1, 1), 0.5, math.random(-1, 1))
    end
    dir = dir.Unit

    -- BodyVelocity ile it
    local bv = Instance.new("BodyVelocity")
    bv.Name = "AeroPush"
    bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
    bv.P = 1e5
    bv.Velocity = dir * state.pushForce + Vector3.new(0, state.pushForce * 0.35, 0)
    bv.Parent = targetPart

    -- Ani velocity de bas
    pcall(function()
        targetPart.AssemblyLinearVelocity = dir * state.pushForce + Vector3.new(0, 300, 0)
    end)

    task.delay(0.25, function()
        if bv and bv.Parent then bv:Destroy() end
    end)
end

local function doPush()
    local hrp = getHRP()
    if not hrp then return end

    local pushedPlayers = 0
    local pushedParts = 0

    -- 1) Yakındaki oyuncuları it
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local tHRP = plr.Character:FindFirstChild("HumanoidRootPart")
            if tHRP then
                local dist = (tHRP.Position - hrp.Position).Magnitude
                if dist <= state.pushRange then
                    pushTarget(tHRP, hrp)
                    pushedPlayers += 1
                end
            end
        end
    end

    -- 2) Yakındaki unanchored parçaları (blok/kutu) it
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("BasePart") and not d.Anchored and d ~= hrp then
            local dist = (d.Position - hrp.Position).Magnitude
            if dist <= state.pushRange and dist > 0.5 then
                -- kendi karakterinin parçası değilse
                local char = getChar()
                if not (char and d:IsDescendantOf(char)) then
                    pushTarget(d, hrp)
                    pushedParts += 1
                    if pushedParts >= 40 then break end -- performans sınırı
                end
            end
        end
    end

    -- geri bildirim yok (görsel istenmedi)
end

-- ====================== NOCLIP ======================

RunService.Stepped:Connect(function()
    if not state.noclip then return end
    local char = getChar()
    if not char then return end
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") then d.CanCollide = false end
    end
end)

-- ====================== SPEED ======================

RunService.Heartbeat:Connect(function()
    if not state.speed then return end
    local hum = getHum()
    if hum then hum.WalkSpeed = state.walkSpeed end
end)

-- ====================== RESPAWN ======================

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.3)
    if state.fly then
        state.fly = false
        stopFly()
    end
end)

-- ====================== TUŞLAR ======================

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    local k = input.KeyCode

    if k == Enum.KeyCode.F then
        state.fly = not state.fly
        if state.fly then startFly() else stopFly() end
    elseif k == Enum.KeyCode.G then
        doPush()
    elseif k == Enum.KeyCode.R then
        state.noclip = not state.noclip
        if not state.noclip then
            local char = getChar()
            if char then
                for _, d in ipairs(char:GetDescendants()) do
                    if d:IsA("BasePart") then d.CanCollide = true end
                end
            end
        end
    elseif k == Enum.KeyCode.T then
        state.speed = not state.speed
        if not state.speed then
            local hum = getHum()
            if hum then hum.WalkSpeed = 16 end
        end
    elseif k == Enum.KeyCode.RightShift then
        state.antiKick = not state.antiKick
    end
end)

getgenv().Aero = {
    state = state,
    fly = function(v)
        state.fly = v and true or false
        if state.fly then startFly() else stopFly() end
    end,
    push = doPush,
    setAntiKick = function(v) state.antiKick = v and true or false end,
}