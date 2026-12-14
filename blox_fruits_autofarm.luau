-- Blox Fruits Auto Farm (First Sea Lv. 1 - 700)
-- Designed for Potassium (v2.7.2)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local CommF_ = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommF_")
local Net = ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Net")
local RegisterAttack = Net:FindFirstChild("RE/RegisterAttack")
local RegisterHit = Net:FindFirstChild("RE/RegisterHit")

-- Clean up previous instance if re-executed
if getgenv()._AutoFarmCleanup then
    pcall(getgenv()._AutoFarmCleanup)
end

local Config = {
    Enabled = false,
    WeaponType = "Melee", -- "Melee", "Sword", "Blox Fruit"
    TweenSpeed = 300,
    FarmHeight = 15,
    BringMobs = true,
    BringRange = 250,
    FastAttack = true,
    AttackDelay = 0.12,
    AutoHaki = true,
}
getgenv().AutoFarmConfig = Config

-- First Sea Quest Table (Level 1 - 700)
local Quests = {
    {Min = 1,   Max = 9,   Mob = "Bandit",            Quest = "BanditQuest1",     Level = 1, NPC = Vector3.new(1060, 17, 1547),   Spawn = Vector3.new(1145, 17, 1634)},
    {Min = 10,  Max = 14,  Mob = "Monkey",            Quest = "JungleQuest",      Level = 1, NPC = Vector3.new(-1601, 37, 153),   Spawn = Vector3.new(-1448, 67, 11)},
    {Min = 15,  Max = 29,  Mob = "Gorilla",           Quest = "JungleQuest",      Level = 2, NPC = Vector3.new(-1601, 37, 153),   Spawn = Vector3.new(-1142, 40, -515)},
    {Min = 30,  Max = 39,  Mob = "Pirate",            Quest = "BuggyQuest1",      Level = 1, NPC = Vector3.new(-1140, 5, 3829),   Spawn = Vector3.new(-1201, 14, 3915)},
    {Min = 40,  Max = 59,  Mob = "Brute",             Quest = "BuggyQuest1",      Level = 2, NPC = Vector3.new(-1140, 5, 3829),   Spawn = Vector3.new(-1147, 15, 4305)},
    {Min = 60,  Max = 74,  Mob = "Desert Bandit",     Quest = "DesertQuest",      Level = 1, NPC = Vector3.new(897, 7, 4388),     Spawn = Vector3.new(924, 7, 4481)},
    {Min = 75,  Max = 89,  Mob = "Desert Officer",    Quest = "DesertQuest",      Level = 2, NPC = Vector3.new(897, 7, 4388),     Spawn = Vector3.new(1580, 10, 4366)},
    {Min = 90,  Max = 99,  Mob = "Snow Bandit",       Quest = "SnowQuest",        Level = 1, NPC = Vector3.new(1386, 87, -1298),  Spawn = Vector3.new(1354, 106, -1392)},
    {Min = 100, Max = 119, Mob = "Snowman",           Quest = "SnowQuest",        Level = 2, NPC = Vector3.new(1386, 87, -1298),  Spawn = Vector3.new(1201, 144, -1550)},
    {Min = 120, Max = 149, Mob = "Chief Petty Officer",Quest = "MarineQuest2",    Level = 1, NPC = Vector3.new(-5035, 29, 4324),  Spawn = Vector3.new(-4881, 23, 4273)},
    {Min = 150, Max = 174, Mob = "Sky Bandit",        Quest = "SkyQuest",         Level = 1, NPC = Vector3.new(-4842, 717, -2623),Spawn = Vector3.new(-4955, 295, -2899)},
    {Min = 175, Max = 189, Mob = "Dark Master",       Quest = "SkyQuest",         Level = 2, NPC = Vector3.new(-4842, 717, -2623),Spawn = Vector3.new(-5259, 391, -2229)},
    {Min = 190, Max = 209, Mob = "Prisoner",          Quest = "PrisonerQuest",    Level = 1, NPC = Vector3.new(5308, 2, 474),     Spawn = Vector3.new(5098, 1, 474)},
    {Min = 210, Max = 249, Mob = "Dangerous Prisoner",Quest = "PrisonerQuest",    Level = 2, NPC = Vector3.new(5308, 2, 474),     Spawn = Vector3.new(5432, 1, 691)},
    {Min = 250, Max = 274, Mob = "Toga Warrior",      Quest = "ColosseumQuest",   Level = 1, NPC = Vector3.new(-1576, 8, -2985),  Spawn = Vector3.new(-1820, 51, -2743)},
    {Min = 275, Max = 299, Mob = "Gladiator",         Quest = "ColosseumQuest",   Level = 2, NPC = Vector3.new(-1576, 8, -2985),  Spawn = Vector3.new(-1292, 56, -3339)},
    {Min = 300, Max = 324, Mob = "Military Soldier",  Quest = "MagmaQuest",       Level = 1, NPC = Vector3.new(-5316, 12, 8517),  Spawn = Vector3.new(-5411, 11, 8454)},
    {Min = 325, Max = 374, Mob = "Military Spy",      Quest = "MagmaQuest",       Level = 2, NPC = Vector3.new(-5316, 12, 8517),  Spawn = Vector3.new(-5802, 86, 8828)},
    {Min = 375, Max = 399, Mob = "Fishman Warrior",   Quest = "FishmanQuest",     Level = 1, NPC = Vector3.new(61123, 19, 1569),  Spawn = Vector3.new(60878, 19, 1543)},
    {Min = 400, Max = 449, Mob = "Fishman Commando",  Quest = "FishmanQuest",     Level = 2, NPC = Vector3.new(61123, 19, 1569),  Spawn = Vector3.new(61922, 19, 1493)},
    {Min = 450, Max = 474, Mob = "God's Guard",       Quest = "SkyExp1Quest",     Level = 1, NPC = Vector3.new(-4721, 845, -1953),Spawn = Vector3.new(-4710, 846, -1927)},
    {Min = 475, Max = 524, Mob = "Shanda",            Quest = "SkyExp1Quest",     Level = 2, NPC = Vector3.new(-7861, 5545, -380),Spawn = Vector3.new(-7678, 5567, -497)},
    {Min = 525, Max = 549, Mob = "Royal Squad",       Quest = "SkyExp2Quest",     Level = 1, NPC = Vector3.new(-7903, 5636, -1412),Spawn = Vector3.new(-7624, 5638, -1465)},
    {Min = 550, Max = 624, Mob = "Royal Soldier",     Quest = "SkyExp2Quest",     Level = 2, NPC = Vector3.new(-7903, 5636, -1412),Spawn = Vector3.new(-7836, 5645, -1790)},
    {Min = 625, Max = 649, Mob = "Galley Pirate",     Quest = "FountainQuest",    Level = 1, NPC = Vector3.new(5255, 39, 4050),   Spawn = Vector3.new(5551, 78, 3930)},
    {Min = 650, Max = 700, Mob = "Galley Captain",    Quest = "FountainQuest",    Level = 2, NPC = Vector3.new(5255, 39, 4050),   Spawn = Vector3.new(5441, 78, 4950)},
}

local function getQuestForLevel(lvl)
    for _, q in ipairs(Quests) do
        if lvl >= q.Min and lvl <= q.Max then
            return q
        end
    end
    return Quests[#Quests]
end

local activeTween = nil
local noclipConn = nil
local statusLabel = nil

local function setStatus(text)
    if statusLabel then
        statusLabel.Text = "Status: " .. text
    end
end

local function stopTween()
    if activeTween then
        pcall(function() activeTween:Cancel() end)
        activeTween = nil
    end
end

local function getCharacterParts()
    local char = LocalPlayer.Character
    if not char then return nil end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return nil end
    return char, hrp, hum
end

local function tweenTo(targetCFrame)
    local _, hrp = getCharacterParts()
    if not hrp then return end

    local dist = (hrp.Position - targetCFrame.Position).Magnitude
    if dist < 5 then
        hrp.CFrame = targetCFrame
        return
    end

    local duration = math.max(0.05, dist / Config.TweenSpeed)
    stopTween()
    activeTween = TweenService:Create(
        hrp,
        TweenInfo.new(duration, Enum.EasingStyle.Linear),
        {CFrame = targetCFrame}
    )
    activeTween:Play()
end

local function equipWeapon()
    local char, _, hum = getCharacterParts()
    if not char or not hum then return end

    for _, t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") and t.ToolTip == Config.WeaponType then
            return t
        end
    end

    local bp = LocalPlayer:FindFirstChild("Backpack")
    if bp then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") and t.ToolTip == Config.WeaponType then
                hum:EquipTool(t)
                return t
            end
        end
        -- Fallback: equip any combat tool
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") and (t.ToolTip == "Melee" or t.ToolTip == "Sword" or t.ToolTip == "Blox Fruit") then
                hum:EquipTool(t)
                return t
            end
        end
    end
    return nil
end

local function enableHaki()
    if not Config.AutoHaki then return end
    local char = LocalPlayer.Character
    if char and not char:FindFirstChild("HasBuso") then
        pcall(function()
            CommF_:InvokeServer("Buso")
        end)
    end
end

local function hasActiveQuest(mobName)
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local main = pg and pg:FindFirstChild("Main")
    local questFrame = main and main:FindFirstChild("Quest")
    if not questFrame or not questFrame.Visible then
        return false, false
    end
    local container = questFrame:FindFirstChild("Container")
    local title = container and container:FindFirstChild("QuestTitle")
    local titleLabel = title and title:FindFirstChild("Title")
    if titleLabel and string.find(titleLabel.Text, mobName, 1, true) then
        return true, true
    end
    return true, false
end

local function acceptQuest(q)
    local hasAny, matches = hasActiveQuest(q.Mob)
    if hasAny and matches then return true end

    if hasAny and not matches then
        pcall(function() CommF_:InvokeServer("AbandonQuest") end)
        task.wait(0.2)
    end

    local _, hrp = getCharacterParts()
    if not hrp then return false end

    setStatus("Moving to Quest NPC (" .. q.Mob .. ")")
    local npcCFrame = CFrame.new(q.NPC + Vector3.new(0, 4, 0))
    if (hrp.Position - q.NPC).Magnitude > 15 then
        tweenTo(npcCFrame)
        return false
    end

    stopTween()
    pcall(function()
        CommF_:InvokeServer("StartQuest", q.Quest, q.Level)
    end)
    task.wait(0.3)
    return true
end

local function findNearestEnemy(mobName)
    local enemies = workspace:FindFirstChild("Enemies")
    if not enemies then return nil end
    local _, hrp = getCharacterParts()
    if not hrp then return nil end

    local best, bestDist = nil, math.huge
    for _, mob in ipairs(enemies:GetChildren()) do
        if mob.Name == mobName then
            local mHrp = mob:FindFirstChild("HumanoidRootPart")
            local mHum = mob:FindFirstChildOfClass("Humanoid")
            if mHrp and mHum and mHum.Health > 0 then
                local d = (hrp.Position - mHrp.Position).Magnitude
                if d < bestDist then
                    best = mob
                    bestDist = d
                end
            end
        end
    end
    return best
end

local function bringMatchingMobs(mobName, anchorPos)
    if not Config.BringMobs then return end
    local enemies = workspace:FindFirstChild("Enemies")
    if not enemies then return end

    for _, mob in ipairs(enemies:GetChildren()) do
        if mob.Name == mobName then
            local mHrp = mob:FindFirstChild("HumanoidRootPart")
            local mHum = mob:FindFirstChildOfClass("Humanoid")
            if mHrp and mHum and mHum.Health > 0 then
                if (mHrp.Position - anchorPos).Magnitude <= Config.BringRange then
                    mHrp.CFrame = CFrame.new(anchorPos)
                    mHrp.CanCollide = false
                    mHrp.Velocity = Vector3.zero
                    if sethiddenproperty then
                        pcall(sethiddenproperty, LocalPlayer, "SimulationRadius", math.huge)
                    end
                end
            end
        end
    end
end

local function attackTarget(targetMob)
    local char = LocalPlayer.Character
    if not char then return end
    local tool = equipWeapon()

    if Config.FastAttack and RegisterAttack and RegisterHit then
        local hits = {}
        local enemies = workspace:FindFirstChild("Enemies")
        if enemies then
            for _, mob in ipairs(enemies:GetChildren()) do
                local mHrp = mob:FindFirstChild("HumanoidRootPart")
                local mHum = mob:FindFirstChildOfClass("Humanoid")
                if mHrp and mHum and mHum.Health > 0 and (mHrp.Position - targetMob.HumanoidRootPart.Position).Magnitude <= 60 then
                    table.insert(hits, {mob, mHrp})
                end
            end
        end
        if #hits > 0 then
            pcall(function()
                RegisterAttack:FireServer(0)
                RegisterHit:FireServer(hits[1][2], hits)
            end)
            return
        end
    end

    if tool then
        pcall(function() tool:Activate() end)
    end
end

-- Noclip & Anti-Gravity loop while enabled
noclipConn = RunService.Stepped:Connect(function()
    if not Config.Enabled then return end
    local char, hrp = getCharacterParts()
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = false
        end
    end
    if hrp then
        hrp.Velocity = Vector3.zero
    end
end)

-- Build lightweight toggle UI
local guiParent = (type(gethui) == "function" and gethui()) or CoreGui
local oldGui = guiParent:FindFirstChild("PotassiumAutoFarmUI")
if oldGui then oldGui:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PotassiumAutoFarmUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = guiParent

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 240, 0, 145)
Frame.Position = UDim2.new(0, 20, 0, 120)
Frame.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Draggable = true
Frame.Parent = ScreenGui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 8)
Corner.Parent = Frame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -16, 0, 28)
Title.Position = UDim2.new(0, 8, 0, 4)
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.TextColor3 = Color3.fromRGB(240, 240, 245)
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Text = "Blox Fruits Auto Farm"
Title.Parent = Frame

statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -16, 0, 22)
statusLabel.Position = UDim2.new(0, 8, 0, 32)
statusLabel.BackgroundTransparency = 1
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 12
statusLabel.TextColor3 = Color3.fromRGB(180, 185, 195)
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.TextTruncate = Enum.TextTruncate.AtEnd
statusLabel.Text = "Status: Idle"
statusLabel.Parent = Frame

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(1, -16, 0, 34)
ToggleBtn.Position = UDim2.new(0, 8, 0, 62)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(55, 60, 75)
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 13
ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleBtn.Text = "Auto Farm: OFF"
ToggleBtn.Parent = Frame
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 6)

local WeaponBtn = Instance.new("TextButton")
WeaponBtn.Size = UDim2.new(1, -16, 0, 30)
WeaponBtn.Position = UDim2.new(0, 8, 0, 104)
WeaponBtn.BackgroundColor3 = Color3.fromRGB(40, 44, 56)
WeaponBtn.Font = Enum.Font.Gotham
WeaponBtn.TextSize = 12
WeaponBtn.TextColor3 = Color3.fromRGB(220, 225, 235)
WeaponBtn.Text = "Weapon: " .. Config.WeaponType
WeaponBtn.Parent = Frame
Instance.new("UICorner", WeaponBtn).CornerRadius = UDim.new(0, 6)

ToggleBtn.MouseButton1Click:Connect(function()
    Config.Enabled = not Config.Enabled
    if Config.Enabled then
        ToggleBtn.Text = "Auto Farm: ON"
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(46, 160, 85)
    else
        ToggleBtn.Text = "Auto Farm: OFF"
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(55, 60, 75)
        stopTween()
        setStatus("Idle")
    end
end)

local weaponOrder = {"Melee", "Sword", "Blox Fruit"}
local weaponIdx = 1
WeaponBtn.MouseButton1Click:Connect(function()
    weaponIdx = (weaponIdx % #weaponOrder) + 1
    Config.WeaponType = weaponOrder[weaponIdx]
    WeaponBtn.Text = "Weapon: " .. Config.WeaponType
end)

-- Main Farm Loop
local running = true
task.spawn(function()
    while running do
        if Config.Enabled then
            local ok, err = pcall(function()
                local data = LocalPlayer:FindFirstChild("Data")
                local lvlVal = data and data:FindFirstChild("Level")
                local level = lvlVal and lvlVal.Value or 1
                local q = getQuestForLevel(level)

                if acceptQuest(q) then
                    local enemy = findNearestEnemy(q.Mob)
                    if enemy and enemy:FindFirstChild("HumanoidRootPart") then
                        setStatus("Farming " .. q.Mob)
                        enableHaki()
                        local mHrp = enemy.HumanoidRootPart
                        local hoverCFrame = mHrp.CFrame * CFrame.new(0, Config.FarmHeight, 0)
                        tweenTo(hoverCFrame)
                        if (LocalPlayer.Character.HumanoidRootPart.Position - hoverCFrame.Position).Magnitude <= 35 then
                            bringMatchingMobs(q.Mob, mHrp.Position)
                            attackTarget(enemy)
                        end
                    else
                        setStatus("Waiting for " .. q.Mob)
                        tweenTo(CFrame.new(q.Spawn + Vector3.new(0, 20, 0)))
                    end
                end
            end)
            if not ok then
                warn("[AutoFarm]", err)
            end
            task.wait(Config.AttackDelay)
        else
            task.wait(0.25)
        end
    end
end)

getgenv()._AutoFarmCleanup = function()
    running = false
    Config.Enabled = false
    stopTween()
    if noclipConn then
        noclipConn:Disconnect()
        noclipConn = nil
    end
    if ScreenGui then
        ScreenGui:Destroy()
    end
end

print("[AutoFarm] Loaded! Use the on-screen UI to toggle Auto Farm ON/OFF.")
