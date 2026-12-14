-- blox_fruits_autofarm.luau
-- Full-featured Blox Fruits Auto Farm & Utility Hub for Potassium (v2.7.2+)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local CommF_ = Remotes:WaitForChild("CommF_")
local Net = ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Net")
local RegisterAttack = Net:FindFirstChild("RE/RegisterAttack")
local RegisterHit = Net:FindFirstChild("RE/RegisterHit")

-- Load game_data.lua (local file -> GitHub raw -> minimal fallback)
local REPO_RAW = "https://raw.githubusercontent.com/hovtrung20052008-bot/Bloxfruit/refs/heads/main/"
local GameData
do
    local ok, mod = pcall(function()
        if type(isfile) == "function" and type(readfile) == "function" then
            if isfile("Bloxfruit/game_data.lua") then
                return loadstring(readfile("Bloxfruit/game_data.lua"))()
            elseif isfile("game_data.lua") then
                return loadstring(readfile("game_data.lua"))()
            end
        end
        return loadstring(game:HttpGet(REPO_RAW .. "game_data.lua"))()
    end)
    if ok and type(mod) == "table" then
        GameData = mod
    else
        GameData = {
            PlaceToRegion = {[2753915549] = 1, [127888232241302] = 1, [4442272183] = 2, [7449423635] = 3},
            Quests = {},
            Bosses = {},
            StoryGates = {},
            HiddenQuests = {},
            Islands = {[1] = {}, [2] = {}, [3] = {}},
            Raids = {Chips = {"Flame", "Ice", "Light", "Magma", "Buddha", "Dough"}},
            WorldEvents = {WorldBosses = {}, SeaCreatures = {}, InteractiveObjects = {}, RareIslandName = "Mirage Island", RarePieceNames = {}},
            RaceTrials = {},
            RewardRemotes = {},
        }
    end
end

-- Cleanup previous instance
if getgenv()._BloxHubCleanup then
    pcall(getgenv()._BloxHubCleanup)
end

--==============================================================================
-- CONFIGURATION STATE
--==============================================================================
local Config = {
    -- Auto Farm
    AutoFarm = false,
    FarmMode = "Normal", -- "Normal" | "Fast" | "Boss"
    FastCooldownFloor = 0.08,
    WeaponCategory = "Melee", -- "Melee" | "Blade" | "Ranged" | "Martial Art" | "Ability Item"
    StoryProgression = true,
    AutoAbilities = true,
    AbilityKeys = {"Z", "X", "C", "V"},
    AutoCollectDrops = true,
    TweenSpeed = 300,
    FarmHeight = 15,
    BringMobs = true,
    BringRange = 250,
    SelectedBoss = "Any",

    -- Ability Items
    ItemFinder = false,
    AutoEquipBetterItem = false,
    ItemWhitelist = {"Dragon", "Kitsune", "Leopard", "Dough", "Venom", "Spirit", "Buddha", "Magma", "Light"},
    SpawnWatcher = false,
    AutoBuyStock = false,
    AutoStoreDuplicates = false,
    RareIslandSolver = false,

    -- World Events (Region 3)
    AutoWorldBoss = false,
    AutoSeaHunt = false,
    AutoCannon = true,
    AutoCollectObjects = false,
    ObjectFilter = {"Chest1", "Chest2", "Chest3", "DiamondChest", "Berry"},
    DangerMode = "Below", -- "Above" | "Below"
    DangerThreshold = 4,

    -- Group Events / Raids
    SelectedRaid = "Flame",
    AutoBuyChip = false,
    AutoJoinRaid = false,
    AutoClearRaid = false,
    DungeonMode = false,

    -- Progression
    SelectedRace = "Human",
    RunRaceTrial = false,
    AutoStats = false,
    StatBuild = "Melee", -- "Melee" | "Blade" | "Ranged" | "Defense" | "Ability"
    StatRatio = 3,
    AutoMastery = false,
    TargetMastery = 300,
    SelectedHiddenQuest = 1,
    RunHiddenQuest = false,
    AutoAura = true,
    ObservationTraining = false,

    -- Teleports
    AutoTeleportQuest = false,
    WaypointsFile = "bloxfruit_waypoints.json",

    -- Misc
    AutoRejoin = true,
    AutoClaimRewards = false,
    SelectedPlayer = "",
}
getgenv().BloxHubConfig = Config

--==============================================================================
-- HELPERS: REGION, CHARACTER, TWEEN, COMBAT, NOTIFY
--==============================================================================
local currentRegion = GameData.PlaceToRegion[game.PlaceId] or 1
local activeTween = nil
local connections = {}
local alive = true
local statusText = "Idle"
local itemTrackers = {} -- [Instance] = {Name, FirstSeen, DespawnAt}

local function notify(title, msg)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = title,
            Text = msg,
            Duration = 4,
        })
    end)
    print(string.format("[%s] %s", title, msg))
end

local function getChar()
    local char = LocalPlayer.Character
    if not char then return nil end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return nil end
    return char, hrp, hum
end

local function stopTween()
    if activeTween then
        pcall(function() activeTween:Cancel() end)
        activeTween = nil
    end
end

local function tweenTo(targetCF)
    local _, hrp = getChar()
    if not hrp then return false end
    local dist = (hrp.Position - targetCF.Position).Magnitude
    if dist <= 6 then
        hrp.CFrame = targetCF
        return true
    end
    local dur = math.max(0.05, dist / Config.TweenSpeed)
    stopTween()
    activeTween = TweenService:Create(hrp, TweenInfo.new(dur, Enum.EasingStyle.Linear), {CFrame = targetCF})
    activeTween:Play()
    return false
end

local CATEGORY_TOOLTIPS = {
    ["Melee"] = "Melee",
    ["Martial Art"] = "Melee",
    ["Blade"] = "Sword",
    ["Ranged"] = "Gun",
    ["Ability Item"] = "Blox Fruit",
}

local function getToolScore(tool)
    local mastery = 0
    local mVal = tool:FindFirstChild("Level") or tool:FindFirstChild("Mastery")
    if mVal and typeof(mVal.Value) == "number" then
        mastery = mVal.Value
    end
    return mastery
end

local function equipBestWeapon(categoryOverride)
    local char, _, hum = getChar()
    if not char or not hum then return nil end
    local targetTip = CATEGORY_TOOLTIPS[categoryOverride or Config.WeaponCategory] or "Melee"

    local bestTool, bestScore = nil, -1
    local function scan(container)
        if not container then return end
        for _, t in ipairs(container:GetChildren()) do
            if t:IsA("Tool") and (t.ToolTip == targetTip or (targetTip == "Melee" and t.ToolTip == "")) then
                local sc = getToolScore(t)
                if sc > bestScore then
                    bestTool = t
                    bestScore = sc
                end
            end
        end
    end

    scan(char)
    scan(LocalPlayer:FindFirstChild("Backpack"))

    if bestTool then
        if bestTool.Parent ~= char then
            hum:EquipTool(bestTool)
        end
        return bestTool
    end
    return char:FindFirstChildOfClass("Tool")
end

local lastAuraAttempt = 0
local function ensureAura()
    if not Config.AutoAura then return end
    if os.clock() - lastAuraAttempt < 5 then return end
    local char = LocalPlayer.Character
    if char and not char:FindFirstChild("HasBuso") then
        lastAuraAttempt = os.clock()
        pcall(function() CommF_:InvokeServer("Buso") end)
    end
end

local lastAbilityUse = {}
local function useAbilitiesOnCooldown()
    if not Config.AutoAbilities then return end
    for _, key in ipairs(Config.AbilityKeys) do
        local now = os.clock()
        if now - (lastAbilityUse[key] or 0) >= 2.0 then
            lastAbilityUse[key] = now
            pcall(function()
                local kc = Enum.KeyCode[key]
                VirtualInputManager:SendKeyEvent(true, kc, false, game)
                task.wait(0.05)
                VirtualInputManager:SendKeyEvent(false, kc, false, game)
            end)
            break
        end
    end
end

local function attackMob(mob)
    if not mob or not mob:FindFirstChild("HumanoidRootPart") then return end
    local tool = equipBestWeapon()
    ensureAura()
    useAbilitiesOnCooldown()

    if RegisterAttack and RegisterHit then
        local hits = {}
        local enemies = workspace:FindFirstChild("Enemies")
        if enemies then
            for _, e in ipairs(enemies:GetChildren()) do
                local eHrp = e:FindFirstChild("HumanoidRootPart")
                local eHum = e:FindFirstChildOfClass("Humanoid")
                if eHrp and eHum and eHum.Health > 0 and (eHrp.Position - mob.HumanoidRootPart.Position).Magnitude <= 65 then
                    table.insert(hits, {e, eHrp})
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

local function bringMobs(mobName, anchorPos)
    if not Config.BringMobs then return end
    local enemies = workspace:FindFirstChild("Enemies")
    if not enemies then return end
    for _, e in ipairs(enemies:GetChildren()) do
        if not mobName or e.Name == mobName then
            local eHrp = e:FindFirstChild("HumanoidRootPart")
            local eHum = e:FindFirstChildOfClass("Humanoid")
            if eHrp and eHum and eHum.Health > 0 and (eHrp.Position - anchorPos).Magnitude <= Config.BringRange then
                eHrp.CFrame = CFrame.new(anchorPos)
                eHrp.CanCollide = false
                eHrp.Velocity = Vector3.zero
                if sethiddenproperty then
                    pcall(sethiddenproperty, LocalPlayer, "SimulationRadius", math.huge)
                end
            end
        end
    end
end

local function collectNearbyDrops()
    if not Config.AutoCollectDrops then return end
    local _, hrp = getChar()
    if not hrp then return end
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj:IsA("Tool") or string.find(obj.Name, "Drop", 1, true) or string.find(obj.Name, "Fruit", 1, true) then
            local handle = obj:FindFirstChild("Handle") or (obj:IsA("BasePart") and obj)
            if handle and (handle.Position - hrp.Position).Magnitude <= 120 then
                pcall(function()
                    if firetouchinterest then
                        firetouchinterest(hrp, handle, 0)
                        firetouchinterest(hrp, handle, 1)
                    else
                        handle.CFrame = hrp.CFrame
                    end
                end)
            end
        end
    end
end

--==============================================================================
-- QUEST & STORY PROGRESSION HELPERS
--==============================================================================
local function getPlayerLevel()
    local data = LocalPlayer:FindFirstChild("Data")
    local lvl = data and data:FindFirstChild("Level")
    return lvl and lvl.Value or 1
end

local function getQuestForLevel(lvl, region)
    local candidate = nil
    for _, q in ipairs(GameData.Quests) do
        if q.Region == region and lvl >= q.Min and lvl <= q.Max then
            return q
        end
        if q.Region == region then
            candidate = q
        end
    end
    return candidate
end

local function hasActiveQuest(mobName)
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local main = pg and pg:FindFirstChild("Main")
    local qf = main and main:FindFirstChild("Quest")
    if not qf or not qf.Visible then return false, false end
    local container = qf:FindFirstChild("Container")
    local title = container and container:FindFirstChild("QuestTitle")
    local lbl = title and title:FindFirstChild("Title")
    if lbl and string.find(lbl.Text, mobName, 1, true) then
        return true, true
    end
    return true, false
end

local function tryStoryUnlock(lvl)
    if not Config.StoryProgression then return false end
    local gates = GameData.StoryGates
    if currentRegion == 1 and gates.Region2Unlock and lvl >= gates.Region2Unlock.RequiredLevel then
        local g = gates.Region2Unlock
        statusText = "Story: Unlocking Region 2"
        for _, args in ipairs(g.CommArgs) do
            pcall(function() CommF_:InvokeServer(unpack(args)) end)
        end
        return true
    elseif currentRegion == 2 and gates.Region3Unlock and lvl >= gates.Region3Unlock.RequiredLevel then
        local g = gates.Region3Unlock
        statusText = "Story: Unlocking Region 3"
        for _, args in ipairs(g.CommArgs) do
            pcall(function() CommF_:InvokeServer(unpack(args)) end)
        end
        return true
    end
    return false
end

local function findEnemy(mobName)
    local enemies = workspace:FindFirstChild("Enemies")
    if not enemies then return nil end
    local _, hrp = getChar()
    if not hrp then return nil end
    local best, bestDist = nil, math.huge
    for _, e in ipairs(enemies:GetChildren()) do
        if not mobName or e.Name == mobName then
            local eHrp = e:FindFirstChild("HumanoidRootPart")
            local eHum = e:FindFirstChildOfClass("Humanoid")
            if eHrp and eHum and eHum.Health > 0 then
                local d = (hrp.Position - eHrp.Position).Magnitude
                if d < bestDist then
                    best = e
                    bestDist = d
                end
            end
        end
    end
    return best
end

--==============================================================================
-- UI CONSTRUCTION (DARK HUB WITH 7 TABS)
--==============================================================================
local guiParent = (type(gethui) == "function" and gethui()) or CoreGui
local old = guiParent:FindFirstChild("BloxFruitOmniHub")
if old then old:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BloxFruitOmniHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = guiParent

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 620, 0, 420)
MainFrame.Position = UDim2.new(0.5, -310, 0.5, -210)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

-- Top bar
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 38)
TopBar.BackgroundColor3 = Color3.fromRGB(26, 29, 38)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 10)

local HeaderLabel = Instance.new("TextLabel")
HeaderLabel.Size = UDim2.new(1, -120, 1, 0)
HeaderLabel.Position = UDim2.new(0, 14, 0, 0)
HeaderLabel.BackgroundTransparency = 1
HeaderLabel.Font = Enum.Font.GothamBold
HeaderLabel.TextSize = 14
HeaderLabel.TextColor3 = Color3.fromRGB(235, 240, 250)
HeaderLabel.TextXAlignment = Enum.TextXAlignment.Left
HeaderLabel.Text = "Bloxfruit Hub  |  Region " .. tostring(currentRegion)
HeaderLabel.Parent = TopBar

local StatusLbl = Instance.new("TextLabel")
StatusLbl.Size = UDim2.new(0, 230, 1, 0)
StatusLbl.Position = UDim2.new(1, -270, 0, 0)
StatusLbl.BackgroundTransparency = 1
StatusLbl.Font = Enum.Font.Gotham
StatusLbl.TextSize = 11
StatusLbl.TextColor3 = Color3.fromRGB(150, 200, 255)
StatusLbl.TextXAlignment = Enum.TextXAlignment.Right
StatusLbl.TextTruncate = Enum.TextTruncate.AtEnd
StatusLbl.Text = "Status: Idle"
StatusLbl.Parent = TopBar

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 28, 0, 24)
MinBtn.Position = UDim2.new(1, -34, 0, 7)
MinBtn.BackgroundColor3 = Color3.fromRGB(48, 53, 68)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Text = "-"
MinBtn.Parent = TopBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

-- Sidebar & Content area
local TabSidebar = Instance.new("ScrollingFrame")
TabSidebar.Size = UDim2.new(0, 145, 1, -46)
TabSidebar.Position = UDim2.new(0, 8, 0, 42)
TabSidebar.BackgroundColor3 = Color3.fromRGB(23, 26, 34)
TabSidebar.BorderSizePixel = 0
TabSidebar.ScrollBarThickness = 2
TabSidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
TabSidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
TabSidebar.Parent = MainFrame
Instance.new("UICorner", TabSidebar).CornerRadius = UDim.new(0, 8)
local sideLayout = Instance.new("UIListLayout", TabSidebar)
sideLayout.Padding = UDim.new(0, 4)
local sidePad = Instance.new("UIPadding", TabSidebar)
sidePad.PaddingTop = UDim.new(0, 6)
sidePad.PaddingLeft = UDim.new(0, 6)
sidePad.PaddingRight = UDim.new(0, 6)

local ContentHolder = Instance.new("Frame")
ContentHolder.Size = UDim2.new(1, -166, 1, -46)
ContentHolder.Position = UDim2.new(0, 158, 0, 42)
ContentHolder.BackgroundColor3 = Color3.fromRGB(22, 24, 31)
ContentHolder.BorderSizePixel = 0
ContentHolder.Parent = MainFrame
Instance.new("UICorner", ContentHolder).CornerRadius = UDim.new(0, 8)

local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    TabSidebar.Visible = not minimized
    ContentHolder.Visible = not minimized
    MainFrame.Size = minimized and UDim2.new(0, 620, 0, 38) or UDim2.new(0, 620, 0, 420)
    MinBtn.Text = minimized and "+" or "-"
end)

-- UI Widget Builders
local tabs = {}
local tabButtons = {}

local function createTab(name)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 32)
    btn.BackgroundColor3 = Color3.fromRGB(32, 36, 46)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 12
    btn.TextColor3 = Color3.fromRGB(200, 206, 220)
    btn.Text = name
    btn.Parent = TabSidebar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, -12, 1, -12)
    page.Position = UDim2.new(0, 6, 0, 6)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = ContentHolder

    local layout = Instance.new("UIListLayout", page)
    layout.Padding = UDim.new(0, 6)
    local pad = Instance.new("UIPadding", page)
    pad.PaddingRight = UDim.new(0, 6)

    btn.MouseButton1Click:Connect(function()
        for k, p in pairs(tabs) do
            p.Visible = (k == name)
        end
        for k, b in pairs(tabButtons) do
            b.BackgroundColor3 = (k == name) and Color3.fromRGB(52, 105, 210) or Color3.fromRGB(32, 36, 46)
            b.TextColor3 = (k == name) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 206, 220)
        end
    end)

    tabs[name] = page
    tabButtons[name] = btn
    return page
end

local function addSection(parent, title)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 22)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12
    lbl.TextColor3 = Color3.fromRGB(130, 185, 255)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = "  " .. title
    lbl.Parent = parent
    return lbl
end

local function addToggle(parent, text, defaultVal, callback)
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, 0, 0, 32)
    row.BackgroundColor3 = Color3.fromRGB(31, 35, 45)
    row.Text = ""
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -60, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextColor3 = Color3.fromRGB(230, 234, 242)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = text
    lbl.Parent = row

    local pill = Instance.new("TextLabel")
    pill.Size = UDim2.new(0, 44, 0, 20)
    pill.Position = UDim2.new(1, -52, 0.5, -10)
    pill.Font = Enum.Font.GothamBold
    pill.TextSize = 11
    pill.TextColor3 = Color3.fromRGB(255, 255, 255)
    pill.Parent = row
    Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 10)

    local state = defaultVal
    local function refresh()
        pill.Text = state and "ON" or "OFF"
        pill.BackgroundColor3 = state and Color3.fromRGB(46, 165, 92) or Color3.fromRGB(72, 78, 94)
    end
    refresh()

    row.MouseButton1Click:Connect(function()
        state = not state
        refresh()
        callback(state)
    end)
    return row
end

local function addCycle(parent, labelText, options, defaultVal, callback)
    local idx = 1
    for i, v in ipairs(options) do
        if v == defaultVal then idx = i break end
    end
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 32)
    btn.BackgroundColor3 = Color3.fromRGB(34, 38, 50)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 12
    btn.TextColor3 = Color3.fromRGB(228, 232, 240)
    btn.Text = labelText .. ": " .. tostring(options[idx])
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    btn.MouseButton1Click:Connect(function()
        idx = (idx % #options) + 1
        btn.Text = labelText .. ": " .. tostring(options[idx])
        callback(options[idx])
    end)
    return btn
end

local function addButton(parent, text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 30)
    btn.BackgroundColor3 = Color3.fromRGB(48, 86, 165)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 12
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Text = text
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    btn.MouseButton1Click:Connect(callback)
    return btn
end

local function addInput(parent, placeholder, defaultText, onChanged)
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, 0, 0, 30)
    box.BackgroundColor3 = Color3.fromRGB(28, 31, 40)
    box.Font = Enum.Font.Gotham
    box.TextSize = 12
    box.TextColor3 = Color3.fromRGB(235, 240, 245)
    box.PlaceholderText = placeholder
    box.Text = defaultText or ""
    box.ClearTextOnFocus = false
    box.Parent = parent
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
    box:GetPropertyChangedSignal("Text"):Connect(function()
        if onChanged then onChanged(box.Text) end
    end)
    return box
end

--==============================================================================
-- POPULATE ALL 7 TABS
--==============================================================================
local tabAutoFarm   = createTab("Auto Farm")
local tabItems      = createTab("Ability Items")
local tabWorld      = createTab("World Events")
local tabRaids      = createTab("Raids")
local tabProgress   = createTab("Progression")
local tabTeleports  = createTab("Teleports")
local tabMisc       = createTab("Misc")

-- Select first tab by default
tabAutoFarm.Visible = true
tabButtons["Auto Farm"].BackgroundColor3 = Color3.fromRGB(52, 105, 210)
tabButtons["Auto Farm"].TextColor3 = Color3.fromRGB(255, 255, 255)

-- 1. AUTO FARM TAB
addSection(tabAutoFarm, "Core Farming (All Regions)")
addToggle(tabAutoFarm, "Enable Auto Farm", Config.AutoFarm, function(v)
    Config.AutoFarm = v
    if not v then stopTween(); statusText = "Idle" end
end)
addCycle(tabAutoFarm, "Farm Mode", {"Normal", "Fast", "Boss"}, Config.FarmMode, function(v) Config.FarmMode = v end)
addCycle(tabAutoFarm, "Weapon Category", {"Melee", "Blade", "Ranged", "Martial Art", "Ability Item"}, Config.WeaponCategory, function(v) Config.WeaponCategory = v end)
addInput(tabAutoFarm, "Fast Mode Cooldown Floor (sec)", tostring(Config.FastCooldownFloor), function(txt)
    local n = tonumber(txt)
    if n and n >= 0.03 then Config.FastCooldownFloor = n end
end)

local bossNames = {"Any"}
for _, b in ipairs(GameData.Bosses) do
    if b.Region == currentRegion then table.insert(bossNames, b.Name) end
end
addCycle(tabAutoFarm, "Boss Target", bossNames, Config.SelectedBoss, function(v) Config.SelectedBoss = v end)

addSection(tabAutoFarm, "Combat & Story")
addToggle(tabAutoFarm, "Story Progression (Unlock Sea 2 / 3)", Config.StoryProgression, function(v) Config.StoryProgression = v end)
addToggle(tabAutoFarm, "Auto-Use Combat Abilities (Z/X/C/V)", Config.AutoAbilities, function(v) Config.AutoAbilities = v end)
addToggle(tabAutoFarm, "Auto-Collect Drops & Quest Objects", Config.AutoCollectDrops, function(v) Config.AutoCollectDrops = v end)
addToggle(tabAutoFarm, "Bring / Group Mobs", Config.BringMobs, function(v) Config.BringMobs = v end)

-- 2. ABILITY ITEMS TAB
addSection(tabItems, "Item Finder & On-Screen List")
addToggle(tabItems, "Enable Item Finder", Config.ItemFinder, function(v) Config.ItemFinder = v end)
local itemListLabel = Instance.new("TextLabel")
itemListLabel.Size = UDim2.new(1, 0, 0, 72)
itemListLabel.BackgroundColor3 = Color3.fromRGB(27, 30, 39)
itemListLabel.Font = Enum.Font.Code
itemListLabel.TextSize = 11
itemListLabel.TextColor3 = Color3.fromRGB(185, 225, 195)
itemListLabel.TextXAlignment = Enum.TextXAlignment.Left
itemListLabel.TextYAlignment = Enum.TextYAlignment.Top
itemListLabel.TextWrapped = true
itemListLabel.Text = "  No ability items detected."
itemListLabel.Parent = tabItems
Instance.new("UICorner", itemListLabel).CornerRadius = UDim.new(0, 6)

addToggle(tabItems, "Auto-Equip Better Found Item", Config.AutoEquipBetterItem, function(v) Config.AutoEquipBetterItem = v end)
addInput(tabItems, "Whitelist (comma-separated)", table.concat(Config.ItemWhitelist, ", "), function(txt)
    local list = {}
    for w in string.gmatch(txt, "[^,]+") do
        table.insert(list, (w:gsub("^%s*(.-)%s*$", "%1")))
    end
    Config.ItemWhitelist = list
end)

addSection(tabItems, "Dealer, Inventory & Rare Island")
addToggle(tabItems, "Spawn Watcher + Stock Notifier", Config.SpawnWatcher, function(v) Config.SpawnWatcher = v end)
addToggle(tabItems, "Auto-Buy Whitelisted From Dealer", Config.AutoBuyStock, function(v) Config.AutoBuyStock = v end)
addToggle(tabItems, "Auto-Store Duplicate Items", Config.AutoStoreDuplicates, function(v) Config.AutoStoreDuplicates = v end)
addToggle(tabItems, "Rare Island Solver (Mirage Pieces)", Config.RareIslandSolver, function(v) Config.RareIslandSolver = v end)

-- 3. WORLD EVENTS TAB (REGION 3)
addSection(tabWorld, "World Boss & Sea Hunting (Region 3)")
addToggle(tabWorld, "Auto World-Boss (Teleport & Loot)", Config.AutoWorldBoss, function(v) Config.AutoWorldBoss = v end)
addToggle(tabWorld, "Auto Sea-Creature Hunt (Boat)", Config.AutoSeaHunt, function(v) Config.AutoSeaHunt = v end)
addToggle(tabWorld, "Auto-Cannon on Boat", Config.AutoCannon, function(v) Config.AutoCannon = v end)
addCycle(tabWorld, "Danger Meter Divider", {"Below", "Above"}, Config.DangerMode, function(v) Config.DangerMode = v end)
addCycle(tabWorld, "Danger Threshold", {1, 2, 3, 4, 5, 6}, Config.DangerThreshold, function(v) Config.DangerThreshold = v end)

addSection(tabWorld, "Island Interactive Objects")
addToggle(tabWorld, "Auto-Collect Island Objects", Config.AutoCollectObjects, function(v) Config.AutoCollectObjects = v end)
addInput(tabWorld, "Object Names (comma-separated)", table.concat(Config.ObjectFilter, ", "), function(txt)
    local list = {}
    for w in string.gmatch(txt, "[^,]+") do
        table.insert(list, (w:gsub("^%s*(.-)%s*$", "%1")))
    end
    Config.ObjectFilter = list
end)

-- 4. GROUP EVENTS / RAIDS TAB
addSection(tabRaids, "Raids & Dungeons")
addCycle(tabRaids, "Raid Chip", GameData.Raids.Chips, Config.SelectedRaid, function(v) Config.SelectedRaid = v end)
addToggle(tabRaids, "Auto-Buy Entry Chip", Config.AutoBuyChip, function(v) Config.AutoBuyChip = v end)
addToggle(tabRaids, "Auto-Join Selected Raid Room", Config.AutoJoinRaid, function(v) Config.AutoJoinRaid = v end)
addToggle(tabRaids, "Auto-Clear Raid Waves & Rewards", Config.AutoClearRaid, function(v) Config.AutoClearRaid = v end)
addToggle(tabRaids, "Region 3 Dungeon Mode", Config.DungeonMode, function(v) Config.DungeonMode = v end)

-- 5. PROGRESSION TAB
addSection(tabProgress, "Race Stage 4 (V4) Trials")
local raceNames = {}
for rName, _ in pairs(GameData.RaceTrials) do table.insert(raceNames, rName) end
table.sort(raceNames)
if #raceNames == 0 then raceNames = {"Human", "Rabbit", "Shark", "Angel", "Cyborg", "Ghoul", "Draco"} end
addCycle(tabProgress, "Active Race Routine", raceNames, Config.SelectedRace, function(v) Config.SelectedRace = v end)
addToggle(tabProgress, "Run Race V4 Trial Driver", Config.RunRaceTrial, function(v) Config.RunRaceTrial = v end)

addSection(tabProgress, "Stats, Mastery & Buffs")
addCycle(tabProgress, "Stat Build", {"Melee", "Blade", "Ranged", "Defense", "Ability"}, Config.StatBuild, function(v) Config.StatBuild = v end)
addInput(tabProgress, "Points per Cycle (Ratio)", tostring(Config.StatRatio), function(txt)
    local n = tonumber(txt)
    if n and n >= 1 then Config.StatRatio = math.floor(n) end
end)
addToggle(tabProgress, "Auto Allocate Stat Points", Config.AutoStats, function(v) Config.AutoStats = v end)
addInput(tabProgress, "Target Mastery Level", tostring(Config.TargetMastery), function(txt)
    local n = tonumber(txt)
    if n and n >= 1 then Config.TargetMastery = math.floor(n) end
end)
addToggle(tabProgress, "Auto-Mastery Farm", Config.AutoMastery, function(v) Config.AutoMastery = v end)
addToggle(tabProgress, "Auto-Toggle Combat Aura (Buso)", Config.AutoAura, function(v) Config.AutoAura = v end)
addToggle(tabProgress, "Observation Skill Training Mode", Config.ObservationTraining, function(v) Config.ObservationTraining = v end)

addSection(tabProgress, "Hidden / Secret Quests (game_data.lua)")
local hqNames = {}
for _, hq in ipairs(GameData.HiddenQuests) do table.insert(hqNames, hq.Name) end
if #hqNames > 0 then
    addCycle(tabProgress, "Hidden Quest", hqNames, hqNames[1], function(v)
        for i, name in ipairs(hqNames) do
            if name == v then Config.SelectedHiddenQuest = i break end
        end
    end)
end
addToggle(tabProgress, "Run Selected Hidden Quest", Config.RunHiddenQuest, function(v) Config.RunHiddenQuest = v end)

-- 6. TELEPORTS TAB
addSection(tabTeleports, "Region Islands & Search")
addToggle(tabTeleports, "Auto-Teleport to Current Target/NPC", Config.AutoTeleportQuest, function(v) Config.AutoTeleportQuest = v end)
local searchText = ""
local tpListFrame = Instance.new("Frame")
tpListFrame.Size = UDim2.new(1, 0, 0, 0)
tpListFrame.AutomaticSize = Enum.AutomaticSize.Y
tpListFrame.BackgroundTransparency = 1
local tpLayout = Instance.new("UIListLayout", tpListFrame)
tpLayout.Padding = UDim.new(0, 4)

local function rebuildTeleportList()
    for _, c in ipairs(tpListFrame:GetChildren()) do
        if c:IsA("GuiObject") then c:Destroy() end
    end
    for r = 1, 3 do
        for _, isl in ipairs(GameData.Islands[r] or {}) do
            if searchText == "" or string.find(string.lower(isl.Name), string.lower(searchText), 1, true) then
                addButton(tpListFrame, string.format("[R%d] %s", r, isl.Name), function()
                    statusText = "Teleporting -> " .. isl.Name
                    tweenTo(CFrame.new(isl.Pos + Vector3.new(0, 5, 0)))
                end)
            end
        end
    end
end

addInput(tabTeleports, "Search island...", "", function(txt)
    searchText = txt
    rebuildTeleportList()
end)
tpListFrame.Parent = tabTeleports
rebuildTeleportList()

addSection(tabTeleports, "Custom Waypoints")
local customWaypoints = {}
local wpNameInput = addInput(tabTeleports, "Waypoint name...", "MySpot", nil)
addButton(tabTeleports, "Save Current Position as Waypoint", function()
    local _, hrp = getChar()
    if not hrp then return end
    local name = (wpNameInput.Text ~= "" and wpNameInput.Text) or ("WP_" .. (#customWaypoints + 1))
    customWaypoints[name] = {hrp.Position.X, hrp.Position.Y, hrp.Position.Z}
    if type(writefile) == "function" then
        pcall(writefile, Config.WaypointsFile, HttpService:JSONEncode(customWaypoints))
    end
    notify("Waypoints", "Saved: " .. name)
end)
addButton(tabTeleports, "Load & Teleport to Named Waypoint", function()
    if type(isfile) == "function" and isfile(Config.WaypointsFile) then
        pcall(function()
            customWaypoints = HttpService:JSONDecode(readfile(Config.WaypointsFile))
        end)
    end
    local wp = customWaypoints[wpNameInput.Text]
    if wp then
        tweenTo(CFrame.new(wp[1], wp[2], wp[3]))
    else
        notify("Waypoints", "Not found: " .. wpNameInput.Text)
    end
end)

-- 7. MISC TAB
addSection(tabMisc, "Connection & Rewards")
addToggle(tabMisc, "Auto-Rejoin on Disconnect", Config.AutoRejoin, function(v) Config.AutoRejoin = v end)
addButton(tabMisc, "Server Hop (Lowest/Random Server)", function()
    local ok, res = pcall(function()
        return HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=50"))
    end)
    if ok and res and res.data then
        for _, srv in ipairs(res.data) do
            if srv.id ~= game.JobId and srv.playing < srv.maxPlayers then
                TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LocalPlayer)
                return
            end
        end
    end
    TeleportService:Teleport(game.PlaceId, LocalPlayer)
end)
addToggle(tabMisc, "Auto-Claim Daily/Event Rewards", Config.AutoClaimRewards, function(v) Config.AutoClaimRewards = v end)

addSection(tabMisc, "Player Target Helper (Dueling)")
local playerCycleBtn
local function getOtherPlayerNames()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then table.insert(list, p.Name) end
    end
    if #list == 0 then table.insert(list, "None") end
    return list
end
local pNames = getOtherPlayerNames()
Config.SelectedPlayer = pNames[1]
playerCycleBtn = addCycle(tabMisc, "Target Player", pNames, Config.SelectedPlayer, function(v) Config.SelectedPlayer = v end)
addButton(tabMisc, "Refresh Player List", function()
    local list = getOtherPlayerNames()
    Config.SelectedPlayer = list[1]
    playerCycleBtn.Text = "Target Player: " .. Config.SelectedPlayer
end)
addButton(tabMisc, "Travel to Selected Player", function()
    local target = Players:FindFirstChild(Config.SelectedPlayer)
    local tHrp = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
    if tHrp then
        statusText = "Traveling to " .. target.Name
        tweenTo(tHrp.CFrame * CFrame.new(0, 4, 4))
    else
        notify("Player Helper", "Target not found or has no character.")
    end
end)

--==============================================================================
-- BACKGROUND ENGINES
--==============================================================================
-- 1. Noclip & Status Updater
table.insert(connections, RunService.Stepped:Connect(function()
    StatusLbl.Text = "Status: " .. statusText
    local activeMovement = Config.AutoFarm or Config.AutoWorldBoss or Config.AutoSeaHunt
        or Config.AutoClearRaid or Config.DungeonMode or Config.RunRaceTrial or Config.RunHiddenQuest
    if not activeMovement then return end
    local char, hrp = getChar()
    if char and hrp then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
        hrp.Velocity = Vector3.zero
    end
end))

-- 2. Auto-Rejoin on Teleport/Disconnect prompt
pcall(function()
    local promptGui = CoreGui:WaitForChild("RobloxPromptGui", 5)
    local overlay = promptGui and promptGui:WaitForChild("promptOverlay", 5)
    if overlay then
        table.insert(connections, overlay.ChildAdded:Connect(function(child)
            if Config.AutoRejoin and child.Name == "ErrorPrompt" then
                task.wait(2)
                TeleportService:Teleport(game.PlaceId, LocalPlayer)
            end
        end))
    end
end)

-- 3. Main Auto Farm Loop
task.spawn(function()
    while alive do
        if Config.AutoFarm then
            pcall(function()
                local lvl = getPlayerLevel()
                if tryStoryUnlock(lvl) then
                    task.wait(1)
                    return
                end
                collectNearbyDrops()

                if Config.FarmMode == "Fast" then
                    local enemy = findEnemy(nil)
                    if enemy then
                        statusText = "Fast Farm: " .. enemy.Name
                        local eHrp = enemy.HumanoidRootPart
                        local hover = eHrp.CFrame * CFrame.new(0, Config.FarmHeight, 0)
                        tweenTo(hover)
                        if (LocalPlayer.Character.HumanoidRootPart.Position - hover.Position).Magnitude <= 35 then
                            bringMobs(enemy.Name, eHrp.Position)
                            attackMob(enemy)
                        end
                    else
                        statusText = "Fast Farm: Searching..."
                    end
                    task.wait(Config.FastCooldownFloor)
                    return
                elseif Config.FarmMode == "Boss" then
                    local bossName = Config.SelectedBoss ~= "Any" and Config.SelectedBoss or nil
                    local targetBoss = nil
                    for _, b in ipairs(GameData.Bosses) do
                        if b.Region == currentRegion and (not bossName or b.Name == bossName) then
                            local e = findEnemy(b.Mob)
                            if e then targetBoss = e break end
                        end
                    end
                    if targetBoss then
                        statusText = "Boss: " .. targetBoss.Name
                        local hover = targetBoss.HumanoidRootPart.CFrame * CFrame.new(0, Config.FarmHeight, 0)
                        tweenTo(hover)
                        if (LocalPlayer.Character.HumanoidRootPart.Position - hover.Position).Magnitude <= 35 then
                            attackMob(targetBoss)
                        end
                    else
                        statusText = "Waiting for Boss..."
                    end
                else
                    -- Normal Quest Progression
                    local q = getQuestForLevel(lvl, currentRegion)
                    if q then
                        local hasAny, matches = hasActiveQuest(q.Mob)
                        if not hasAny or not matches then
                            if hasAny and not matches then
                                pcall(function() CommF_:InvokeServer("AbandonQuest") end)
                                task.wait(0.2)
                            end
                            local _, hrp = getChar()
                            if hrp then
                                statusText = "Quest NPC: " .. q.Mob
                                if (hrp.Position - q.NPC).Magnitude > 15 then
                                    tweenTo(CFrame.new(q.NPC + Vector3.new(0, 4, 0)))
                                    task.wait(0.15)
                                    return
                                end
                                stopTween()
                                pcall(function() CommF_:InvokeServer("StartQuest", q.Quest, q.Level) end)
                                task.wait(0.25)
                            end
                        end

                        local enemy = findEnemy(q.Mob)
                        if enemy then
                            statusText = "Farming: " .. q.Mob
                            local eHrp = enemy.HumanoidRootPart
                            local hover = eHrp.CFrame * CFrame.new(0, Config.FarmHeight, 0)
                            tweenTo(hover)
                            if (LocalPlayer.Character.HumanoidRootPart.Position - hover.Position).Magnitude <= 35 then
                                bringMobs(q.Mob, eHrp.Position)
                                attackMob(enemy)
                            end
                        else
                            statusText = "Waiting: " .. q.Mob
                            tweenTo(CFrame.new(q.Spawn + Vector3.new(0, 20, 0)))
                        end
                    end
                end
            end)
            task.wait(0.12)
        else
            task.wait(0.25)
        end
    end
end)

-- 4. Ability Items / Fruit Finder, Dealer & Mirage Solver Loop
task.spawn(function()
    local lastStockCheck = 0
    while alive do
        if Config.ItemFinder or Config.SpawnWatcher or Config.AutoStoreDuplicates or Config.RareIslandSolver then
            pcall(function()
                local _, hrp = getChar()
                local lines = {}
                local now = os.clock()
                for _, obj in ipairs(workspace:GetChildren()) do
                    if (obj:IsA("Tool") or obj:IsA("Model")) and (string.find(obj.Name, "Fruit", 1, true) or obj:FindFirstChild("Handle")) then
                        local part = obj:FindFirstChild("Handle") or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
                        if part then
                            if not itemTrackers[obj] then
                                itemTrackers[obj] = {Name = obj.Name, DespawnAt = now + 1200}
                                if Config.SpawnWatcher then
                                    notify("Item Spawned", obj.Name)
                                end
                            end
                            local dist = hrp and math.floor((part.Position - hrp.Position).Magnitude) or 0
                            local rem = math.max(0, math.floor(itemTrackers[obj].DespawnAt - now))
                            table.insert(lines, string.format("%s | %dm | %ds", obj.Name, dist, rem))

                            if Config.AutoEquipBetterItem and hrp then
                                for _, wl in ipairs(Config.ItemWhitelist) do
                                    if string.find(string.lower(obj.Name), string.lower(wl), 1, true) then
                                        tweenTo(part.CFrame)
                                        break
                                    end
                                end
                            end
                        end
                    end
                end
                if Config.ItemFinder then
                    itemListLabel.Text = (#lines > 0) and table.concat(lines, "\n") or "  No ability items detected."
                end

                if Config.AutoStoreDuplicates then
                    for _, container in ipairs({LocalPlayer:FindFirstChild("Backpack"), LocalPlayer.Character}) do
                        if container then
                            for _, t in ipairs(container:GetChildren()) do
                                if t:IsA("Tool") and string.find(t.Name, "Fruit", 1, true) then
                                    local fruitId = t:GetAttribute("OriginalName") or t.Name
                                    pcall(function() CommF_:InvokeServer("StoreFruit", fruitId, t) end)
                                end
                            end
                        end
                    end
                end

                if Config.AutoBuyStock and now - lastStockCheck > 30 then
                    lastStockCheck = now
                    local ok, stock = pcall(function() return CommF_:InvokeServer("GetFruits") end)
                    if ok and type(stock) == "table" then
                        for _, entry in ipairs(stock) do
                            if entry.OnSale then
                                for _, wl in ipairs(Config.ItemWhitelist) do
                                    if string.find(string.lower(tostring(entry.Name)), string.lower(wl), 1, true) then
                                        if Config.SpawnWatcher then notify("Dealer Stock", entry.Name .. " in stock!") end
                                        pcall(function() CommF_:InvokeServer("BuyFruit", entry.Name) end)
                                    end
                                end
                            end
                        end
                    end
                end

                if Config.RareIslandSolver and hrp then
                    local map = workspace:FindFirstChild("Map")
                    local mirage = map and map:FindFirstChild(GameData.WorldEvents.RareIslandName)
                    if mirage then
                        for _, d in ipairs(mirage:GetDescendants()) do
                            if d:IsA("BasePart") then
                                for _, pname in ipairs(GameData.WorldEvents.RarePieceNames) do
                                    if string.find(d.Name, pname, 1, true) then
                                        statusText = "Mirage: Collecting " .. d.Name
                                        tweenTo(d.CFrame)
                                        task.wait(0.4)
                                    end
                                end
                            end
                        end
                        notify("Rare Island", "Mirage Island scan complete!")
                    end
                end
            end)
        end
        task.wait(0.8)
    end
end)

-- 5. World Events (Region 3) & Raids Loop
task.spawn(function()
    while alive do
        pcall(function()
            local _, hrp = getChar()
            if Config.AutoWorldBoss then
                for _, wb in ipairs(GameData.WorldEvents.WorldBosses) do
                    local boss = findEnemy(wb)
                    if boss then
                        statusText = "World Boss: " .. boss.Name
                        tweenTo(boss.HumanoidRootPart.CFrame * CFrame.new(0, Config.FarmHeight, 0))
                        attackMob(boss)
                        collectNearbyDrops()
                        break
                    end
                end
            end

            if Config.AutoSeaHunt and hrp then
                local sbFolder = workspace:FindFirstChild("SeaBeasts")
                local targetSea = sbFolder and sbFolder:FindFirstChildWhichIsA("Model")
                if targetSea and targetSea.PrimaryPart then
                    statusText = "Sea Hunt: " .. targetSea.Name
                    tweenTo(targetSea.PrimaryPart.CFrame * CFrame.new(0, 35, 0))
                    attackMob(targetSea)
                else
                    tweenTo(CFrame.new(GameData.WorldEvents.SeaZonePos))
                end
            end

            if Config.AutoCollectObjects and hrp then
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if obj:IsA("BasePart") then
                        for _, f in ipairs(Config.ObjectFilter) do
                            if obj.Name == f then
                                tweenTo(obj.CFrame)
                                task.wait(0.25)
                                break
                            end
                        end
                    end
                end
            end

            if Config.AutoBuyChip then
                pcall(function() CommF_:InvokeServer("RaidsNpc", "Select", Config.SelectedRaid) end)
            end
            if Config.AutoJoinRaid then
                local btnPos = (currentRegion == 3) and GameData.Raids.CastleButtonPos or GameData.Raids.LabButtonPos
                if btnPos then tweenTo(CFrame.new(btnPos)) end
            end
            if Config.AutoClearRaid or Config.DungeonMode then
                local mob = findEnemy(nil)
                if mob then
                    statusText = Config.DungeonMode and ("Dungeon: " .. mob.Name) or ("Raid: " .. mob.Name)
                    tweenTo(mob.HumanoidRootPart.CFrame * CFrame.new(0, Config.FarmHeight, 0))
                    bringMobs(nil, mob.HumanoidRootPart.Position)
                    attackMob(mob)
                end
            end
        end)
        task.wait(0.25)
    end
end)

-- 6. Progression Loop (Stats, Race V4 Driver, Hidden Quests, Observation)
local STAT_MAP = {
    Melee = "Melee",
    Blade = "Sword",
    Ranged = "Gun",
    Defense = "Defense",
    Ability = "Demon Fruit",
}
task.spawn(function()
    while alive do
        pcall(function()
            if Config.AutoStats then
                local statKey = STAT_MAP[Config.StatBuild] or "Melee"
                pcall(function() CommF_:InvokeServer("AddPoint", statKey, Config.StatRatio) end)
            end

            if Config.AutoMastery then
                local tool = equipBestWeapon()
                if tool and getToolScore(tool) >= Config.TargetMastery then
                    statusText = "Target Mastery Reached (" .. Config.TargetMastery .. ")"
                end
            end

            if Config.RunRaceTrial then
                local routine = GameData.RaceTrials[Config.SelectedRace]
                if routine and routine.Steps then
                    for _, step in ipairs(routine.Steps) do
                        if not Config.RunRaceTrial then break end
                        statusText = "Race Trial (" .. Config.SelectedRace .. "): " .. step.Type
                        if step.Type == "Wait" then
                            task.wait(step.Duration or 1)
                        elseif step.Type == "MoveTo" and typeof(step.Target) == "Vector3" then
                            tweenTo(CFrame.new(step.Target))
                            task.wait(1)
                        elseif step.Type == "TouchPart" then
                            local part = workspace:FindFirstChild(step.Target, true)
                            if part and part:IsA("BasePart") then tweenTo(part.CFrame) end
                            task.wait(0.5)
                        elseif step.Type == "AttackNearest" then
                            local mob = findEnemy(nil)
                            if mob then
                                tweenTo(mob.HumanoidRootPart.CFrame * CFrame.new(0, 12, 0))
                                attackMob(mob)
                            end
                            task.wait(0.2)
                        elseif step.Type == "Interact" then
                            local obj = workspace:FindFirstChild(step.Target, true)
                            if obj and obj:IsA("BasePart") then tweenTo(obj.CFrame) end
                            task.wait(0.5)
                        end
                    end
                end
            end

            if Config.RunHiddenQuest then
                local hq = GameData.HiddenQuests[Config.SelectedHiddenQuest]
                if hq then
                    statusText = "Hidden Quest: " .. hq.Name
                    tweenTo(CFrame.new(hq.NPC + Vector3.new(0, 4, 0)))
                    if hq.Remote then
                        pcall(function() CommF_:InvokeServer(unpack(hq.Remote)) end)
                    end
                    local mob = findEnemy(hq.Mob)
                    if mob then
                        tweenTo(mob.HumanoidRootPart.CFrame * CFrame.new(0, Config.FarmHeight, 0))
                        attackMob(mob)
                    end
                end
            end

            if Config.ObservationTraining then
                local mob = findEnemy(nil)
                if mob then
                    statusText = "Observation Training"
                    tweenTo(mob.HumanoidRootPart.CFrame * CFrame.new(0, 4, 5))
                    task.wait(1.5)
                    tweenTo(mob.HumanoidRootPart.CFrame * CFrame.new(0, 35, 0))
                    task.wait(1.5)
                end
            end

            if Config.AutoClaimRewards then
                for _, r in ipairs(GameData.RewardRemotes) do
                    local rem = Remotes:FindFirstChild(r.Remote)
                    if rem and rem:IsA("RemoteFunction") then
                        pcall(function() rem:InvokeServer(unpack(r.Args)) end)
                    elseif rem and rem:IsA("RemoteEvent") then
                        pcall(function() rem:FireServer(unpack(r.Args)) end)
                    end
                end
            end
        end)
        task.wait(0.5)
    end
end)

getgenv()._BloxHubCleanup = function()
    alive = false
    Config.AutoFarm = false
    stopTween()
    for _, c in ipairs(connections) do
        pcall(function() c:Disconnect() end)
    end
    if ScreenGui then ScreenGui:Destroy() end
end

print("[Bloxfruit Hub] Loaded successfully! Region:", currentRegion)
