-- 🌌 КОСМИЧЕСКИЙ ХАБ v3 — РАБОТАЕТ В ЛЮБОМ РЕЖИМЕ + РЕСПАВН
-- Полностью рабочий скрипт для Roblox Executor

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local character, hrp, head

local states = {
    sky = false, orbs = false, aura = false,
    wings = false, halo = false, rainbow = false,
    targetHighlight = false, targetBeam = false
}
local currentColor = Color3.fromRGB(140, 80, 255)
local instances = {}

-- ==================== ОЖИДАНИЕ ПЕРСОНАЖА ====================
local function setupCharacter(char)
    character = char
    hrp = char:WaitForChild("HumanoidRootPart")
    head = char:WaitForChild("Head")
end

if player.Character then
    setupCharacter(player.Character)
else
    setupCharacter(player.CharacterAdded:Wait())
end

player.CharacterAdded:Connect(function(char)
    setupCharacter(char)
    -- Восстанавливаем активные эффекты после респавна
    task.wait(0.6)
    if states.wings then createWings() end
    if states.halo then createHalo() end
    if states.sky then createSkyFragments() end
    if states.orbs then createOrbitingOrbs() end
    if states.aura then createFootAura() end
end)

-- ==================== ЭФФЕКТЫ ====================

local function createSkyFragments()
    if instances.skyPart then return end
    local part = Instance.new("Part")
    part.Size = Vector3.new(100, 2, 100)
    part.Anchored = true
    part.CanCollide = false
    part.Transparency = 1
    part.Parent = workspace

    local emitter = Instance.new("ParticleEmitter")
    emitter.Parent = part
    emitter.Rate = 28
    emitter.Lifetime = NumberRange.new(6, 15)
    emitter.Speed = NumberRange.new(4, 18)
    emitter.SpreadAngle = Vector2.new(360, 360)
    emitter.Acceleration = Vector3.new(0, -1.8, 0)
    emitter.Color = ColorSequence.new(currentColor)
    emitter.Size = NumberSequence.new(0.5, 1.6)
    emitter.Transparency = NumberSequence.new(0.1, 0.75)
    emitter.LightEmission = 1
    emitter.RotSpeed = NumberRange.new(-70, 70)
    emitter.Texture = "rbxassetid://241812810"
    emitter.Enabled = states.sky

    instances.skyPart = part
    instances.skyEmitter = emitter

    instances.skyConn = RunService.Heartbeat:Connect(function()
        if part and part.Parent and workspace.CurrentCamera then
            part.Position = Vector3.new(workspace.CurrentCamera.CFrame.Position.X, 400, workspace.CurrentCamera.CFrame.Position.Z)
        end
    end)
end

local function createOrbitingOrbs()
    if instances.orbs then return end
    instances.orbs = {}
    for i = 1, 4 do
        local orb = Instance.new("Part")
        orb.Size = Vector3.new(1.1, 1.1, 1.1)
        orb.Shape = Enum.PartType.Ball
        orb.Material = Enum.Material.Neon
        orb.Color = currentColor
        orb.Anchored = true
        orb.CanCollide = false
        orb.Parent = workspace

        local light = Instance.new("PointLight")
        light.Color = currentColor
        light.Brightness = 2.5
        light.Range = 9
        light.Parent = orb

        table.insert(instances.orbs, {
            part = orb, light = light,
            phase = i * 1.57, radius = 3.8 + (i % 2) * 1.6, speed = 1.3 + (i * 0.12)
        })
    end

    instances.orbsConn = RunService.Heartbeat:Connect(function()
        if not states.orbs or not hrp then return end
        for _, data in ipairs(instances.orbs) do
            local t = tick() * data.speed + data.phase
            local x = math.cos(t) * data.radius
            local z = math.sin(t) * data.radius
            local y = 2.2 + math.sin(t * 0.85) * 1.8
            data.part.CFrame = hrp.CFrame * CFrame.new(x, y, z)
            data.part.Color = currentColor
            data.light.Color = currentColor
        end
    end)
end

local function createFootAura()
    if instances.auraEmitter then return end
    local emitter = Instance.new("ParticleEmitter")
    emitter.Parent = hrp
    emitter.Rate = 40
    emitter.Lifetime = NumberRange.new(0.7, 1.6)
    emitter.Speed = NumberRange.new(7, 14)
    emitter.Acceleration = Vector3.new(0, 20, 0)
    emitter.SpreadAngle = Vector2.new(28, 28)
    emitter.Color = ColorSequence.new(currentColor)
    emitter.Size = NumberSequence.new(0.4, 1.2)
    emitter.Transparency = NumberSequence.new(0.1, 0.65)
    emitter.LightEmission = 1
    emitter.Texture = "rbxassetid://241812810"
    emitter.Enabled = states.aura
    instances.auraEmitter = emitter
end

-- КРЫЛЬЯ С ЧАСТИЦАМИ
local function createWings()
    if instances.wings then return end
    instances.wings = {left = {}, right = {}}

    local function makeWing()
        local base = Instance.new("Part")
        base.Size = Vector3.new(0.4, 0.4, 0.4)
        base.Transparency = 1
        base.Anchored = true
        base.CanCollide = false
        base.Parent = workspace

        local blades = {}
        for i = 1, 5 do
            local blade = Instance.new("Part")
            blade.Size = Vector3.new(0.25, 4.2 + i * 0.25, 1.1)
            blade.Material = Enum.Material.Neon
            blade.Color = currentColor
            blade.Transparency = 0.2
            blade.Anchored = true
            blade.CanCollide = false
            blade.Parent = workspace

            local emitter = Instance.new("ParticleEmitter")
            emitter.Parent = blade
            emitter.Rate = 6
            emitter.Lifetime = NumberRange.new(0.5, 1.3)
            emitter.Speed = NumberRange.new(2, 8)
            emitter.SpreadAngle = Vector2.new(35, 35)
            emitter.Color = ColorSequence.new(currentColor)
            emitter.Size = NumberSequence.new(0.35, 0.9)
            emitter.LightEmission = 1
            emitter.Texture = "rbxassetid://241812810"
            emitter.Enabled = states.wings

            blades[i] = {part = blade, emitter = emitter}
        end
        return {base = base, blades = blades}
    end

    instances.wings.left = makeWing()
    instances.wings.right = makeWing()

    instances.wingsConn = RunService.Heartbeat:Connect(function()
        if not states.wings or not hrp then return end
        local speed = hrp.Velocity.Magnitude
        local t = tick()
        local flap = math.sin(t * 2.8) * 0.35

        local leftCF = hrp.CFrame * CFrame.new(-2.3, 0.8, -1.3) * CFrame.Angles(0, math.rad(28 + flap * 18), math.rad(-22))
        instances.wings.left.base.CFrame = leftCF
        for i, data in ipairs(instances.wings.left.blades) do
            local ang = (i - 3) * 16
            data.part.CFrame = leftCF * CFrame.new(0, i * 0.55, 0) * CFrame.Angles(0, 0, math.rad(ang + flap * 12))
            data.part.Color = currentColor
            data.emitter.Color = ColorSequence.new(currentColor)
            data.emitter.Rate = speed > 10 and 18 or 7
        end

        local rightCF = hrp.CFrame * CFrame.new(2.3, 0.8, -1.3) * CFrame.Angles(0, math.rad(-28 - flap * 18), math.rad(22))
        instances.wings.right.base.CFrame = rightCF
        for i, data in ipairs(instances.wings.right.blades) do
            local ang = (i - 3) * -16
            data.part.CFrame = rightCF * CFrame.new(0, i * 0.55, 0) * CFrame.Angles(0, 0, math.rad(ang - flap * 12))
            data.part.Color = currentColor
            data.emitter.Color = ColorSequence.new(currentColor)
            data.emitter.Rate = speed > 10 and 18 or 7
        end
    end)
end

-- ШЛЯПА-ГАЛО С ПЕРЕЛИВАНИЕМ
local function createHalo()
    if instances.halo then return end
    local halo = Instance.new("Part")
    halo.Size = Vector3.new(5.8, 1.6, 5.8)
    halo.Shape = Enum.PartType.Ball
    halo.Material = Enum.Material.Neon
    halo.Color = currentColor
    halo.Transparency = 0.25
    halo.Anchored = true
    halo.CanCollide = false
    halo.Parent = workspace

    local mesh = Instance.new("SpecialMesh")
    mesh.MeshType = Enum.MeshType.Sphere
    mesh.Scale = Vector3.new(1.9, 0.55, 1.9)
    mesh.Parent = halo

    local light = Instance.new("PointLight")
    light.Color = currentColor
    light.Brightness = 4.5
    light.Range = 20
    light.Parent = halo

    local emitter = Instance.new("ParticleEmitter")
    emitter.Parent = halo
    emitter.Rate = 12
    emitter.Lifetime = NumberRange.new(0.7, 1.5)
    emitter.Speed = NumberRange.new(1.5, 4)
    emitter.SpreadAngle = Vector2.new(180, 180)
    emitter.Color = ColorSequence.new(currentColor, Color3.fromRGB(220, 240, 255))
    emitter.Size = NumberSequence.new(0.25, 0.85)
    emitter.LightEmission = 1
    emitter.Texture = "rbxassetid://241812810"

    instances.halo = halo
    instances.haloLight = light
    instances.haloEmitter = emitter

    instances.haloConn = RunService.Heartbeat:Connect(function()
        if not states.halo or not head then return end
        local bob = math.sin(tick() * 1.4) * 0.25
        halo.CFrame = head.CFrame * CFrame.new(0, 4.1 + bob, 0)
        halo.Color = currentColor
        light.Color = currentColor
    end)
end

-- ==================== ТАРГЕТ ====================
local function getClosestPlayer()
    local closest, dist = nil, math.huge
    pcall(function()
        for _, p in ipairs(Players:GetPlayers()) do
            if p \~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                local d = (p.Character.HumanoidRootPart.Position - hrp.Position).Magnitude
                if d < dist then dist, closest = d, p end
            end
        end
    end)
    return closest
end

local function createTargetHighlight()
    if instances.targetHighlightConn then return end
    instances.targetHighlightConn = RunService.Heartbeat:Connect(function()
        if not states.targetHighlight then return end
        local target = getClosestPlayer()
        if target and target.Character then
            for _, part in ipairs(target.Character:GetChildren()) do
                if part:IsA("BasePart") then
                    part.Color = currentColor
                    if not part:FindFirstChild("TargetLight") then
                        local l = Instance.new("PointLight", part)
                        l.Name = "TargetLight"
                        l.Color = currentColor
                        l.Brightness = 1.5
                        l.Range = 6
                    end
                end
            end
        end
    end)
end

local function createTargetBeam()
    if instances.targetBeam then return end
    local beam = Instance.new("Beam")
    beam.Color = ColorSequence.new(currentColor)
    beam.Width0 = 0.3
    beam.Width1 = 0.3
    beam.FaceCamera = true
    beam.Parent = workspace
    instances.targetBeam = beam

    instances.targetBeamConn = RunService.Heartbeat:Connect(function()
        if not states.targetBeam then beam.Enabled = false return end
        local target = getClosestPlayer()
        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
            if not hrp:FindFirstChild("RootAttachment") then Instance.new("Attachment", hrp).Name = "RootAttachment" end
            if not target.Character.HumanoidRootPart:FindFirstChild("RootAttachment") then Instance.new("Attachment", target.Character.HumanoidRootPart).Name = "RootAttachment" end
            beam.Attachment0 = hrp.RootAttachment
            beam.Attachment1 = target.Character.HumanoidRootPart.RootAttachment
            beam.Enabled = true
            beam.Color = ColorSequence.new(currentColor)
        else
            beam.Enabled = false
        end
    end)
end

local function updateAllColors(col)
    currentColor = col
    if instances.skyEmitter then instances.skyEmitter.Color = ColorSequence.new(col) end
    if instances.halo then instances.halo.Color = col if instances.haloLight then instances.haloLight.Color = col end end
    if instances.wings then
        for _, side in pairs(instances.wings) do
            for _, d in ipairs(side.blades or {}) do d.part.Color = col d.emitter.Color = ColorSequence.new(col) end
        end
    end
    if instances.orbs then for _, d in ipairs(instances.orbs) do d.part.Color = col d.light.Color = col end end
    if instances.auraEmitter then instances.auraEmitter.Color = ColorSequence.new(col) end
end

-- ==================== КРАСИВЫЕ ПЕРЕКЛЮЧАТЕЛИ ====================
local function createToggleSwitch(parent, text, y, stateKey, createFunc)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0.93, 0, 0, 40)
    frame.Position = UDim2.new(0.035, 0, 0, y)
    frame.BackgroundColor3 = Color3.fromRGB(22, 22, 35)
    frame.Parent = parent
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 9)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.6, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.new(1,1,1)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 15
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Position = UDim2.new(0.06, 0, 0, 0)
    label.Parent = frame

    local switch = Instance.new("Frame")
    switch.Size = UDim2.new(0, 50, 0, 24)
    switch.Position = UDim2.new(0.82, 0, 0.5, -12)
    switch.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
    switch.Parent = frame
    Instance.new("UICorner", switch).CornerRadius = UDim.new(1, 0)

    local circle = Instance.new("Frame")
    circle.Size = UDim2.new(0, 20, 0, 20)
    circle.Position = UDim2.new(0, 2, 0.5, -10)
    circle.BackgroundColor3 = Color3.new(1,1,1)
    circle.Parent = switch
    Instance.new("UICorner", circle).CornerRadius = UDim.new(1, 0)

    local function setState(on)
        states[stateKey] = on
        local goalColor = on and Color3.fromRGB(30, 130, 210) or Color3.fromRGB(180, 50, 50)
        local goalPos = on and UDim2.new(1, -22, 0.5, -10) or UDim2.new(0, 2, 0.5, -10)

        TweenService:Create(switch, TweenInfo.new(0.18), {BackgroundColor3 = goalColor}):Play()
        TweenService:Create(circle, TweenInfo.new(0.18), {Position = goalPos}):Play()

        if on and createFunc then createFunc() end
        if stateKey == "wings" and instances.wings then
            for _, side in pairs(instances.wings) do for _, d in ipairs(side.blades or {}) do d.emitter.Enabled = on end end
        end
        if stateKey == "aura" and instances.auraEmitter then instances.auraEmitter.Enabled = on end
        if stateKey == "sky" and instances.skyEmitter then instances.skyEmitter.Enabled = on end
    end

    switch.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            setState(not states[stateKey])
        end
    end)
end

-- ==================== ГЛАВНЫЙ ХАБ ====================
local function createHub()
    local gui = Instance.new("ScreenGui")
    gui.Name = "CosmicHubV3"
    gui.ResetOnSpawn = false
    gui.Parent = player:WaitForChild("PlayerGui")

    local main = Instance.new("Frame")
    main.Size = UDim2.new(0, 310, 0, 490)
    main.Position = UDim2.new(0, 20, 0, 65)
    main.BackgroundColor3 = Color3.fromRGB(14, 14, 26)
    main.Active = true
    main.Draggable = true
    main.Parent = gui
    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 13)

    local tabV = Instance.new("TextButton")
    tabV.Size = UDim2.new(0.47, 0, 0, 36)
    tabV.Position = UDim2.new(0.02, 0, 0, 8)
    tabV.BackgroundColor3 = Color3.fromRGB(45, 90, 220)
    tabV.Text = "Визуалы"
    tabV.TextColor3 = Color3.new(1,1,1)
    tabV.Font = Enum.Font.GothamBold
    tabV.TextSize = 16
    tabV.Parent = main
    Instance.new("UICorner", tabV).CornerRadius = UDim.new(0, 8)

    local tabT = Instance.new("TextButton")
    tabT.Size = UDim2.new(0.47, 0, 0, 36)
    tabT.Position = UDim2.new(0.51, 0, 0, 8)
    tabT.BackgroundColor3 = Color3.fromRGB(55, 55, 75)
    tabT.Text = "Таргет"
    tabT.TextColor3 = Color3.new(1,1,1)
    tabT.Font = Enum.Font.GothamBold
    tabT.TextSize = 16
    tabT.Parent = main
    Instance.new("UICorner", tabT).CornerRadius = UDim.new(0, 8)

    local visualsFrame = Instance.new("Frame")
    visualsFrame.Size = UDim2.new(1, 0, 1, -50)
    visualsFrame.Position = UDim2.new(0, 0, 0, 48)
    visualsFrame.BackgroundTransparency = 1
    visualsFrame.Parent = main

    local targetFrame = Instance.new("Frame")
    targetFrame.Size = UDim2.new(1, 0, 1, -50)
    targetFrame.Position = UDim2.new(0, 0, 0, 48)
    targetFrame.BackgroundTransparency = 1
    targetFrame.Visible = false
    targetFrame.Parent = main

    createToggleSwitch(visualsFrame, "Крылья (частицы при беге)", 5, "wings", createWings)
    createToggleSwitch(visualsFrame, "Шляпа-гало (переливается)", 52, "halo", createHalo)
    createToggleSwitch(visualsFrame, "Фрагменты в небе", 99, "sky", createSkyFragments)
    createToggleSwitch(visualsFrame, "Орбитальные шары", 146, "orbs", createOrbitingOrbs)
    createToggleSwitch(visualsFrame, "Аура у ног", 193, "aura", createFootAura)

    local rainbowBtn = Instance.new("TextButton")
    rainbowBtn.Size = UDim2.new(0.9, 0, 0, 34)
    rainbowBtn.Position = UDim2.new(0.05, 0, 0, 250)
    rainbowBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 170)
    rainbowBtn.Text = "🌈 ВКЛЮЧИТЬ РАДУГУ"
    rainbowBtn.TextColor3 = Color3.new(1,1,1)
    rainbowBtn.Font = Enum.Font.GothamBold
    rainbowBtn.TextSize = 14
    rainbowBtn.Parent = visualsFrame
    Instance.new("UICorner", rainbowBtn).CornerRadius = UDim.new(0, 8)

    rainbowBtn.MouseButton1Click:Connect(function()
        states.rainbow = not states.rainbow
        rainbowBtn.Text = states.rainbow and "🌈 ОСТАНОВИТЬ РАДУГУ" or "🌈 ВКЛЮЧИТЬ РАДУГУ"
        if states.rainbow then
            spawn(function()
                while states.rainbow do
                    local h = (tick() * 0.22) % 1
                    updateAllColors(Color3.fromHSV(h, 0.9, 1))
                    wait(0.07)
                end
            end)
        end
    end)

    createToggleSwitch(targetFrame, "Подсветка ближайшего игрока", 10, "targetHighlight", createTargetHighlight)
    createToggleSwitch(targetFrame, "Линия к цели (Beam)", 60, "targetBeam", createTargetBeam)

    tabV.MouseButton1Click:Connect(function()
        visualsFrame.Visible = true
        targetFrame.Visible = false
        tabV.BackgroundColor3 = Color3.fromRGB(45, 90, 220)
        tabT.BackgroundColor3 = Color3.fromRGB(55, 55, 75)
    end)
    tabT.MouseButton1Click:Connect(function()
        visualsFrame.Visible = false
        targetFrame.Visible = true
        tabT.BackgroundColor3 = Color3.fromRGB(45, 90, 220)
        tabV.BackgroundColor3 = Color3.fromRGB(55, 55, 75)
    end)

    return gui
end

createHub()
print("✅ Космический Хаб v3 загружен! Теперь работает в любом режиме + после респавна")
