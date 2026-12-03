-- ============================================
-- WEBS_MY MULTI-CHEAT v4.0 (Rayfield) by Webs_My
-- ============================================

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local VirtualUser = game:GetService("VirtualUser")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

local Window = Rayfield:CreateWindow({
    Name = "Webs_My v4",
    LoadingTitle = "Загрузка...",
    LoadingSubtitle = "by Webs_My",
    ConfigurationSaving = { Enabled = false }
})

-- ============================================
-- HUD (Координаты, FPS, Ping)
-- ============================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = game.CoreGui
ScreenGui.Name = "WebsHUD"
ScreenGui.ResetOnSpawn = false

local HudFrame = Instance.new("Frame")
HudFrame.Size = UDim2.new(0, 260, 0, 56)
HudFrame.Position = UDim2.new(0, 10, 0, 40)
HudFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
HudFrame.BackgroundTransparency = 0.25
HudFrame.BorderSizePixel = 0
HudFrame.Parent = ScreenGui
Instance.new("UICorner", HudFrame).CornerRadius = UDim.new(0, 8)

local CoordsText = Instance.new("TextLabel")
CoordsText.Size = UDim2.new(1, 0, 0.6, 0)
CoordsText.BackgroundTransparency = 1
CoordsText.TextColor3 = Color3.fromRGB(0, 255, 120)
CoordsText.Font = Enum.Font.Code
CoordsText.TextSize = 14
CoordsText.Text = "X: 0  Y: 0  Z: 0"
CoordsText.Parent = HudFrame

local FpsText = Instance.new("TextLabel")
FpsText.Size = UDim2.new(1, 0, 0.4, 0)
FpsText.Position = UDim2.new(0, 0, 0.6, 0)
FpsText.BackgroundTransparency = 1
FpsText.TextColor3 = Color3.fromRGB(255, 200, 60)
FpsText.Font = Enum.Font.Code
FpsText.TextSize = 13
FpsText.Text = "FPS: —  Ping: —"
FpsText.Parent = HudFrame

local fpsCount, fpsTime = 0, tick()
task.spawn(function()
    while task.wait(0.1) do
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            local p = char.HumanoidRootPart.Position
            CoordsText.Text = "X: " .. math.floor(p.X) .. "  Y: " .. math.floor(p.Y) .. "  Z: " .. math.floor(p.Z)
        end
        fpsCount = fpsCount + 1
        if tick() - fpsTime >= 1 then
            local ping = "—"
            pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
            FpsText.Text = "FPS: " .. fpsCount .. "  Ping: " .. ping
            fpsCount, fpsTime = 0, tick()
        end
    end
end)
RunService.RenderStepped:Connect(function() fpsCount = fpsCount + 1 end)

-- ============================================
-- ВКЛАДКА MAIN
-- ============================================
local MainTab = Window:CreateTab("Main", 4483362458)
MainTab:CreateSection("Персонаж")

local walkSpeed = 16
local jumpPower = 50
local spinEnabled = false
local spinSpeed = 360
local rgbEnabled = false

local function applyStats(char)
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = walkSpeed
        hum.UseJumpPower = true
        hum.JumpPower = jumpPower
    end
end

MainTab:CreateSlider({ Name = "Скорость (WalkSpeed)", Range = {16, 1000}, Increment = 1, CurrentValue = 16,
    Callback = function(v) walkSpeed = v; applyStats(LocalPlayer.Character) end })

MainTab:CreateSlider({ Name = "Высота прыжка", Range = {50, 5000}, Increment = 5, CurrentValue = 50,
    Callback = function(v) jumpPower = v; applyStats(LocalPlayer.Character) end })

MainTab:CreateSection("Spin")
MainTab:CreateSlider({ Name = "Скорость вращения (°/сек)", Range = {0, 50000}, Increment = 100, CurrentValue = 360,
    Callback = function(v) spinSpeed = v end })
MainTab:CreateButton({ Name = "🌀 360°/сек", Callback = function() spinSpeed = 360 end })
MainTab:CreateButton({ Name = "🌀 3600°/сек", Callback = function() spinSpeed = 3600 end })
MainTab:CreateToggle({ Name = "Spin (себя)", CurrentValue = false, Callback = function(s) spinEnabled = s end })

RunService.Heartbeat:Connect(function(dt)
    if not spinEnabled then return end
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(spinSpeed) * dt, 0)
end)

MainTab:CreateSection("RGB")
MainTab:CreateToggle({ Name = "RGB (радуга)", CurrentValue = false, Callback = function(s) rgbEnabled = s end })

task.spawn(function()
    while task.wait(0.05) do
        if rgbEnabled then
            local char = LocalPlayer.Character
            if char then
                local col = Color3.fromHSV(tick() % 1, 1, 1)
                for _, obj in pairs(char:GetDescendants()) do
                    if obj:IsA("BasePart") then obj.Color = col end
                end
            end
        end
    end
end)

MainTab:CreateSection("Система")
MainTab:CreateButton({
    Name = "🛑 ЗАКРЫТЬ СКРИПТ",
    Callback = function()
        ScreenGui:Destroy()
        Window:Destroy()
    end
})

-- ============================================
-- ВКЛАДКА MOVEMENT
-- ============================================
local MoveTab = Window:CreateTab("Movement", 4483362458)
MoveTab:CreateSection("Noclip")
local noclipEnabled = false
MoveTab:CreateToggle({ Name = "Noclip", CurrentValue = false,
    Callback = function(state)
        noclipEnabled = state
        local char = LocalPlayer.Character
        if char and not state then
            for _, obj in pairs(char:GetDescendants()) do
                if obj:IsA("BasePart") then obj.CanCollide = true end
            end
        end
    end })

RunService.Stepped:Connect(function()
    if not noclipEnabled then return end
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    for _, obj in pairs(char:GetDescendants()) do
        if obj:IsA("BasePart") and obj ~= hrp then obj.CanCollide = false end
    end
end)

MoveTab:CreateSection("Полёт")
local flyEnabled = false
local flySpeed = 50
local flyBV = nil
local currentVel = Vector3.new(0, 0, 0)

MoveTab:CreateSlider({ Name = "Скорость полёта", Range = {10, 500}, Increment = 5, CurrentValue = 50,
    Callback = function(v) flySpeed = v end })

local function cleanupFly()
    if flyBV then flyBV:Destroy() flyBV = nil end
    local char = LocalPlayer.Character
    if char then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then
            local bv = hrp:FindFirstChild("FlyBV")
            if bv then bv:Destroy() end
        end
    end
    currentVel = Vector3.new(0, 0, 0)
end

MoveTab:CreateToggle({ Name = "Полёт (Fly)", CurrentValue = false,
    Callback = function(state)
        flyEnabled = state
        if state then
            local char = LocalPlayer.Character
            if not char then return end
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            currentVel = Vector3.new(0, 0, 0)
            flyBV = Instance.new("BodyVelocity")
            flyBV.Name = "FlyBV"
            flyBV.MaxForce = Vector3.new(1e6, 1e6, 1e6)
            flyBV.Velocity = Vector3.new(0, 0, 0)
            flyBV.Parent = hrp
        else cleanupFly() end
    end })

RunService.RenderStepped:Connect(function(dt)
    if not flyEnabled then return end
    local cam = workspace.CurrentCamera
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    if not flyBV or not flyBV.Parent then
        flyBV = Instance.new("BodyVelocity")
        flyBV.Name = "FlyBV"
        flyBV.MaxForce = Vector3.new(1e6, 1e6, 1e6)
        flyBV.Parent = hrp
    end
    local move = hum and hum.MoveDirection or Vector3.new(0, 0, 0)
    local camCF = cam.CFrame
    local camLook = camCF.LookVector
    local camRight = camCF.RightVector
    local camForwardFlat = Vector3.new(camLook.X, 0, camLook.Z)
    if camForwardFlat.Magnitude > 0.01 then camForwardFlat = camForwardFlat.Unit end
    local rightInput = move:Dot(camRight)
    local forwardInput = move:Dot(camForwardFlat)
    local targetVel = camLook * forwardInput + camRight * rightInput
    if targetVel.Magnitude > 0.01 then targetVel = targetVel.Unit * flySpeed
    else targetVel = Vector3.new(0, 0, 0) end
    currentVel = currentVel:Lerp(targetVel, math.clamp(dt * 8, 0, 1))
    flyBV.Velocity = currentVel
end)

-- Gravity
MoveTab:CreateSection("Гравитация")
MoveTab:CreateSlider({ Name = "Гравитация", Range = {0, 200}, Increment = 1, CurrentValue = workspace.Gravity,
    Callback = function(v) workspace.Gravity = v end })
MoveTab:CreateButton({ Name = "Стандарт (196)", Callback = function() workspace.Gravity = 196 end })

-- ============================================
-- ВКЛАДКА ESP
-- ============================================
local EspTab = Window:CreateTab("ESP", 4483362458)
EspTab:CreateSection("ESP")

local espBox = false
local espName = false
local espTracer = false
local espBoxSize = 3
local espObjects = {}
local tracerLines = {}

local function clearESP(plr)
    if espObjects[plr] then
        for _, obj in pairs(espObjects[plr]) do if obj then obj:Destroy() end end
        espObjects[plr] = nil
    end
    if tracerLines[plr] then
        pcall(function() tracerLines[plr]:Remove() end)
        tracerLines[plr] = nil
    end
end

local function createESP(plr)
    clearESP(plr)
    espObjects[plr] = {}
    local char = plr.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    if espBox then
        local box = Instance.new("BoxHandleAdornment")
        box.Name = "ESP_Box"
        box.Size = Vector3.new(espBoxSize, espBoxSize*1.8, espBoxSize)
        box.Adornee = hrp
        box.AlwaysOnTop = true
        box.ZIndex = 5
        box.Transparency = 0.5
        box.Color3 = Color3.fromRGB(255, 0, 0)
        box.Parent = hrp
        table.insert(espObjects[plr], box)
    end
    if espName then
        local bg = Instance.new("BillboardGui")
        bg.Name = "ESP_Name"
        bg.Size = UDim2.new(0, 100, 0, 20)
        bg.StudsOffset = Vector3.new(0, 3, 0)
        bg.AlwaysOnTop = true
        bg.Adornee = hrp
        bg.Parent = hrp
        local txt = Instance.new("TextLabel")
        txt.Size = UDim2.new(1, 0, 1, 0)
        txt.BackgroundTransparency = 1
        txt.Text = plr.Name
        txt.TextColor3 = Color3.fromRGB(255, 255, 255)
        txt.TextStrokeTransparency = 0
        txt.Font = Enum.Font.SourceSansBold
        txt.TextSize = 14
        txt.Parent = bg
        table.insert(espObjects[plr], bg)
    end
end

local function updateAllESP()
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then createESP(plr) end
    end
end

RunService.RenderStepped:Connect(function()
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            if espTracer and Drawing then
                if not tracerLines[plr] then
                    local line = Drawing.new("Line")
                    line.Thickness = 2
                    line.Color = Color3.fromRGB(255, 255, 0)
                    line.Transparency = 1
                    line.Visible = false
                    tracerLines[plr] = line
                end
                local line = tracerLines[plr]
                local char = plr.Character
                if char and char:FindFirstChild("HumanoidRootPart") then
                    local cam = workspace.CurrentCamera
                    local pos, onScreen = cam:WorldToViewportPoint(char.HumanoidRootPart.Position)
                    if onScreen then
                        line.From = Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y)
                        line.To = Vector2.new(pos.X, pos.Y)
                        line.Visible = true
                    else
                        line.Visible = false
                    end
                else
                    line.Visible = false
                end
            elseif tracerLines[plr] then
                pcall(function() tracerLines[plr]:Remove() end)
                tracerLines[plr] = nil
            end
        end
    end
end)

EspTab:CreateToggle({ Name = "ESP: Бокс", CurrentValue = false, Callback = function(s) espBox = s; updateAllESP() end })
EspTab:CreateToggle({ Name = "ESP: Ники", CurrentValue = false, Callback = function(s) espName = s; updateAllESP() end })
EspTab:CreateToggle({ Name = "ESP: Трейсер", CurrentValue = false, Callback = function(s) espTracer = s end })
EspTab:CreateSlider({ Name = "Размер бокса", Range = {1, 10}, Increment = 0.5, CurrentValue = 3, Callback = function(v) espBoxSize = v; updateAllESP() end })

Players.PlayerAdded:Connect(function(plr) task.wait(1); createESP(plr) end)
Players.PlayerRemoving:Connect(function(plr) clearESP(plr) end)

-- ============================================
-- ВКЛАДКА AIMBOT
-- ============================================
local AimTab = Window:CreateTab("Aimbot", 4483362458)
AimTab:CreateSection("Aimbot")

local aimEnabled = false
local aimFOV = 300
local aimRange = 500
local aimSmooth = 0.3
local aimPart = "Head"

AimTab:CreateToggle({ Name = "Aimbot (камера)", CurrentValue = false, Callback = function(s) aimEnabled = s end })
AimTab:CreateSlider({ Name = "FOV", Range = {50, 1500}, Increment = 10, CurrentValue = 300, Callback = function(v) aimFOV = v end })
AimTab:CreateSlider({ Name = "Плавность", Range = {0.02, 1}, Increment = 0.02, CurrentValue = 0.3, Callback = function(v) aimSmooth = v end })
AimTab:CreateDropdown({ Name = "Часть тела", Options = {"Head","HumanoidRootPart","UpperTorso","LowerTorso"}, CurrentOption = {"Head"},
    Callback = function(opt) aimPart = opt[1] end })

local function getClosestTarget()
    local cam = workspace.CurrentCamera
    local camPos = cam.CFrame.Position
    local center = Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)
    local closest, closestScore = nil, aimFOV
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                local part = plr.Character:FindFirstChild(aimPart) or plr.Character:FindFirstChild("Head")
                if part then
                    if (part.Position - camPos).Magnitude <= aimRange then
                        local screenPos, onScreen = cam:WorldToViewportPoint(part.Position)
                        if onScreen then
                            local screenDist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                            if screenDist < closestScore then
                                closestScore = screenDist
                                closest = part
                            end
                        end
                    end
                end
            end
        end
    end
    return closest
end

RunService:BindToRenderStep("AimbotCamera", Enum.RenderPriority.Camera.Value + 1, function()
    if not aimEnabled then return end
    local target = getClosestTarget()
    if not target then return end
    local cam = workspace.CurrentCamera
    cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, target.Position), math.clamp(aimSmooth, 0, 1))
end)

-- ============================================
-- ВКЛАДКА TELEPORT
-- ============================================
local TpTab = Window:CreateTab("Teleport", 4483362458)
local savedPoints = {}

local function doTeleport(targetPos)
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    hrp.CFrame = CFrame.new(targetPos + Vector3.new(0,3,0))
end

TpTab:CreateSection("Сохранение точек")
for i = 1, 5 do
    TpTab:CreateButton({ Name = "Сохранить точку " .. i, Callback = function()
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            savedPoints[i] = char.HumanoidRootPart.Position
            Rayfield:Notify({ Title = "Сохранено", Content = "Точка " .. i, Duration = 2 })
        end
    end })
    TpTab:CreateButton({ Name = "Телепорт к точке " .. i, Callback = function()
        if savedPoints[i] then doTeleport(savedPoints[i]) end
    end })
end

-- ============================================
-- ВКЛАДКА PLAYERS
-- ============================================
local PlrTab = Window:CreateTab("Players", 4483362458)
local selectedPlayer = nil

PlrTab:CreateSection("Выбор игрока")
local function getPlayerNames()
    local names = {}
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then table.insert(names, plr.Name) end
    end
    return names
end

local playerDropdown = PlrTab:CreateDropdown({ Name = "Игрок", Options = getPlayerNames(), CurrentOption = {},
    Callback = function(opt)
        if #opt > 0 then selectedPlayer = Players:FindFirstChild(opt[1]) end
    end })

PlrTab:CreateButton({ Name = "🔄 Обновить список", Callback = function()
    pcall(function() playerDropdown:Refresh(getPlayerNames()) end)
end })

PlrTab:CreateSection("Действия")

PlrTab:CreateButton({ Name = "🚀 К игроку", Callback = function()
    if not selectedPlayer or not selectedPlayer.Character then return end
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local tHrp = selectedPlayer.Character:FindFirstChild("HumanoidRootPart")
    if hrp and tHrp then hrp.CFrame = CFrame.new(tHrp.Position + Vector3.new(0,3,0)) end
end })

PlrTab:CreateButton({ Name = "🎣 Притянуть ко мне (BodyPosition)", Callback = function()
    if not selectedPlayer or not selectedPlayer.Character then 
        Rayfield:Notify({ Title = "Ошибка", Content = "Игрок не выбран", Duration = 2 })
        return 
    end
    local char = LocalPlayer.Character
    if not char then return end
    local myHrp = char:FindFirstChild("HumanoidRootPart")
    local tHrp = selectedPlayer.Character:FindFirstChild("HumanoidRootPart")
    if myHrp and tHrp then
        local oldBP = tHrp:FindFirstChild("PullBP")
        if oldBP then oldBP:Destroy() end
        
        local bp = Instance.new("BodyPosition")
        bp.Name = "PullBP"
        bp.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bp.P = 50000
        bp.D = 1000
        bp.Position = myHrp.Position + Vector3.new(0, 0, -3)
        bp.Parent = tHrp
        
        Rayfield:Notify({ Title = "Притягиваю", Content = selectedPlayer.Name .. " летит ко мне", Duration = 2 })
        
        task.delay(3, function()
            if bp and bp.Parent then bp:Destroy() end
        end)
    end
end })

PlrTab:CreateButton({ Name = "❄️ Заморозить", Callback = function()
    if not selectedPlayer or not selectedPlayer.Character then return end
    local hum = selectedPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = 0; hum.JumpPower = 0 end
end })

PlrTab:CreateButton({ Name = "🔥 Разморозить", Callback = function()
    if not selectedPlayer or not selectedPlayer.Character then return end
    local hum = selectedPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = 16; hum.JumpPower = 50 end
end })

PlrTab:CreateButton({ Name = "💀 УБИТЬ (все RemoteEvent)", Callback = function()
    if not selectedPlayer or not selectedPlayer.Character then 
        Rayfield:Notify({ Title = "Ошибка", Content = "Игрок не выбран", Duration = 2 })
        return 
    end
    local hum = selectedPlayer.Character:FindFirstChild 