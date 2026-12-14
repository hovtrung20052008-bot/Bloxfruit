-- blox_fruits_autofarm.luau
-- Admin-Grade Blox Fruits Auto Farm & Utility Hub (Fighting Style / Sword / Gun / Ability)
-- Designed for Potassium (v2.7.2+)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local CommF_ = Remotes:WaitForChild("CommF_")
local Net = ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Net")
local RegisterAttack = Net:FindFirstChild("RE/RegisterAttack")
local RegisterHit = Net:FindFirstChild("RE/RegisterHit")

-- Load game_data.lua (local -> GitHub raw -> minimal fallback)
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
            RaceTrials = {}, RewardRemotes = {},
        }
    end
end

if getgenv()._BloxHubCleanup then
    pcall(getgenv()._BloxHubCleanup)
end

--==============================================================================
-- CONFIGURATION & SESSION TRACKING
--==============================================================================
local Config = {
    -- Core Admin Toggles
    AutoLevel = false,
    AutoMoney = false,
    AutoGold = false,
    AutoMastery = false,
    AutoBoss = false,
    AutoChest = false,
    AutoStats = false,

    -- Selectors
    SeaSelector = "Automatic",       -- "Sea 1" | "Sea 2" | "Automatic"
    WeaponSelector = "Fighting Style", -- "Fighting Style" | "Sword" | "Gun" | "Ability"
    StatPreset = "Melee",            -- "Melee" | "Sword" | "Gun" | "Power" | "Balanced"
    SafeHPPercent = 30,              -- 10 - 90%
    MaxLevel = 1500,                 -- Initial cap 1500 (configurable)
    SafePoint = Vector3.new(0, 1800, 0),

    -- Combat & Movement
    TweenSpeed = 300,
    AttackRange = 15,
    BossSafeDist = 18,
    AttackCooldown = 0.14,
    BringMobs = true,
    BringRange = 250,
    AutoAbilities = true,
    AbilityKeys = {"Z", "X", "C", "V"},
    MasteryCap = 600,
    SwitchNextSkillOnMastery = false,
    SelectedBoss = "Any",
    EstPlayerDPS = 1200,

    -- Ability Items Tab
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
    DangerMode = "Below",
    DangerThreshold = 4,

    -- Raids
    SelectedRaid = "Flame",
    AutoBuyChip = false,
    AutoJoinRaid = false,
    AutoClearRaid = false,
    DungeonMode = false,

    -- Progression
    SelectedRace = "Human",
    RunRaceTrial = false,
    SelectedHiddenQuest = 1,
    RunHiddenQuest = false,
    AutoAura = true,
    ObservationTraining = false,

    -- Teleports & Misc
    AutoTeleportQuest = false,
    WaypointsFile = "bloxfruit_waypoints.json",
    AutoRejoin = true,
    AutoClaimRewards = false,
    SelectedPlayer = "",
}
getgenv().BloxHubConfig = Config

local detectedRegion = GameData.PlaceToRegion[game.PlaceId] or 1
local activeTween = nil
local connections = {}
local alive = true
local bossCooldowns = {} -- [bossName] = expireClock
local debugLogs = {}
local statusText = "Idle"
local currentQuestText = "None"
local currentTargetText = "None"
local toggleRefreshers = {}

local Session = {
    StartTime = os.clock(),
    Kills = 0,
    QuestsCompleted = 0,
    StartExp = 0,
    StartMoney = 0,
    StartGold = 0,
    StartMastery = 0,
    ExpGained = 0,
    MoneyGained = 0,
    GoldGained = 0,
    MasteryGained = 0,
    LastQuestVisible = false,
    LastTargetMob = nil,
}

local function getDataValue(name, default)
    local d = LocalPlayer:FindFirstChild("Data")
    local v = d and d:FindFirstChild(name)
    return (v and typeof(v.Value) == "number") and v.Value or (default or 0)
end

local WEAPON_TOOLTIP_MAP = {
    ["Fighting Style"] = "Melee",
    ["Sword"]          = "Sword",
    ["Gun"]            = "Gun",
    ["Ability"]        = "Blox Fruit",
}

local function getSelectedToolMastery()
    local targetTip = WEAPON_TOOLTIP_MAP[Config.WeaponSelector] or "Melee"
    for _, container in ipairs({LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack")}) do
        if container then
            for _, t in ipairs(container:GetChildren()) do
                if t:IsA("Tool") and (t.ToolTip == targetTip or (targetTip == "Melee" and t.ToolTip == "")) then
                    local m = t:FindFirstChild("Level") or t:FindFirstChild("Mastery")
                    return (m and typeof(m.Value) == "number") and m.Value or 0
                end
            end
        end
    end
    return 0
end

Session.StartExp = getDataValue("Exp", 0)
Session.StartMoney = getDataValue("Beli", 0)
Session.StartGold = getDataValue("Fragments", 0)
Session.StartMastery = getSelectedToolMastery()

local debugLogLabel = nil
local function logDebug(msg)
    local stamp = os.date("%H:%M:%S")
    table.insert(debugLogs, 1, string.format("[%s] %s", stamp, msg))
    if #debugLogs > 12 then table.remove(debugLogs) end
    if debugLogLabel then
        debugLogLabel.Text = table.concat(debugLogs, "\n")
    end
end

local function notify(title, msg)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {Title = title, Text = msg, Duration = 4})
    end)
    logDebug(title .. ": " .. msg)
end

--==============================================================================
-- HELPERS: SEA, CHARACTER, SAFETY, MOVEMENT, COMBAT
--==============================================================================
local function getTargetSea()
    if Config.SeaSelector == "Sea 1" then return 1 end
    if Config.SeaSelector == "Sea 2" then return 2 end
    return detectedRegion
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

local function stopAllFarms(reason)
    Config.AutoLevel = false
    Config.AutoMoney = false
    Config.AutoGold = false
    Config.AutoMastery = false
    Config.AutoBoss = false
    Config.AutoChest = false
    Config.AutoWorldBoss = false
    Config.AutoSeaHunt = false
    Config.AutoClearRaid = false
    Config.DungeonMode = false
    Config.RunRaceTrial = false
    Config.RunHiddenQuest = false
    Config.ObservationTraining = false
    stopTween()
    currentTargetText = "None"
    statusText = reason or "Stopped All"
    for _, refresh in ipairs(toggleRefreshers) do
        pcall(refresh)
    end
    if reason then
        logDebug(reason)
    end
end

-- Stuck detection state
local lastMovePos = nil
local lastMoveTime = os.clock()
local failedMoveAttempts = 0

local function resetStuckTracker()
    local _, hrp = getChar()
    lastMovePos = hrp and hrp.Position or nil
    lastMoveTime = os.clock()
    failedMoveAttempts = 0
end

local function moveToCFrame(targetCF)
    local _, hrp = getChar()
    if not hrp then return false end

    local dist = (hrp.Position - targetCF.Position).Magnitude
    if dist <= 6 then
        hrp.CFrame = targetCF
        resetStuckTracker()
        return true
    end

    -- Check stuck > 5s
    local now = os.clock()
    if lastMovePos then
        if (hrp.Position - lastMovePos).Magnitude < 3 then
            if now - lastMoveTime > 5 then
                failedMoveAttempts = failedMoveAttempts + 1
                logDebug(string.format("Stuck detected (>5s). Retry %d/3", failedMoveAttempts))
                stopTween()
                if failedMoveAttempts >= 3 then
                    stopAllFarms("ERROR: Movement failed 3 times (stuck). Auto Farm stopped.")
                    notify("Movement Error", "Stuck 3 times in a row. Stopped Auto Farm.")
                    return false
                end
                lastMoveTime = now
            end
        else
            lastMovePos = hrp.Position
            lastMoveTime = now
            failedMoveAttempts = 0
        end
    else
        lastMovePos = hrp.Position
        lastMoveTime = now
    end

    local dur = math.max(0.05, dist / Config.TweenSpeed)
    stopTween()
    activeTween = TweenService:Create(hrp, TweenInfo.new(dur, Enum.EasingStyle.Linear), {CFrame = targetCF})
    activeTween:Play()
    return false
end

local function checkSafetyHP()
    local char, hrp, hum = getChar()
    if not char then
        statusText = "Waiting for respawn..."
        return false
    end
    local hpPct = (hum.Health / math.max(1, hum.MaxHealth)) * 100
    if hpPct < Config.SafeHPPercent then
        statusText = string.format("Low HP (%.0f%% < %d%%) -> Safe Point", hpPct, Config.SafeHPPercent)
        stopTween()
        local safeCF = CFrame.new(hrp.Position.X, math.max(hrp.Position.Y + 250, Config.SafePoint.Y), hrp.Position.Z)
        moveToCFrame(safeCF)
        return false
    end
    return true
end

local function equipSelectedWeapon()
    local char, _, hum = getChar()
    if not char or not hum then return nil end
    local targetTip = WEAPON_TOOLTIP_MAP[Config.WeaponSelector] or "Melee"

    for _, t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") and (t.ToolTip == targetTip or (targetTip == "Melee" and t.ToolTip == "")) then
            return t
        end
    end
    local bp = LocalPlayer:FindFirstChild("Backpack")
    if bp then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") and (t.ToolTip == targetTip or (targetTip == "Melee" and t.ToolTip == "")) then
                hum:EquipTool(t)
                return t
            end
        end
    end
    return nil
end

local lastAura = 0
local function ensureAura()
    if not Config.AutoAura then return end
    if os.clock() - lastAura < 5 then return end
    local char = LocalPlayer.Character
    if char and not char:FindFirstChild("HasBuso") then
        lastAura = os.clock()
        pcall(function() CommF_:InvokeServer("Buso") end)
    end
end

local lastSkillUse = {}
local function useSelectedAbilities()
    if not Config.AutoAbilities then return end
    for _, key in ipairs(Config.AbilityKeys) do
        local now = os.clock()
        if now - (lastSkillUse[key] or 0) >= 2.2 then
            lastSkillUse[key] = now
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

local function attackTarget(mob)
    if not mob or not mob.Parent then return false end
    local mHrp = mob:FindFirstChild("HumanoidRootPart")
    local mHum = mob:FindFirstChildOfClass("Humanoid")
    if not mHrp or not mHum or mHum.Health <= 0 then return false end

    local tool = equipSelectedWeapon()
    if not tool then
        statusText = "No " .. Config.WeaponSelector .. " equipped!"
        return false
    end
    ensureAura()

    if Config.WeaponSelector == "Ability" or Config.AutoAbilities then
        useSelectedAbilities()
    end

    if Config.WeaponSelector == "Gun" then
        pcall(function() tool:Activate() end)
        return true
    end

    if RegisterAttack and RegisterHit then
        local hits = {}
        local enemies = workspace:FindFirstChild("Enemies")
        if enemies then
            for _, e in ipairs(enemies:GetChildren()) do
                local eHrp = e:FindFirstChild("HumanoidRootPart")
                local eHum = e:FindFirstChildOfClass("Humanoid")
                if eHrp and eHum and eHum.Health > 0 and (eHrp.Position - mHrp.Position).Magnitude <= 60 then
                    table.insert(hits, {e, eHrp})
                end
            end
        end
        if #hits > 0 then
            pcall(function()
                RegisterAttack:FireServer(0)
                RegisterHit:FireServer(hits[1][2], hits)
            end)
            return true
        end
    end

    pcall(function() tool:Activate() end)
    return true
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
-- QUEST, MONEY/MIN, GOLD/MIN & BOSS HELPERS
--==============================================================================
local function getActiveQuestInfo()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local main = pg and pg:FindFirstChild("Main")
    local qf = main and main:FindFirstChild("Quest")
    if not qf or not qf.Visible then return false, "" end
    local container = qf:FindFirstChild("Container")
    local title = container and container:FindFirstChild("QuestTitle")
    local lbl = title and title:FindFirstChild("Title")
    return true, (lbl and lbl.Text or "")
end

local function ensureQuest(q)
    local vis, txt = getActiveQuestInfo()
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
        moveToCFrame(CFrame.new(q.NPC + Vector3.new(0, 4, 0)))
        return false
    end
    stopTween()
    pcall(function() CommF_:InvokeServer("StartQuest", q.Quest, q.Level) end)
    task.wait(0.3)
    return true
end

local function selectBestLevelQuest(lvl, sea)
    local best = nil
    for _, q in ipairs(GameData.Quests) do
        if q.Region == sea and lvl >= q.Min then
            if not best or q.Min > best.Min then
                best = q
            end
        end
    end
    return best
end

local function selectBestMoneyTarget(lvl, sea)
    local _, hrp = getChar()
    local pos = hrp and hrp.Position or Vector3.zero
    local bestQ, bestRate, bestReason = nil, -1, ""

    for _, q in ipairs(GameData.Quests) do
        if q.Region == sea and lvl >= q.Min then
            local travelSec = (pos - q.NPC).Magnitude / Config.TweenSpeed + (q.NPC - q.Spawn).Magnitude / Config.TweenSpeed
            local killSec = ((q.EstHP or 5000) / math.max(100, Config.EstPlayerDPS)) * (q.ReqCount or 8)
            local respawnSec = 4
            local totalMin = math.max(0.15, (travelSec + killSec + respawnSec) / 60)
            local reward = (q.RewardMoney or 1000) + ((q.ReqCount or 8) * 150)
            local rate = reward / totalMin
            if rate > bestRate then
                bestRate = rate
                bestQ = q
                bestReason = string.format("AutoMoney: %s (~%.0f/min, reward %d, travel %.1fs)", q.Mob, rate, reward, travelSec)
            end
        end
    end
    return bestQ, bestReason
end

local function selectBestGoldTarget(sea)
    local _, hrp = getChar()
    local pos = hrp and hrp.Position or Vector3.zero
    local bestType, bestObj, bestRate, bestReason = nil, nil, -1, ""

    -- Check Bosses only if AutoBoss is enabled
    if Config.AutoBoss then
        for _, b in ipairs(GameData.Bosses) do
            if b.Region == sea and (bossCooldowns[b.Name] or 0) <= os.clock() then
                local liveBoss = findNearestEnemy(b.Mob)
                if liveBoss then
                    local travelMin = ((pos - b.Spawn).Magnitude / Config.TweenSpeed) / 60
                    local rate = (b.EstGold or 50) / math.max(0.25, travelMin + 0.5)
                    if rate > bestRate then
                        bestRate = rate
                        bestType = "Boss"
                        bestObj = b
                        bestReason = string.format("AutoGold: Boss %s (~%.1f Gold/min)", b.Name, rate)
                    end
                end
            end
        end
    end

    -- Check Chests
    local chests = workspace:FindFirstChild("ChestModels") or workspace
    for _, obj in ipairs(chests:GetDescendants()) do
        if obj:IsA("BasePart") and string.find(obj.Name, "Chest", 1, true) then
            local d = (pos - obj.Position).Magnitude
            local estGoldPerMin = 15 / math.max(0.1, (d / Config.TweenSpeed) / 60 + 0.05)
            if estGoldPerMin > bestRate then
                bestRate = estGoldPerMin
                bestType = "Chest"
                bestObj = obj
                bestReason = string.format("AutoGold: %s (%dm, ~%.1f/min)", obj.Name, math.floor(d), estGoldPerMin)
            end
        end
    end

    return bestType, bestObj, bestReason
end

--==============================================================================
-- BUILD ADMIN-ONLY UI (DARK HUB)
--==============================================================================
local guiParent = (type(gethui) == "function" and gethui()) or CoreGui
local oldGui = guiParent:FindFirstChild("BloxFruitOmniHub")
if oldGui then oldGui:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BloxFruitOmniHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = guiParent

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 680, 0, 470)
MainFrame.Position = UDim2.new(0.5, -340, 0.5, -235)
MainFrame.BackgroundColor3 = Color3.fromRGB(17, 19, 25)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 40)
TopBar.BackgroundColor3 = Color3.fromRGB(25, 28, 37)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 10)

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(0, 220, 1, 0)
TitleLbl.Position = UDim2.new(0, 12, 0, 0)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Font = Enum.Font.GothamBold
TitleLbl.TextSize = 14
TitleLbl.TextColor3 = Color3.fromRGB(240, 244, 252)
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.Text = "Bloxfruit Admin Hub"
TitleLbl.Parent = TopBar

local TopStatusLbl = Instance.new("TextLabel")
TopStatusLbl.Size = UDim2.new(1, -345, 1, 0)
TopStatusLbl.Position = UDim2.new(0, 220, 0, 0)
TopStatusLbl.BackgroundTransparency = 1
TopStatusLbl.Font = Enum.Font.Gotham
TopStatusLbl.TextSize = 11
TopStatusLbl.TextColor3 = Color3.fromRGB(145, 200, 255)
TopStatusLbl.TextXAlignment = Enum.TextXAlignment.Right
TopStatusLbl.TextTruncate = Enum.TextTruncate.AtEnd
TopStatusLbl.Text = "Status: Idle"
TopStatusLbl.Parent = TopBar

local StopAllTopBtn = Instance.new("TextButton")
StopAllTopBtn.Size = UDim2.new(0, 74, 0, 26)
StopAllTopBtn.Position = UDim2.new(1, -114, 0, 7)
StopAllTopBtn.BackgroundColor3 = Color3.fromRGB(205, 52, 52)
StopAllTopBtn.Font = Enum.Font.GothamBold
StopAllTopBtn.TextSize = 11
StopAllTopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
StopAllTopBtn.Text = "STOP ALL"
StopAllTopBtn.Parent = TopBar
Instance.new("UICorner", StopAllTopBtn).CornerRadius = UDim.new(0, 6)
StopAllTopBtn.MouseButton1Click:Connect(function()
    stopAllFarms("Stopped All by user.")
end)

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
TabSidebar.Size = UDim2.new(0, 148, 1, -50)
TabSidebar.Position = UDim2.new(0, 8, 0, 44)
TabSidebar.BackgroundColor3 = Color3.fromRGB(23, 26, 34)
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
ContentHolder.Size = UDim2.new(1, -170, 1, -50)
ContentHolder.Position = UDim2.new(0, 162, 0, 44)
ContentHolder.BackgroundColor3 = Color3.fromRGB(22, 24, 31)
ContentHolder.BorderSizePixel = 0
ContentHolder.Parent = MainFrame
Instance.new("UICorner", ContentHolder).CornerRadius = UDim.new(0, 8)

local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    TabSidebar.Visible = not minimized
    ContentHolder.Visible = not minimized
    MainFrame.Size = minimized and UDim2.new(0, 680, 0, 40) or UDim2.new(0, 680, 0, 470)
    MinBtn.Text = minimized and "+" or "-"
end)

local tabs, tabButtons = {}, {}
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

local function addToggle(parent, text, configKey, callback)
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

    local function refresh()
        local val = Config[configKey]
        pill.Text = val and "ON" or "OFF"
        pill.BackgroundColor3 = val and Color3.fromRGB(46, 165, 92) or Color3.fromRGB(72, 78, 94)
    end
    refresh()
    table.insert(toggleRefreshers, refresh)

    row.MouseButton1Click:Connect(function()
        Config[configKey] = not Config[configKey]
        refresh()
        if not Config[configKey] then stopTween() end
        if callback then callback(Config[configKey]) end
    end)
    return row
end

local function addCycle(parent, labelText, options, defaultVal, callback)
    local idx = 1
    for i, v in ipairs(options) do if v == defaultVal then idx = i break end end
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

local function addSlider(parent, labelText, minV, maxV, defaultV, callback)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 44)
    holder.BackgroundColor3 = Color3.fromRGB(31, 35, 45)
    holder.Parent = parent
    Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -20, 0, 20)
    lbl.Position = UDim2.new(0, 10, 0, 2)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextColor3 = Color3.fromRGB(230, 234, 242)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = labelText .. ": " .. tostring(defaultV) .. "%"
    lbl.Parent = holder

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -20, 0, 8)
    track.Position = UDim2.new(0, 10, 0, 27)
    track.BackgroundColor3 = Color3.fromRGB(52, 58, 74)
    track.Parent = holder
    Instance.new("UICorner", track).CornerRadius = UDim.new(0, 4)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((defaultV - minV) / (maxV - minV), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(52, 135, 235)
    fill.Parent = track
    Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 4)

    local dragging = false
    local function updateFromX(x)
        local rel = math.clamp((x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
        local val = math.floor(minV + rel * (maxV - minV) + 0.5)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        lbl.Text = labelText .. ": " .. tostring(val) .. "%"
        callback(val)
    end

    track.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            updateFromX(inp.Position.X)
        end
    end)
    table.insert(connections, UserInputService.InputChanged:Connect(function(inp)
        if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
            updateFromX(inp.Position.X)
        end
    end))
    table.insert(connections, UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end))
    return holder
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
-- CREATE TABS & CONTROLS
--==============================================================================
local tabAdmin      = createTab("Auto Farm")
local tabStats      = createTab("Session Stats")
local tabItems      = createTab("Ability Items")
local tabWorld      = createTab("World Events")
local tabRaids      = createTab("Raids")
local tabTeleports  = createTab("Teleports")
local tabMisc       = createTab("Misc")

tabAdmin.Visible = true
tabButtons["Auto Farm"].BackgroundColor3 = Color3.fromRGB(52, 105, 210)
tabButtons["Auto Farm"].TextColor3 = Color3.fromRGB(255, 255, 255)

-- TAB 1: ADMIN AUTO FARM CONTROLS
addSection(tabAdmin, "Admin Farm Toggles")
addToggle(tabAdmin, "Auto Level (Lv.1 -> Max)", "AutoLevel")
addToggle(tabAdmin, "Auto Money (Best Beli/min)", "AutoMoney")
addToggle(tabAdmin, "Auto Gold (Best Gold/min)", "AutoGold")
addToggle(tabAdmin, "Auto Mastery (Selected Weapon)", "AutoMastery")
addToggle(tabAdmin, "Auto Boss", "AutoBoss")
addToggle(tabAdmin, "Auto Chest", "AutoChest")
addToggle(tabAdmin, "Auto Stats", "AutoStats")

addSection(tabAdmin, "Selectors & Safety")
addCycle(tabAdmin, "Sea Selector", {"Automatic", "Sea 1", "Sea 2"}, Config.SeaSelector, function(v) Config.SeaSelector = v end)
addCycle(tabAdmin, "Weapon Selector", {"Fighting Style", "Sword", "Gun", "Ability"}, Config.WeaponSelector, function(v)
    Config.WeaponSelector = v
    Session.StartMastery = getSelectedToolMastery()
end)
addCycle(tabAdmin, "Stat Preset", {"Melee", "Sword", "Gun", "Power", "Balanced"}, Config.StatPreset, function(v) Config.StatPreset = v end)
addSlider(tabAdmin, "Safe HP Percentage", 10, 90, Config.SafeHPPercent, function(v) Config.SafeHPPercent = v end)

local bossNames = {"Any"}
for _, b in ipairs(GameData.Bosses) do table.insert(bossNames, b.Name) end
addCycle(tabAdmin, "Boss Selector", bossNames, Config.SelectedBoss, function(v) Config.SelectedBoss = v end)
addInput(tabAdmin, "Max Level Cap (default 1500)", tostring(Config.MaxLevel), function(txt)
    local n = tonumber(txt)
    if n and n >= 1 then Config.MaxLevel = math.floor(n) end
end)
addToggle(tabAdmin, "Switch Next Skill on Mastery Cap", "SwitchNextSkillOnMastery")
addToggle(tabAdmin, "Auto Buso Aura", "AutoAura")
addToggle(tabAdmin, "Observation Training Mode", "ObservationTraining")

local stopBtn = addButton(tabAdmin, "STOP ALL FARMS & MOVEMENT", function()
    stopAllFarms("Stopped All by user.")
end)
stopBtn.BackgroundColor3 = Color3.fromRGB(195, 50, 50)

-- TAB 2: SESSION STATS, CURRENT QUEST/TARGET & DEBUG LOG
addSection(tabStats, "Live Target & Quest")
local questDisplayLbl = Instance.new("TextLabel")
questDisplayLbl.Size = UDim2.new(1, 0, 0, 26)
questDisplayLbl.BackgroundColor3 = Color3.fromRGB(28, 31, 40)
questDisplayLbl.Font = Enum.Font.GothamSemibold
questDisplayLbl.TextSize = 12
questDisplayLbl.TextColor3 = Color3.fromRGB(220, 235, 255)
questDisplayLbl.Text = "  Current Quest: None"
questDisplayLbl.TextXAlignment = Enum.TextXAlignment.Left
questDisplayLbl.Parent = tabStats
Instance.new("UICorner", questDisplayLbl).CornerRadius = UDim.new(0, 6)

local targetDisplayLbl = Instance.new("TextLabel")
targetDisplayLbl.Size = UDim2.new(1, 0, 0, 26)
targetDisplayLbl.BackgroundColor3 = Color3.fromRGB(28, 31, 40)
targetDisplayLbl.Font = Enum.Font.GothamSemibold
targetDisplayLbl.TextSize = 12
targetDisplayLbl.TextColor3 = Color3.fromRGB(255, 225, 165)
targetDisplayLbl.Text = "  Current Target: None"
targetDisplayLbl.TextXAlignment = Enum.TextXAlignment.Left
targetDisplayLbl.Parent = tabStats
Instance.new("UICorner", targetDisplayLbl).CornerRadius = UDim.new(0, 6)

addSection(tabStats, "Session Statistics & Gains/Hour")
local statsDisplayLbl = Instance.new("TextLabel")
statsDisplayLbl.Size = UDim2.new(1, 0, 0, 128)
statsDisplayLbl.BackgroundColor3 = Color3.fromRGB(26, 29, 37)
statsDisplayLbl.Font = Enum.Font.Code
statsDisplayLbl.TextSize = 11
statsDisplayLbl.TextColor3 = Color3.fromRGB(185, 235, 200)
statsDisplayLbl.TextXAlignment = Enum.TextXAlignment.Left
statsDisplayLbl.TextYAlignment = Enum.TextYAlignment.Top
statsDisplayLbl.TextWrapped = true
statsDisplayLbl.Text = "  Initializing stats..."
statsDisplayLbl.Parent = tabStats
Instance.new("UICorner", statsDisplayLbl).CornerRadius = UDim.new(0, 6)

addSection(tabStats, "Debug Log (Target Selection & Recovery)")
debugLogLabel = Instance.new("TextLabel")
debugLogLabel.Size = UDim2.new(1, 0, 0, 130)
debugLogLabel.BackgroundColor3 = Color3.fromRGB(24, 26, 33)
debugLogLabel.Font = Enum.Font.Code
debugLogLabel.TextSize = 11
debugLogLabel.TextColor3 = Color3.fromRGB(205, 210, 222)
debugLogLabel.TextXAlignment = Enum.TextXAlignment.Left
debugLogLabel.TextYAlignment = Enum.TextYAlignment.Top
debugLogLabel.TextWrapped = true
debugLogLabel.Text = "  Ready."
debugLogLabel.Parent = tabStats
Instance.new("UICorner", debugLogLabel).CornerRadius = UDim.new(0, 6)

-- TAB 3: ABILITY ITEMS
addSection(tabItems, "Item Finder & Inventory")
addToggle(tabItems, "Enable Item Finder", "ItemFinder")
local itemListLbl = Instance.new("TextLabel")
itemListLbl.Size = UDim2.new(1, 0, 0, 70)
itemListLbl.BackgroundColor3 = Color3.fromRGB(27, 30, 39)
itemListLbl.Font = Enum.Font.Code
itemListLbl.TextSize = 11
itemListLbl.TextColor3 = Color3.fromRGB(185, 225, 195)
itemListLbl.TextXAlignment = Enum.TextXAlignment.Left
itemListLbl.TextYAlignment = Enum.TextYAlignment.Top
itemListLbl.Text = "  No ability items detected."
itemListLbl.Parent = tabItems
Instance.new("UICorner", itemListLbl).CornerRadius = UDim.new(0, 6)
addToggle(tabItems, "Auto-Equip Better Found Item", "AutoEquipBetterItem")
addToggle(tabItems, "Spawn Watcher + Stock Notifier", "SpawnWatcher")
addToggle(tabItems, "Auto-Buy Whitelisted From Dealer", "AutoBuyStock")
addToggle(tabItems, "Auto-Store Duplicate Items", "AutoStoreDuplicates")
addToggle(tabItems, "Rare Island Solver (Mirage)", "RareIslandSolver")

-- TAB 4: WORLD EVENTS (REGION 3)
addSection(tabWorld, "Region 3 World Events")
addToggle(tabWorld, "Auto World-Boss", "AutoWorldBoss")
addToggle(tabWorld, "Auto Sea-Creature Hunt (Boat)", "AutoSeaHunt")
addToggle(tabWorld, "Auto-Cannon on Boat", "AutoCannon")
addCycle(tabWorld, "Danger Meter Divider", {"Below", "Above"}, Config.DangerMode, function(v) Config.DangerMode = v end)
addCycle(tabWorld, "Danger Threshold", {1, 2, 3, 4, 5, 6}, Config.DangerThreshold, function(v) Config.DangerThreshold = v end)
addToggle(tabWorld, "Auto-Collect Island Objects", "AutoCollectObjects")

-- TAB 5: RAIDS & DUNGEONS
addSection(tabRaids, "Raids & Dungeons")
addCycle(tabRaids, "Raid Chip", GameData.Raids.Chips, Config.SelectedRaid, function(v) Config.SelectedRaid = v end)
addToggle(tabRaids, "Auto-Buy Entry Chip", "AutoBuyChip")
addToggle(tabRaids, "Auto-Join Selected Raid Room", "AutoJoinRaid")
addToggle(tabRaids, "Auto-Clear Raid Waves", "AutoClearRaid")
addToggle(tabRaids, "Region 3 Dungeon Mode", "DungeonMode")

-- TAB 6: TELEPORTS
addSection(tabTeleports, "Islands (Grouped by Region)")
addToggle(tabTeleports, "Auto-Teleport to Current Target/NPC", "AutoTeleportQuest")
local searchText = ""
local tpListFrame = Instance.new("Frame")
tpListFrame.Size = UDim2.new(1, 0, 0, 0)
tpListFrame.AutomaticSize = Enum.AutomaticSize.Y
tpListFrame.BackgroundTransparency = 1
Instance.new("UIListLayout", tpListFrame).Padding = UDim.new(0, 4)

local function rebuildTP()
    for _, c in ipairs(tpListFrame:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
    for r = 1, 3 do
        for _, isl in ipairs(GameData.Islands[r] or {}) do
            if searchText == "" or string.find(string.lower(isl.Name), string.lower(searchText), 1, true) then
                addButton(tpListFrame, string.format("[Sea %d] %s", r, isl.Name), function()
                    moveToCFrame(CFrame.new(isl.Pos + Vector3.new(0, 5, 0)))
                end)
            end
        end
    end
end
addInput(tabTeleports, "Search island...", "", function(txt) searchText = txt; rebuildTP() end)
tpListFrame.Parent = tabTeleports
rebuildTP()

-- TAB 7: MISC & RACE TRIALS
addSection(tabMisc, "Connection, Rewards & Player Helper")
addToggle(tabMisc, "Auto-Rejoin on Disconnect", "AutoRejoin")
addButton(tabMisc, "Server Hop", function()
    local ok, res = pcall(function()
        return HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=50"))
    end)
    if ok and res and res.data then
        for _, s in ipairs(res.data) do
            if s.id ~= game.JobId and s.playing < s.maxPlayers then
                TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LocalPlayer)
                return
            end
        end
    end
    TeleportService:Teleport(game.PlaceId, LocalPlayer)
end)
addToggle(tabMisc, "Auto-Claim Daily/Event Rewards", "AutoClaimRewards")

local raceNames = {}
for k in pairs(GameData.RaceTrials) do table.insert(raceNames, k) end
table.sort(raceNames)
if #raceNames > 0 then
    addCycle(tabMisc, "Race V4 Trial", raceNames, Config.SelectedRace, function(v) Config.SelectedRace = v end)
end
addToggle(tabMisc, "Run Race V4 Trial Driver", "RunRaceTrial")

local function getOtherPlayers()
    local l = {}
    for _, p in ipairs(Players:GetPlayers()) do if p ~= LocalPlayer then table.insert(l, p.Name) end end
    if #l == 0 then table.insert(l, "None") end
    return l
end
local pList = getOtherPlayers()
Config.SelectedPlayer = pList[1]
addCycle(tabMisc, "Target Player", pList, Config.SelectedPlayer, function(v) Config.SelectedPlayer = v end)
addButton(tabMisc, "Travel to Selected Player", function()
    local t = Players:FindFirstChild(Config.SelectedPlayer)
    local tHrp = t and t.Character and t.Character:FindFirstChild("HumanoidRootPart")
    if tHrp then moveToCFrame(tHrp.CFrame * CFrame.new(0, 4, 4)) end
end)

--==============================================================================
-- BACKGROUND ENGINES
--==============================================================================
-- 1. Noclip + Live UI Stats Updater
table.insert(connections, RunService.Stepped:Connect(function()
    TopStatusLbl.Text = "Status: " .. statusText
    questDisplayLbl.Text = "  Current Quest: " .. currentQuestText
    targetDisplayLbl.Text = "  Current Target: " .. currentTargetText

    local elapsed = math.max(1, os.clock() - Session.StartTime)
    local hrs = elapsed / 3600
    Session.ExpGained = math.max(0, getDataValue("Exp", Session.StartExp) - Session.StartExp)
    Session.MoneyGained = math.max(0, getDataValue("Beli", Session.StartMoney) - Session.StartMoney)
    Session.GoldGained = math.max(0, getDataValue("Fragments", Session.StartGold) - Session.StartGold)
    Session.MasteryGained = math.max(0, getSelectedToolMastery() - Session.StartMastery)

    local qVis = getActiveQuestInfo()
    if Session.LastQuestVisible and not qVis then
        Session.QuestsCompleted = Session.QuestsCompleted + 1
    end
    Session.LastQuestVisible = qVis

    if Session.LastTargetMob and (not Session.LastTargetMob.Parent or (Session.LastTargetMob:FindFirstChildOfClass("Humanoid") and Session.LastTargetMob:FindFirstChildOfClass("Humanoid").Health <= 0)) then
        Session.Kills = Session.Kills + 1
        Session.LastTargetMob = nil
    end

    statsDisplayLbl.Text = string.format(
        "  Time: %02d:%02d:%02d  |  Kills: %d  |  Quests: %d\n  EXP: +%d (%.0f/hr)\n  Money: +%d (%.0f/hr)\n  Gold: +%d (%.0f/hr)\n  Mastery (%s): +%d (%.1f/hr)",
        math.floor(elapsed / 3600), math.floor((elapsed % 3600) / 60), math.floor(elapsed % 60),
        Session.Kills, Session.QuestsCompleted,
        Session.ExpGained, Session.ExpGained / hrs,
        Session.MoneyGained, Session.MoneyGained / hrs,
        Session.GoldGained, Session.GoldGained / hrs,
        Config.WeaponSelector, Session.MasteryGained, Session.MasteryGained / hrs
    )

    local anyActive = Config.AutoLevel or Config.AutoMoney or Config.AutoGold or Config.AutoMastery
        or Config.AutoBoss or Config.AutoChest or Config.AutoWorldBoss or Config.AutoSeaHunt
        or Config.AutoClearRaid or Config.DungeonMode or Config.RunRaceTrial
    if not anyActive then return end

    local char, hrp = getChar()
    if char and hrp then
        for _, p in ipairs(char:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
        hrp.Velocity = Vector3.zero
    end
end))

-- 2. Main Farm Orchestrator Loop
local lastReasonLog = ""
task.spawn(function()
    while alive do
        local anyMain = Config.AutoLevel or Config.AutoMoney or Config.AutoGold or Config.AutoMastery or Config.AutoBoss or Config.AutoChest
        if anyMain then
            pcall(function()
                if not checkSafetyHP() then
                    task.wait(0.4)
                    return
                end

                local sea = getTargetSea()
                local lvl = getDataValue("Level", 1)

                -- AUTO STATS
                if Config.AutoStats then
                    local pts = getDataValue("Points", 0)
                    if pts > 0 then
                        if Config.StatPreset == "Balanced" then
                            for _, k in ipairs({"Melee", "Defense", "Sword"}) do
                                pcall(function() CommF_:InvokeServer("AddPoint", k, 1) end)
                            end
                        else
                            local map = {Melee = "Melee", Sword = "Sword", Gun = "Gun", Power = "Demon Fruit"}
                            pcall(function() CommF_:InvokeServer("AddPoint", map[Config.StatPreset] or "Melee", math.min(pts, 3)) end)
                        end
                    end
                end

                -- 1) AUTO BOSS
                if Config.AutoBoss then
                    for _, b in ipairs(GameData.Bosses) do
                        if (Config.SelectedBoss == "Any" or b.Name == Config.SelectedBoss) and b.Region == sea and (bossCooldowns[b.Name] or 0) <= os.clock() then
                            local boss = findNearestEnemy(b.Mob)
                            if boss then
                                currentTargetText = "Boss: " .. b.Name
                                statusText = "Fighting Boss: " .. b.Name
                                Session.LastTargetMob = boss
                                local bHrp = boss.HumanoidRootPart
                                moveToCFrame(bHrp.CFrame * CFrame.new(0, b.SafeDist or Config.BossSafeDist, 0))
                                if (LocalPlayer.Character.HumanoidRootPart.Position - bHrp.Position).Magnitude <= 35 then
                                    attackTarget(boss)
                                end
                                return
                            else
                                bossCooldowns[b.Name] = os.clock() + 15
                            end
                        end
                    end
                end

                -- 2) AUTO CHEST
                if Config.AutoChest then
                    local chests = workspace:FindFirstChild("ChestModels") or workspace
                    local _, hrp = getChar()
                    local nearestChest, bestD = nil, math.huge
                    for _, obj in ipairs(chests:GetDescendants()) do
                        if obj:IsA("BasePart") and string.find(obj.Name, "Chest", 1, true) then
                            local d = hrp and (hrp.Position - obj.Position).Magnitude or math.huge
                            if d < bestD then nearestChest, bestD = obj, d end
                        end
                    end
                    if nearestChest then
                        currentTargetText = nearestChest.Name
                        statusText = "Collecting " .. nearestChest.Name
                        moveToCFrame(nearestChest.CFrame)
                        return
                    end
                end

                -- 3) AUTO GOLD
                if Config.AutoGold then
                    local gType, gObj, reason = selectBestGoldTarget(sea)
                    if reason ~= "" and reason ~= lastReasonLog then
                        lastReasonLog = reason
                        logDebug(reason)
                    end
                    if gType == "Boss" and gObj then
                        local boss = findNearestEnemy(gObj.Mob)
                        if boss then
                            currentTargetText = "Gold Boss: " .. gObj.Name
                            statusText = "Auto Gold -> " .. gObj.Name
                            Session.LastTargetMob = boss
                            moveToCFrame(boss.HumanoidRootPart.CFrame * CFrame.new(0, gObj.SafeDist or 18, 0))
                            attackTarget(boss)
                            return
                        end
                    elseif gType == "Chest" and gObj then
                        currentTargetText = "Gold Chest: " .. gObj.Name
                        statusText = "Auto Gold -> " .. gObj.Name
                        moveToCFrame(gObj.CFrame)
                        return
                    end
                end

                -- 4) AUTO MONEY
                if Config.AutoMoney then
                    local q, reason = selectBestMoneyTarget(lvl, sea)
                    if reason ~= "" and reason ~= lastReasonLog then
                        lastReasonLog = reason
                        logDebug(reason)
                    end
                    if q and ensureQuest(q) then
                        local enemy = findNearestEnemy(q.Mob)
                        if enemy then
                            currentTargetText = enemy.Name
                            statusText = "Auto Money: " .. q.Mob
                            Session.LastTargetMob = enemy
                            local eHrp = enemy.HumanoidRootPart
                            moveToCFrame(eHrp.CFrame * CFrame.new(0, Config.AttackRange, 0))
                            if (LocalPlayer.Character.HumanoidRootPart.Position - eHrp.Position).Magnitude <= 35 then
                                bringMobs(q.Mob, eHrp.Position)
                                attackTarget(enemy)
                            end
                        else
                            moveToCFrame(CFrame.new(q.Spawn + Vector3.new(0, 20, 0)))
                        end
                        return
                    end
                end

                -- 5) AUTO MASTERY
                if Config.AutoMastery then
                    local curM = getSelectedToolMastery()
                    if curM >= Config.MasteryCap then
                        Config.AutoMastery = false
                        notify("Auto Mastery", Config.WeaponSelector .. " reached Mastery cap (" .. Config.MasteryCap .. ")!")
                        for _, r in ipairs(toggleRefreshers) do pcall(r) end
                        return
                    end
                    local enemy = findNearestEnemy(nil)
                    if enemy then
                        currentTargetText = enemy.Name .. " (Mastery " .. curM .. "/" .. Config.MasteryCap .. ")"
                        statusText = "Auto Mastery: " .. Config.WeaponSelector
                        Session.LastTargetMob = enemy
                        local eHrp = enemy.HumanoidRootPart
                        moveToCFrame(eHrp.CFrame * CFrame.new(0, Config.AttackRange, 0))
                        if (LocalPlayer.Character.HumanoidRootPart.Position - eHrp.Position).Magnitude <= 35 then
                            bringMobs(enemy.Name, eHrp.Position)
                            attackTarget(enemy)
                        end
                        return
                    end
                end

                -- 6) AUTO LEVEL
                if Config.AutoLevel then
                    if lvl >= Config.MaxLevel then
                        Config.AutoLevel = false
                        notify("Auto Level", "Reached Max Level (" .. Config.MaxLevel .. ")!")
                        for _, r in ipairs(toggleRefreshers) do pcall(r) end
                        return
                    end
                    if detectedRegion == 1 and lvl >= 701 and Config.SeaSelector == "Automatic" then
                        statusText = "Lv 701+ -> Progressing to Sea 2"
                        pcall(function() CommF_:InvokeServer("TravelDressrosa") end)
                    end
                    local q = selectBestLevelQuest(lvl, sea)
                    if q and ensureQuest(q) then
                        local enemy = findNearestEnemy(q.Mob)
                        if enemy then
                            currentTargetText = enemy.Name
                            statusText = "Auto Level: " .. q.Mob
                            Session.LastTargetMob = enemy
                            local eHrp = enemy.HumanoidRootPart
                            moveToCFrame(eHrp.CFrame * CFrame.new(0, Config.AttackRange, 0))
                            if (LocalPlayer.Character.HumanoidRootPart.Position - eHrp.Position).Magnitude <= 35 then
                                bringMobs(q.Mob, eHrp.Position)
                                attackTarget(enemy)
                            end
                        else
                            currentTargetText = "Waiting for " .. q.Mob
                            statusText = "Waiting at spawn: " .. q.Mob
                            moveToCFrame(CFrame.new(q.Spawn + Vector3.new(0, 20, 0)))
                        end
                    end
                end
            end)
            task.wait(Config.AttackCooldown)
        else
            task.wait(0.25)
        end
    end
end)

-- 3. Auto-Stats standalone loop (when no farm toggle is active)
task.spawn(function()
    while alive do
        if Config.AutoStats then
            pcall(function()
                local pts = getDataValue("Points", 0)
                if pts > 0 then
                    if Config.StatPreset == "Balanced" then
                        for _, k in ipairs({"Melee", "Defense", "Sword"}) do
                            pcall(function() CommF_:InvokeServer("AddPoint", k, 1) end)
                        end
                    else
                        local map = {Melee = "Melee", Sword = "Sword", Gun = "Gun", Power = "Demon Fruit"}
                        pcall(function() CommF_:InvokeServer("AddPoint", map[Config.StatPreset] or "Melee", math.min(pts, 3)) end)
                    end
                end
            end)
        end
        task.wait(0.6)
    end
end)

getgenv()._BloxHubCleanup = function()
    alive = false
    stopAllFarms("Cleaned up")
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    if ScreenGui then ScreenGui:Destroy() end
end

logDebug("Admin Hub loaded. Region " .. tostring(detectedRegion) .. " | Level " .. tostring(getDataValue("Level", 1)))
print("[Bloxfruit Admin Hub] Loaded successfully!")
