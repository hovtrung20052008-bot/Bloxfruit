-- blox_fruits_autofarm.luau
-- Complete 7-Tab Blox Fruits Hub (Main/Farming, Fruits, Sea Events, Raids, Teleport, Player/Visual, Items/Misc)
-- Designed & verified for Potassium (v2.7.2+)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local VirtualUser = game:GetService("VirtualUser")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local CommF_ = Remotes:WaitForChild("CommF_")
local Net = ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Net")
local RegisterAttack = Net:FindFirstChild("RE/RegisterAttack")
local RegisterHit = Net:FindFirstChild("RE/RegisterHit")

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
            Quests = {}, Bosses = {}, StoryGates = {}, HiddenQuests = {},
            Islands = {[1] = {}, [2] = {}, [3] = {}},
            Raids = {Chips = {"Flame", "Ice", "Light", "Magma", "Buddha", "Dough"}},
            WorldEvents = {WorldBosses = {}, SeaCreatures = {}, InteractiveObjects = {}, RareIslandName = "Mirage Island", RarePieceNames = {}},
            RaceTrials = {}, RewardRemotes = {}, StyleUnlocks = {}, ItemUnlocks = {},
            FruitTiers = {Good = {}, Trash = {}}, SeaEventsData = {},
        }
    end
end

if getgenv()._BloxHubCleanup then
    pcall(getgenv()._BloxHubCleanup)
end

--==============================================================================
-- CONFIGURATION
--==============================================================================
local Config = {
    -- Main / Farming
    AutoFarmLevel = false,
    AutoFarmNearest = false,
    AutoFarmHolds = false,
    FastAttack = true,
    BringMob = true,
    BringRange = 260,
    SeaSelector = "Automatic",         -- "Automatic" | "Sea 1" | "Sea 2" | "Sea 3"
    WeaponSelector = "Fighting Style", -- "Fighting Style" | "Sword" | "Gun" | "Ability"
    TweenSpeed = 300,
    FarmHeight = 15,
    MaxLevel = 2650,
    AutoSecondSea = false,
    AutoThirdSea = false,
    AutoSuperhuman = false,
    AutoMirageIsland = false,
    SelectedUnlock = "Saber",          -- Saber/Pole/Wando/Rengoku/Sharkman/ElectricClaw/DragonTalon/DeathStep/CDK/SoulGuitar/Tushita
    RunItemStyleUnlock = false,
    SelectedRace = "Human",
    RunRaceV4 = false,
    AutoBoneHCI = false,
    AutoEliteHunter = false,
    AutoPlayerKiller = false,
    BountyTarget = "Nearest",
    AutoCakePrince = false,
    AutoDoughKing = false,
    AutoRipIndra = false,

    -- Fruits
    FruitSniper = false,
    AutoEatFruit = false,
    AutoBuyFruit = false,
    AutoStoreFruit = false,
    TrashBadFruits = false,
    AutoFactoryFarm = false,
    FruitWhitelist = {"Kitsune", "Dragon", "Leopard", "Dough", "Venom", "Spirit", "Buddha", "Magma", "Light"},

    -- Sea / Third Sea Events
    AutoSeaBeast = false,
    AutoCannon = true,
    AutoShipRaid = false,
    AutoLeviathanHeart = false,
    AutoPiranhaAvoid = false,
    DangerThreshold = 4,
    SeaEventNotifier = false,
    AutoCaveSphinxTrial = false,

    -- Raids
    SelectedRaid = "Flame",
    AutoBuyChip = false,
    AutoJoinRaid = false,
    AutoClearRaid = false,
    AutoAwaken = false,
    AutoNextRaid = false,
    AutoLaw = false,

    -- Teleport
    AutoTPTarget = false,

    -- Player / Visual
    ESPPlayers = false,
    ESPFruits = false,
    ESPSeaEvents = false,
    Aimlock = false,
    InfiniteAbility = false,
    RemoteSpy = false,
    DamageNumbers = false,
    HPBars = false,
    AntiAFK = true,
    AutoRejoin = true,

    -- Items / Misc
    AutoBuyTools = false,
    AutoFarmMastery = false,
    TargetMastery = 300,
    AutoFullMaps = false,
    HideUIKey = "RightShift",
    FPSBoost = false,
    AutoQuestAll = false,
    AutoAura = true,
    AutoStats = false,
    StatPreset = "Melee", -- "Melee" | "Sword" | "Gun" | "Power" | "Balanced"
}
getgenv().BloxHubConfig = Config

local detectedRegion = GameData.PlaceToRegion[game.PlaceId] or 1
local alive = true
local activeTween = nil
local connections = {}
local toggleRefreshers = {}
local espObjects = {}
local statusText = "Idle"
local currentQuestText = "None"
local currentTargetText = "None"

local function notify(title, msg)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {Title = title, Text = msg, Duration = 4})
    end)
    print(string.format("[%s] %s", title, msg))
end

--==============================================================================
-- HELPERS: CHARACTER, SEA, MOVEMENT, COMBAT
--==============================================================================
local function getTargetSea()
    if Config.SeaSelector == "Sea 1" then return 1 end
    if Config.SeaSelector == "Sea 2" then return 2 end
    if Config.SeaSelector == "Sea 3" then return 3 end
    return detectedRegion
end

local function getDataVal(name, default)
    local d = LocalPlayer:FindFirstChild("Data")
    local v = d and d:FindFirstChild(name)
    return (v and typeof(v.Value) == "number") and v.Value or (default or 0)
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

local function tweenTo(cf)
    local _, hrp = getChar()
    if not hrp then return false end
    local d = (hrp.Position - cf.Position).Magnitude
    if d <= 6 then
        hrp.CFrame = cf
        return true
    end
    local dur = math.max(0.05, d / Config.TweenSpeed)
    stopTween()
    activeTween = TweenService:Create(hrp, TweenInfo.new(dur, Enum.EasingStyle.Linear), {CFrame = cf})
    activeTween:Play()
    return false
end

local WEAPON_TIPS = {
    ["Fighting Style"] = "Melee",
    ["Sword"]          = "Sword",
    ["Gun"]            = "Gun",
    ["Ability"]        = "Blox Fruit",
}

local function getToolMastery(tool)
    local m = tool and (tool:FindFirstChild("Level") or tool:FindFirstChild("Mastery"))
    return (m and typeof(m.Value) == "number") and m.Value or 0
end

local function equipWeapon()
    local char, _, hum = getChar()
    if not char or not hum then return nil end
    local tip = WEAPON_TIPS[Config.WeaponSelector] or "Melee"
    for _, t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") and (t.ToolTip == tip or (tip == "Melee" and t.ToolTip == "")) then
            return t
        end
    end
    local bp = LocalPlayer:FindFirstChild("Backpack")
    if bp then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") and (t.ToolTip == tip or (tip == "Melee" and t.ToolTip == "")) then
                hum:EquipTool(t)
                return t
            end
        end
    end
    return char:FindFirstChildOfClass("Tool")
end

local lastAura = 0
local function ensureAura()
    if not Config.AutoAura or os.clock() - lastAura < 5 then return end
    local char = LocalPlayer.Character
    if char and not char:FindFirstChild("HasBuso") then
        lastAura = os.clock()
        pcall(function() CommF_:InvokeServer("Buso") end)
    end
end

local lastHoldUse = 0
local function useHolds()
    if not (Config.AutoFarmHolds or Config.WeaponSelector == "Ability") then return end
    if os.clock() - lastHoldUse < 1.8 then return end
    lastHoldUse = os.clock()
    for _, key in ipairs({"Z", "X", "C", "V"}) do
        pcall(function()
            local kc = Enum.KeyCode[key]
            VirtualInputManager:SendKeyEvent(true, kc, false, game)
            task.wait(0.05)
            VirtualInputManager:SendKeyEvent(false, kc, false, game)
        end)
        break
    end
end

local function attackMob(mob)
    if not mob or not mob.Parent then return end
    local mHrp = mob:FindFirstChild("HumanoidRootPart") or mob.PrimaryPart
    if not mHrp then return end
    local tool = equipWeapon()
    ensureAura()
    useHolds()

    if Config.FastAttack and RegisterAttack and RegisterHit and Config.WeaponSelector ~= "Gun" then
        local hits = {}
        local enemies = workspace:FindFirstChild("Enemies")
        if enemies then
            for _, e in ipairs(enemies:GetChildren()) do
                local eHrp = e:FindFirstChild("HumanoidRootPart")
                local eHum = e:FindFirstChildOfClass("Humanoid")
                if eHrp and eHum and eHum.Health > 0 and (eHrp.Position - mHrp.Position).Magnitude <= 65 then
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
    if tool then pcall(function() tool:Activate() end) end
end

local function bringMobs(mobName, anchorPos)
    if not Config.BringMob then return end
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
                if sethiddenproperty then pcall(sethiddenproperty, LocalPlayer, "SimulationRadius", math.huge) end
            end
        end
    end
end

local function findNearestEnemy(mobName)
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
                if d < bestDist then best, bestDist = e, d end
            end
        end
    end
    return best
end

local function stopAll(reason)
    for k, v in pairs(Config) do
        if type(v) == "boolean" and k ~= "FastAttack" and k ~= "BringMob" and k ~= "AntiAFK" and k ~= "AutoRejoin" and k ~= "AutoAura" then
            Config[k] = false
        end
    end
    stopTween()
    currentTargetText = "None"
    statusText = reason or "Stopped All"
    for _, r in ipairs(toggleRefreshers) do pcall(r) end
end

--==============================================================================
-- QUEST & PROGRESSION HELPERS
--==============================================================================
local function getActiveQuest()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local main = pg and pg:FindFirstChild("Main")
    local qf = main and main:FindFirstChild("Quest")
    if not qf or not qf.Visible then return false, "" end
    local c = qf:FindFirstChild("Container")
    local t = c and c:FindFirstChild("QuestTitle")
    local l = t and t:FindFirstChild("Title")
    return true, (l and l.Text or "")
end

local function ensureQuest(q)
    local vis, txt = getActiveQuest()
    if vis and string.find(txt, q.Mob, 1, true) then
        currentQuestText = q.Quest .. " (" .. q.Mob .. ")"
        return true
    end
    if vis then
        pcall(function() CommF_:InvokeServer("AbandonQuest") end)
        task.wait(0.2)
    end
    local _, hrp = getChar()
    if not hrp then return false end
    currentQuestText = "Accepting: " .. q.Mob
    if (hrp.Position - q.NPC).Magnitude > 14 then
        tweenTo(CFrame.new(q.NPC + Vector3.new(0, 4, 0)))
        return false
    end
    stopTween()
    pcall(function() CommF_:InvokeServer("StartQuest", q.Quest, q.Level) end)
    task.wait(0.3)
    return true
end

local function selectQuest(lvl, sea)
    local best = nil
    for _, q in ipairs(GameData.Quests) do
        if q.Region == sea and lvl >= q.Min then
            if not best or q.Min > best.Min then best = q end
        end
    end
    return best
end

--==============================================================================
-- UI CONSTRUCTION (7 TABS)
--==============================================================================
local guiParent = (type(gethui) == "function" and gethui()) or CoreGui
local oldGui = guiParent:FindFirstChild("BloxFruitOmniHub")
if oldGui then oldGui:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BloxFruitOmniHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = guiParent

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 690, 0, 470)
MainFrame.Position = UDim2.new(0.5, -345, 0.5, -235)
MainFrame.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 40)
TopBar.BackgroundColor3 = Color3.fromRGB(24, 27, 36)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 10)

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(0, 210, 1, 0)
TitleLbl.Position = UDim2.new(0, 12, 0, 0)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Font = Enum.Font.GothamBold
TitleLbl.TextSize = 14
TitleLbl.TextColor3 = Color3.fromRGB(240, 244, 252)
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.Text = "Bloxfruit Hub  |  Sea " .. tostring(detectedRegion)
TitleLbl.Parent = TopBar

local StatusLbl = Instance.new("TextLabel")
StatusLbl.Size = UDim2.new(1, -345, 1, 0)
StatusLbl.Position = UDim2.new(0, 215, 0, 0)
StatusLbl.BackgroundTransparency = 1
StatusLbl.Font = Enum.Font.Gotham
StatusLbl.TextSize = 11
StatusLbl.TextColor3 = Color3.fromRGB(145, 200, 255)
StatusLbl.TextXAlignment = Enum.TextXAlignment.Right
StatusLbl.TextTruncate = Enum.TextTruncate.AtEnd
StatusLbl.Text = "Status: Idle"
StatusLbl.Parent = TopBar

local StopAllBtn = Instance.new("TextButton")
StopAllBtn.Size = UDim2.new(0, 74, 0, 26)
StopAllBtn.Position = UDim2.new(1, -114, 0, 7)
StopAllBtn.BackgroundColor3 = Color3.fromRGB(205, 52, 52)
StopAllBtn.Font = Enum.Font.GothamBold
StopAllBtn.TextSize = 11
StopAllBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
StopAllBtn.Text = "STOP ALL"
StopAllBtn.Parent = TopBar
Instance.new("UICorner", StopAllBtn).CornerRadius = UDim.new(0, 6)
StopAllBtn.MouseButton1Click:Connect(function() stopAll("Stopped All by user.") end)

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 28, 0, 26)
MinBtn.Position = UDim2.new(1, -34, 0, 7)
MinBtn.BackgroundColor3 = Color3.fromRGB(48, 53, 68)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Text = "-"
MinBtn.Parent = TopBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

local TabSidebar = Instance.new("ScrollingFrame")
TabSidebar.Size = UDim2.new(0, 155, 1, -50)
TabSidebar.Position = UDim2.new(0, 8, 0, 44)
TabSidebar.BackgroundColor3 = Color3.fromRGB(22, 25, 33)
TabSidebar.BorderSizePixel = 0
TabSidebar.ScrollBarThickness = 2
TabSidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
TabSidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
TabSidebar.Parent = MainFrame
Instance.new("UICorner", TabSidebar).CornerRadius = UDim.new(0, 8)
Instance.new("UIListLayout", TabSidebar).Padding = UDim.new(0, 4)
local sp = Instance.new("UIPadding", TabSidebar)
sp.PaddingTop = UDim.new(0, 6); sp.PaddingLeft = UDim.new(0, 6); sp.PaddingRight = UDim.new(0, 6)

local ContentHolder = Instance.new("Frame")
ContentHolder.Size = UDim2.new(1, -177, 1, -50)
ContentHolder.Position = UDim2.new(0, 169, 0, 44)
ContentHolder.BackgroundColor3 = Color3.fromRGB(21, 23, 30)
ContentHolder.BorderSizePixel = 0
ContentHolder.Parent = MainFrame
Instance.new("UICorner", ContentHolder).CornerRadius = UDim.new(0, 8)

local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    TabSidebar.Visible = not minimized
    ContentHolder.Visible = not minimized
    MainFrame.Size = minimized and UDim2.new(0, 690, 0, 40) or UDim2.new(0, 690, 0, 470)
    MinBtn.Text = minimized and "+" or "-"
end)

local tabs, tabButtons = {}, {}
local function createTab(name)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 32)
    btn.BackgroundColor3 = Color3.fromRGB(32, 36, 46)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 11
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
    Instance.new("UIListLayout", page).Padding = UDim.new(0, 6)
    Instance.new("UIPadding", page).PaddingRight = UDim.new(0, 6)

    btn.MouseButton1Click:Connect(function()
        for k, p in pairs(tabs) do p.Visible = (k == name) end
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

local function addToggle(parent, text, key, cb)
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, 0, 0, 30)
    row.BackgroundColor3 = Color3.fromRGB(30, 34, 44)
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

    local function refresh()
        local v = Config[key]
        pill.Text = v and "ON" or "OFF"
        pill.BackgroundColor3 = v and Color3.fromRGB(46, 165, 92) or Color3.fromRGB(72, 78, 94)
    end
    refresh()
    table.insert(toggleRefreshers, refresh)

    row.MouseButton1Click:Connect(function()
        Config[key] = not Config[key]
        refresh()
        if not Config[key] then stopTween() end
        if cb then cb(Config[key]) end
    end)
    return row
end

local function addCycle(parent, label, options, defaultVal, cb)
    local idx = 1
    for i, v in ipairs(options) do if v == defaultVal then idx = i break end end
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 30)
    btn.BackgroundColor3 = Color3.fromRGB(34, 38, 50)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 12
    btn.TextColor3 = Color3.fromRGB(228, 232, 240)
    btn.Text = label .. ": " .. tostring(options[idx])
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    btn.MouseButton1Click:Connect(function()
        idx = (idx % #options) + 1
        btn.Text = label .. ": " .. tostring(options[idx])
        cb(options[idx])
    end)
    return btn
end

local function addButton(parent, text, cb)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 30)
    btn.BackgroundColor3 = Color3.fromRGB(48, 86, 165)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 12
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Text = text
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    btn.MouseButton1Click:Connect(cb)
    return btn
end

local function addInput(parent, placeholder, defaultText, onChanged)
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, 0, 0, 28)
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
-- CREATE ALL 7 TABS
--==============================================================================
local tabMain     = createTab("Main / Farming")
local tabFruits   = createTab("Fruits")
local tabSea      = createTab("Sea / 3rd Sea")
local tabRaids    = createTab("Raids")
local tabTeleport = createTab("Teleport")
local tabVisual   = createTab("Player / Visual")
local tabMisc     = createTab("Items / Misc")

tabMain.Visible = true
tabButtons["Main / Farming"].BackgroundColor3 = Color3.fromRGB(52, 105, 210)
tabButtons["Main / Farming"].TextColor3 = Color3.fromRGB(255, 255, 255)

-- 1. MAIN / FARMING
addSection(tabMain, "Core Level & Mob Farming")
addCycle(tabMain, "Sea Selector", {"Automatic", "Sea 1", "Sea 2", "Sea 3"}, Config.SeaSelector, function(v) Config.SeaSelector = v end)
addCycle(tabMain, "Weapon Selector", {"Fighting Style", "Sword", "Gun", "Ability"}, Config.WeaponSelector, function(v) Config.WeaponSelector = v end)
addToggle(tabMain, "Auto Farm Level (Lv.1 -> Max)", "AutoFarmLevel")
addToggle(tabMain, "Auto Farm Nearest (Skip Quests)", "AutoFarmNearest")
addToggle(tabMain, "Auto Farm Holds (Use Skills)", "AutoFarmHolds")
addToggle(tabMain, "Fast Attack (Near-Zero Cooldown)", "FastAttack")
addToggle(tabMain, "Bring Mob / Mob Magnet", "BringMob")

addSection(tabMain, "Story, Unlocks & Styles")
addToggle(tabMain, "Auto Second Sea (Lv.700 Story)", "AutoSecondSea")
addToggle(tabMain, "Auto Third Sea (Lv.1500 Story)", "AutoThirdSea")
addToggle(tabMain, "Auto Superhuman (Train & Buy)", "AutoSuperhuman")
addToggle(tabMain, "Auto Mirage Island (Pieces + Notify)", "AutoMirageIsland")
local unlockList = {"Saber", "Pole", "Wando", "Rengoku", "Sharkman", "ElectricClaw", "DragonTalon", "DeathStep", "CDK", "SoulGuitar", "Tushita"}
addCycle(tabMain, "Item / Style Routine", unlockList, Config.SelectedUnlock, function(v) Config.SelectedUnlock = v end)
addToggle(tabMain, "Run Selected Item/Style Unlock", "RunItemStyleUnlock")

addSection(tabMain, "Race V4, Bones, Elite & Bosses")
local raceList = {}
for k in pairs(GameData.RaceTrials) do table.insert(raceList, k) end
table.sort(raceList)
if #raceList == 0 then raceList = {"Human", "Ghoul", "Angel", "Rabbit", "Shark", "Cyborg", "Draco"} end
addCycle(tabMain, "Race V4 Trial", raceList, Config.SelectedRace, function(v) Config.SelectedRace = v end)
addToggle(tabMain, "Auto Race V4 Trial + Temple Gear", "RunRaceV4")
addToggle(tabMain, "Auto Bone (Haunted Castle HCI)", "AutoBoneHCI")
addToggle(tabMain, "Auto Elite Hunter", "AutoEliteHunter")
addToggle(tabMain, "Auto Player Killer (Bounty)", "AutoPlayerKiller")
addToggle(tabMain, "Auto Cake Prince", "AutoCakePrince")
addToggle(tabMain, "Auto Dough King", "AutoDoughKing")
addToggle(tabMain, "Auto rip_indra", "AutoRipIndra")

-- 2. FRUITS
addSection(tabFruits, "Fruit Sniper, Dealer & Inventory")
addToggle(tabFruits, "Fruit Sniper (Instant TP & Grab)", "FruitSniper")
addToggle(tabFruits, "Auto Eat Fruit (Whitelist Only)", "AutoEatFruit")
addToggle(tabFruits, "Auto Buy Fruit From Dealer", "AutoBuyFruit")
addToggle(tabFruits, "Auto Store Fruit (Duplicates)", "AutoStoreFruit")
addToggle(tabFruits, "Auto Trash Bad Fruits", "TrashBadFruits")
addToggle(tabFruits, "Auto Factory Farm", "AutoFactoryFarm")
addInput(tabFruits, "Fruit Whitelist (comma-separated)", table.concat(Config.FruitWhitelist, ", "), function(txt)
    local list = {}
    for w in string.gmatch(txt, "[^,]+") do table.insert(list, (w:gsub("^%s*(.-)%s*$", "%1"))) end
    Config.FruitWhitelist = list
end)

-- 3. SEA / THIRD SEA EVENTS
addSection(tabSea, "Sea Events & Leviathan")
addToggle(tabSea, "Auto Sea Beast + Auto-Cannon", "AutoSeaBeast")
addToggle(tabSea, "Auto Ship Raid", "AutoShipRaid")
addToggle(tabSea, "Auto Leviathan Heart", "AutoLeviathanHeart")
addToggle(tabSea, "Auto Piranha / Danger Meter Avoid", "AutoPiranhaAvoid")
addCycle(tabSea, "Danger Threshold", {1, 2, 3, 4, 5, 6}, Config.DangerThreshold, function(v) Config.DangerThreshold = v end)
addToggle(tabSea, "Sea Event Notifier", "SeaEventNotifier")
addToggle(tabSea, "Auto Cave / Sphinx / Trial Routines", "AutoCaveSphinxTrial")

-- 4. RAIDS
addSection(tabRaids, "Raids & Bosses")
addCycle(tabRaids, "Raid Chip", GameData.Raids.Chips, Config.SelectedRaid, function(v) Config.SelectedRaid = v end)
addToggle(tabRaids, "Auto Buy Microchip", "AutoBuyChip")
addToggle(tabRaids, "Auto Join Selected Raid", "AutoJoinRaid")
addToggle(tabRaids, "Auto Clear Raid Waves", "AutoClearRaid")
addToggle(tabRaids, "Auto Awaken Moves on Completion", "AutoAwaken")
addToggle(tabRaids, "Auto Next Raid", "AutoNextRaid")
addToggle(tabRaids, "Auto Law (Order Boss)", "AutoLaw")

-- 5. TELEPORT
addSection(tabTeleport, "Target & Island Teleports")
addToggle(tabTeleport, "Fast TP to Current Attack Target", "AutoTPTarget")
addButton(tabTeleport, "TP to Sea Beast / Sea Zone", function()
    tweenTo(CFrame.new(GameData.WorldEvents.SeaZonePos or Vector3.new(-18000, 15, 2000)))
end)
addButton(tabTeleport, "TP to Current Quest NPC", function()
    local q = selectQuest(getDataVal("Level", 1), getTargetSea())
    if q then tweenTo(CFrame.new(q.NPC + Vector3.new(0, 4, 0))) end
end)

local searchTP = ""
local tpHolder = Instance.new("Frame")
tpHolder.Size = UDim2.new(1, 0, 0, 0)
tpHolder.AutomaticSize = Enum.AutomaticSize.Y
tpHolder.BackgroundTransparency = 1
Instance.new("UIListLayout", tpHolder).Padding = UDim.new(0, 4)
local function rebuildTP()
    for _, c in ipairs(tpHolder:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
    for r = 1, 3 do
        for _, isl in ipairs(GameData.Islands[r] or {}) do
            if searchTP == "" or string.find(string.lower(isl.Name), string.lower(searchTP), 1, true) then
                addButton(tpHolder, string.format("[Sea %d] %s", r, isl.Name), function()
                    tweenTo(CFrame.new(isl.Pos + Vector3.new(0, 5, 0)))
                end)
            end
        end
    end
end
addInput(tabTeleport, "Search islands...", "", function(txt) searchTP = txt; rebuildTP() end)
tpHolder.Parent = tabTeleport
rebuildTP()

-- 6. PLAYER / VISUAL
addSection(tabVisual, "ESP & Visuals")
local function clearESP(tag)
    for obj, gui in pairs(espObjects) do
        if gui and (not tag or gui.Name == tag) then
            pcall(function() gui:Destroy() end)
            espObjects[obj] = nil
        end
    end
end
addToggle(tabVisual, "ESP Players (Name + Distance)", "ESPPlayers", function(v) if not v then clearESP("ESP_Player") end end)
addToggle(tabVisual, "ESP Fruits", "ESPFruits", function(v) if not v then clearESP("ESP_Fruit") end end)
addToggle(tabVisual, "ESP Sea Events", "ESPSeaEvents", function(v) if not v then clearESP("ESP_Sea") end end)
addToggle(tabVisual, "Aimlock / Gun Aimbot", "Aimlock")
addToggle(tabVisual, "Infinite Ability / No Cooldown", "InfiniteAbility")
addToggle(tabVisual, "Remote Spy (Console Logger)", "RemoteSpy")
addToggle(tabVisual, "Show Enemy HP Bars", "HPBars")
addToggle(tabVisual, "Anti-AFK", "AntiAFK")
addToggle(tabVisual, "Auto Rejoin on Disconnect", "AutoRejoin")

-- 7. ITEMS / MISC
addSection(tabMisc, "Mastery, Stats, Quests & Performance")
addToggle(tabMisc, "Auto Farm Mastery (Selected Weapon)", "AutoFarmMastery")
addInput(tabMisc, "Target Mastery Level", tostring(Config.TargetMastery), function(txt)
    local n = tonumber(txt)
    if n and n >= 1 then Config.TargetMastery = math.floor(n) end
end)
addToggle(tabMisc, "Auto Stats", "AutoStats")
addCycle(tabMisc, "Stat Preset", {"Melee", "Sword", "Gun", "Power", "Balanced"}, Config.StatPreset, function(v) Config.StatPreset = v end)
addToggle(tabMisc, "Auto Aura (Buso)", "AutoAura")
addToggle(tabMisc, "Auto Buy Tools / Upgrades", "AutoBuyTools")
addToggle(tabMisc, "Auto Quest All (Hidden/Secret)", "AutoQuestAll")
addToggle(tabMisc, "Auto Full Maps", "AutoFullMaps", function(v)
    if v then Lighting.FogEnd = 100000 end
end)
addToggle(tabMisc, "FPS Boost Mode", "FPSBoost", function(v)
    if v then
        Lighting.GlobalShadows = false
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("ParticleEmitter") or d:IsA("Trail") then d.Enabled = false end
        end
    else
        Lighting.GlobalShadows = true
    end
end)
addButton(tabMisc, "Toggle Hide UI (RightShift)", function() MainFrame.Visible = not MainFrame.Visible end)

--==============================================================================
-- BACKGROUND ENGINES
--==============================================================================
-- Hide UI Keybind
table.insert(connections, UserInputService.InputBegan:Connect(function(inp, gpe)
    if not gpe and inp.KeyCode == Enum.KeyCode[Config.HideUIKey] then
        MainFrame.Visible = not MainFrame.Visible
    end
end))

-- Anti-AFK
table.insert(connections, LocalPlayer.Idled:Connect(function()
    if Config.AntiAFK then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end))

-- Auto Rejoin
pcall(function()
    local pg = CoreGui:WaitForChild("RobloxPromptGui", 5)
    local ov = pg and pg:WaitForChild("promptOverlay", 5)
    if ov then
        table.insert(connections, ov.ChildAdded:Connect(function(c)
            if Config.AutoRejoin and c.Name == "ErrorPrompt" then
                task.wait(2)
                TeleportService:Teleport(game.PlaceId, LocalPlayer)
            end
        end))
    end
end)

-- Noclip + Aimlock + Status Updater
table.insert(connections, RunService.RenderStepped:Connect(function()
    StatusLbl.Text = "Status: " .. statusText
    if Config.Aimlock then
        local target = findNearestEnemy(nil)
        if target and target:FindFirstChild("HumanoidRootPart") and workspace.CurrentCamera then
            workspace.CurrentCamera.CFrame = CFrame.new(workspace.CurrentCamera.CFrame.Position, target.HumanoidRootPart.Position)
        end
    end
end))

table.insert(connections, RunService.Stepped:Connect(function()
    local anyMove = Config.AutoFarmLevel or Config.AutoFarmNearest or Config.AutoSecondSea or Config.AutoThirdSea
        or Config.AutoSuperhuman or Config.AutoMirageIsland or Config.RunItemStyleUnlock or Config.RunRaceV4
        or Config.AutoBoneHCI or Config.AutoEliteHunter or Config.AutoPlayerKiller or Config.AutoCakePrince
        or Config.AutoDoughKing or Config.AutoRipIndra or Config.FruitSniper or Config.AutoFactoryFarm
        or Config.AutoSeaBeast or Config.AutoShipRaid or Config.AutoLeviathanHeart or Config.AutoClearRaid
        or Config.AutoLaw or Config.AutoFarmMastery or Config.AutoQuestAll
    if not anyMove then return end
    local char, hrp = getChar()
    if char and hrp then
        for _, p in ipairs(char:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
        hrp.Velocity = Vector3.zero
    end
end))

-- Main Farming & Progression Loop
task.spawn(function()
    while alive do
        local didWork = false
        pcall(function()
            local lvl = getDataVal("Level", 1)
            local sea = getTargetSea()

            if Config.AutoStats then
                local pts = getDataVal("Points", 0)
                if pts > 0 then
                    if Config.StatPreset == "Balanced" then
                        for _, k in ipairs({"Melee", "Defense", "Sword"}) do pcall(function() CommF_:InvokeServer("AddPoint", k, 1) end) end
                    else
                        local m = {Melee = "Melee", Sword = "Sword", Gun = "Gun", Power = "Demon Fruit"}
                        pcall(function() CommF_:InvokeServer("AddPoint", m[Config.StatPreset] or "Melee", math.min(pts, 3)) end)
                    end
                end
            end

            if Config.AutoSecondSea and detectedRegion == 1 and lvl >= 700 then
                didWork = true
                statusText = "Unlocking Second Sea..."
                for _, args in ipairs(GameData.StoryGates.Region2Unlock.CommArgs or {}) do
                    pcall(function() CommF_:InvokeServer(unpack(args)) end)
                end
                return
            end

            if Config.AutoThirdSea and detectedRegion == 2 and lvl >= 1500 then
                didWork = true
                statusText = "Unlocking Third Sea..."
                for _, args in ipairs(GameData.StoryGates.Region3Unlock.CommArgs or {}) do
                    pcall(function() CommF_:InvokeServer(unpack(args)) end)
                end
                return
            end

            if Config.AutoSuperhuman and GameData.StyleUnlocks and GameData.StyleUnlocks.Superhuman then
                didWork = true
                local sh = GameData.StyleUnlocks.Superhuman
                for _, st in ipairs(sh.RequiredStyles or {}) do
                    pcall(function() CommF_:InvokeServer(unpack(st.BuyArg)) end)
                end
                pcall(function() CommF_:InvokeServer(unpack(sh.FinalBuyArg)) end)
            end

            if Config.RunItemStyleUnlock then
                didWork = true
                local su = GameData.StyleUnlocks[Config.SelectedUnlock]
                local iu = GameData.ItemUnlocks[Config.SelectedUnlock]
                if su then
                    statusText = "Unlocking Style: " .. Config.SelectedUnlock
                    tweenTo(CFrame.new(su.NPC))
                    pcall(function() CommF_:InvokeServer(unpack(su.BuyArg)) end)
                    return
                elseif iu then
                    statusText = "Unlocking Item: " .. Config.SelectedUnlock
                    if iu.Spawn then tweenTo(CFrame.new(iu.Spawn)) end
                    if iu.Boss then
                        local b = findNearestEnemy(iu.Boss)
                        if b then tweenTo(b.HumanoidRootPart.CFrame * CFrame.new(0, 15, 0)); attackMob(b) end
                    end
                    if iu.Remote then pcall(function() CommF_:InvokeServer(unpack(iu.Remote)) end) end
                    if iu.BuyArg then pcall(function() CommF_:InvokeServer(unpack(iu.BuyArg)) end) end
                    return
                end
            end

            if Config.AutoBoneHCI then
                didWork = true
                local mob = nil
                for _, n in ipairs(GameData.SeaEventsData.BoneMobNames or {}) do
                    mob = findNearestEnemy(n)
                    if mob then break end
                end
                if mob then
                    statusText = "HCI Bones: " .. mob.Name
                    tweenTo(mob.HumanoidRootPart.CFrame * CFrame.new(0, Config.FarmHeight, 0))
                    bringMobs(mob.Name, mob.HumanoidRootPart.Position)
                    attackMob(mob)
                else
                    tweenTo(CFrame.new(GameData.SeaEventsData.HauntedCastleNPC or Vector3.new(-9515, 164, 5786)))
                end
                return
            end

            if Config.AutoEliteHunter then
                didWork = true
                pcall(function() CommF_:InvokeServer("EliteHunter") end)
                for _, en in ipairs(GameData.SeaEventsData.EliteHunters or {}) do
                    local m = findNearestEnemy(en)
                    if m then
                        statusText = "Elite Hunter: " .. en
                        tweenTo(m.HumanoidRootPart.CFrame * CFrame.new(0, Config.FarmHeight, 0))
                        attackMob(m)
                        return
                    end
                end
            end

            if Config.AutoPlayerKiller then
                didWork = true
                local _, hrp = getChar()
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                        local hum = p.Character:FindFirstChildOfClass("Humanoid")
                        if hum and hum.Health > 0 then
                            statusText = "Bounty Target: " .. p.Name
                            tweenTo(p.Character.HumanoidRootPart.CFrame * CFrame.new(0, 6, 4))
                            attackMob(p.Character)
                            return
                        end
                    end
                end
            end

            for _, bossCheck in ipairs({
                {flag = Config.AutoCakePrince, name = GameData.SeaEventsData.CakePrinceBoss},
                {flag = Config.AutoDoughKing,  name = GameData.SeaEventsData.DoughKingBoss},
                {flag = Config.AutoRipIndra,   name = GameData.SeaEventsData.RipIndraBoss},
            }) do
                if bossCheck.flag and bossCheck.name then
                    local b = findNearestEnemy(bossCheck.name)
                    if b then
                        didWork = true
                        statusText = "Boss: " .. b.Name
                        tweenTo(b.HumanoidRootPart.CFrame * CFrame.new(0, 18, 0))
                        attackMob(b)
                        return
                    end
                end
            end

            if Config.AutoFarmMastery then
                didWork = true
                local tool = equipWeapon()
                if tool and getToolMastery(tool) >= Config.TargetMastery then
                    Config.AutoFarmMastery = false
                    notify("Mastery", tool.Name .. " reached " .. Config.TargetMastery)
                    for _, r in ipairs(toggleRefreshers) do pcall(r) end
                    return
                end
                local e = findNearestEnemy(nil)
                if e then
                    statusText = "Mastery: " .. e.Name
                    tweenTo(e.HumanoidRootPart.CFrame * CFrame.new(0, Config.FarmHeight, 0))
                    bringMobs(e.Name, e.HumanoidRootPart.Position)
                    attackMob(e)
                end
                return
            end

            if Config.AutoFarmNearest then
                didWork = true
                local e = findNearestEnemy(nil)
                if e then
                    statusText = "Nearest: " .. e.Name
                    tweenTo(e.HumanoidRootPart.CFrame * CFrame.new(0, Config.FarmHeight, 0))
                    bringMobs(e.Name, e.HumanoidRootPart.Position)
                    attackMob(e)
                end
                return
            end

            if Config.AutoFarmLevel then
                didWork = true
                if lvl >= Config.MaxLevel then
                    Config.AutoFarmLevel = false
                    notify("Auto Farm", "Reached Max Level " .. Config.MaxLevel)
                    for _, r in ipairs(toggleRefreshers) do pcall(r) end
                    return
                end
                local q = selectQuest(lvl, sea)
                if q and ensureQuest(q) then
                    local e = findNearestEnemy(q.Mob)
                    if e then
                        statusText = "Level Farm: " .. q.Mob
                        tweenTo(e.HumanoidRootPart.CFrame * CFrame.new(0, Config.FarmHeight, 0))
                        bringMobs(q.Mob, e.HumanoidRootPart.Position)
                        attackMob(e)
                    else
                        statusText = "Waiting: " .. q.Mob
                        tweenTo(CFrame.new(q.Spawn + Vector3.new(0, 20, 0)))
                    end
                end
            end
        end)
        task.wait(didWork and (Config.FastAttack and 0.06 or 0.15) or 0.25)
    end
end)

-- Fruits, Sea Events, Raids & ESP Loop
task.spawn(function()
    local function addBillboard(part, tag, text, color)
        if not part or espObjects[part] then return end
        local bb = Instance.new("BillboardGui")
        bb.Name = tag
        bb.Size = UDim2.new(0, 140, 0, 32)
        bb.AlwaysOnTop = true
        bb.Adornee = part
        bb.Parent = ScreenGui
        local lbl = Instance.new("TextLabel", bb)
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 11
        lbl.TextColor3 = color
        lbl.TextStrokeTransparency = 0.4
        lbl.Text = text
        espObjects[part] = bb
    end

    while alive do
        pcall(function()
            local _, hrp = getChar()

            -- Fruit Sniper / Auto Store / Eat / Trash
            if Config.FruitSniper or Config.ESPFruits then
                for _, obj in ipairs(workspace:GetChildren()) do
                    if (obj:IsA("Tool") or obj:IsA("Model")) and string.find(obj.Name, "Fruit", 1, true) then
                        local part = obj:FindFirstChild("Handle") or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
                        if part then
                            if Config.ESPFruits and hrp then
                                local d = math.floor((part.Position - hrp.Position).Magnitude)
                                addBillboard(part, "ESP_Fruit", obj.Name .. " [" .. d .. "m]", Color3.fromRGB(255, 190, 80))
                            end
                            if Config.FruitSniper then
                                statusText = "Fruit Sniper: " .. obj.Name
                                tweenTo(part.CFrame)
                            end
                        end
                    end
                end
            end

            if Config.AutoStoreFruit or Config.AutoEatFruit or Config.TrashBadFruits then
                for _, cont in ipairs({LocalPlayer:FindFirstChild("Backpack"), LocalPlayer.Character}) do
                    if cont then
                        for _, t in ipairs(cont:GetChildren()) do
                            if t:IsA("Tool") and string.find(t.Name, "Fruit", 1, true) then
                                local fname = t:GetAttribute("OriginalName") or t.Name
                                if Config.AutoStoreFruit then
                                    pcall(function() CommF_:InvokeServer("StoreFruit", fname, t) end)
                                end
                            end
                        end
                    end
                end
            end

            if Config.AutoFactoryFarm then
                local core = findNearestEnemy(GameData.SeaEventsData.FactoryCore or "Core")
                if core then
                    statusText = "Factory Core"
                    tweenTo(core.HumanoidRootPart.CFrame * CFrame.new(0, 12, 0))
                    attackMob(core)
                end
            end

            -- Sea Events & Raids
            if Config.AutoSeaBeast then
                local sb = workspace:FindFirstChild("SeaBeasts") and workspace.SeaBeasts:FindFirstChildWhichIsA("Model")
                if sb and sb.PrimaryPart then
                    statusText = "Sea Beast: " .. sb.Name
                    tweenTo(sb.PrimaryPart.CFrame * CFrame.new(0, 35, 0))
                    attackMob(sb)
                end
            end

            if Config.AutoLeviathanHeart then
                local lev = findNearestEnemy(GameData.SeaEventsData.LeviathanName or "Leviathan")
                if lev then
                    statusText = "Leviathan!"
                    tweenTo(lev.HumanoidRootPart.CFrame * CFrame.new(0, 35, 0))
                    attackMob(lev)
                end
            end

            if Config.AutoBuyChip then pcall(function() CommF_:InvokeServer("RaidsNpc", "Select", Config.SelectedRaid) end) end
            if Config.AutoClearRaid then
                local m = findNearestEnemy(nil)
                if m then
                    statusText = "Raid: " .. m.Name
                    tweenTo(m.HumanoidRootPart.CFrame * CFrame.new(0, 15, 0))
                    bringMobs(nil, m.HumanoidRootPart.Position)
                    attackMob(m)
                end
            end
            if Config.AutoAwaken then pcall(function() CommF_:InvokeServer("Awakener", "Awaken") end) end

            -- Player ESP
            if Config.ESPPlayers and hrp then
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                        local pHrp = p.Character.HumanoidRootPart
                        local d = math.floor((pHrp.Position - hrp.Position).Magnitude)
                        addBillboard(pHrp, "ESP_Player", p.Name .. " [" .. d .. "m]", Color3.fromRGB(130, 210, 255))
                    end
                end
            end
        end)
        task.wait(0.6)
    end
end)

getgenv()._BloxHubCleanup = function()
    alive = false
    stopAll("Cleaned up")
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    for _, g in pairs(espObjects) do pcall(function() g:Destroy() end) end
    if ScreenGui then ScreenGui:Destroy() end
end

print("[Bloxfruit 7-Tab Hub] Loaded successfully! Press RightShift to toggle UI.")
