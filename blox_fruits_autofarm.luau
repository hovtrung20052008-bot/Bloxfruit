-- blox_fruits_autofarm.luau
-- Blox Fruits Hub: Main/Farming, Sea Events/Raiding, PvP/Killing, Economy/Items, Player/Utility + Config System
-- Designed for Potassium (v2.7.2+)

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
local GuiService = game:GetService("GuiService")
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
            Quests = {}, Islands = {[1] = {}, [2] = {}, [3] = {}},
            Raids = {Chips = {"Flame", "Ice", "Light", "Magma", "Buddha", "Dough"}},
            StoryGates = {}, StyleUnlocks = {}, ItemUnlocks = {}, SeaEventsData = {},
        }
    end
end

if getgenv()._BloxHubCleanup then
    pcall(getgenv()._BloxHubCleanup)
end

--==============================================================================
-- CONFIG & SAVE/LOAD SYSTEM
--==============================================================================
local CONFIG_FILE = "bloxfruit_hub_config.json"

local Config = {
    -- Main / Farming
    AutoFarmLevel     = false,
    AutoBossFirst     = true,
    AutoBossOnly      = false,
    FarmWeapon        = "Melee", -- "Melee" | "Sword" | "Gun" | "Devil Fruit"
    FastAttack        = true,
    AutoQuest         = true,
    BringMobs         = true,
    BringRange        = 450,
    AutoHaki          = true,
    AutoKenHaki       = true,
    AutoSuperhuman    = false,
    AutoStats         = false,
    StatChoice        = "Melee", -- "Melee" | "Sword" | "Gun" | "Blox Fruit" | "Defense"
    StatTargets       = {Melee = 500, Defense = 500, Sword = 1, Gun = 1, ["Demon Fruit"] = 500},
    SelectedShopMelee = "Dark Step",
    SelectedShopSword = "Triple Katana",
    SelectedShopItem  = "Buso Haki",
    SelectedFarmMelee = "Current (Equipped)",
    SelectedFarmSword = "Current (Equipped)",
    SelectedSecretQuest = "Saber Expert (Prize: Saber Sword)",
    RunSecretQuest    = false,
    AutoAllSecretQuests = false,
    SelectedPuzzle    = "Jungle 5-Button & Saber Puzzle",
    RunPuzzle         = false,
    AutoAllPuzzles    = false,
    AutoSaber         = false,
    AutoSecondSea     = false,
    AutoThirdSea      = false,
    LegacyRoutine     = "Bartilo", -- "Bartilo" | "Rip Indra" | "Factory" | "Shanks" | "Cake Prince" | "Auto Law" | "Phoenix"
    RunLegacyRoutine  = false,
    TweenSpeed        = 200,
    FarmHeight        = 9,
    AutoDodge         = false,
    DodgeRadius       = 18,
    FruitFinishHPPercent = 20,
    SkillReachAssist  = true,
    AutoCamAim        = false,
    MaxLevel          = 2650,

    -- Sea Events / Raiding
    SelectedRaid      = "Flame",
    AutoRaid          = false,
    AutoFarmFactory   = false,
    AutoCakePrince    = false,
    AutoSeaBeast      = false,
    AutoTerrorshark   = false,
    AutoShipRaid      = false,
    AutoLeviathan     = false,
    AutoMirageAzure   = false,

    -- PvP / Killing
    AutoBounty        = false,
    BountyHop         = false,
    SkipFriends       = true,
    KillAura          = false,
    KillAuraRange     = 75,
    AutoEliteHunter   = false,
    AutoPlayerHunter  = false,
    AimbotSilentAim   = false,
    AttackThroughWalls= false,

    -- Economy / Items
    FruitSniper       = false,
    AutoTreasureFruit = false,
    SniperTargetFruit = "Dough",
    AutoEatFruit      = false,
    AutoStoreFruit    = false,
    AutoBuyItems      = false,
    AutoBuyStyles     = false,
    BuyRandomFruit    = false,
    DeleteRandomFruit = false,

    -- Player / Utility
    InfiniteJump      = false,
    FlyEnabled        = false,
    FlySpeed          = 80,
    NoclipEnabled     = false,
    WalkSpeed         = 16,
    TPWalkSpeed       = 0,
    ESPPlayers        = false,
    ESPNPCs           = false,
    ESPFruits         = false,
    ESPChests         = false,
    MinServerPlayers  = 2,
    AutoRejoin        = true,
    AutoHopOnBlocked  = false,
    RemoteSpy         = false,
    FPSBoost          = false,
    AntiAFK           = true,
    HideUIKey         = "RightShift",

    -- Raced (V1/V2/V3 + Reroll + Unlocks + Draco)
    SelectedTargetRace = "Shark",
    AutoRaceReroll     = false,
    AutoUnlockRace     = false,
    AutoRaceV2         = false,
    AutoRaceV3         = false,
    AutoRaceV3Ability  = false,
}
getgenv().BloxHubConfig = Config

local function saveConfig()
    if type(writefile) ~= "function" then return false end
    local ok = pcall(function()
        writefile(CONFIG_FILE, HttpService:JSONEncode(Config))
    end)
    return ok
end

local function loadConfig()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then return false end
    if not isfile(CONFIG_FILE) then return false end
    local ok, decoded = pcall(function()
        return HttpService:JSONDecode(readfile(CONFIG_FILE))
    end)
    if ok and type(decoded) == "table" then
        for k, v in pairs(decoded) do
            if Config[k] ~= nil then Config[k] = v end
        end
        return true
    end
    return false
end

loadConfig()

local detectedRegion = GameData.PlaceToRegion[game.PlaceId]
if not detectedRegion then
    local map = workspace:FindFirstChild("Map")
    if map then
        if map:FindFirstChild("PortTown") or map:FindFirstChild("FloatingTurtle") or map:FindFirstChild("HydraIsland") or map:FindFirstChild("CastleOnTheSea") then
            detectedRegion = 3
        elseif map:FindFirstChild("Dressrosa") or map:FindFirstChild("SnowMountain") or map:FindFirstChild("GreenBit") or map:FindFirstChild("Graveyard") then
            detectedRegion = 2
        end
    end
    detectedRegion = detectedRegion or 1
end
local alive = true
local activeTween = nil
local lastTweenPos = nil
local lastFlightCheckPos, lastFlightMoveTime = nil, nil
local steadyHoverPos = nil
local acceptedQuestKey = nil
local connections = {}
local toggleRefreshers = {}
local espHighlights = {}
local statusText = "Idle"
local waitingSince = nil
local lastPlayerHP = nil
local dodgeEvadeUntil = 0
local puzzleProgress = {}   -- [puzzleName] = lastCompletedStepIdx
local puzzleCompleted = {}  -- [puzzleName] = true
local puzzleTouched = {}    -- [Instance] = true

local function notify(title, msg)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {Title = title, Text = msg, Duration = 4})
    end)
    print(string.format("[%s] %s", title, msg))
end

--==============================================================================
-- HELPERS
--==============================================================================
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

local function getLiveSpawnPos(mobName, fallbackPos)
    local wo = workspace:FindFirstChild("_WorldOrigin")
    local es = wo and wo:FindFirstChild("EnemySpawns")
    if es then
        local bestPos, bestDist = nil, math.huge
        for _, v in ipairs(es:GetChildren()) do
            if string.sub(v.Name, 1, #mobName) == mobName then
                if not fallbackPos or fallbackPos.Y <= 10 or v.Position.Y >= 4 then
                    if not fallbackPos then return v.Position end
                    local d = (v.Position - fallbackPos).Magnitude
                    if d < bestDist then
                        bestDist = d
                        bestPos = v.Position
                    end
                end
            end
        end
        if bestPos then return bestPos end
    end
    return fallbackPos
end

local tweenTo, stopTween
local function warpThroughPortal(pPos, portalPart, label)
    local _, hrp = getChar()
    if not hrp then return false end
    statusText = label
    if (hrp.Position - pPos).Magnitude > 25 then
        tweenTo(CFrame.new(pPos))
    else
        stopTween()
        hrp.Anchored = false
        hrp.CFrame = CFrame.new(pPos)
        if portalPart and portalPart:IsA("BasePart") and firetouchinterest then
            pcall(function()
                firetouchinterest(hrp, portalPart, 0)
                task.wait(0.05)
                firetouchinterest(hrp, portalPart, 1)
            end)
        end
        task.wait(0.4)
    end
    return true
end

local function findUnderwaterPortalPart(insideUnderwater)
    local map = workspace:FindFirstChild("Map")
    if not map then return nil end
    local ts = map:FindFirstChild("TeleportSpawn")
    if ts then
        local named = insideUnderwater and (ts:FindFirstChild("Exit") or ts:FindFirstChild("EntrancePoint")) or ts:FindFirstChild("Entrance")
        if named then
            if named:IsA("BasePart") then return named end
            local tt = named:FindFirstChildWhichIsA("TouchTransmitter", true)
            if tt and tt.Parent and tt.Parent:IsA("BasePart") then return tt.Parent end
        end
        for _, d in ipairs(ts:GetDescendants()) do
            if d:IsA("TouchTransmitter") and d.Parent and d.Parent:IsA("BasePart") then
                local x = d.Parent.Position.X
                if (insideUnderwater and x > 50000) or (not insideUnderwater and x < 50000) then
                    return d.Parent
                end
            end
        end
    end
    return nil
end

local function findSkyPortalPart(insideUpperSky)
    local map = workspace:FindFirstChild("Map")
    if not map then return nil end
    if insideUpperSky then
        local sky2 = map:FindFirstChild("SkyArea2")
        local p = sky2 and sky2:FindFirstChild("Exit")
        if p and p:IsA("BasePart") then return p end
    else
        local sky = map:FindFirstChild("Sky")
        local p = sky and sky:FindFirstChild("Entrance")
        if p and p:IsA("BasePart") then return p end
    end
    return nil
end

local function enterPortalIfNeeded(targetPos)
    if detectedRegion ~= 1 then return false end
    local _, hrp = getChar()
    if not hrp then return false end
    -- Upper Skylands entrance (Sky -> SkyArea2, Y > 4000)
    if targetPos.Y > 4000 and hrp.Position.Y < 4000 then
        pcall(function() CommF_:InvokeServer("requestEntrance", Vector3.new(-7894.62, 5547.14, -380.29)) end)
        task.wait(0.35)
        local _, h2 = getChar()
        if h2 and h2.Position.Y > 4000 then return true end
        local skyEnt = findSkyPortalPart(false)
        local pPos = (skyEnt and skyEnt.Position) or Vector3.new(-4208, 1090, -373)
        return warpThroughPortal(pPos, skyEnt, "Entering Sky Island Portal...")
    end
    -- Upper Skylands exit (SkyArea2 -> Sky, Y < 4000)
    if hrp.Position.Y > 4000 and targetPos.Y < 4000 then
        pcall(function() CommF_:InvokeServer("requestEntrance", Vector3.new(-4607.87, 872.54, -1667.55)) end)
        task.wait(0.35)
        local _, h2 = getChar()
        if h2 and h2.Position.Y < 4000 then return true end
        local skyExit = findSkyPortalPart(true)
        local pPos = (skyExit and skyExit.Position) or Vector3.new(-6022, 5470, 2217)
        return warpThroughPortal(pPos, skyExit, "Exiting Sky Island Portal...")
    end
    -- Underwater City entrance (Whirlpool)
    if targetPos.X > 50000 and hrp.Position.X < 50000 then
        pcall(function() CommF_:InvokeServer("requestEntrance", Vector3.new(61163.85, 11.68, 1819.78)) end)
        task.wait(0.35)
        local _, h2 = getChar()
        if h2 and h2.Position.X > 50000 then return true end
        local tpEnt = findUnderwaterPortalPart(false)
        local pPos = (tpEnt and tpEnt.Position) or Vector3.new(4050, -2, -1814)
        return warpThroughPortal(pPos, tpEnt, "Entering Underwater Portal...")
    end
    -- Exit Underwater City
    if hrp.Position.X > 50000 and targetPos.X < 50000 then
        pcall(function() CommF_:InvokeServer("requestEntrance", Vector3.new(3864.69, 6.74, -1926.21)) end)
        task.wait(0.35)
        local _, h2 = getChar()
        if h2 and h2.Position.X < 50000 then return true end
        local tpExit = findUnderwaterPortalPart(true)
        local pPos = (tpExit and tpExit.Position) or Vector3.new(61170, -2, 1953)
        return warpThroughPortal(pPos, tpExit, "Exiting Underwater Portal...")
    end
    return false
end

local isFlying = false
local snipingMapFruit = false
local snipeStartedAt = 0
local function setFlightState(flying)
    if isFlying == flying then return end
    isFlying = flying
    local char, hrp, hum = getChar()
    if not hrp then return end
    local bv = hrp:FindFirstChild("BloxHubAntiGrav")
    if flying then
        if hum then hum.PlatformStand = true end
        if not bv then
            bv = Instance.new("BodyVelocity")
            bv.Name = "BloxHubAntiGrav"
            bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
            bv.P = 1250
            bv.Velocity = Vector3.zero
            bv.Parent = hrp
        end
        if char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
        end
    else
        if hum then hum.PlatformStand = false end
        if bv then bv:Destroy() end
        if char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") and (p.Name == "HumanoidRootPart" or p.Name == "Torso" or p.Name == "UpperTorso" or p.Name == "LowerTorso" or p.Name == "Head") then
                    p.CanCollide = true
                end
            end
        end
    end
end

local ensureClearHoverPos
local lastGoalPos = nil
stopTween = function()
    if activeTween then
        pcall(function() activeTween:Cancel() end)
        activeTween = nil
    end
    lastTweenPos = nil
    lastGoalPos = nil
    steadyHoverPos = nil
    local char, hrp = getChar()
    if hrp then
        hrp.Anchored = false
        if ensureClearHoverPos then
            local clearPos = ensureClearHoverPos(hrp.Position)
            if (clearPos - hrp.Position).Magnitude > 0.5 then
                hrp.CFrame = CFrame.new(clearPos)
            end
        end
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end
    if char then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanTouch = true end
        end
    end
    setFlightState(false)
end

local lastStreamReq = 0
tweenTo = function(cf)
    local char, hrp, hum = getChar()
    if not hrp then return false end
    if hum and hum.Sit then hum.Sit = false end
    local targetPos = cf.Position
    local d = (hrp.Position - targetPos).Magnitude

    if d <= 900 and os.clock() - lastStreamReq >= 2.0 then
        lastStreamReq = os.clock()
        task.spawn(function()
            pcall(function() LocalPlayer:RequestStreamAroundAsync(targetPos) end)
        end)
    end

    if d <= 20 then
        if activeTween then
            pcall(function() activeTween:Cancel() end)
            activeTween = nil
        end
        lastTweenPos = nil
        lastGoalPos = nil
        steadyHoverPos = targetPos
        setFlightState(false)
        if char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
        end
        hrp.CFrame = CFrame.new(targetPos)
        hrp.Anchored = true
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        return true
    end

    hrp.Anchored = false
    steadyHoverPos = nil
    setFlightState(true)

    if activeTween and activeTween.PlaybackState == Enum.PlaybackState.Playing and lastGoalPos and (lastGoalPos - targetPos).Magnitude < 16 then
        -- Watchdog: if stuck in flight for >2.5s without moving, pop up over obstacle and reset tween
        if lastFlightCheckPos and (hrp.Position - lastFlightCheckPos).Magnitude < 2.5 then
            if os.clock() - (lastFlightMoveTime or os.clock()) > 2.5 then
                pcall(function() activeTween:Cancel() end)
                activeTween = nil
                hrp.CFrame = hrp.CFrame + Vector3.new(0, 45, 0)
                lastFlightCheckPos = hrp.Position
                lastFlightMoveTime = os.clock()
            end
        else
            lastFlightCheckPos = hrp.Position
            lastFlightMoveTime = os.clock()
        end
        return false
    end

    -- High-altitude cruise between distant islands (prevents terrain clipping & map/anti-cheat rubberband)
    local horizDist = Vector3.new(targetPos.X - hrp.Position.X, 0, targetPos.Z - hrp.Position.Z).Magnitude
    local flightTarget = targetPos
    if horizDist > 120 and targetPos.Y < 3000 and hrp.Position.Y < 3000 then
        local cruiseY = math.max(targetPos.Y + 25, hrp.Position.Y, 95)
        flightTarget = Vector3.new(targetPos.X, cruiseY, targetPos.Z)
    end

    lastFlightCheckPos = hrp.Position
    lastFlightMoveTime = os.clock()
    local fDist = (hrp.Position - flightTarget).Magnitude
    local effectiveSpeed = (fDist > 250) and math.min(Config.TweenSpeed, 200) or Config.TweenSpeed
    local dur = math.max(0.05, fDist / effectiveSpeed)
    if activeTween then pcall(function() activeTween:Cancel() end) end
    lastGoalPos = targetPos
    lastTweenPos = flightTarget
    activeTween = TweenService:Create(hrp, TweenInfo.new(dur, Enum.EasingStyle.Linear), {CFrame = CFrame.new(flightTarget)})
    activeTween:Play()
    return false
end

local function isQuestWindowVisible()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then return false end
    local hud = pg:FindFirstChild("HUDRoot")
    local qw = hud and hud:FindFirstChild("Root")
        and hud.Root:FindFirstChild("HUD")
        and hud.Root.HUD:FindFirstChild("CoreSafeArea")
        and hud.Root.HUD.CoreSafeArea:FindFirstChild("QuestWindow")
    if qw and qw:IsA("GuiObject") then
        return qw.Visible
    end
    local main = pg:FindFirstChild("Main")
    local legacyQ = main and main:FindFirstChild("Quest")
    return (legacyQ and legacyQ:IsA("GuiObject") and legacyQ.Visible) or false
end

local WEAPON_TIPS = {
    ["Melee"]       = "Melee",
    ["Sword"]       = "Sword",
    ["Gun"]         = "Gun",
    ["Devil Fruit"] = "Blox Fruit",
}

-- Fruits that have their own built-in M1 melee clicks
local MELEE_M1_FRUITS = {
    ["Light"] = true, ["Ice"] = true, ["Buddha"] = true, ["Kitsune"] = true,
    ["Leopard"] = true, ["Dough"] = true, ["T-Rex"] = true, ["Mammoth"] = true,
    ["Dragon"] = true, ["Gas"] = true, ["Yeti"] = true, ["Blade"] = true, ["Eagle"] = true,
}

local FARM_WEAPON_ALIASES = {
    ["Dark Step"]     = {"Dark Step", "Black Leg"},
    ["Electric"]      = {"Electric", "Electro"},
    ["Water Kung Fu"] = {"Water Kung Fu", "Fishman Karate"},
    ["Dragon Breath"] = {"Dragon Breath", "Dragon Claw"},
}

local function matchSpecificTool(t, targetName)
    if not t or not t:IsA("Tool") or not targetName or targetName == "Current (Equipped)" then return false end
    local aliases = FARM_WEAPON_ALIASES[targetName] or {targetName}
    local tLow = string.lower(t.Name)
    for _, a in ipairs(aliases) do
        if string.find(tLow, string.lower(a), 1, true) then return true end
    end
    return false
end

local function equipWeapon(weaponOverride)
    local char, _, hum = getChar()
    if not char or not hum then return nil, false end
    local mode = weaponOverride or Config.FarmWeapon
    local tip = WEAPON_TIPS[mode] or "Melee"
    local preferred = (mode == "Melee" and Config.SelectedFarmMelee) or (mode == "Sword" and Config.SelectedFarmSword) or nil
    if preferred and preferred ~= "Current (Equipped)" then
        for _, t in ipairs(char:GetChildren()) do
            if matchSpecificTool(t, preferred) then return t, false end
        end
        local bp = LocalPlayer:FindFirstChild("Backpack")
        if bp then
            for _, t in ipairs(bp:GetChildren()) do
                if matchSpecificTool(t, preferred) then
                    hum:EquipTool(t)
                    return t, true
                end
            end
        end
    end
    for _, t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") and t.ToolTip == tip then return t, false end
    end
    local bp = LocalPlayer:FindFirstChild("Backpack")
    if bp then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") and t.ToolTip == tip then
                hum:EquipTool(t)
                return t, true
            end
        end
    end
    return char:FindFirstChildOfClass("Tool"), false
end

local function isNonMeleeFruit()
    local d = LocalPlayer:FindFirstChild("Data")
    local df = d and d:FindFirstChild("DevilFruit")
    local fruitName = df and tostring(df.Value) or ""
    if fruitName == "" then return false end
    for meleeName, _ in pairs(MELEE_M1_FRUITS) do
        if string.find(string.lower(fruitName), string.lower(meleeName), 1, true) then
            return false
        end
    end
    return true
end

local FRUIT_KEYS = {"Z", "X", "C", "V"}
local function isSkillUnlockedAndReady(fruitTool, key)
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local main = pg and pg:FindFirstChild("Main")
    local skills = main and main:FindFirstChild("Skills")
    local container = skills and fruitTool and skills:FindFirstChild(fruitTool.Name)
    if not container then return true end
    local sf = container:FindFirstChild(key)
    if not sf or not sf.Visible then return false end
    local locked = sf:FindFirstChild("Locked")
    if locked and locked:IsA("GuiObject") and locked.Visible then return false end
    local title = sf:FindFirstChild("Title")
    if title and title:IsA("TextLabel") and title.TextTransparency >= 0.45 then return false end
    local cd = sf:FindFirstChild("Cooldown")
    if cd and cd:IsA("GuiObject") and cd.Size.X.Scale > 0.01 then return false end
    return true
end

local lastFruitSkill = 0
local function useFruitSkills(targetPos, fruitTool, targetPart)
    local cam = workspace.CurrentCamera
    if Config.AutoCamAim and targetPos and cam then
        local _, hrp = getChar()
        local camPos = hrp and (hrp.Position + Vector3.new(0, 4, 0)) or cam.CFrame.Position
        if (targetPos - camPos).Magnitude > 0.5 then
            cam.CFrame = CFrame.new(camPos, targetPos)
        end
    end
    if os.clock() - lastFruitSkill < 1.25 then return end
    for _, key in ipairs(FRUIT_KEYS) do
        if isSkillUnlockedAndReady(fruitTool, key) then
            lastFruitSkill = os.clock()
            getgenv()._BloxAimTargetPos = targetPos
            getgenv()._BloxAimTargetPart = targetPart
            if fruitTool then
                local rem = fruitTool:FindFirstChild("RemoteEvent")
                if rem then pcall(function() rem:FireServer(targetPos) end) end
            end
            pcall(function()
                local kc = Enum.KeyCode[key]
                VirtualInputManager:SendKeyEvent(true, kc, false, game)
                task.wait(0.08)
                VirtualInputManager:SendKeyEvent(false, kc, false, game)
            end)
            task.delay(0.35, function()
                if getgenv()._BloxAimTargetPos == targetPos then
                    getgenv()._BloxAimTargetPos = nil
                    getgenv()._BloxAimTargetPart = nil
                end
            end)
            return
        end
    end
end

local function getFruitPileState(mob)
    if Config.FarmWeapon ~= "Devil Fruit" or not isNonMeleeFruit() then
        return false, nil
    end
    local enemies = workspace:FindFirstChild("Enemies")
    if not mob or not mob.Parent or not enemies then return false, nil end
    local mHrp = mob:FindFirstChild("HumanoidRootPart") or mob.PrimaryPart
    if not mHrp then return false, nil end

    local needWeaken = {}
    local totalLiving = 0
    for _, e in ipairs(enemies:GetChildren()) do
        local eHrp = e:FindFirstChild("HumanoidRootPart")
        local eHum = e:FindFirstChildOfClass("Humanoid")
        if eHrp and eHum and eHum.Health > 0 and eHum.MaxHealth > 0 and (eHrp.Position - mHrp.Position).Magnitude <= 55 then
            totalLiving = totalLiving + 1
            local pct = (eHum.Health / eHum.MaxHealth) * 100
            if pct > Config.FruitFinishHPPercent then
                table.insert(needWeaken, {e, eHrp})
            end
        end
    end

    if totalLiving == 0 then return false, nil end
    -- Only trigger Fruit Finisher once ALL mobs in the pile are <= FruitFinishHPPercent
    return (#needWeaken == 0), needWeaken
end

local function shouldUseFruitFinish(mob)
    local allReady = getFruitPileState(mob)
    return allReady
end

local lastHaki = 0
local function ensureHaki()
    if not Config.AutoHaki or os.clock() - lastHaki < 5 then return end
    lastHaki = os.clock()
    local char = LocalPlayer.Character
    if char and not char:FindFirstChild("HasBuso") then
        pcall(function() CommF_:InvokeServer("Buso") end)
    end
    if Config.AutoKenHaki then
        pcall(function()
            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
            task.wait(0.05)
            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
        end)
    end
end

local lastToolActivate = 0
local lastMeleeBuff = 0
local MELEE_M1_BUFF_TOOLS = {
    ["Black Leg"] = "V",
    ["Dark Step"] = "V",
    ["Death Step"] = "V",
}
local function attackTarget(mob)
    if not mob or not mob.Parent then return end
    local mHrp = mob:FindFirstChild("HumanoidRootPart") or mob.PrimaryPart
    if not mHrp then return end

    local useFruitFinish, needWeaken = getFruitPileState(mob)
    local activeWeapon = useFruitFinish and "Devil Fruit" or (Config.FarmWeapon == "Devil Fruit" and isNonMeleeFruit() and "Melee" or Config.FarmWeapon)

    local tool, justEquipped = equipWeapon(activeWeapon)
    if justEquipped then task.wait(0.05) end
    ensureHaki()

    if Config.AttackThroughWalls or Config.AutoRaid then
        mHrp.Size = Vector3.new(28, 28, 28)
        mHrp.Transparency = 0.7
        mHrp.CanCollide = false
    end

    if useFruitFinish then
        useFruitSkills(mHrp.Position, tool, mHrp)
        if tool then pcall(function() tool:Activate() end) end
        return
    end

    if Config.FastAttack and RegisterAttack and RegisterHit and activeWeapon ~= "Gun" then
        local hits = needWeaken
        if not hits then
            local _, myHrp = getChar()
            hits = {{mob, mHrp}}
            local enemies = workspace:FindFirstChild("Enemies")
            if enemies and myHrp then
                local maxRange = math.min(Config.KillAuraRange or 45, 50)
                for _, e in ipairs(enemies:GetChildren()) do
                    if e ~= mob then
                        local eHrp = e:FindFirstChild("HumanoidRootPart")
                        local eHum = e:FindFirstChildOfClass("Humanoid")
                        if eHrp and eHum and eHum.Health > 0 and (eHrp.Position - myHrp.Position).Magnitude <= maxRange then
                            table.insert(hits, {e, eHrp})
                        end
                    end
                end
            end
        end
        if #hits > 0 then
            pcall(function()
                local cap = math.min(#hits, Config.AutoRaid and 16 or 14)
                local burst = Config.AutoRaid and 4 or 2
                for _ = 1, burst do
                    RegisterAttack:FireServer(0)
                    RegisterHit:FireServer(hits[1][2], hits)
                    for i = 2, cap do
                        RegisterHit:FireServer(hits[i][2], {hits[i]})
                    end
                end
            end)
        end
    end
    if activeWeapon == "Melee" and tool and MELEE_M1_BUFF_TOOLS[tool.Name] and os.clock() - lastMeleeBuff >= 10 then
        local buffKey = MELEE_M1_BUFF_TOOLS[tool.Name]
        if isSkillUnlockedAndReady(tool, buffKey) then
            lastMeleeBuff = os.clock()
            task.spawn(function()
                pcall(function()
                    local kc = Enum.KeyCode[buffKey]
                    VirtualInputManager:SendKeyEvent(true, kc, false, game)
                    task.wait(0.06)
                    VirtualInputManager:SendKeyEvent(false, kc, false, game)
                end)
            end)
        end
    end

    if tool and os.clock() - lastToolActivate >= 0.08 then
        lastToolActivate = os.clock()
        pcall(function() tool:Activate() end)
    end
end

local cachedGroundKey, cachedGroundPos = nil, nil
local function getSafeGroundPos(basePos)
    local key = string.format("%.0f_%.0f_%.0f", basePos.X, basePos.Y, basePos.Z)
    if cachedGroundKey == key and cachedGroundPos then
        return cachedGroundPos
    end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.IgnoreWater = true
    local ignore = {}
    if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
    if workspace:FindFirstChild("Enemies") then table.insert(ignore, workspace.Enemies) end
    params.FilterDescendantsInstances = ignore
    -- Raycast from +12 studs (avoids hitting high prison roofs) down to -50
    local res = workspace:Raycast(basePos + Vector3.new(0, 12, 0), Vector3.new(0, -62, 0), params)
    local out = res and Vector3.new(basePos.X, math.max(basePos.Y, res.Position.Y + 3.2), basePos.Z) or (basePos + Vector3.new(0, 3.2, 0))
    cachedGroundKey, cachedGroundPos = key, out
    return out
end

ensureClearHoverPos = function(pos)
    local params = OverlapParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local ignore = {}
    if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
    if workspace:FindFirstChild("Enemies") then table.insert(ignore, workspace.Enemies) end
    params.FilterDescendantsInstances = ignore
    local checkPos = pos
    for _ = 1, 3 do
        local hits = workspace:GetPartBoundsInRadius(checkPos, 1.5, params)
        local blocked = false
        for _, p in ipairs(hits) do
            if p.CanCollide then blocked = true break end
        end
        if not blocked then return checkPos end
        checkPos = checkPos + Vector3.new(0, 4, 0)
    end
    return pos
end

local function getSafeSidePos(centerPos)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.IgnoreWater = true
    local ignore = {}
    if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
    if workspace:FindFirstChild("Enemies") then table.insert(ignore, workspace.Enemies) end
    params.FilterDescendantsInstances = ignore
    local offsets = {
        Vector3.new(0, 3.5, 6),
        Vector3.new(0, 3.5, -6),
        Vector3.new(6, 3.5, 0),
        Vector3.new(-6, 3.5, 0),
    }
    for _, off in ipairs(offsets) do
        local hitWall = workspace:Raycast(centerPos + Vector3.new(0, 3.5, 0), Vector3.new(off.X, 0, off.Z), params)
        if not hitWall then
            return getSafeGroundPos(centerPos + Vector3.new(off.X, 0, off.Z))
        end
    end
    return centerPos + Vector3.new(0, 6, 0)
end

local function bringMobs(mobName, anchorPos, rangeOverride)
    if not Config.BringMobs and not rangeOverride then return end
    local enemies = workspace:FindFirstChild("Enemies")
    if not enemies then return end
    local safeAnchor = ensureClearHoverPos(anchorPos)
    local maxRange = rangeOverride or (mobName and 2500 or Config.BringRange)
    if sethiddenproperty then pcall(sethiddenproperty, LocalPlayer, "SimulationRadius", math.huge) end
    local raidOnly = math.abs(safeAnchor.X) > 25000
    for _, e in ipairs(enemies:GetChildren()) do
        if not mobName or e.Name == mobName then
            local eHrp = e:FindFirstChild("HumanoidRootPart")
            local eHum = e:FindFirstChildOfClass("Humanoid")
            if eHrp and eHum and eHum.Health > 0 and (not raidOnly or math.abs(eHrp.Position.X) > 25000) and (eHrp.Position - safeAnchor).Magnitude <= maxRange then
                eHrp.CanCollide = false
                eHrp.Anchored = false
                if raidOnly then
                    eHrp.Size = Vector3.new(28, 28, 28)
                end
                local bp = eHrp:FindFirstChild("_BringBP")
                if not bp then
                    bp = Instance.new("BodyPosition")
                    bp.Name = "_BringBP"
                    bp.MaxForce = Vector3.new(1e9, 1e9, 1e9)
                    bp.P = 25000
                    bp.D = 600
                    bp.Parent = eHrp
                end
                bp.Position = safeAnchor
                eHrp.CFrame = CFrame.new(safeAnchor)
                eHrp.AssemblyLinearVelocity = Vector3.zero
                eHrp.AssemblyAngularVelocity = Vector3.zero
                eHum.WalkSpeed = 0
                eHum.JumpPower = 0
            end
        end
    end
end

local BOSS_QUESTS = {
    -- Sea 1
    ["The Gorilla King"]     = {Region = 1, Min = 20,   Quest = "JungleQuest",         Level = 3, NPC = Vector3.new(-1601, 37, 153),    Spawn = Vector3.new(-1142, 40, -515)},
    ["Bobby"]                = {Region = 1, Min = 55,   Quest = "BuggyQuest1",         Level = 3, NPC = Vector3.new(-1140, 5, 3829),    Spawn = Vector3.new(-1121, 54, 4121)},
    ["Chef"]                 = {Region = 1, Min = 55,   Quest = "BuggyQuest1",         Level = 3, NPC = Vector3.new(-1140, 5, 3829),    Spawn = Vector3.new(-1121, 54, 4121)},
    ["Yeti"]                 = {Region = 1, Min = 105,  Quest = "SnowQuest",           Level = 3, NPC = Vector3.new(1386, 87, -1298),   Spawn = Vector3.new(1212, 20, -1430)},
    ["Ice Admiral"]          = {Region = 1, Min = 105,  Quest = "SnowQuest",           Level = 3, NPC = Vector3.new(1386, 87, -1298),   Spawn = Vector3.new(1212, 20, -1430)},
    ["Vice Admiral"]         = {Region = 1, Min = 130,  Quest = "MarineQuest2",        Level = 2, NPC = Vector3.new(-5035, 29, 4324),   Spawn = Vector3.new(-4980, 29, 4324)},
    ["Warden"]               = {Region = 1, Min = 220,  Quest = "ImpelQuest",          Level = 1, NPC = Vector3.new(5191, 4, 692),      Spawn = Vector3.new(5232, 4, 745)},
    ["Chief Warden"]         = {Region = 1, Min = 230,  Quest = "ImpelQuest",          Level = 2, NPC = Vector3.new(5191, 4, 692),      Spawn = Vector3.new(5232, 4, 745)},
    ["Swan"]                 = {Region = 1, Min = 240,  Quest = "ImpelQuest",          Level = 3, NPC = Vector3.new(5191, 4, 692),      Spawn = Vector3.new(5232, 4, 745)},
    ["Magma Admiral"]        = {Region = 1, Min = 350,  Quest = "MagmaQuest",          Level = 3, NPC = Vector3.new(-5316, 12, 8517),   Spawn = Vector3.new(-5626, 55, 8623)},
    ["Magma General"]        = {Region = 1, Min = 350,  Quest = "MagmaQuest",          Level = 3, NPC = Vector3.new(-5316, 12, 8517),   Spawn = Vector3.new(-5626, 55, 8623)},
    ["Fishman Lord"]         = {Region = 1, Min = 425,  Quest = "FishmanQuest",        Level = 3, NPC = Vector3.new(61123, 19, 1569),   Spawn = Vector3.new(61352, 67, 1029)},
    ["Wysper"]               = {Region = 1, Min = 500,  Quest = "SkyExp1Quest",        Level = 3, NPC = Vector3.new(-5949, 5468, 2087), Spawn = Vector3.new(-6272, 5472, 1887)},
    ["Sky Warlord"]          = {Region = 1, Min = 500,  Quest = "SkyExp1Quest",        Level = 3, NPC = Vector3.new(-5949, 5468, 2087), Spawn = Vector3.new(-6272, 5472, 1887)},
    ["Thunder God"]          = {Region = 1, Min = 575,  Quest = "SkyExp2Quest",        Level = 3, NPC = Vector3.new(-7034, 5590, 1353), Spawn = Vector3.new(-7126, 5596, 111)},
    ["Lightning God"]        = {Region = 1, Min = 575,  Quest = "SkyExp2Quest",        Level = 3, NPC = Vector3.new(-7034, 5590, 1353), Spawn = Vector3.new(-7126, 5596, 111)},
    ["Cyborg"]               = {Region = 1, Min = 675,  Quest = "FountainQuest",       Level = 3, NPC = Vector3.new(5255, 39, 4050),    Spawn = Vector3.new(6252, 9, 4941)},
    -- Sea 2
    ["Diamond"]              = {Region = 2, Min = 750,  Quest = "Area1Quest",          Level = 3, NPC = Vector3.new(-427, 73, 1835),    Spawn = Vector3.new(-1736, 198, 13)},
    ["Jeremy"]               = {Region = 2, Min = 850,  Quest = "Area2Quest",          Level = 3, NPC = Vector3.new(635, 73, 917),      Spawn = Vector3.new(2316, 449, 787)},
    ["Fajita"]               = {Region = 2, Min = 925,  Quest = "MarineQuest3",        Level = 3, NPC = Vector3.new(-2440, 73, -3217),  Spawn = Vector3.new(-2085, 73, -3320)},
    ["Orbitus"]              = {Region = 2, Min = 925,  Quest = "MarineQuest3",        Level = 3, NPC = Vector3.new(-2440, 73, -3217),  Spawn = Vector3.new(-2138, 76, -4326)},
    ["Smoke Admiral"]        = {Region = 2, Min = 1150, Quest = "IceSideQuest",        Level = 3, NPC = Vector3.new(-6061, 15, -4902),  Spawn = Vector3.new(-5430, 15, -5297)},
    ["Awakened Ice Admiral"] = {Region = 2, Min = 1400, Quest = "FrostQuest",          Level = 3, NPC = Vector3.new(5668, 28, -6484),   Spawn = Vector3.new(6473, 297, -6944)},
    ["Tide Keeper"]          = {Region = 2, Min = 1475, Quest = "ForgottenQuest",      Level = 3, NPC = Vector3.new(-3054, 236, -10147),Spawn = Vector3.new(-3795, 123, -11497)},
    -- Sea 3
    ["Stone"]                = {Region = 3, Min = 1550, Quest = "PiratePortQuest",     Level = 3, NPC = Vector3.new(-290, 44, 5580),    Spawn = Vector3.new(-1049, 40, 6791)},
    ["Island Empress"]       = {Region = 3, Min = 1675, Quest = "AmazonQuest2",        Level = 3, NPC = Vector3.new(5446, 602, 751),    Spawn = Vector3.new(5713, 601, 202)},
    ["Hydra Leader"]         = {Region = 3, Min = 1675, Quest = "AmazonQuest2",        Level = 3, NPC = Vector3.new(5446, 602, 751),    Spawn = Vector3.new(5713, 601, 202)},
    ["Kilo Admiral"]         = {Region = 3, Min = 1750, Quest = "MarineTreeIsland",    Level = 3, NPC = Vector3.new(2180, 29, -6737),   Spawn = Vector3.new(2889, 424, -7233)},
    ["Captain Elephant"]     = {Region = 3, Min = 1875, Quest = "DeepForestIsland",    Level = 3, NPC = Vector3.new(-13232, 332, -7626),Spawn = Vector3.new(-13393, 319, -8423)},
    ["Beautiful Pirate"]     = {Region = 3, Min = 1950, Quest = "DeepForestIsland2",   Level = 3, NPC = Vector3.new(-12682, 332, -7202),Spawn = Vector3.new(5312, 22, -135)},
    ["Cake Queen"]           = {Region = 3, Min = 2175, Quest = "IceCreamIslandQuest", Level = 3, NPC = Vector3.new(-819, 65, -10965),  Spawn = Vector3.new(-710, 381, -11010)},
}

local function findBossQuest(bossName)
    if not bossName then return nil end
    local clean = (bossName:gsub("%s*%[Lv%.%s*%d+%]%s*%[Boss%]", "")):gsub("^%s*(.-)%s*$", "%1")
    return BOSS_QUESTS[clean] or BOSS_QUESTS[bossName]
end

local QUEST_NPC_NAMES = {
    BanditQuest1    = {"Bandit Quest Giver"},
    JungleQuest     = {"Adventurer"},
    BuggyQuest1     = {"Pirate Adventurer"},
    DesertQuest     = {"Desert Adventurer"},
    SnowQuest       = {"Villager"},
    MarineQuest2    = {"Marine Leader"},
    SkyQuest        = {"Sky Adventurer"},
    PrisonerQuest   = {"Prisoner Quest Giver", "Jail Keeper"},
    ImpelQuest      = {"Warden", "Head Jailer"},
    ColosseumQuest  = {"Colosseum Quest Giver"},
    MagmaQuest      = {"The Mayor"},
    FishmanQuest    = {"King Neptune"},
    SkyExp1Quest    = {"Mole"},
    SkyExp2Quest    = {"Sky Quest Giver 2"},
    FountainQuest   = {"Freezeburg Quest Giver"},
}

local function resolveLiveQuestNpcPos(questName, fallbackPos)
    local names = QUEST_NPC_NAMES[questName]
    local npcs = workspace:FindFirstChild("NPCs")
    if names and npcs then
        local bestPos, bestDist = nil, 900
        for _, nName in ipairs(names) do
            for _, npc in ipairs(npcs:GetChildren()) do
                if npc.Name == nName then
                    local nHrp = npc:FindFirstChild("HumanoidRootPart")
                    if nHrp then
                        local d = (nHrp.Position - fallbackPos).Magnitude
                        if d < bestDist then
                            bestDist = d
                            bestPos = nHrp.Position
                        end
                    end
                end
            end
        end
        if bestPos then return bestPos end
    end
    return fallbackPos
end

local function findIslandBoss(nearPos, lvl)
    local enemies = workspace:FindFirstChild("Enemies")
    if not enemies then return nil end
    local wo = workspace:FindFirstChild("_WorldOrigin")
    local es = wo and wo:FindFirstChild("EnemySpawns")
    local bossNames = {}
    if es then
        for _, v in ipairs(es:GetChildren()) do
            if string.find(v.Name, "[Boss]", 1, true) and (v.Position - nearPos).Magnitude <= 1800 then
                local cleanName = (v.Name:gsub("%s*%[Lv%.%s*%d+%]%s*%[Boss%]", "")):gsub("^%s*(.-)%s*$", "%1")
                bossNames[cleanName] = true
            end
        end
    end
    local regionFallback = nil
    for _, e in ipairs(enemies:GetChildren()) do
        local bq = findBossQuest(e.Name)
        local isRegionBoss = bq and bq.Region == detectedRegion
        if bossNames[e.Name] or isRegionBoss or string.find(e.Name, "Boss", 1, true) then
            local eHrp = e:FindFirstChild("HumanoidRootPart")
            local eHum = e:FindFirstChildOfClass("Humanoid")
            if eHrp and eHum and eHum.Health > 0 then
                if (eHrp.Position - nearPos).Magnitude <= 1800 then
                    return e
                elseif isRegionBoss and (not lvl or lvl >= bq.Min) and not regionFallback then
                    regionFallback = e
                end
            end
        end
    end
    return regionFallback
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

local function serverHop(minPlayers)
    local ok, res = pcall(function()
        return HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=50"))
    end)
    if ok and res and res.data then
        for _, srv in ipairs(res.data) do
            if srv.id ~= game.JobId and srv.playing >= (minPlayers or 1) and srv.playing < srv.maxPlayers then
                TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LocalPlayer)
                return
            end
        end
    end
    TeleportService:Teleport(2753915549, LocalPlayer)
end

local cancelActiveShopGoal
local function stopAll(reason)
    if cancelActiveShopGoal then cancelActiveShopGoal(false) end
    for k, v in pairs(Config) do
        if type(v) == "boolean" and k ~= "FastAttack" and k ~= "BringMobs" and k ~= "AutoQuest" and k ~= "AutoHaki" and k ~= "AntiAFK" and k ~= "AutoRejoin" and k ~= "SkipFriends" then
            Config[k] = false
        end
    end
    stopTween()
    statusText = reason or "Stopped All"
    for _, r in ipairs(toggleRefreshers) do pcall(r) end
end

--==============================================================================
-- UI LIBRARY (TABS, SEARCH BAR, SLIDERS, TOGGLES, DROPDOWNS)
--==============================================================================
local guiParent = (type(gethui) == "function" and gethui()) or CoreGui
local oldGui = guiParent:FindFirstChild("BloxFruitOmniHub")
if oldGui then oldGui:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BloxFruitOmniHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = guiParent

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 700, 0, 480)
MainFrame.Position = UDim2.new(0.5, -350, 0.5, -240)
MainFrame.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 40)
TopBar.BackgroundColor3 = Color3.fromRGB(24, 27, 36)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 10)

do
    local dragging, dragStart, startPos = false, nil, nil
    TopBar.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true; dragStart = inp.Position; startPos = MainFrame.Position
        end
    end)
    table.insert(connections, UserInputService.InputChanged:Connect(function(inp)
        if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = inp.Position - dragStart
            MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))
    table.insert(connections, UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end))
end

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(0, 195, 1, 0)
TitleLbl.Position = UDim2.new(0, 12, 0, 0)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Font = Enum.Font.GothamBold
TitleLbl.TextSize = 14
TitleLbl.TextColor3 = Color3.fromRGB(240, 244, 252)
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.Text = "Bloxfruit Hub | Sea " .. tostring(detectedRegion)
TitleLbl.Parent = TopBar

local SearchBox = Instance.new("TextBox")
SearchBox.Size = UDim2.new(0, 150, 0, 26)
SearchBox.Position = UDim2.new(0, 210, 0, 7)
SearchBox.BackgroundColor3 = Color3.fromRGB(32, 36, 48)
SearchBox.Font = Enum.Font.Gotham
SearchBox.TextSize = 11
SearchBox.TextColor3 = Color3.fromRGB(235, 240, 248)
SearchBox.PlaceholderText = "Search controls..."
SearchBox.Text = ""
SearchBox.ClearTextOnFocus = false
SearchBox.Parent = TopBar
Instance.new("UICorner", SearchBox).CornerRadius = UDim.new(0, 6)

local StatusLbl = Instance.new("TextLabel")
StatusLbl.Size = UDim2.new(1, -485, 1, 0)
StatusLbl.Position = UDim2.new(0, 366, 0, 0)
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
StopAllBtn.MouseButton1Click:Connect(function() stopAll("Stopped All") end)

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
TabSidebar.Size = UDim2.new(0, 162, 1, -50)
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
ContentHolder.Size = UDim2.new(1, -184, 1, -50)
ContentHolder.Position = UDim2.new(0, 176, 0, 44)
ContentHolder.BackgroundColor3 = Color3.fromRGB(21, 23, 30)
ContentHolder.BorderSizePixel = 0
ContentHolder.Parent = MainFrame
Instance.new("UICorner", ContentHolder).CornerRadius = UDim.new(0, 8)

local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    TabSidebar.Visible = not minimized
    ContentHolder.Visible = not minimized
    MainFrame.Size = minimized and UDim2.new(0, 700, 0, 40) or UDim2.new(0, 700, 0, 480)
    MinBtn.Text = minimized and "+" or "-"
end)

local tabs, tabButtons, searchableItems = {}, {}, {}
local function registerSearch(widget, text)
    table.insert(searchableItems, {widget = widget, text = string.lower(text)})
end

SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
    local q = string.lower(SearchBox.Text)
    for _, item in ipairs(searchableItems) do
        item.widget.Visible = (q == "" or string.find(item.text, q, 1, true) ~= nil)
    end
end)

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
    registerSearch(row, text)

    row.MouseButton1Click:Connect(function()
        Config[key] = not Config[key]
        refresh()
        if not Config[key] then stopTween() end
        if cb then cb(Config[key]) end
    end)
    return row
end

local function addDropdown(parent, label, options, key, cb)
    local idx = 1
    for i, v in ipairs(options) do if v == Config[key] then idx = i break end end
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 30)
    btn.BackgroundColor3 = Color3.fromRGB(34, 38, 50)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 12
    btn.TextColor3 = Color3.fromRGB(228, 232, 240)
    btn.Text = label .. ": " .. tostring(options[idx]) .. "  [v]"
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    registerSearch(btn, label)

    local function refresh()
        btn.Text = label .. ": " .. tostring(Config[key]) .. "  [v]"
    end
    table.insert(toggleRefreshers, refresh)

    btn.MouseButton1Click:Connect(function()
        idx = (idx % #options) + 1
        Config[key] = options[idx]
        refresh()
        if cb then cb(options[idx]) end
    end)
    return btn
end

local function addSlider(parent, label, minV, maxV, key, cb)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 42)
    holder.BackgroundColor3 = Color3.fromRGB(30, 34, 44)
    holder.Parent = parent
    Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 6)
    registerSearch(holder, label)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -20, 0, 18)
    lbl.Position = UDim2.new(0, 10, 0, 2)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 11
    lbl.TextColor3 = Color3.fromRGB(230, 234, 242)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = label .. ": " .. tostring(Config[key])
    lbl.Parent = holder

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -20, 0, 8)
    track.Position = UDim2.new(0, 10, 0, 26)
    track.BackgroundColor3 = Color3.fromRGB(52, 58, 74)
    track.Parent = holder
    Instance.new("UICorner", track).CornerRadius = UDim.new(0, 4)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(math.clamp((Config[key] - minV) / (maxV - minV), 0, 1), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(52, 135, 235)
    fill.Parent = track
    Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 4)

    local dragging = false
    local function setX(x)
        local rel = math.clamp((x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
        local val = math.floor(minV + rel * (maxV - minV) + 0.5)
        Config[key] = val
        fill.Size = UDim2.new(rel, 0, 1, 0)
        lbl.Text = label .. ": " .. tostring(val)
        if cb then cb(val) end
    end

    track.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true; setX(inp.Position.X) end
    end)
    table.insert(connections, UserInputService.InputChanged:Connect(function(inp)
        if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then setX(inp.Position.X) end
    end))
    table.insert(connections, UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end))
    return holder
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
    registerSearch(btn, text)
    btn.MouseButton1Click:Connect(cb)
    return btn
end

--==============================================================================
-- CREATE TABS (5 CATEGORIES + CONFIG)
--==============================================================================
local tabMain      = createTab("Main / Farming")
local tabEventMain = createTab("Event Main")
local tabRaced     = createTab("Raced")
local tabStatsShop = createTab("Stats & Shop")
local tabSeaRaid   = createTab("Sea Events / Raids")
local tabPvP       = createTab("PvP / Killing")
local tabEcon      = createTab("Economy / Items")
local tabPlayer    = createTab("Player / Utility")

tabMain.Visible = true
tabButtons["Main / Farming"].BackgroundColor3 = Color3.fromRGB(52, 105, 210)
tabButtons["Main / Farming"].TextColor3 = Color3.fromRGB(255, 255, 255)

-- 1. MAIN / FARMING
addSection(tabMain, "Farming & Weapon Selection")
do
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 32)
    row.BackgroundTransparency = 1
    row.Parent = tabMain
    registerSearch(row, "Farm Weapon Melee Sword Gun Devil Fruit")
    local hl = Instance.new("UIListLayout", row)
    hl.FillDirection = Enum.FillDirection.Horizontal
    hl.Padding = UDim.new(0, 6)

    local weaponBtns = {}
    local function refreshWeaponBtns()
        for wName, b in pairs(weaponBtns) do
            local active = (Config.FarmWeapon == wName)
            b.BackgroundColor3 = active and Color3.fromRGB(52, 135, 235) or Color3.fromRGB(34, 38, 50)
            b.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(205, 212, 226)
        end
    end
    for _, wName in ipairs({"Melee", "Sword", "Gun", "Devil Fruit"}) do
        local wb = Instance.new("TextButton")
        wb.Size = UDim2.new(0.25, -5, 1, 0)
        wb.Font = Enum.Font.GothamBold
        wb.TextSize = 11
        wb.Text = wName
        wb.Parent = row
        Instance.new("UICorner", wb).CornerRadius = UDim.new(0, 6)
        wb.MouseButton1Click:Connect(function()
            Config.FarmWeapon = wName
            refreshWeaponBtns()
            equipWeapon(wName)
            notify("Farm Weapon", "Selected: " .. wName)
        end)
        weaponBtns[wName] = wb
    end
    refreshWeaponBtns()
    table.insert(toggleRefreshers, refreshWeaponBtns)
end
local function switchToSpecificWeapon(kind, itemName)
    Config.FarmWeapon = kind
    for _, r in ipairs(toggleRefreshers) do pcall(r) end
    if not itemName or itemName == "Current (Equipped)" then
        equipWeapon(kind)
        notify("Farm Weapon", "Using current " .. kind)
        return
    end
    task.spawn(function()
        local char, _, hum = getChar()
        for _, cont in ipairs({char, LocalPlayer:FindFirstChild("Backpack")}) do
            if cont then
                for _, t in ipairs(cont:GetChildren()) do
                    if matchSpecificTool(t, itemName) then
                        if hum and t.Parent ~= char then pcall(function() hum:EquipTool(t) end) end
                        notify("Farm Weapon", "Switched to " .. itemName .. "!")
                        return
                    end
                end
            end
        end
        if kind == "Melee" then
            local entry = SHOP_CATALOG.Melee and SHOP_CATALOG.Melee[itemName]
            if entry then
                if entry.Sea == detectedRegion then
                    tryRemoteBuy("Melee", itemName)
                    return
                end
                local okChk, chkRes = pcall(function() return CommF_:InvokeServer(entry.Args[1], true) end)
                if okChk and (chkRes == 1 or chkRes == true) then
                    pcall(function() CommF_:InvokeServer(unpack(entry.Args)) end)
                    task.wait(0.3)
                    local char2, _, hum2 = getChar()
                    for _, cont in ipairs({char2, LocalPlayer:FindFirstChild("Backpack")}) do
                        if cont then
                            for _, t in ipairs(cont:GetChildren()) do
                                if matchSpecificTool(t, itemName) then
                                    if hum2 and t.Parent ~= char2 then pcall(function() hum2:EquipTool(t) end) end
                                    notify("Farm Weapon", "Swapped free & equipped " .. itemName .. "!")
                                    return
                                end
                            end
                        end
                    end
                end
                tryRemoteBuy("Melee", itemName)
                return
            end
            notify("Farm Weapon", itemName .. " not found in Melee catalog.")
        elseif kind == "Sword" then
            local okInv, inv = pcall(function() return CommF_:InvokeServer("getInventory") end)
            local owned = false
            if okInv and type(inv) == "table" then
                for _, it in ipairs(inv) do
                    if type(it) == "table" and string.lower(tostring(it.Name)) == string.lower(itemName) then
                        owned = true; break
                    end
                end
            end
            if owned then
                pcall(function() CommF_:InvokeServer("LoadItem", itemName) end)
                task.wait(0.25)
                equipWeapon("Sword")
                notify("Farm Weapon", "Loaded & equipped " .. itemName .. "!")
            else
                notify("Farm Weapon", itemName .. " not in Inventory yet - check Stats & Shop.")
            end
        end
    end)
end
addDropdown(tabMain, "Farm Melee Type", {"Current (Equipped)", "Dark Step", "Electric", "Water Kung Fu", "Dragon Breath", "Superhuman", "Death Step", "Sharkman Karate", "Electric Claw", "Dragon Talon", "Godhuman", "Sanguine Art"}, "SelectedFarmMelee", function(v) switchToSpecificWeapon("Melee", v) end)
addDropdown(tabMain, "Farm Sword Type", {"Current (Equipped)", "Katana", "Cutlass", "Dual Katana", "Iron Mace", "Shark Saw", "Triple Katana", "Pipe", "Dual-Headed Blade", "Soul Cane", "Bisento", "Saber", "Rengoku", "Buddy Sword", "Midnight Blade", "Saddi", "Shisui", "Wando", "True Triple Katana", "Yama", "Tushita", "Cursed Dual Katana"}, "SelectedFarmSword", function(v) switchToSpecificWeapon("Sword", v) end)
addSlider(tabMain, "Farm Height (Studs)", 5, 60, "FarmHeight")
addSlider(tabMain, "Flight Speed (Anti-Rubberband)", 100, 250, "TweenSpeed")
addSlider(tabMain, "Fruit Finish HP % (Non-Melee)", 5, 60, "FruitFinishHPPercent")
addToggle(tabMain, "Skill Reach Assist (Lift Mobs + Aim)", "SkillReachAssist")
addToggle(tabMain, "Auto Dodge Skills (Safe Orbit)", "AutoDodge")
addToggle(tabMain, "View Cam Lock While Farming", "AutoCamAim")
addToggle(tabMain, "Auto Farm Level (Lv.1 -> Max)", "AutoFarmLevel", function(v)
    if v then
        Config.FastAttack = true
        Config.AutoQuest = true
        Config.BringMobs = true
        Config.AutoHaki = true
        Config.AutoKenHaki = true
        if cancelActiveShopGoal then cancelActiveShopGoal(true) end
    elseif not Config.AutoBossOnly then
        pcall(stopTween); statusText = "Idle"
    end
end)
addToggle(tabMain, "Kill Island Boss First (When Spawned)", "AutoBossFirst")
addToggle(tabMain, "Boss Farm Only (All Map Bosses + Quest + Hop)", "AutoBossOnly", function(v)
    if v then
        Config.FastAttack = true
        Config.AutoQuest = true
        Config.AutoHaki = true
        Config.AutoKenHaki = true
        if cancelActiveShopGoal then cancelActiveShopGoal(true) end
    end
end)

addSection(tabMain, "2x EXP Codes, Unlocks & Legacy")
addButton(tabMain, "Apply x2 EXP & Money/Beli Codes", function()
    local Redeem = Remotes:FindFirstChild("Redeem")
    if not Redeem then notify("Codes", "Redeem remote not found."); return end
    task.spawn(function()
        local codes = {
            -- Beli / Money Codes
            "fudd10_v2", "FUDD10", "Bignews", "Chandler",
            -- 2x EXP Codes
            "SUB2GAMERROBOT_EXP1", "SUB2FER999", "Enyu_is_Pro", "Magicbus",
            "JCWK", "Starcodeheo", "Bluxxy", "THEGREATACE", "SUB2NOOBMASTER123",
            "Sub2Daigrock", "Axiore", "TantaiGaming", "StrawHatMaine",
            "Sub2OfficialNoobie", "KittGaming", "ENYU_IS_PRO", "Sub2CaptainMaui",
            "EARN_FRUITS", "FIGHT4FRUIT", "NOEXPLOIT", "NOOB2ADMIN", "CODESLIDE",
            "ADMINHACKED", "ADMINDARES", "FRUITCONCEPTS", "KRAZYYARES", "TRIPLEABUSE",
            "SEATROLLING", "24NOADMIN", "REWARDFUN", "NEWTROLL", "SECRET_ADMIN",
            "ADMIN_TROLL", "STAFFBATTLE", "ADMIN_STRENGTH", "DRAGONABUSE", "NOOB2PRO",
            "DEVSCOOKING", "CODE_SERVICIO", "15B_BESTBROTHERS", "CINCODEMAYO_BOOST",
            "ADMINGIVEAWAY", "GAMER_ROBOT_1M", "TY_FOR_WATCHING", "EXP_5B",
            "GETPRANKED", "GIFTING_HOURS", "NOMOREHACK", "BANEXPLOIT",
        }
        local applied = 0
        for _, code in ipairs(codes) do
            local ok, res = pcall(function() return Redeem:InvokeServer(code) end)
            if ok and res and (string.find(string.lower(tostring(res)), "success", 1, true) or string.find(string.lower(tostring(res)), "redeemed", 1, true)) then
                applied = applied + 1
            end
        end
        notify("EXP & Money Codes", "Checked " .. #codes .. " codes (" .. applied .. " newly redeemed).")
    end)
end)
addToggle(tabMain, "Auto Second Sea (Lv.700 Chain)", "AutoSecondSea")
addToggle(tabMain, "Auto Third Sea (Lv.1500 Chain)", "AutoThirdSea")
addDropdown(tabMain, "Legacy / Boss Routine", {"Bartilo", "Rip Indra", "Factory", "Shanks", "Cake Prince", "Auto Law", "Phoenix"}, "LegacyRoutine")
addToggle(tabMain, "Run Legacy / Boss Routine", "RunLegacyRoutine")

-- 1A. EVENT MAIN (SECRET QUESTS & PRIZE UNLOCKS)
addSection(tabEventMain, "Secret Quests & Weapon/Level Prizes")
local secretQuestNames = {}
for _, sq in ipairs(GameData.SecretQuests or {}) do
    table.insert(secretQuestNames, sq.Name)
end
if #secretQuestNames == 0 then
    secretQuestNames = {"Saber Expert (Prize: Saber Sword)"}
end
local secretInfoLbl = Instance.new("TextLabel")
secretInfoLbl.Size = UDim2.new(1, 0, 0, 38)
secretInfoLbl.BackgroundColor3 = Color3.fromRGB(26, 29, 37)
secretInfoLbl.Font = Enum.Font.Code
secretInfoLbl.TextSize = 11
secretInfoLbl.TextColor3 = Color3.fromRGB(255, 225, 165)
secretInfoLbl.TextXAlignment = Enum.TextXAlignment.Left
secretInfoLbl.TextWrapped = true
secretInfoLbl.Parent = tabEventMain
Instance.new("UICorner", secretInfoLbl).CornerRadius = UDim.new(0, 6)

local function updateSecretInfo()
    for _, sq in ipairs(GameData.SecretQuests or {}) do
        if sq.Name == Config.SelectedSecretQuest then
            secretInfoLbl.Text = string.format("  Sea %d | Min Lv.%d | Prize: %s", sq.Region, sq.MinLv, sq.Prize)
            return
        end
    end
    secretInfoLbl.Text = "  Select a secret quest below."
end
updateSecretInfo()

addDropdown(tabEventMain, "Secret Quest", secretQuestNames, "SelectedSecretQuest", function()
    updateSecretInfo()
end)
addToggle(tabEventMain, "Run Selected Secret Quest", "RunSecretQuest")
addToggle(tabEventMain, "Auto Run All Secret Quests (Current Sea)", "AutoAllSecretQuests")

addSection(tabEventMain, "All Secret Quests List (Click to Select & Run)")
for _, sq in ipairs(GameData.SecretQuests or {}) do
    addButton(tabEventMain, string.format("[Sea %d | Lv.%d+] %s", sq.Region, sq.MinLv, sq.Name), function()
        Config.SelectedSecretQuest = sq.Name
        Config.RunSecretQuest = true
        updateSecretInfo()
        for _, r in ipairs(toggleRefreshers) do pcall(r) end
        notify("Event Main", "Started: " .. sq.Name)
    end)
end

addSection(tabEventMain, "Puzzles (Per Sea)")
local puzzleNames = {}
for _, pz in ipairs(GameData.Puzzles or {}) do
    table.insert(puzzleNames, pz.Name)
end
if #puzzleNames == 0 then puzzleNames = {"Jungle 5-Button & Saber Puzzle"} end
addDropdown(tabEventMain, "Select Puzzle", puzzleNames, "SelectedPuzzle")
addToggle(tabEventMain, "Run Selected Puzzle", "RunPuzzle")
addToggle(tabEventMain, "Auto Solve All Puzzles (Current Sea)", "AutoAllPuzzles")
addButton(tabEventMain, "Reset Puzzle Progress", function()
    puzzleProgress = {}
    puzzleCompleted = {}
    puzzleTouched = {}
    notify("Puzzle Solver", "Cleared saved puzzle progress.")
end)
for _, pz in ipairs(GameData.Puzzles or {}) do
    addButton(tabEventMain, string.format("[Sea %d] %s -> %s", pz.Region, pz.Name, pz.Reward), function()
        Config.SelectedPuzzle = pz.Name
        Config.RunPuzzle = true
        for _, r in ipairs(toggleRefreshers) do pcall(r) end
        notify("Puzzle Solver", "Started: " .. pz.Name)
    end)
end

-- 1B. STATS & REMOTE SHOP
addSection(tabStatsShop, "Character Status (Live)")
local charStatusLbl = Instance.new("TextLabel")
charStatusLbl.Size = UDim2.new(1, 0, 0, 74)
charStatusLbl.BackgroundColor3 = Color3.fromRGB(26, 29, 37)
charStatusLbl.Font = Enum.Font.Code
charStatusLbl.TextSize = 11
charStatusLbl.TextColor3 = Color3.fromRGB(185, 235, 200)
charStatusLbl.TextXAlignment = Enum.TextXAlignment.Left
charStatusLbl.TextYAlignment = Enum.TextYAlignment.Top
charStatusLbl.TextWrapped = true
charStatusLbl.Text = "  Loading character status..."
charStatusLbl.Parent = tabStatsShop
Instance.new("UICorner", charStatusLbl).CornerRadius = UDim.new(0, 6)

addSection(tabStatsShop, "Auto Stats (Target Point Cap)")
addToggle(tabStatsShop, "Auto Apply Stat Points to Targets", "AutoStats")
for _, statDef in ipairs({
    {Label = "Target Melee",      Key = "Melee"},
    {Label = "Target Defense",    Key = "Defense"},
    {Label = "Target Sword",      Key = "Sword"},
    {Label = "Target Gun",        Key = "Gun"},
    {Label = "Target Blox Fruit", Key = "Demon Fruit"},
}) do
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 30)
    row.BackgroundColor3 = Color3.fromRGB(30, 34, 44)
    row.Parent = tabStatsShop
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)
    registerSearch(row, statDef.Label)

    local lbl = Instance.new("TextLabel", row)
    lbl.Size = UDim2.new(0.55, 0, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextColor3 = Color3.fromRGB(230, 234, 242)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = statDef.Label

    local box = Instance.new("TextBox", row)
    box.Size = UDim2.new(0.4, -10, 0, 22)
    box.Position = UDim2.new(0.6, 0, 0.5, -11)
    box.BackgroundColor3 = Color3.fromRGB(22, 25, 33)
    box.Font = Enum.Font.GothamBold
    box.TextSize = 12
    box.TextColor3 = Color3.fromRGB(145, 200, 255)
    box.Text = tostring(Config.StatTargets[statDef.Key] or 1)
    box.ClearTextOnFocus = false
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 4)
    box:GetPropertyChangedSignal("Text"):Connect(function()
        local n = tonumber(box.Text)
        if n and n >= 1 then Config.StatTargets[statDef.Key] = math.floor(n) end
    end)
end

addSection(tabStatsShop, "Shop (Requirement Check, Auto-Fulfill & Buy)")
local shopGoalLbl = Instance.new("TextLabel")
shopGoalLbl.Size = UDim2.new(1, 0, 0, 78)
shopGoalLbl.BackgroundColor3 = Color3.fromRGB(26, 29, 37)
shopGoalLbl.Font = Enum.Font.Code
shopGoalLbl.TextSize = 11
shopGoalLbl.TextColor3 = Color3.fromRGB(255, 220, 140)
shopGoalLbl.TextXAlignment = Enum.TextXAlignment.Left
shopGoalLbl.TextYAlignment = Enum.TextYAlignment.Top
shopGoalLbl.TextWrapped = true
shopGoalLbl.Text = "  Shop Goal: Select an item to see requirements"
shopGoalLbl.Parent = tabStatsShop
Instance.new("UICorner", shopGoalLbl).CornerRadius = UDim.new(0, 6)

local SHOP_CATALOG = {
    Melee = {
        ["Dark Step"]       = {Sea = 1, MinLv = 1,    Beli = 150000,  Frags = 0,    Pos = Vector3.new(-991, 26, 4025),      NpcName = "Dark Step Teacher",     Args = {"BuyBlackLeg"},       Guide = "Sea 1 Pirate Village | 150k Beli -> Dark Step Teacher"},
        ["Electric"]        = {Sea = 1, MinLv = 1,    Beli = 500000,  Frags = 0,    Pos = Vector3.new(-4629, 12, -356),     NpcName = "Mad Scientist",         Args = {"BuyElectro"},        QuestType = "LightningBolt", Guide = "Sea 1 Skylands | Talk to Mad Scientist -> Break Storm Cloud for Lightning Bolt -> 500k Beli"},
        ["Water Kung Fu"]   = {Sea = 1, MinLv = 1,    Beli = 750000,  Frags = 0,    Pos = Vector3.new(61715, 53, 872),      NpcName = "Water Kung-fu Teacher", Args = {"BuyFishmanKarate"},  Guide = "Sea 1 Underwater City | 750k Beli -> Water Kung-fu Teacher"},
        ["Dragon Breath"]   = {Sea = 2, MinLv = 700,  Beli = 0,       Frags = 1500, Pos = Vector3.new(708, 185, 650),       NpcName = "Sabi",                  Args = {"BlackbeardReward", "DragonClaw", "2"}, Guide = "Sea 2 Kingdom of Rose | 1.5k Frags -> Sabi"},
        ["Superhuman"]      = {Sea = 2, MinLv = 700,  Beli = 3000000, Frags = 0,    Pos = Vector3.new(1375, 247, -5187),    NpcName = "Martial Arts Master",   Args = {"BuySuperhuman"},     PreStyles = {"Dark Step", "Electric", "Water Kung Fu", "Dragon Breath"}, PreMastery = 300, Guide = "Sea 2 Snow Mountain | 3M Beli + 300 Mastery on 4 Sea1/2 Styles"},
        ["Death Step"]      = {Sea = 2, MinLv = 700,  Beli = 2500000, Frags = 5000, Pos = Vector3.new(6350, 297, -6788),    NpcName = "Phoeyu, the Reformed",  Args = {"BuyDeathStep"},      PreStyles = {"Dark Step"}, PreMastery = 400, QuestType = "LibraryKey", Guide = "Sea 2 Ice Castle | Dark Step 400 + Library Key (Awakened Ice Admiral) + 2.5M Beli + 5k Frags"},
        ["Sharkman Karate"] = {Sea = 2, MinLv = 700,  Beli = 2500000, Frags = 5000, Pos = Vector3.new(-2604, 239, -10891),  NpcName = "Daigrock, the Sharkman",Args = {"BuySharkmanKarate"}, PreStyles = {"Water Kung Fu"}, PreMastery = 400, QuestType = "WaterKey", Guide = "Sea 2 Forgotten Island | Water Kung Fu 400 + Water Key (Tide Keeper) + 2.5M Beli + 5k Frags"},
        ["Electric Claw"]   = {Sea = 3, MinLv = 1500, Beli = 3000000, Frags = 5000, Pos = Vector3.new(-10371, 331, -10131), NpcName = "Previous Hero",         Args = {"BuyElectricClaw"},   PreStyles = {"Electric"}, PreMastery = 400, QuestType = "ElectricClawRun", Guide = "Sea 3 Floating Turtle | Electric 400 + 30s Mansion Run Quest + 3M Beli + 5k Frags"},
        ["Dragon Talon"]    = {Sea = 3, MinLv = 1500, Beli = 3000000, Frags = 5000, Pos = Vector3.new(5662, 1211, 865),     NpcName = "Uzoth",                 Args = {"BuyDragonTalon"},    PreStyles = {"Dragon Breath"}, PreMastery = 400, QuestType = "FireEssence", Guide = "Sea 3 Hydra/Haunted | Dragon Breath 400 + Fire Essence (Death King Bones) + 3M Beli + 5k Frags"},
        ["Godhuman"]        = {Sea = 3, MinLv = 1500, Beli = 5000000, Frags = 5000, Pos = Vector3.new(-13776, 334, -9876),  NpcName = "Ancient Monk",          Args = {"BuyGodhuman"},       PreStyles = {"Superhuman", "Death Step", "Sharkman Karate", "Electric Claw", "Dragon Talon"}, PreMastery = 400, QuestType = "GodhumanMats", Guide = "Sea 3 Floating Turtle | All 5 Styles 400 + Mats (10 Scale, 20 Tail, 10 Droplet, 20 Ore) + 5M Beli + 5k Frags"},
        ["Sanguine Art"]    = {Sea = 3, MinLv = 1500, Beli = 5000000, Frags = 5000, Pos = Vector3.new(-16500, 22, -190),   NpcName = "Shafi",                 Args = {"BuySanguineArt"},    QuestType = "SanguineArtMats", Guide = "Sea 3 Tiki Outpost | 1 Leviathan Heart (Danger Lv.6 Co-op) + 20 Wisp + 20 Fang + 2 Dark Frag + 5M Beli + 5k Frags"},
    },
    Sword = {
        ["Katana"]            = {Sea = 1, MinLv = 1,   Beli = 1000,    Frags = 0, Pos = Vector3.new(1080, 16, 1465),    Args = {"BuyItem", "Katana"}},
        ["Cutlass"]           = {Sea = 1, MinLv = 1,   Beli = 1000,    Frags = 0, Pos = Vector3.new(-1135, 14, 3832),   Args = {"BuyItem", "Cutlass"}},
        ["Dual Katana"]       = {Sea = 1, MinLv = 1,   Beli = 12000,   Frags = 0, Pos = Vector3.new(-1135, 14, 3832),   Args = {"BuyItem", "Dual Katana"}},
        ["Iron Mace"]         = {Sea = 1, MinLv = 1,   Beli = 25000,   Frags = 0, Pos = Vector3.new(-1135, 14, 3832),   Args = {"BuyItem", "Iron Mace"}},
        ["Shark Saw"]         = {Sea = 1, MinLv = 1,   Beli = 50000,   Frags = 0, Pos = Vector3.new(-4918, 42, 4340),   Args = {"BuyItem", "Shark Saw"}},
        ["Triple Katana"]     = {Sea = 1, MinLv = 1,   Beli = 60000,   Frags = 0, Pos = Vector3.new(-4918, 42, 4340),   Args = {"BuyItem", "Triple Katana"}},
        ["Pipe"]              = {Sea = 1, MinLv = 1,   Beli = 100000,  Frags = 0, Pos = Vector3.new(-4918, 42, 4340),   Args = {"BuyItem", "Pipe"}},
        ["Dual-Headed Blade"] = {Sea = 1, MinLv = 1,   Beli = 400000,  Frags = 0, Pos = Vector3.new(-4918, 42, 4340),   Args = {"BuyItem", "Dual-Headed Blade"}},
        ["Soul Cane"]         = {Sea = 1, MinLv = 1,   Beli = 750000,  Frags = 0, Pos = Vector3.new(-5379, 13, 8485),   Args = {"BuyItem", "Soul Cane"}},
        ["Bisento"]           = {Sea = 1, MinLv = 1,   Beli = 1200000, Frags = 0, Pos = Vector3.new(-4955, 295, -2640), Args = {"BuyItem", "Bisento"}},
        ["Saber"]             = {Sea = 1, MinLv = 200, Beli = 0,       Frags = 0, ReqSaberPuzzle = true, QuestRewardOnly = true},
        ["True Triple Katana"]= {Sea = 2, MinLv = 850, Beli = 2000000, Frags = 0, Pos = Vector3.new(-12550, 337, -7505),Args = {"MysteriousMan", "2"}, PreSwords = {"Saddi", "Shisui", "Wando"}, PreMastery = 300},
    },
    Item = {
        ["Buso Haki"]         = {Sea = 1, MinLv = 1,   Beli = 25000,   Frags = 0,    Pos = Vector3.new(1352, 27, -1336),   Args = {"BuyHaki", "Buso"}},
        ["Geppo"]             = {Sea = 1, MinLv = 1,   Beli = 10000,   Frags = 0,    Pos = Vector3.new(1352, 27, -1336),   Args = {"BuyHaki", "Geppo"}},
        ["Soru"]              = {Sea = 1, MinLv = 1,   Beli = 100000,  Frags = 0,    Pos = Vector3.new(1352, 27, -1336),   Args = {"BuyHaki", "Soru"}},
        ["Observation Haki"]  = {Sea = 1, MinLv = 300, Beli = 750000,  Frags = 0,    Pos = Vector3.new(-7375, 5791, 383),  NpcName = "Instinct Teacher", Args = {"KenTalk", "Buy"}, ReqSaberPuzzle = true},
        ["Slingshot"]         = {Sea = 1, MinLv = 1,   Beli = 5000,    Frags = 0,    Pos = Vector3.new(-1135, 14, 3832),   Args = {"BuyItem", "Slingshot"}},
        ["Musket"]            = {Sea = 1, MinLv = 1,   Beli = 8000,    Frags = 0,    Pos = Vector3.new(-1135, 14, 3832),   Args = {"BuyItem", "Musket"}},
        ["Flintlock"]         = {Sea = 1, MinLv = 1,   Beli = 10500,   Frags = 0,    Pos = Vector3.new(-4918, 42, 4340),   Args = {"BuyItem", "Flintlock"}},
        ["Refined Slingshot"] = {Sea = 1, MinLv = 1,   Beli = 30000,   Frags = 0,    Pos = Vector3.new(-4918, 42, 4340),   Args = {"BuyItem", "Refined Slingshot"}},
        ["Refined Flintlock"] = {Sea = 1, MinLv = 1,   Beli = 65000,   Frags = 0,    Pos = Vector3.new(-4918, 42, 4340),   Args = {"BuyItem", "Refined Flintlock"}},
        ["Cannon"]            = {Sea = 1, MinLv = 1,   Beli = 100000,  Frags = 0,    Pos = Vector3.new(5255, 39, 4050),    Args = {"BuyItem", "Cannon"}},
        ["Kabucha"]           = {Sea = 2, MinLv = 700, Beli = 0,       Frags = 1500, Pos = Vector3.new(-16176, 12, 440),   Args = {"BlackbeardReward", "Slingshot", "2"}},
    },
}

local TOOL_NAME_ALIASES = {
    ["Dark Step"]     = {"Dark Step", "Black Leg"},
    ["Electric"]      = {"Electric", "Electro"},
    ["Water Kung Fu"] = {"Water Kung Fu", "Fishman Karate"},
    ["Dragon Breath"] = {"Dragon Breath", "Dragon Claw"},
}

local function findOwnedToolByName(name)
    local names = TOOL_NAME_ALIASES[name] or {name}
    local char = LocalPlayer.Character
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    for _, n in ipairs(names) do
        if char then
            local t = char:FindFirstChild(n)
            if t and t:IsA("Tool") then return t end
        end
        if bp then
            local t = bp:FindFirstChild(n)
            if t and t:IsA("Tool") then return t end
        end
    end
    return nil
end

local function getInventoryItemInfo(itemName)
    local ok, inv = pcall(function() return CommF_:InvokeServer("getInventory") end)
    if ok and type(inv) == "table" then
        for _, v in ipairs(inv) do
            if type(v) == "table" and v.Name == itemName then
                return v
            end
        end
    end
    return nil
end

local function refreshAllToggles()
    if type(toggleRefreshers) == "table" then
        for _, fn in ipairs(toggleRefreshers) do pcall(fn) end
    end
end

local activeShopGoal = nil

local function stopShopGoalHelpers(goal)
    if not goal or not goal.StartedHelpers then return end
    for k, _ in pairs(goal.StartedHelpers) do
        Config[k] = false
    end
    goal.StartedHelpers = {}
    refreshAllToggles()
end

local function setShopHelper(goal, key, val)
    if Config[key] ~= val then
        Config[key] = val
        if val and goal and goal.StartedHelpers then
            goal.StartedHelpers[key] = true
        end
        refreshAllToggles()
    end
end

local isShopping = false
cancelActiveShopGoal = function(keepHelpers)
    isShopping = false
    if activeShopGoal then
        local name = activeShopGoal.ItemName
        if not keepHelpers then
            stopShopGoalHelpers(activeShopGoal)
        else
            activeShopGoal.StartedHelpers = {}
        end
        activeShopGoal = nil
        shopGoalLbl.TextColor3 = Color3.fromRGB(255, 220, 140)
        shopGoalLbl.Text = "  Shop Goal: Cancelled (" .. tostring(name) .. ")"
    elseif not keepHelpers and shopGoalLbl then
        shopGoalLbl.TextColor3 = Color3.fromRGB(255, 220, 140)
        shopGoalLbl.Text = "  Shop Goal: Idle"
    end
    stopTween()
end
local function travelAndInvokeBuy(itemName, entry, goal)
    if entry.QuestRewardOnly then
        local owned = findOwnedToolByName(itemName) or getInventoryItemInfo(itemName)
        if owned then
            pcall(function() CommF_:InvokeServer("LoadItem", itemName) end)
            return true, "Unlocked"
        end
        return false, "Kill Saber Expert after puzzle to receive Saber"
    end
    isShopping = true
    if entry.Pos and (not entry.Sea or entry.Sea == detectedRegion) then
        stopTween()
        statusText = "Moving to Seller: " .. itemName
        local deadline = os.clock() + 75
        while alive and isShopping and (not goal or activeShopGoal == goal) and os.clock() < deadline do
            local _, hrp = getChar()
            if not hrp then break end
            local dest = entry.Pos
            if entry.NpcName then
                local targetLow = string.lower(entry.NpcName)
                for _, folder in ipairs({workspace:FindFirstChild("NPCs"), ReplicatedStorage:FindFirstChild("NPCs")}) do
                    if folder then
                        for _, npc in ipairs(folder:GetChildren()) do
                            if string.lower(npc.Name) == targetLow then
                                local nHrp = npc:FindFirstChild("HumanoidRootPart") or npc.PrimaryPart
                                if nHrp then dest = nHrp.Position; break end
                            end
                        end
                    end
                    if dest ~= entry.Pos then break end
                end
            end
            if (hrp.Position - dest).Magnitude <= 10 then break end
            if not enterPortalIfNeeded(dest) then
                tweenTo(CFrame.new(dest + Vector3.new(0, 3, 0)))
            end
            task.wait(0.15)
        end
        stopTween()
        if not isShopping or (goal and activeShopGoal ~= goal) then
            isShopping = false
            return false, "Cancelled"
        end
    end
    local ok, res = pcall(function() return CommF_:InvokeServer(unpack(entry.Args)) end)
    task.wait(0.25)
    local wasShopping = isShopping
    isShopping = false
    stopTween()
    if wasShopping and not Config.AutoFarmLevel and not Config.AutoBossOnly then
        statusText = "Idle"
    end
    local rLow = type(res) == "string" and string.lower(res) or ""
    local bought = ok and (
        res == 1 or res == true
        or string.find(rLow, "success", 1, true)
        or string.find(rLow, "equip", 1, true)
        or string.find(rLow, "bought", 1, true)
        or string.find(rLow, "learned", 1, true)
        or findOwnedToolByName(itemName) ~= nil
    )
    return bought, res
end

local function isMeleeAlreadyBought(entry)
    if not entry or not entry.Args or not entry.Args[1] then return false end
    local ok, res = pcall(function() return CommF_:InvokeServer(entry.Args[1], true) end)
    return ok and (res == 1 or res == true)
end

local function evaluateShopStep(category, itemName, entry, goal)
    local lv = getDataVal("Level", 1)
    local beli = getDataVal("Beli", 0)
    local frags = getDataVal("Fragments", 0)

    -- 1. If Melee was already bought before and we're in the NPC's Sea, skip mastery/money/quest checks and free re-equip!
    if category == "Melee" and isMeleeAlreadyBought(entry) and (not entry.Sea or entry.Sea == detectedRegion) then
        return true, "Already bought! Free re-equipping...", nil
    end

    -- 2. Check Sea requirement
    if entry.Sea and entry.Sea ~= detectedRegion then
        if entry.Sea == 2 and detectedRegion == 1 then
            if lv >= 700 then
                return false, "Need Sea 2 (Doing Auto Second Sea)", function()
                    stopShopGoalHelpers(goal)
                    setShopHelper(goal, "AutoSecondSea", true)
                end
            else
                return false, string.format("Need Sea 2 / Lv.700 (Lv.%d/700)", lv), function()
                    stopShopGoalHelpers(goal)
                    setShopHelper(goal, "AutoFarmLevel", true)
                end
            end
        elseif entry.Sea == 3 and detectedRegion < 3 then
            if detectedRegion == 1 then
                if lv >= 700 then
                    return false, "Need Sea 3 (Unlocking Sea 2 first)", function()
                        stopShopGoalHelpers(goal)
                        setShopHelper(goal, "AutoSecondSea", true)
                    end
                else
                    return false, string.format("Need Sea 3 / Lv.1500 (Lv.%d/1500)", lv), function()
                        stopShopGoalHelpers(goal)
                        setShopHelper(goal, "AutoFarmLevel", true)
                    end
                end
            elseif lv >= 1500 then
                return false, "Need Sea 3 (Doing Auto Third Sea)", function()
                    stopShopGoalHelpers(goal)
                    setShopHelper(goal, "AutoThirdSea", true)
                end
            else
                return false, string.format("Need Sea 3 / Lv.1500 (Lv.%d/1500)", lv), function()
                    stopShopGoalHelpers(goal)
                    setShopHelper(goal, "AutoFarmLevel", true)
                end
            end
        elseif entry.Sea == 1 and detectedRegion > 1 then
            local alreadyOwned = (category == "Melee" and isMeleeAlreadyBought(entry))
            if not alreadyOwned and entry.Beli and entry.Beli > 0 and beli < entry.Beli then
                return false, string.format("Need %d Beli before Sea 1 (%d/%d)", entry.Beli, beli, entry.Beli), function()
                    stopShopGoalHelpers(goal)
                    setShopHelper(goal, "AutoFarmLevel", true)
                end
            end
            return false, string.format("Need Sea 1 (Teleporting from Sea %d...)", detectedRegion), function()
                stopShopGoalHelpers(goal)
                notify("Shop", "Teleporting to Sea 1 to buy " .. itemName .. "...")
                pcall(function() CommF_:InvokeServer("TravelMain") end)
                task.wait(5)
            end
        elseif entry.Sea == 2 and detectedRegion == 3 then
            if entry.Beli and entry.Beli > 0 and beli < entry.Beli then
                return false, string.format("Need %d Beli before Sea 2 (%d/%d)", entry.Beli, beli, entry.Beli), function()
                    stopShopGoalHelpers(goal)
                    setShopHelper(goal, "AutoFarmLevel", true)
                end
            end
            return false, "Need Sea 2 (Teleporting from Sea 3...)", function()
                stopShopGoalHelpers(goal)
                notify("Shop", "Teleporting to Sea 2 to buy " .. itemName .. "...")
                pcall(function() CommF_:InvokeServer("TravelDressrosa") end)
                task.wait(5)
            end
        end
    end

    -- 2. Check Level requirement
    if entry.MinLv and lv < entry.MinLv then
        return false, string.format("Need Lv.%d (Currently Lv.%d)", entry.MinLv, lv), function()
            stopShopGoalHelpers(goal)
            setShopHelper(goal, "AutoFarmLevel", true)
        end
    end

    -- 3. Check Saber Puzzle requirement (Observation Haki)
    if entry.ReqSaberPuzzle then
        local okP, prog = pcall(function() return CommF_:InvokeServer("ProQuestProgress") end)
        local killedShanks = okP and type(prog) == "table" and prog.KilledShanks == true
        if not killedShanks then
            return false, "Need Saber Expert Puzzle (Running Puzzle)", function()
                stopShopGoalHelpers(goal)
                Config.SelectedPuzzle = "Jungle 5-Button & Saber Puzzle"
                setShopHelper(goal, "RunPuzzle", true)
            end
        end
    end

    -- 4. Check Prerequisite Fighting Styles & Mastery
    if entry.PreStyles and entry.PreMastery then
        for _, reqStyle in ipairs(entry.PreStyles) do
            if not (goal and goal.Mastered[reqStyle]) then
                local tool = findOwnedToolByName(reqStyle)
                if not tool then
                    local reqEntry = SHOP_CATALOG.Melee[reqStyle]
                    if reqEntry then
                        local okSub, subDesc, subAct = evaluateShopStep("Melee", reqStyle, reqEntry, goal)
                        if not okSub then
                            return false, reqStyle .. ": " .. subDesc, subAct
                        end
                        return false, "Equipping/Buying " .. reqStyle .. " to check Mastery", function()
                            setShopHelper(goal, "AutoFarmLevel", false)
                            travelAndInvokeBuy(reqStyle, reqEntry, goal)
                        end
                    end
                else
                    local mastery = getToolMastery(tool)
                    if mastery < entry.PreMastery then
                        return false, string.format("Need %s Mastery %d (%d/%d)", reqStyle, entry.PreMastery, mastery, entry.PreMastery), function()
                            local char = LocalPlayer.Character
                            local hum = char and char:FindFirstChildOfClass("Humanoid")
                            if hum and tool.Parent ~= char then pcall(function() hum:EquipTool(tool) end) end
                            Config.FarmWeapon = "Melee"
                            setShopHelper(goal, "AutoFarmLevel", true)
                        end
                    else
                        if goal then goal.Mastered[reqStyle] = true end
                    end
                end
            end
        end
    end

    -- 5. Check Prerequisite Swords & Mastery (True Triple Katana)
    if entry.PreSwords and entry.PreMastery then
        for _, reqSword in ipairs(entry.PreSwords) do
            if not (goal and goal.Mastered[reqSword]) then
                local tool = findOwnedToolByName(reqSword)
                local invItem = not tool and getInventoryItemInfo(reqSword) or nil
                if not tool and not invItem then
                    return false, string.format("Missing %s (Buy from Legendary Sword Dealer)", reqSword), nil
                end
                local mastery = tool and getToolMastery(tool) or (invItem and (invItem.Mastery or 0)) or 0
                if mastery < entry.PreMastery then
                    return false, string.format("Need %s Mastery %d (%d/%d)", reqSword, entry.PreMastery, mastery, entry.PreMastery), function()
                        if not tool then
                            pcall(function() CommF_:InvokeServer("LoadItem", reqSword) end)
                            task.wait(0.25)
                            tool = findOwnedToolByName(reqSword)
                        end
                        local char = LocalPlayer.Character
                        local hum = char and char:FindFirstChildOfClass("Humanoid")
                        if tool and hum and tool.Parent ~= char then pcall(function() hum:EquipTool(tool) end) end
                        Config.FarmWeapon = "Sword"
                        setShopHelper(goal, "AutoFarmLevel", true)
                    end
                else
                    if goal then goal.Mastered[reqSword] = true end
                end
            end
        end
    end

    -- 6. Check Beli / Fragments
    if beli < entry.Beli or frags < entry.Frags then
        if frags < entry.Frags and detectedRegion >= 2 then
            return false, string.format("Need %d Frags (%d/%d) - Farming Raids", entry.Frags, frags, entry.Frags), function()
                stopShopGoalHelpers(goal)
                setShopHelper(goal, "AutoRaid", true)
            end
        else
            return false, string.format("Need %d Beli (%d/%d) - Farming Beli", entry.Beli, beli, entry.Beli), function()
                stopShopGoalHelpers(goal)
                setShopHelper(goal, "AutoFarmLevel", true)
            end
        end
    end

    -- 7. Check Melee Unlock Quest / Key / Speedrun / Materials
    if entry.QuestType and not (goal and goal.QuestDone) then
        local okChk, chkRes = pcall(function() return CommF_:InvokeServer(entry.Args[1], true) end)
        if okChk and (chkRes == 1 or chkRes == 2) then
            if goal then goal.QuestDone = true end
        elseif entry.QuestType == "LightningBolt" then
            local bolt = findOwnedToolByName("Lightning Bolt") or getInventoryItemInfo("Lightning Bolt")
            if bolt then
                return false, "Returning Lightning Bolt to Mad Scientist", function()
                    if goal then goal.QuestDone = true end
                end
            end
            return false, "Quest: Searching Lower Skylands for Storm Cloud / Lightning Bolt", function()
                stopShopGoalHelpers(goal)
                isShopping = true
                -- 1) Talk to Mad Scientist once to start/check the fetch quest
                if not goal.StartedElectricTalk then
                    goal.StartedElectricTalk = true
                    local dl = os.clock() + 30
                    while alive and isShopping and activeShopGoal == goal and os.clock() < dl do
                        local _, hrp = getChar()
                        local dest = entry.Pos
                        local npcs = workspace:FindFirstChild("NPCs")
                        local npc = npcs and npcs:FindFirstChild("Mad Scientist")
                        if npc and npc:FindFirstChild("HumanoidRootPart") then dest = npc.HumanoidRootPart.Position end
                        if not hrp or (hrp.Position - dest).Magnitude <= 10 then break end
                        tweenTo(CFrame.new(dest + Vector3.new(0, 3, 0)))
                        task.wait(0.12)
                    end
                    stopTween()
                    local okB, resB = pcall(function() return CommF_:InvokeServer("BuyElectro") end)
                    if okB and (resB == 1 or resB == 2 or resB == true or findOwnedToolByName("Electric")) then
                        isShopping = false
                        goal.QuestDone = true
                        return
                    end
                end
                -- 2) Patrol all verified Lower Skylands islands & edges (Y < 3000) for Storm Cloud / Lightning Bolt
                local skyPatrol = {
                    {Name = "Lower Sky Docks",     Pos = Vector3.new(-4629, 45, -356)},
                    {Name = "Sky Bandit Island",   Pos = Vector3.new(-5222, 300, -1069)},
                    {Name = "Dark Master Island",  Pos = Vector3.new(-5284, 520, -222)},
                    {Name = "Dark Master Edge",    Pos = Vector3.new(-5348, 520, -275)},
                    {Name = "Mid Sky Plateau",     Pos = Vector3.new(-4890, 960, -778)},
                    {Name = "God's Guard Island",  Pos = Vector3.new(-4309, 1105, -556)},
                    {Name = "God's Guard Temple",  Pos = Vector3.new(-4148, 1105, -378)},
                    {Name = "God's Guard East",    Pos = Vector3.new(-4131, 1105, -292)},
                }
                local function scanForStormOrBolt()
                    for _, obj in ipairs(workspace:GetDescendants()) do
                        local n = string.lower(obj.Name)
                        local isBolt = string.find(n, "lightning", 1, true) or string.find(n, "storm", 1, true)
                        local isInteractiveCloud = string.find(n, "cloud", 1, true) and (
                            obj:FindFirstChildOfClass("Humanoid") ~= nil
                            or obj:FindFirstChildWhichIsA("TouchTransmitter", true) ~= nil
                            or obj:FindFirstChildWhichIsA("ProximityPrompt", true) ~= nil
                            or obj:FindFirstChildWhichIsA("ClickDetector", true) ~= nil
                        )
                        if (isBolt or isInteractiveCloud) and (obj:IsA("BasePart") or obj:IsA("Model")) then
                            local p = obj:IsA("BasePart") and obj or (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart"))
                            if p and p.Position.Y < 3000 and p.Position.Y > 10 then
                                return obj, p
                            end
                        end
                    end
                    return nil, nil
                end
                for idx, wp in ipairs(skyPatrol) do
                    if not alive or activeShopGoal ~= goal then break end
                    shopGoalLbl.Text = string.format("  Shop Goal: %s [In Progress]\n  Task: Checking %s (%d/%d)", itemName, wp.Name, idx, #skyPatrol)
                    local foundBolt, foundPart = nil, nil
                    local wpDeadline = os.clock() + 20
                    while alive and activeShopGoal == goal and os.clock() < wpDeadline do
                        local arrived = tweenTo(CFrame.new(wp.Pos))
                        foundBolt, foundPart = scanForStormOrBolt()
                        if foundBolt or arrived then break end
                        task.wait(0.25)
                    end
                    stopTween()
                    if not foundBolt then
                        task.wait(0.4)
                        foundBolt, foundPart = scanForStormOrBolt()
                    end
                    if foundBolt and foundPart then
                        local dlB = os.clock() + 20
                        while alive and isShopping and activeShopGoal == goal and os.clock() < dlB and foundBolt.Parent do
                            local _, hrp = getChar()
                            if not hrp then break end
                            if (hrp.Position - foundPart.Position).Magnitude <= 12 then
                                stopTween()
                                hrp.CFrame = foundPart.CFrame
                                if firetouchinterest then pcall(function() firetouchinterest(hrp, foundPart, 0); task.wait(0.05); firetouchinterest(hrp, foundPart, 1) end) end
                                local pp = foundBolt:FindFirstChildOfClass("ProximityPrompt", true)
                                if pp and type(fireproximityprompt) == "function" then pcall(fireproximityprompt, pp) end
                                local hum = foundBolt:FindFirstChildOfClass("Humanoid")
                                if hum and hum.Health > 0 then attackTarget(foundBolt) end
                                task.wait(0.15)
                            else
                                tweenTo(CFrame.new(foundPart.Position + Vector3.new(0, 4, 0)))
                                task.wait(0.1)
                            end
                            if findOwnedToolByName("Lightning Bolt") or getInventoryItemInfo("Lightning Bolt") then
                                goal.QuestDone = true
                                break
                            end
                        end
                        if goal.QuestDone then break end
                    end
                    task.wait(0.3)
                end
                isShopping = false
            end
        elseif entry.QuestType == "LibraryKey" then
            local keyTool = findOwnedToolByName("Library Key")
            if keyTool then
                return false, "Opening Ice Castle Library with Library Key", function()
                    stopShopGoalHelpers(goal)
                    isShopping = true
                    local libDoor = Vector3.new(6371, 297, -6842)
                    local dl = os.clock() + 30
                    while alive and isShopping and activeShopGoal == goal and os.clock() < dl do
                        local _, hrp = getChar()
                        if not hrp or (hrp.Position - libDoor).Magnitude <= 8 then break end
                        tweenTo(CFrame.new(libDoor))
                        task.wait(0.1)
                    end
                    stopTween()
                    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                    if hum and keyTool.Parent ~= LocalPlayer.Character then pcall(function() hum:EquipTool(keyTool) end) end
                    task.wait(0.5)
                    isShopping = false
                    if goal then goal.QuestDone = true end
                end
            end
            return false, "Quest: Defeat Awakened Ice Admiral for Library Key", function()
                stopShopGoalHelpers(goal)
                isShopping = true
                local bossPos = Vector3.new(6473, 297, -6944)
                local b = findNearestEnemy("Awakened Ice Admiral")
                local dest = (b and b:FindFirstChild("HumanoidRootPart")) and b.HumanoidRootPart.Position or bossPos
                if tweenTo(CFrame.new(dest + Vector3.new(0, Config.FarmHeight, 0))) and b then
                    attackTarget(b)
                end
                isShopping = false
            end
        elseif entry.QuestType == "WaterKey" then
            local wKey = findOwnedToolByName("Water Key")
            if wKey then
                return false, "Turning in Water Key to Daigrock", function()
                    if goal then goal.QuestDone = true end
                end
            end
            return false, "Quest: Defeat Tide Keeper for Water Key", function()
                stopShopGoalHelpers(goal)
                isShopping = true
                local bossPos = Vector3.new(-3795, 123, -11497)
                local b = findNearestEnemy("Tide Keeper")
                local dest = (b and b:FindFirstChild("HumanoidRootPart")) and b.HumanoidRootPart.Position or bossPos
                if tweenTo(CFrame.new(dest + Vector3.new(0, Config.FarmHeight, 0))) and b then
                    attackTarget(b)
                end
                isShopping = false
            end
        elseif entry.QuestType == "ElectricClawRun" then
            return false, "Quest: Running 30s Electric Claw Mansion Quest", function()
                stopShopGoalHelpers(goal)
                isShopping = true
                local heroPos = entry.Pos
                local dl1 = os.clock() + 30
                while alive and isShopping and activeShopGoal == goal and os.clock() < dl1 do
                    local _, hrp = getChar()
                    if not hrp or (hrp.Position - heroPos).Magnitude <= 10 then break end
                    tweenTo(CFrame.new(heroPos + Vector3.new(0, 3, 0)))
                    task.wait(0.1)
                end
                stopTween()
                pcall(function() CommF_:InvokeServer("BuyElectricClaw", "Start") end)
                local mansionPos = Vector3.new(-12550, 337, -7505)
                local dl2 = os.clock() + 30
                while alive and isShopping and activeShopGoal == goal and os.clock() < dl2 do
                    local _, hrp = getChar()
                    if not hrp or (hrp.Position - mansionPos).Magnitude <= 18 then break end
                    local rem = math.max(0, dl2 - os.clock())
                    shopGoalLbl.Text = string.format("  Shop Goal: %s [In Progress]\n  Task: Mansion Speedrun (Remaining: %.1fs)", itemName, rem)
                    tweenTo(CFrame.new(mansionPos + Vector3.new(0, 4, 0)))
                    task.wait(0.1)
                end
                stopTween()
                isShopping = false
                if goal then goal.QuestDone = true end
            end
        elseif entry.QuestType == "FireEssence" then
            local fEss = findOwnedToolByName("Fire Essence")
            if fEss then
                return false, "Delivering Fire Essence to Uzoth", function()
                    if goal then goal.QuestDone = true end
                end
            end
            return false, "Quest: Rolling Bones at Death King for Fire Essence", function()
                stopShopGoalHelpers(goal)
                local _, bRes = pcall(function() return CommF_:InvokeServer("Bones", "Buy", 1, 1) end)
                if findOwnedToolByName("Fire Essence") then
                    if goal then goal.QuestDone = true end
                elseif type(bRes) == "string" and string.find(string.lower(bRes), "bone", 1, true) then
                    setShopHelper(goal, "AutoBone", true)
                end
            end
        elseif entry.QuestType == "GodhumanMats" then
            local needMats = {
                {Name = "Dragon Scale",   Count = 10, Mob = "Dragon Crew Warrior", Pos = Vector3.new(6241, 52, -1243)},
                {Name = "Fish Tail",      Count = 20, Mob = "Fishman Raider",      Pos = Vector3.new(-10407, 331, -8368)},
                {Name = "Mystic Droplet", Count = 10, Mob = "Water Fighter",       Pos = Vector3.new(-3262, 298, -10552)},
                {Name = "Magma Ore",      Count = 20, Mob = "Lava Pirate",         Pos = Vector3.new(-5169, 34, -4669)},
            }
            for _, mat in ipairs(needMats) do
                local info = getInventoryItemInfo(mat.Name)
                local have = info and (info.Count or 0) or 0
                if have < mat.Count then
                    return false, string.format("Farming %s (%d/%d)", mat.Name, have, mat.Count), function()
                        stopShopGoalHelpers(goal)
                        isShopping = true
                        local m = findNearestEnemy(mat.Mob)
                        local dest = (m and m:FindFirstChild("HumanoidRootPart")) and m.HumanoidRootPart.Position or mat.Pos
                        if tweenTo(CFrame.new(dest + Vector3.new(0, Config.FarmHeight, 0))) then
                            bringMobs(mat.Mob, dest)
                            if m then attackTarget(m) end
                        end
                        isShopping = false
                    end
                end
            end
            if goal then goal.QuestDone = true end
        elseif entry.QuestType == "SanguineArtMats" then
            local lh = getInventoryItemInfo("Leviathan Heart")
            if not lh or (lh.Count or 0) < 1 then
                return false, "Need 1 Leviathan Heart (Co-op Beast Hunter Boat in Danger Lv.6 -> Tiki Outpost)", nil
            end
            local df = getInventoryItemInfo("Dark Fragment")
            if not df or (df.Count or 0) < 2 then
                return false, string.format("Need Dark Fragment (%d/2 - Defeat Darkbeard in Sea 2)", df and (df.Count or 0) or 0), nil
            end
            local wisp = getInventoryItemInfo("Demonic Wisp")
            local wCount = wisp and (wisp.Count or 0) or 0
            if wCount < 20 then
                return false, string.format("Farming Demonic Wisp (%d/20)", wCount), function()
                    stopShopGoalHelpers(goal)
                    isShopping = true
                    local m = findNearestEnemy("Demonic Soul")
                    local dest = (m and m:FindFirstChild("HumanoidRootPart")) and m.HumanoidRootPart.Position or Vector3.new(-9505, 172, 6158)
                    if tweenTo(CFrame.new(dest + Vector3.new(0, Config.FarmHeight, 0))) then
                        bringMobs("Demonic Soul", dest)
                        if m then attackTarget(m) end
                    end
                    isShopping = false
                end
            end
            local fang = getInventoryItemInfo("Vampire Fang")
            local fCount = fang and (fang.Count or 0) or 0
            if fCount < 20 then
                if detectedRegion ~= 2 then
                    return false, string.format("Need Vampire Fang (%d/20 - Farm Vampires in Sea 2)", fCount), nil
                end
                return false, string.format("Farming Vampire Fang (%d/20)", fCount), function()
                    stopShopGoalHelpers(goal)
                    isShopping = true
                    local m = findNearestEnemy("Vampire")
                    local dest = (m and m:FindFirstChild("HumanoidRootPart")) and m.HumanoidRootPart.Position or Vector3.new(-6030, 6, -1313)
                    if tweenTo(CFrame.new(dest + Vector3.new(0, Config.FarmHeight, 0))) then
                        bringMobs("Vampire", dest)
                        if m then attackTarget(m) end
                    end
                    isShopping = false
                end
            end
            if goal then goal.QuestDone = true end
        end
    end

    return true, "All requirements met! Ready to buy.", nil
end

local function getMissingRequirementsList(category, itemName)
    local entry = SHOP_CATALOG[category] and SHOP_CATALOG[category][itemName]
    if not entry then return {} end
    local missing = {}
    local lv = getDataVal("Level", 1)
    local beli = getDataVal("Beli", 0)
    local frags = getDataVal("Fragments", 0)

    if category == "Melee" and isMeleeAlreadyBought(entry) then
        return missing
    end
    if entry.Sea and entry.Sea ~= detectedRegion then
        table.insert(missing, string.format("Sea %d (Currently Sea %d)", entry.Sea, detectedRegion))
    end
    if entry.MinLv and lv < entry.MinLv then
        table.insert(missing, string.format("Lv.%d (Have %d)", entry.MinLv, lv))
    end
    if entry.ReqSaberPuzzle then
        local okP, prog = pcall(function() return CommF_:InvokeServer("ProQuestProgress") end)
        if not (okP and type(prog) == "table" and prog.KilledShanks == true) then
            table.insert(missing, "Saber Expert Puzzle")
        end
    end
    if entry.PreStyles and entry.PreMastery then
        for _, reqStyle in ipairs(entry.PreStyles) do
            local tool = findOwnedToolByName(reqStyle)
            if not tool then
                table.insert(missing, string.format("%s (%d Mastery)", reqStyle, entry.PreMastery))
            else
                local m = getToolMastery(tool)
                if m < entry.PreMastery then
                    table.insert(missing, string.format("%s Mastery %d (%d/%d)", reqStyle, entry.PreMastery, m, entry.PreMastery))
                end
            end
        end
    end
    if entry.PreSwords and entry.PreMastery then
        for _, reqSword in ipairs(entry.PreSwords) do
            local tool = findOwnedToolByName(reqSword)
            local invItem = not tool and getInventoryItemInfo(reqSword) or nil
            if not tool and not invItem then
                table.insert(missing, string.format("Own %s (%d Mastery)", reqSword, entry.PreMastery))
            else
                local m = tool and getToolMastery(tool) or (invItem and (invItem.Mastery or 0)) or 0
                if m < entry.PreMastery then
                    table.insert(missing, string.format("%s Mastery %d (%d/%d)", reqSword, entry.PreMastery, m, entry.PreMastery))
                end
            end
        end
    end
    if entry.Beli and entry.Beli > 0 and beli < entry.Beli then
        table.insert(missing, string.format("%d Beli (Have %d)", entry.Beli, beli))
    end
    if entry.Frags and entry.Frags > 0 and frags < entry.Frags then
        table.insert(missing, string.format("%d Frags (Have %d)", entry.Frags, frags))
    end
    if entry.QuestType then
        local okChk, chkRes = pcall(function() return CommF_:InvokeServer(entry.Args[1], true) end)
        if not (okChk and (chkRes == 1 or chkRes == 2)) then
            local qLabel = ({
                LightningBolt = "Lightning Bolt (Skylands Storm Cloud)",
                LibraryKey = "Library Key (Awakened Ice Admiral)",
                WaterKey = "Water Key (Tide Keeper)",
                ElectricClawRun = "30s Mansion Speedrun Quest",
                FireEssence = "Fire Essence (Death King Bones)",
                GodhumanMats = "Godhuman Materials",
                SanguineArtMats = "Leviathan Heart + 20 Wisp + 20 Fang + 2 Dark Frag",
            })[entry.QuestType]
            if qLabel then table.insert(missing, qLabel) end
        end
    end
    return missing
end

local function previewShopItem(category, itemName)
    if activeShopGoal then return end
    task.spawn(function()
        local entry = SHOP_CATALOG[category] and SHOP_CATALOG[category][itemName]
        local guideLine = (entry and entry.Guide) and ("\n  Guide: " .. entry.Guide) or ""
        if category == "Melee" and findOwnedToolByName(itemName) then
            shopGoalLbl.TextColor3 = Color3.fromRGB(150, 240, 175)
            shopGoalLbl.Text = "  Selected: " .. itemName .. " [Equipped]" .. guideLine
            return
        elseif category == "Melee" and isMeleeAlreadyBought(entry) then
            shopGoalLbl.TextColor3 = Color3.fromRGB(150, 240, 175)
            shopGoalLbl.Text = "  Selected: " .. itemName .. " [Already Bought - Click Buy to Swap Free!]" .. guideLine
            return
        elseif category == "Sword" and (findOwnedToolByName(itemName) or getInventoryItemInfo(itemName)) then
            shopGoalLbl.TextColor3 = Color3.fromRGB(150, 240, 175)
            shopGoalLbl.Text = "  Selected: " .. itemName .. " [Owned]" .. guideLine
            return
        end
        local missing = getMissingRequirementsList(category, itemName)
        if #missing == 0 then
            shopGoalLbl.TextColor3 = Color3.fromRGB(150, 240, 175)
            shopGoalLbl.Text = "  Selected: " .. itemName .. " [Eligible - Click Buy]" .. guideLine
        else
            shopGoalLbl.TextColor3 = Color3.fromRGB(255, 200, 110)
            shopGoalLbl.Text = "  Selected: " .. itemName .. " [Not Started]" .. guideLine .. "\n  Missing: " .. table.concat(missing, " | ")
        end
    end)
end

local function tryRemoteBuy(category, itemName)
    local entry = SHOP_CATALOG[category] and SHOP_CATALOG[category][itemName]
    if not entry then return end

    -- Check if already equipped/owned in Backpack/Character or Inventory (for Swords/Guns)
    if category == "Melee" and findOwnedToolByName(itemName) then
        notify("Shop", itemName .. " is already equipped!")
        shopGoalLbl.TextColor3 = Color3.fromRGB(150, 240, 175)
        shopGoalLbl.Text = "  Shop Goal: Already equipped " .. itemName
        return
    elseif category == "Sword" and (findOwnedToolByName(itemName) or getInventoryItemInfo(itemName)) then
        notify("Shop", itemName .. " is already owned! Equipping...")
        pcall(function() CommF_:InvokeServer("LoadItem", itemName) end)
        shopGoalLbl.TextColor3 = Color3.fromRGB(150, 240, 175)
        shopGoalLbl.Text = "  Shop Goal: Already owned " .. itemName
        return
    end

    -- Cancel any previous shop goal cleanly
    if activeShopGoal then
        stopShopGoalHelpers(activeShopGoal)
        activeShopGoal = nil
    end

    local goal = {
        Category = category,
        ItemName = itemName,
        Entry = entry,
        Mastered = {},
        StartedHelpers = {},
    }
    activeShopGoal = goal

    task.spawn(function()
        local missingAll = getMissingRequirementsList(category, itemName)
        local missingHeader = ""
        if #missingAll > 0 then
            local missingStr = table.concat(missingAll, " | ")
            missingHeader = "\n  Missing: " .. missingStr
            notify("Shop Missing Requirements", string.format("%s needs: %s", itemName, missingStr))
            shopGoalLbl.TextColor3 = Color3.fromRGB(255, 200, 110)
            shopGoalLbl.Text = string.format("  Shop Goal: %s%s", itemName, missingHeader)
            task.wait(0.8)
        end

        local lastDesc = ""
        while alive and activeShopGoal == goal do
            local okReady, stepDesc, stepAction = evaluateShopStep(category, itemName, entry, goal)
            if okReady then
                stopShopGoalHelpers(goal)
                shopGoalLbl.TextColor3 = Color3.fromRGB(150, 240, 175)
                shopGoalLbl.Text = string.format("  Shop Goal: %s\n  Requirements met! Buying from seller...", itemName)
                local bought, res = travelAndInvokeBuy(itemName, entry, goal)
                if bought then
                    notify("Shop", "Purchased & equipped " .. itemName .. "!")
                    shopGoalLbl.TextColor3 = Color3.fromRGB(150, 240, 175)
                    shopGoalLbl.Text = "  Shop Goal: Completed " .. itemName .. "!"
                else
                    notify("Shop Failed", string.format("Could not buy %s (Server: %s)", itemName, tostring(res)))
                    shopGoalLbl.TextColor3 = Color3.fromRGB(255, 130, 130)
                    shopGoalLbl.Text = "  Shop Goal: Failed - " .. tostring(res)
                end
                activeShopGoal = nil
                return
            end

            if stepDesc ~= lastDesc then
                lastDesc = stepDesc
                local curMissing = getMissingRequirementsList(category, itemName)
                local mLine = (#curMissing > 0) and ("\n  Missing: " .. table.concat(curMissing, " | ")) or ""
                shopGoalLbl.TextColor3 = Color3.fromRGB(255, 220, 140)
                shopGoalLbl.Text = string.format("  Shop Goal: %s%s\n  Task: %s", itemName, mLine, stepDesc)
            end
            if stepAction then
                stepAction()
            else
                stopShopGoalHelpers(goal)
                notify("Shop Blocked", string.format("%s: %s", itemName, stepDesc))
                shopGoalLbl.TextColor3 = Color3.fromRGB(255, 130, 130)
                shopGoalLbl.Text = string.format("  Shop Goal: Blocked - %s", stepDesc)
                activeShopGoal = nil
                return
            end
            task.wait(1.5)
        end
    end)
end

addButton(tabStatsShop, "Cancel Shop Auto-Goal", function()
    if activeShopGoal or isShopping then
        local name = activeShopGoal and activeShopGoal.ItemName or "Shop"
        cancelActiveShopGoal(false)
        notify("Shop", "Cancelled auto-goal for " .. name)
    else
        shopGoalLbl.TextColor3 = Color3.fromRGB(255, 220, 140)
        shopGoalLbl.Text = "  Shop Goal: Idle"
    end
end)

addDropdown(tabStatsShop, "Melee Style", {"Dark Step", "Electric", "Water Kung Fu", "Dragon Breath", "Superhuman", "Death Step", "Sharkman Karate", "Electric Claw", "Dragon Talon", "Godhuman", "Sanguine Art"}, "SelectedShopMelee", function(v) previewShopItem("Melee", v) end)
addButton(tabStatsShop, "Buy Selected Melee", function() tryRemoteBuy("Melee", Config.SelectedShopMelee) end)

addDropdown(tabStatsShop, "Sword", {"Katana", "Cutlass", "Dual Katana", "Iron Mace", "Shark Saw", "Triple Katana", "Pipe", "Dual-Headed Blade", "Soul Cane", "Bisento", "Saber", "True Triple Katana"}, "SelectedShopSword", function(v) previewShopItem("Sword", v) end)
addButton(tabStatsShop, "Buy Selected Sword", function() tryRemoteBuy("Sword", Config.SelectedShopSword) end)

addDropdown(tabStatsShop, "Gun / Haki / Item", {"Buso Haki", "Geppo", "Soru", "Observation Haki", "Slingshot", "Musket", "Flintlock", "Refined Slingshot", "Refined Flintlock", "Cannon", "Kabucha"}, "SelectedShopItem", function(v) previewShopItem("Item", v) end)
addButton(tabStatsShop, "Buy Selected Item", function() tryRemoteBuy("Item", Config.SelectedShopItem) end)

-- 2B. RACED (RACES V1/V2/V3, REROLL, QUEST UNLOCKS, DRACO)
local RACE_ALIAS = {
    Mink = "Rabbit", Fishman = "Shark", Skypiean = "Angel",
    Human = "Human", Rabbit = "Rabbit", Shark = "Shark", Angel = "Angel",
    Ghoul = "Ghoul", Cyborg = "Cyborg", Draco = "Draco",
}
local STARTING_RACES = { Human = true, Rabbit = true, Shark = true, Angel = true }
local RACE_ORDER = { "Human", "Rabbit", "Shark", "Angel", "Ghoul", "Cyborg", "Draco" }
local RACE_INFO = {
    Human = {
        Obtain = "Starting / Reroll (62.5%)",
        V2Title = "The Unleashed", V2Cost = "500k Beli",
        V2Summary = "Higher speed, 2x Flash Step range (10s CD), +1 Instinct dodge, longer dash, +10% melee atk speed",
        V3Quest = "Defeat Diamond, Jeremy & Orbitus (Sea 2)", V3Cost = "2M Beli",
        V3Ability = "Last Resort (T, 6s, 30s CD): Damage scales up as HP drops",
    },
    Rabbit = {
        Obtain = "Starting / Reroll (12.5%)",
        V2Title = "Unmatched Speed", V2Cost = "500k Beli",
        V2Summary = "2x movement speed, longer dash, dash energy cost 30 -> 15",
        V3Quest = "Collect 30 chests anywhere in Sea 2", V3Cost = "2M Beli",
        V3Ability = "Agility (T, 6.5s, 30s CD): 4x movement speed",
    },
    Shark = {
        Obtain = "Starting / Reroll (12.5%)",
        V2Title = "Sea Monster", V2Cost = "500k Beli",
        V2Summary = "Faster in/out of water, water immunity (0 HP loss as fruit user)",
        V3Quest = "Kill 1 naturally spawned Sea Beast (summoned don't count)", V3Cost = "2M Beli",
        V3Ability = "Water Body (T, 4.5s, 30s CD): ~70% damage reduction",
    },
    Angel = {
        Obtain = "Starting / Reroll (12.5%)",
        V2Title = "Sacred Warrior", V2Cost = "500k Beli",
        V2Summary = "+1 air jump, higher first air jump, -20% air jump energy cost",
        V3Quest = "Kill another player who has the Angel race", V3Cost = "2M Beli",
        V3Ability = "Heavenly Blood (T, 4.5s, 30s CD): Heal ~14% max HP + 15% defense",
    },
    Ghoul = {
        Obtain = "Quest: Experimic (100 Ectoplasm + Hellfire Torch)",
        V2Title = "The Ghoul", V2Cost = "500k Beli",
        V2Summary = "Melee life leech: 25% vs players, 5% vs NPCs",
        V3Quest = "Kill 5 players in Sea 2 (same server, same target counts)", V3Cost = "2M Beli",
        V3Ability = "Heightened Senses (T, 8s, 30s CD): +5% dmg, +20% spd, +15% def, faster CDs",
    },
    Cyborg = {
        Obtain = "Quest: Core Brain + 2,500 Frags",
        V2Title = "The Cyborg", V2Cost = "500k Beli",
        V2Summary = "10% less dmg from melee/sword/gun, 15% dmg taken -> energy (no speed buff)",
        V3Quest = "Show Arowe any physical fruit (kept by player)", V3Cost = "2M Beli",
        V3Ability = "Energy Core (T, 6.5s, 30s CD): +30% def + AoE lightning tick + Instinct break",
    },
    Draco = {
        Obtain = "Quest: Dragon Wizard (Sea 3 Dragon Dojo)",
        V2Title = "Elder Wyrm", V2Cost = "1M Beli (5 Fire Flowers, Lv.2000+)",
        V2Summary = "Fiery Flight (~5s hold jump), small dash boost, explosive Flash Step + wings",
        V3Quest = "Horned Man 5-boss chain + Terrorshark (>=10% dmg)", V3Cost = "3M Beli",
        V3Ability = "Primordial Reign (T, 10s, 30s CD): +15% dmg/spd aura, -15% enemy spd + soft-stun, burn Flash Step",
    },
}

local function getCurrentRaceName()
    local d = LocalPlayer:FindFirstChild("Data")
    local r = d and d:FindFirstChild("Race")
    local raw = (r and tostring(r.Value)) or "Human"
    return RACE_ALIAS[raw] or raw, raw
end

addSection(tabRaced, "Race Status & Target Selection")
local raceStatusLbl = Instance.new("TextLabel")
raceStatusLbl.Size = UDim2.new(1, -4, 0, 74)
raceStatusLbl.BackgroundColor3 = Color3.fromRGB(27, 32, 44)
raceStatusLbl.Font = Enum.Font.Gotham
raceStatusLbl.TextSize = 11
raceStatusLbl.TextColor3 = Color3.fromRGB(165, 225, 255)
raceStatusLbl.TextXAlignment = Enum.TextXAlignment.Left
raceStatusLbl.TextYAlignment = Enum.TextYAlignment.Top
raceStatusLbl.TextWrapped = true
raceStatusLbl.Parent = tabRaced
Instance.new("UICorner", raceStatusLbl).CornerRadius = UDim.new(0, 6)

local function refreshRaceStatusLabel()
    local curRace, rawRace = getCurrentRaceName()
    local info = RACE_INFO[Config.SelectedTargetRace] or RACE_INFO.Human
    raceStatusLbl.Text = string.format(
        "  Equipped: %s (%s) | Target: %s [%s]\n  V2 (%s %s): %s\n  V3 (%s): %s | %s",
        curRace, rawRace, Config.SelectedTargetRace, info.Obtain,
        info.V2Title, info.V2Cost, info.V2Summary,
        info.V3Cost, info.V3Quest, info.V3Ability
    )
end
refreshRaceStatusLabel()

addDropdown(tabRaced, "Target Race", RACE_ORDER, "SelectedTargetRace", function() refreshRaceStatusLabel() end)
addToggle(tabRaced, "Auto Reroll Starting Race (3,000 Frags)", "AutoRaceReroll")
addToggle(tabRaced, "Auto Unlock Quest Race (Ghoul / Cyborg / Draco)", "AutoUnlockRace")
addButton(tabRaced, "Reroll Race Once (3,000 Frags)", function()
    local ok, res = pcall(function() return CommF_:InvokeServer("BlackbeardReward", "Reroll", "2") end)
    task.wait(0.25)
    refreshRaceStatusLabel()
    local cur = getCurrentRaceName()
    notify("Raced", ok and ("Rerolled -> " .. cur) or ("Reroll failed: " .. tostring(res)))
end)

addSection(tabRaced, "Race V2 & V3 Evolution (Alchemist / Arowe / Dragon Wizard)")
addToggle(tabRaced, "Auto Race V2 (Flower Quest / Draco Fire Flowers)", "AutoRaceV2")
addToggle(tabRaced, "Auto Race V3 (Arowe Quest / Draco Ancient Flame)", "AutoRaceV3")
addToggle(tabRaced, "Auto Activate V3 Ability (T Key, 30s Universal CD)", "AutoRaceV3Ability")

addButton(tabRaced, "Talk to Alchemist (Sea 2 V2 - Green Zone)", function()
    if detectedRegion ~= 2 then notify("Raced", "Alchemist is in Sea 2 (Green Zone)!"); return end
    pcall(function() CommF_:InvokeServer("Alchemist", "1") end)
    local ok, res = pcall(function() return CommF_:InvokeServer("Alchemist", "2") end)
    notify("Raced", "Alchemist response: " .. tostring(res or ok))
end)
addButton(tabRaced, "Talk to Arowe (Sea 2 V3 - Diamond Room)", function()
    if detectedRegion ~= 2 then notify("Raced", "Arowe is in Sea 2 (Diamond Plateau)!"); return end
    pcall(function() CommF_:InvokeServer("Wenlocktoad", "1") end)
    local ok, res = pcall(function() return CommF_:InvokeServer("Wenlocktoad", "2") end)
    notify("Raced", "Arowe response: " .. tostring(res or ok))
end)
addButton(tabRaced, "Talk to Dragon Wizard (Sea 3 Draco V2/V3)", function()
    if detectedRegion ~= 3 then notify("Raced", "Dragon Wizard is in Sea 3 (Hydra Dragon Dojo)!"); return end
    local ok, res = pcall(function() return CommF_:InvokeServer("DragonWizard", "Check") end)
    notify("Raced", "Dragon Wizard: " .. tostring(res or ok))
end)

addSection(tabRaced, "All 7 Races Reference (Click to Select)")
for _, rName in ipairs(RACE_ORDER) do
    local rInfo = RACE_INFO[rName]
    addButton(tabRaced, string.format("%s (%s) | V2: %s -> V3: %s", rName, rInfo.Obtain, rInfo.V2Title, rInfo.V3Cost), function()
        Config.SelectedTargetRace = rName
        refreshRaceStatusLabel()
        notify("Raced", "Selected target race: " .. rName)
    end)
end

-- 2. SEA EVENTS / RAIDING
addSection(tabSeaRaid, "Raids & Awakening (Sea 2 & Sea 3)")
local raidInfoLbl = Instance.new("TextLabel")
raidInfoLbl.Size = UDim2.new(1, -4, 0, 56)
raidInfoLbl.BackgroundColor3 = Color3.fromRGB(27, 32, 44)
raidInfoLbl.Font = Enum.Font.Gotham
raidInfoLbl.TextSize = 11
raidInfoLbl.TextColor3 = Color3.fromRGB(165, 225, 255)
raidInfoLbl.TextXAlignment = Enum.TextXAlignment.Left
raidInfoLbl.TextYAlignment = Enum.TextYAlignment.Top
raidInfoLbl.TextWrapped = true
raidInfoLbl.Parent = tabSeaRaid
Instance.new("UICorner", raidInfoLbl).CornerRadius = UDim.new(0, 6)

local function refreshRaidInfoLabel()
    local info = (GameData.Raids and GameData.Raids.Info and GameData.Raids.Info[Config.SelectedRaid]) or {}
    local unlockLine = info.Unlock and ("\n  Unlock: " .. info.Unlock) or ""
    raidInfoLbl.Text = string.format(
        "  Theme: %s (%s) | Chip: %s\n  Boss: %s (~155.5k HP) | Full Awaken: %s%s",
        tostring(Config.SelectedRaid), tostring(info.Type or "Basic"), tostring(info.Cost or "100k Beli / Fruit"),
        tostring(info.Boss or (Config.SelectedRaid .. " Master")), tostring(info.AwakenCost or "14,500 Frags"), unlockLine
    )
end
refreshRaidInfoLabel()

addDropdown(tabSeaRaid, "Raid Chip (9 Basic + 2 Advanced)", GameData.Raids.Chips, "SelectedRaid", function() refreshRaidInfoLabel() end)
addToggle(tabSeaRaid, "Auto Raid (Lobby/Chip, Raid-Only Enemies, Awaken)", "AutoRaid")
addButton(tabSeaRaid, "Check / Unlock Phoenix Raid (400 Mastery -> Sick Scientist)", function()
    if detectedRegion ~= 3 then notify("Raids", "Sick Scientist is in Sea 3 (Cake Land)!"); return end
    local ok, res = pcall(function() return CommF_:InvokeServer("SickScientist", "Check") end)
    notify("Phoenix Raid", "Sick Scientist: " .. tostring(res or ok))
end)
addButton(tabSeaRaid, "Check / Craft Sweet Chalice (Dough Raid Unlock)", function()
    if detectedRegion ~= 3 then notify("Raids", "Sweet Crafter is in Sea 3 (Cake Land)!"); return end
    local ok, res = pcall(function() return CommF_:InvokeServer("SweetChaliceNpc") end)
    notify("Dough Raid", "Sweet Crafter: " .. tostring(res or ok))
end)
addToggle(tabSeaRaid, "Auto Farm Factory", "AutoFarmFactory")
addToggle(tabSeaRaid, "Auto Cake Prince / Sweet Madness", "AutoCakePrince")

addSection(tabSeaRaid, "Sea Beasts, Terrorshark & Leviathan")
addToggle(tabSeaRaid, "Auto Sea Beast (2nd/3rd Sea)", "AutoSeaBeast")
addToggle(tabSeaRaid, "Auto Terrorshark / Anchored", "AutoTerrorshark")
addToggle(tabSeaRaid, "Auto Ship Raid", "AutoShipRaid")
addToggle(tabSeaRaid, "Auto Leviathan", "AutoLeviathan")
addToggle(tabSeaRaid, "Mirage Island / Puzzle & Azure Tools", "AutoMirageAzure")

-- 3. PVP / KILLING
addSection(tabPvP, "Bounty Hunting & Combat")
addToggle(tabPvP, "Auto Bounty (Combo + Fast Attack)", "AutoBounty")
addToggle(tabPvP, "Skip Friends / Alts", "SkipFriends")
addToggle(tabPvP, "Bounty Hop (No Bounty / Hunted)", "BountyHop")
addToggle(tabPvP, "Kill Aura (Auto Hit All in Range)", "KillAura")
addSlider(tabPvP, "Kill Aura Range", 25, 150, "KillAuraRange")
addToggle(tabPvP, "Auto Elite Hunter", "AutoEliteHunter")
addToggle(tabPvP, "Auto Player Hunter", "AutoPlayerHunter")
addToggle(tabPvP, "Aimbot / Silent Aim (Gun)", "AimbotSilentAim")
addToggle(tabPvP, "Attack Through Walls (Super Hitbox)", "AttackThroughWalls")

-- 4. ECONOMY / ITEMS
addSection(tabEcon, "Fruit Dealer, Inventory & Purchases")
addToggle(tabEcon, "Fruit Sniper (Dealer Stock Watcher)", "FruitSniper")
addToggle(tabEcon, "Treasure & Fruit Hunter (Gold Chests + Fruits + Hop)", "AutoTreasureFruit", function(v) if v and cancelActiveShopGoal then cancelActiveShopGoal(true) end end)
addDropdown(tabEcon, "Target Fruit", {"Dough", "Kitsune", "Dragon", "Leopard", "Venom", "Spirit", "Buddha", "Magma", "Light"}, "SniperTargetFruit")
addToggle(tabEcon, "Auto Eat Fruit", "AutoEatFruit")
addToggle(tabEcon, "Auto Store Fruit (Inventory)", "AutoStoreFruit")
addToggle(tabEcon, "Auto Buy Items", "AutoBuyItems")
addToggle(tabEcon, "Auto Buy Fighting Styles", "AutoBuyStyles")
addButton(tabEcon, "Buy Random Fruit (Zioles/Cousin)", function()
    local lvl = getDataVal("Level", 1)
    if lvl < 50 then
        notify("Random Fruit", "Requires Level 50+ (Current: Lv." .. lvl .. ").")
        return
    end
    task.spawn(function()
        local gachaPosBySea = {
            [1] = Vector3.new(-1005, 8, 1726), -- Middle Town (Blox Fruit Gacha / Zioles)
            [2] = Vector3.new(-388, 73, 297),
            [3] = Vector3.new(-12550, 337, -7505),
        }
        local gachaPos = gachaPosBySea[detectedRegion] or gachaPosBySea[1]
        local function refreshGachaNpcPos()
            local npcFolder = workspace:FindFirstChild("NPCs")
            local gachaNpc = npcFolder and (npcFolder:FindFirstChild("Blox Fruit Gacha") or npcFolder:FindFirstChild("Zioles"))
            if gachaNpc and gachaNpc:FindFirstChild("HumanoidRootPart") then
                gachaPos = gachaNpc.HumanoidRootPart.Position
            end
        end
        refreshGachaNpcPos()

        isShopping = true
        stopTween()
        statusText = "Moving to Zioles (Middle Town)..."
        local deadline = os.clock() + 60
        while alive and os.clock() < deadline do
            refreshGachaNpcPos()
            local _, hrp = getChar()
            if not hrp then break end
            if enterPortalIfNeeded(gachaPos) then
                task.wait(0.25)
            elseif (hrp.Position - gachaPos).Magnitude <= 14 then
                break
            else
                tweenTo(CFrame.new(gachaPos + Vector3.new(0, 4, 0)))
                task.wait(0.15)
            end
        end
        stopTween()

        local _, chk = pcall(function() return CommF_:InvokeServer("Cousin", "Check") end)
        local ok, res = pcall(function() return CommF_:InvokeServer("Cousin", "Buy") end)
        isShopping = false
        if not Config.AutoFarmLevel and not Config.AutoBossOnly and not Config.AutoTreasureFruit then
            statusText = "Idle"
        end

        local gotFruit = nil
        local bp = LocalPlayer:FindFirstChild("Backpack")
        if bp then
            for _, t in ipairs(bp:GetChildren()) do
                if t:IsA("Tool") and string.find(t.Name, "Fruit", 1, true) then
                    gotFruit = t.Name
                end
            end
        end
        if gotFruit and ok and (res == 1 or res == true or type(res) == "string") then
            notify("Random Fruit", "Received: " .. gotFruit .. "!")
        elseif type(res) == "string" then
            notify("Random Fruit", res)
        else
            notify("Random Fruit", "Result: " .. tostring(res or chk or "On cooldown or insufficient Beli"))
        end
    end)
end)
addToggle(tabEcon, "Auto Delete/Drop Trash Fruits", "DeleteRandomFruit")

-- 5. PLAYER / UTILITY & CONFIG
addSection(tabPlayer, "Movement & Local Player")
addToggle(tabPlayer, "Infinite Jump", "InfiniteJump")
addToggle(tabPlayer, "Fly", "FlyEnabled")
addSlider(tabPlayer, "Fly Speed", 30, 250, "FlySpeed")
addToggle(tabPlayer, "Noclip", "NoclipEnabled")
addSlider(tabPlayer, "WalkSpeed", 16, 200, "WalkSpeed", function(v)
    local _, _, hum = getChar()
    if hum then hum.WalkSpeed = v end
end)
addSlider(tabPlayer, "TP Walk Speed", 0, 10, "TPWalkSpeed")

addSection(tabPlayer, "Highlight ESP & Server Tools")
local function clearHighlights(tag)
    for obj, hl in pairs(espHighlights) do
        if hl and (not tag or hl.Name == tag) then
            pcall(function() hl:Destroy() end)
            espHighlights[obj] = nil
        end
    end
end
addToggle(tabPlayer, "ESP Players (Highlight)", "ESPPlayers", function(v) if not v then clearHighlights("HL_Player") end end)
addToggle(tabPlayer, "ESP NPCs / Enemies (Highlight)", "ESPNPCs", function(v) if not v then clearHighlights("HL_NPC") end end)
addToggle(tabPlayer, "ESP Fruits (Highlight)", "ESPFruits", function(v) if not v then clearHighlights("HL_Fruit") end end)
addToggle(tabPlayer, "ESP Chests (Highlight)", "ESPChests", function(v) if not v then clearHighlights("HL_Chest") end end)
addSlider(tabPlayer, "Server Hop Min Players", 1, 10, "MinServerPlayers")
addButton(tabPlayer, "Server Hop Now", function() serverHop(Config.MinServerPlayers) end)
addToggle(tabPlayer, "Auto Rejoin on Disconnect/Kick", "AutoRejoin")
addToggle(tabPlayer, "Auto Hop When Farming Blocked", "AutoHopOnBlocked")
addToggle(tabPlayer, "Remote Spy (Console Log)", "RemoteSpy")
addToggle(tabPlayer, "FPS Boost (No Textures/Particles)", "FPSBoost", function(v)
    Lighting.GlobalShadows = not v
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("ParticleEmitter") or d:IsA("Trail") then d.Enabled = not v end
    end
end)

addSection(tabPlayer, "Config System (Save / Load)")
addButton(tabPlayer, "Save Config (" .. CONFIG_FILE .. ")", function()
    notify("Config", saveConfig() and "Saved!" or "Save unsupported in this executor.")
end)
addButton(tabPlayer, "Load Config (" .. CONFIG_FILE .. ")", function()
    if loadConfig() then
        for _, r in ipairs(toggleRefreshers) do pcall(r) end
        notify("Config", "Loaded!")
    else
        notify("Config", "No saved config found.")
    end
end)

--==============================================================================
-- BACKGROUND LOOPS
--==============================================================================
table.insert(connections, UserInputService.InputBegan:Connect(function(inp, gpe)
    if not gpe and inp.KeyCode == Enum.KeyCode[Config.HideUIKey] then
        MainFrame.Visible = not MainFrame.Visible
    end
end))

table.insert(connections, UserInputService.JumpRequest:Connect(function()
    if Config.InfiniteJump then
        local _, _, hum = getChar()
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end))

table.insert(connections, LocalPlayer.Idled:Connect(function()
    if Config.AntiAFK then
        pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end)
    end
end))

pcall(function()
    local pg = CoreGui:WaitForChild("RobloxPromptGui", 5)
    local ov = pg and pg:WaitForChild("promptOverlay", 5)
    if ov then
        table.insert(connections, ov.ChildAdded:Connect(function(c)
            if Config.AutoRejoin and c and c.Name == "ErrorPrompt" then
                task.wait(3)
                if alive and Config.AutoRejoin and c.Parent then
                    pcall(function() TeleportService:Teleport(2753915549, LocalPlayer) end)
                end
            end
        end))
    end
end)

local function getStatLevel(statName)
    local d = LocalPlayer:FindFirstChild("Data")
    local stats = d and d:FindFirstChild("Stats")
    local s = stats and stats:FindFirstChild(statName)
    local lvl = s and s:FindFirstChild("Level")
    return (lvl and typeof(lvl.Value) == "number") and lvl.Value or 1
end

-- RenderStepped: Status, Aimbot, Fly, TPWalk, WalkSpeed
local lastUIUpdate = 0
table.insert(connections, RunService.RenderStepped:Connect(function(dt)
    StatusLbl.Text = "Status: " .. statusText
    local _, hrp, hum = getChar()
    if os.clock() - lastUIUpdate >= 0.25 then
        lastUIUpdate = os.clock()
        local hpStr = hum and string.format("%d/%d", math.floor(hum.Health), math.floor(hum.MaxHealth)) or "Dead"
        charStatusLbl.Text = string.format(
            "  Lv.%d | HP: %s | Beli: %d | Frags: %d | Pts: %d\n  Melee: %d | Def: %d | Sword: %d | Gun: %d | Fruit: %d",
            getDataVal("Level", 1), hpStr, getDataVal("Beli", 0), getDataVal("Fragments", 0), getDataVal("Points", 0),
            getStatLevel("Melee"), getStatLevel("Defense"), getStatLevel("Sword"), getStatLevel("Gun"), getStatLevel("Demon Fruit")
        )
    end
    if hum and Config.WalkSpeed ~= 16 then
        hum.WalkSpeed = Config.WalkSpeed
    end
    if hrp and Config.TPWalkSpeed > 0 and hum and hum.MoveDirection.Magnitude > 0 then
        hrp.CFrame = hrp.CFrame + (hum.MoveDirection * Config.TPWalkSpeed * dt * 10)
    end
    if hrp and Config.FlyEnabled and workspace.CurrentCamera then
        local cam = workspace.CurrentCamera
        local dir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
        hrp.Velocity = dir * Config.FlySpeed
    end
    if Config.AimbotSilentAim and workspace.CurrentCamera then
        local target = findNearestEnemy(nil)
        if target and target:FindFirstChild("HumanoidRootPart") then
            workspace.CurrentCamera.CFrame = CFrame.new(workspace.CurrentCamera.CFrame.Position, target.HumanoidRootPart.Position)
        end
    end
end))

-- Heartbeat: Smooth Physics-Step Steady Hover (zero camera/screen jitter) + Continuous Raid Mob Pull
table.insert(connections, RunService.Heartbeat:Connect(function()
    if Config.AutoRaid and getgenv()._raidPullAnchor then
        pcall(bringMobs, nil, getgenv()._raidPullAnchor, 3500)
    end
    if not steadyHoverPos then return end
    local _, hrp = getChar()
    if hrp then
        if (hrp.Position - steadyHoverPos).Magnitude > 0.35 then
            hrp.CFrame = CFrame.new(steadyHoverPos)
        end
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end
end))

-- Stepped: Continuous Noclip during NoclipEnabled, Transit Flight (isFlying), or Anchored Hover (+ CanTouch off during combat hover)
table.insert(connections, RunService.Stepped:Connect(function()
    if not (Config.NoclipEnabled or isFlying or steadyHoverPos) then return end
    local char = LocalPlayer.Character
    if char then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then
                p.CanCollide = false
                if steadyHoverPos then p.CanTouch = false end
            end
        end
    end
end))

-- Reset flight/tween state cleanly on CharacterAdded (fixes 20-min+ death/respawn stall)
table.insert(connections, LocalPlayer.CharacterAdded:Connect(function()
    if activeTween then pcall(function() activeTween:Cancel() end) end
    isFlying = false
    snipingMapFruit = false
    activeTween = nil
    lastTweenPos = nil
    lastGoalPos = nil
    lastFlightCheckPos = nil
    lastFlightMoveTime = nil
    steadyHoverPos = nil
    lastPlayerHP = nil
    dodgeEvadeUntil = 0
    cachedGroundKey = nil
    cachedGroundPos = nil
    waitingSince = nil
    lastNormalQuestTryAt = 0
    lastBossQuestTryAt = 0
    lastNormalQuestTryKey = nil
    lastBossQuestTryKey = nil
    lastWatchdogPos = nil
    lastFarmProgressAt = os.clock()
end))

-- Instant Anti-AFK on Roblox Idled signal + 45s heartbeat (prevents 20-60 min idle disconnect)
local function pulseAntiAFK()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
        local cam = workspace.CurrentCamera
        if cam then
            VirtualUser:Button2Down(Vector2.zero, cam.CFrame)
            task.wait(0.05)
            VirtualUser:Button2Up(Vector2.zero, cam.CFrame)
        end
    end)
end
table.insert(connections, LocalPlayer.Idled:Connect(function()
    if Config.AntiAFK then pulseAntiAFK() end
end))
task.spawn(function()
    while alive do
        task.wait(45)
        if Config.AntiAFK then pulseAntiAFK() end
    end
end)

-- Main Farming Loop (with Watchdog recovery against 30-60 min remote/progress hangs)
local farmLoopGen = 0
local lastFarmHeartbeat = os.clock()
local lastFarmProgressAt = os.clock()
local lastWatchdogPos = nil
local function startMainFarmLoop(myGen)
task.spawn(function()
    while alive and farmLoopGen == myGen do
        lastFarmHeartbeat = os.clock()
        local worked = false
        local okLoop, errLoop = pcall(function()
            local lvl = getDataVal("Level", 1)

            if Config.AutoStats then
                local pts = getDataVal("Points", 0)
                if pts > 0 then
                    local order = {"Melee", "Defense", "Sword", "Gun", "Demon Fruit"}
                    if Config.FarmWeapon == "Devil Fruit" then
                        order = {"Demon Fruit", "Defense", "Melee", "Sword", "Gun"}
                    elseif Config.FarmWeapon == "Sword" then
                        order = {"Sword", "Defense", "Melee", "Gun", "Demon Fruit"}
                    elseif Config.FarmWeapon == "Gun" then
                        order = {"Gun", "Defense", "Melee", "Sword", "Demon Fruit"}
                    end
                    for _, statName in ipairs(order) do
                        local cur = getStatLevel(statName)
                        local tgt = Config.StatTargets[statName] or 1
                        if cur < tgt then
                            local addAmt = math.min(pts, tgt - cur, 5)
                            if addAmt > 0 then
                                pcall(function() CommF_:InvokeServer("AddPoint", statName, addAmt) end)
                                break
                            end
                        end
                    end
                end
            end

            if Config.AutoSecondSea and detectedRegion == 1 then
                worked = true
                if lvl < 700 then
                    statusText = string.format("Sea 2 Locked: Need Lv.700 (%d/700)", lvl)
                else
                    local okD, dProg = pcall(function() return CommF_:InvokeServer("DressrosaQuestProgress") end)
                    local prog = (okD and type(dProg) == "table") and dProg or {}
                    local function flyStep(pos, label, stopDist)
                        local _, hrp = getChar()
                        if enterPortalIfNeeded(pos) then statusText = "Entering Portal..."; return false end
                        if hrp and (hrp.Position - pos).Magnitude > (stopDist or 12) then
                            statusText = label .. string.format(" (%dm)", math.floor((hrp.Position - pos).Magnitude))
                            tweenTo(CFrame.new(pos))
                            return false
                        end
                        stopTween()
                        return true
                    end

                    if prog.KilledIceBoss then
                        -- Step 4 & 5: Talk to Military Detective if needed, then travel via Experienced Captain in Middle Town
                        local capPos = Vector3.new(-690, 15, 1582)
                        local npcs = workspace:FindFirstChild("NPCs")
                        local capNpc = npcs and npcs:FindFirstChild("Experienced Captain")
                        if capNpc and capNpc:FindFirstChild("HumanoidRootPart") then capPos = capNpc.HumanoidRootPart.Position end
                        if flyStep(capPos, "Sea 2: Experienced Captain (Middle Town)", 12) then
                            statusText = "Sea 2: Traveling to Kingdom of Rose..."
                            pcall(function() CommF_:InvokeServer("TravelDressrosa") end)
                        end
                        return
                    end

                    local keyTool = findOwnedToolByName("Key")
                    local iceBoss = findNearestEnemy("Ice Admiral")
                    if not prog.TalkedDetective and not prog.UsedKey and not keyTool and not iceBoss then
                        -- Step 1: Talk to Military Detective at Prison entrance
                        local detPos = Vector3.new(4854, 6, 718)
                        local npcs = workspace:FindFirstChild("NPCs")
                        local detNpc = npcs and npcs:FindFirstChild("Military Detective")
                        if detNpc and detNpc:FindFirstChild("HumanoidRootPart") then detPos = detNpc.HumanoidRootPart.Position end
                        if flyStep(detPos, "Sea 2: Military Detective (Prison)", 12) then
                            statusText = "Sea 2: Talking to Military Detective..."
                            pcall(function() CommF_:InvokeServer("DressrosaQuestProgress", "Detective") end)
                            task.wait(0.3)
                        end
                        return
                    elseif keyTool and not prog.UsedKey then
                        -- Step 2: Open Frozen Village cave wooden door with the Key
                        local doorPos = Vector3.new(1348, 37, -1325)
                        if flyStep(doorPos, "Sea 2: Frozen Village Cave Door", 10) then
                            statusText = "Sea 2: Opening Cave Door with Key..."
                            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                            if hum and keyTool.Parent ~= LocalPlayer.Character then pcall(function() hum:EquipTool(keyTool) end) end
                            pcall(function() CommF_:InvokeServer("DressrosaQuestProgress", "UseKey") end)
                            task.wait(0.4)
                        end
                        return
                    else
                        -- Step 3: Defeat Ice Admiral behind the door
                        local bossPos = Vector3.new(1212, 20, -1430)
                        if iceBoss and iceBoss:FindFirstChild("HumanoidRootPart") then
                            local bHover = ensureClearHoverPos(iceBoss.HumanoidRootPart.Position + Vector3.new(0, Config.FarmHeight, 0))
                            if tweenTo(CFrame.new(bHover)) then
                                statusText = "Sea 2 Boss: Ice Admiral"
                                attackTarget(iceBoss)
                            else
                                statusText = "Sea 2: Moving to Ice Admiral"
                            end
                        elseif flyStep(bossPos, "Sea 2: Waiting Ice Admiral", 14) then
                            statusText = "Sea 2: Waiting for Ice Admiral..."
                        end
                        return
                    end
                end
            end

            if Config.AutoThirdSea and detectedRegion == 2 then
                worked = true
                local function flyStep2(pos, label, stopDist)
                    local _, hrp = getChar()
                    if hrp and (hrp.Position - pos).Magnitude > (stopDist or 12) then
                        statusText = label .. string.format(" (%dm)", math.floor((hrp.Position - pos).Magnitude))
                        tweenTo(CFrame.new(pos))
                        return false
                    end
                    stopTween()
                    return true
                end

                -- Prerequisite: Bartilo / Colosseum Quest (starts at Lv.850+)
                if lvl < 850 then
                    statusText = string.format("Sea 3 Locked: Need Lv.850 for Bartilo (%d/850)", lvl)
                else
                    local okB, bProg = pcall(function() return CommF_:InvokeServer("BartiloQuestProgress", "Bartilo") end)
                    local bartDone = okB and type(bProg) == "table" and bProg.KilledJeremy and bProg.DidPlates
                    if not bartDone and type(bProg) == "table" then
                        if not bProg.KilledBandits then
                            -- Stage 1: Bartilo -> Defeat 50 Swan Pirates
                            if not isQuestWindowVisible() then
                                if flyStep2(Vector3.new(-456, 73, 299), "Sea 3 Pre: Bartilo (Cafe)", 12) then
                                    pcall(function() CommF_:InvokeServer("StartQuest", "BartiloQuest", 1) end)
                                    task.wait(0.25)
                                end
                            else
                                local spPos = Vector3.new(970, 142, 1217)
                                local e = findNearestEnemy("Swan Pirate")
                                if tweenTo(CFrame.new(spPos + Vector3.new(0, Config.FarmHeight, 0))) then
                                    bringMobs("Swan Pirate", spPos)
                                    if e then statusText = "Sea 3 Pre: Swan Pirates (Bartilo)"; attackTarget(e) end
                                end
                            end
                            return
                        elseif not bProg.KilledJeremy then
                            -- Stage 2: Defeat Jeremy
                            local jer = findNearestEnemy("Jeremy")
                            local jPos = (jer and jer:FindFirstChild("HumanoidRootPart")) and jer.HumanoidRootPart.Position or Vector3.new(2316, 449, 787)
                            if tweenTo(CFrame.new(jPos + Vector3.new(0, Config.FarmHeight, 0))) and jer then
                                statusText = "Sea 3 Pre: Defeating Jeremy"
                                attackTarget(jer)
                            else
                                statusText = "Sea 3 Pre: Moving to Jeremy"
                            end
                            return
                        elseif not bProg.DidPlates then
                            -- Stage 3: Free Gladiators beneath Colosseum
                            if flyStep2(Vector3.new(-1838, 12, 1370), "Sea 3 Pre: Colosseum Plates", 14) then
                                pcall(function() CommF_:InvokeServer("BartiloQuestProgress", "DidPlates") end)
                            end
                            return
                        end
                    end

                    if lvl < 1500 then
                        statusText = string.format("Sea 3 Locked: Need Lv.1500 (%d/1500)", lvl)
                    else
                        local okZ, zRes = pcall(function() return CommF_:InvokeServer("ZQuestProgress", "Check") end)
                        if okZ and zRes == 1 then
                            -- Step 6 & 7: Mr. Captain at Green Zone Docks -> Travel to Port Town (Sea 3)
                            if flyStep2(Vector3.new(-2080, 10, -2550), "Sea 3: Mr. Captain (Green Zone)", 12) then
                                statusText = "Sea 3: Traveling to Port Town..."
                                pcall(function() CommF_:InvokeServer("TravelZou") end)
                            end
                            return
                        end

                        -- Step 5: rip_indra Story Fight (lower HP to 50% for cutscene)
                        local indra = findNearestEnemy("rip_indra") or findNearestEnemy("rip_indra True Form")
                        if indra and indra:FindFirstChild("HumanoidRootPart") then
                            local iHover = ensureClearHoverPos(indra.HumanoidRootPart.Position + Vector3.new(0, Config.FarmHeight, 0))
                            if tweenTo(CFrame.new(iHover)) then
                                statusText = "Sea 3 Story: Lower rip_indra to 50% HP"
                                attackTarget(indra)
                            end
                            return
                        end

                        -- Step 3: Defeat Don Swan in Mansion if spawned
                        local swan = findNearestEnemy("Don Swan")
                        if swan and swan:FindFirstChild("HumanoidRootPart") then
                            local sHover = ensureClearHoverPos(swan.HumanoidRootPart.Position + Vector3.new(0, Config.FarmHeight, 0))
                            if tweenTo(CFrame.new(sHover)) then
                                statusText = "Sea 3 Boss: Defeating Don Swan"
                                attackTarget(swan)
                            end
                            return
                        end

                        -- Step 2: Check Trevor (1M+ fruit gate) & Step 1/4/5 King Red Head
                        local okZ2, zBegin = pcall(function() return CommF_:InvokeServer("ZQuestProgress", "Begin") end)
                        if not okZ2 or zBegin == false then
                            -- Warn before offering fruit to Trevor; only offer fruits >= 1M Beli
                            local highFruits = {"Quake", "Buddha", "Love", "Spider", "Sound", "Phoenix", "Portal", "Rumble", "Pain", "Blizzard", "Gravity", "Mammoth", "T-Rex", "Dough", "Shadow", "Venom", "Control", "Spirit", "Dragon", "Leopard", "Kitsune"}
                            local hasGoodFruit = false
                            for _, fName in ipairs(highFruits) do
                                if findOwnedToolByName(fName .. "-" .. fName) or getInventoryItemInfo(fName .. "-" .. fName) then
                                    hasGoodFruit = true
                                    break
                                end
                            end
                            if hasGoodFruit then
                                if flyStep2(Vector3.new(2288, 15, 863), "Sea 3: Trevor (Mansion)", 14) then
                                    notify("Sea 3 Trevor", "Offering 1M+ fruit to unlock Don Swan's room...")
                                    pcall(function() CommF_:InvokeServer("TalkTrevor", "1") end)
                                    pcall(function() CommF_:InvokeServer("TalkTrevor", "2") end)
                                end
                            else
                                statusText = "Sea 3: Need 1M+ Fruit for Trevor to unlock Don Swan!"
                            end
                        else
                            -- Step 1/4/5: King Red Head beneath Colosseum
                            if flyStep2(Vector3.new(-1838, 12, 1370), "Sea 3: King Red Head (Colosseum)", 12) then
                                pcall(function() CommF_:InvokeServer("ZQuestProgress", "Check") end)
                            end
                        end
                        return
                    end
                end
            end

            if Config.AutoSuperhuman and GameData.StyleUnlocks.Superhuman then
                worked = true
                for _, args in ipairs(GameData.StyleUnlocks.Superhuman.BuyArgs or {}) do pcall(function() CommF_:InvokeServer(unpack(args)) end) end
            end

            local function runSaberPuzzle()
                local function getProg()
                    local ok, res = pcall(function() return CommF_:InvokeServer("ProQuestProgress") end)
                    return (ok and type(res) == "table") and res or {}
                end
                local function activeFlag()
                    return alive and (Config.RunPuzzle or Config.AutoAllPuzzles or Config.RunSecretQuest or Config.AutoAllSecretQuests or Config.AutoSaber)
                end
                local function flyTo(pos, label)
                    local deadline = os.clock() + 30
                    while activeFlag() and os.clock() < deadline do
                        statusText = label
                        if tweenTo(CFrame.new(pos)) then return true end
                        task.wait(0.1)
                    end
                    return false
                end
                local function hasTool(name)
                    local char = LocalPlayer.Character
                    local bp = LocalPlayer:FindFirstChild("Backpack")
                    for _, cont in ipairs({char, bp}) do
                        if cont then
                            for _, t in ipairs(cont:GetChildren()) do
                                if t:IsA("Tool") and string.find(t.Name, name, 1, true) then return t end
                            end
                        end
                    end
                    return nil
                end
                local function equipNamed(name)
                    local t = hasTool(name)
                    local _, _, hum = getChar()
                    if t and hum and t.Parent ~= LocalPlayer.Character then hum:EquipTool(t) end
                    return t
                end

                local prog = getProg()
                -- Step 1: 5 Jungle Plates -> Opens Underground Torch Door -> Grab Torch
                if not prog.UsedTorch and not hasTool("Torch") then
                    flyTo(Vector3.new(-1601, 37, 153), "Saber: Streaming Jungle...")
                    local qp = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Jungle") and workspace.Map.Jungle:FindFirstChild("QuestPlates")
                    local door = qp and qp:FindFirstChild("Door")
                    if qp and (not door or door.CanCollide) then
                        for i = 1, 5 do
                            if not activeFlag() then return end
                            local plate = qp:FindFirstChild("Plate" .. i)
                            local btn = plate and plate:FindFirstChild("Button")
                            if btn and btn:IsA("BasePart") then
                                flyTo(btn.Position + Vector3.new(0, 2, 0), "Saber: Plate " .. i .. "/5")
                                local _, hrp = getChar()
                                if hrp then
                                    stopTween()
                                    hrp.CFrame = btn.CFrame
                                    if firetouchinterest then pcall(function() firetouchinterest(hrp, btn, 0); task.wait(0.08); firetouchinterest(hrp, btn, 1) end) end
                                end
                                task.wait(0.35)
                            end
                        end
                    end
                    -- Grab Torch & confirm in inventory
                    local torchPart = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Jungle") and workspace.Map.Jungle:FindFirstChild("Torch")
                    local tPos = (torchPart and torchPart:IsA("BasePart") and torchPart.Position) or Vector3.new(-1679, 20, 171)
                    flyTo(tPos, "Saber: Grabbing Torch")
                    stopTween()
                    for _ = 1, 10 do
                        if hasTool("Torch") or not activeFlag() then break end
                        local _, hrp = getChar()
                        torchPart = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Jungle") and workspace.Map.Jungle:FindFirstChild("Torch")
                        if hrp and torchPart then
                            hrp.CFrame = torchPart.CFrame
                            if firetouchinterest then pcall(function() firetouchinterest(hrp, torchPart, 0); task.wait(0.05); firetouchinterest(hrp, torchPart, 1) end) end
                        end
                        task.wait(0.25)
                    end
                end

                -- Step 2: Burn Desert House Door with Torch
                prog = getProg()
                if not prog.UsedTorch then
                    flyTo(Vector3.new(1113, 5, 4365), "Saber: Flying to Desert House")
                    stopTween()
                    local w = os.clock() + 4
                    while activeFlag() and not (workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Desert") and workspace.Map.Desert:FindFirstChild("Burn")) and os.clock() < w do
                        task.wait(0.25)
                    end
                    for _ = 1, 12 do
                        if getProg().UsedTorch or not activeFlag() then break end
                        equipNamed("Torch")
                        local desert = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Desert")
                        local burn = desert and desert:FindFirstChild("Burn")
                        local burnPart = burn and (burn:FindFirstChild("Fire") or burn:FindFirstChildWhichIsA("BasePart"))
                        local _, hrp = getChar()
                        if hrp and burnPart then
                            hrp.CFrame = burnPart.CFrame
                            if firetouchinterest then pcall(function() firetouchinterest(hrp, burnPart, 0); task.wait(0.05); firetouchinterest(hrp, burnPart, 1) end) end
                        end
                        task.wait(0.3)
                    end
                end

                -- Step 3: Grab Cup -> Fill under Icicle -> Talk to Sick Man
                prog = getProg()
                if not prog.UsedCup then
                    if not hasTool("Cup") then
                        flyTo(Vector3.new(1113, 5, 4365), "Saber: Grabbing Cup")
                        stopTween()
                        for _ = 1, 10 do
                            if hasTool("Cup") or not activeFlag() then break end
                            local cupPart = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Desert") and workspace.Map.Desert:FindFirstChild("Cup", true)
                            local _, hrp = getChar()
                            if hrp and cupPart and cupPart:IsA("BasePart") then
                                hrp.CFrame = cupPart.CFrame
                                if firetouchinterest then pcall(function() firetouchinterest(hrp, cupPart, 0); task.wait(0.05); firetouchinterest(hrp, cupPart, 1) end) end
                            end
                            task.wait(0.25)
                        end
                    end
                    local function isCupFilled()
                        local cup = hasTool("Cup")
                        if not cup then return false end
                        for _, d in ipairs(cup:GetDescendants()) do
                            if d:IsA("BasePart") and d.Transparency < 0.9 then
                                local n = string.lower(d.Name)
                                if string.find(n, "water", 1, true) or string.find(n, "liquid", 1, true) or (d.Color.B > 0.55 and d.Color.R < 0.45) then
                                    return true
                                end
                            end
                        end
                        return false
                    end

                    -- Wait under Workspace.Map.Ice.ParticleDrop.Water until Cup has blue water inside
                    local waterDrop = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Ice") and workspace.Map.Ice:FindFirstChild("ParticleDrop") and workspace.Map.Ice.ParticleDrop:FindFirstChild("Water")
                    local fillPos = (waterDrop and waterDrop:IsA("BasePart") and (waterDrop.Position - Vector3.new(0, 3.5, 0))) or Vector3.new(1330, 42, -1291)
                    flyTo(fillPos, "Saber: Waiting for Water in Cup...")
                    stopTween()
                    local fillDeadline = os.clock() + 14
                    while activeFlag() and os.clock() < fillDeadline and not isCupFilled() do
                        equipNamed("Cup")
                        waterDrop = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Ice") and workspace.Map.Ice:FindFirstChild("ParticleDrop") and workspace.Map.Ice.ParticleDrop:FindFirstChild("Water")
                        local _, hrp = getChar()
                        if hrp and waterDrop and waterDrop:IsA("BasePart") then
                            hrp.CFrame = CFrame.new(waterDrop.Position - Vector3.new(0, 3.5, 0))
                            if firetouchinterest then pcall(function() firetouchinterest(hrp, waterDrop, 0); task.wait(0.05); firetouchinterest(hrp, waterDrop, 1) end) end
                        end
                        task.wait(0.35)
                    end
                    -- Give filled Cup to Sick Man
                    local sickNpc = workspace:FindFirstChild("NPCs") and workspace.NPCs:FindFirstChild("Sick Man")
                    local sickPos = (sickNpc and sickNpc:FindFirstChild("HumanoidRootPart") and sickNpc.HumanoidRootPart.Position) or Vector3.new(1503, 77, -1298)
                    flyTo(sickPos, "Saber: Giving Water to Sick Man")
                    stopTween()
                    equipNamed("Cup")
                    for _ = 1, 6 do
                        if getProg().UsedCup or not activeFlag() then break end
                        pcall(function() CommF_:InvokeServer("ProQuestProgress", "SickMan") end)
                        task.wait(0.35)
                    end
                    if not getProg().UsedCup then
                        statusText = "Saber: Retrying Cup..."
                        return
                    end
                end

                -- Step 4: Rich Man -> Mob Leader -> Rich Man (Relic)
                prog = getProg()
                if not prog.KilledMob then
                    flyTo(Vector3.new(-1140, 5, 3829), "Saber: Rich Man")
                    stopTween()
                    pcall(function() CommF_:InvokeServer("ProQuestProgress", "RichSon") end)
                    task.wait(0.3)
                    flyTo(Vector3.new(-2848, 7, 5342) + Vector3.new(0, Config.FarmHeight, 0), "Saber: Mob Leader")
                    equipWeapon(Config.FarmWeapon)
                    local sw = os.clock() + 4
                    while activeFlag() and not findNearestEnemy("Mob Leader") and os.clock() < sw do task.wait(0.25) end
                    local dl = os.clock() + 45
                    while activeFlag() and os.clock() < dl do
                        local mob = findNearestEnemy("Mob Leader")
                        if not mob then break end
                        if tweenTo(CFrame.new(mob.HumanoidRootPart.Position + Vector3.new(0, Config.FarmHeight, 0))) then
                            attackTarget(mob)
                        end
                        task.wait(0.05)
                    end
                end
                prog = getProg()
                if not prog.UsedRelic and not hasTool("Relic") then
                    flyTo(Vector3.new(-1140, 5, 3829), "Saber: Getting Relic")
                    stopTween()
                    pcall(function() CommF_:InvokeServer("ProQuestProgress", "RichSon") end)
                    task.wait(0.4)
                end

                -- Step 5: Open Relic Door (Workspace.Map.Jungle.Final.Part)
                prog = getProg()
                if not prog.UsedRelic then
                    local finalPart = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Jungle") and workspace.Map.Jungle:FindFirstChild("Final") and workspace.Map.Jungle.Final:FindFirstChild("Part")
                    local doorPos = (finalPart and finalPart:IsA("BasePart") and finalPart.Position) or Vector3.new(-1462.5, 44.5, 44.8)
                    flyTo(doorPos, "Saber: Opening Relic Door")
                    stopTween()
                    for _ = 1, 10 do
                        if getProg().UsedRelic or not activeFlag() then break end
                        equipNamed("Relic")
                        finalPart = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Jungle") and workspace.Map.Jungle:FindFirstChild("Final") and workspace.Map.Jungle.Final:FindFirstChild("Part")
                        local _, hrp = getChar()
                        if hrp and finalPart then
                            hrp.CFrame = finalPart.CFrame
                            if firetouchinterest then pcall(function() firetouchinterest(hrp, finalPart, 0); task.wait(0.05); firetouchinterest(hrp, finalPart, 1) end) end
                        end
                        task.wait(0.3)
                    end
                end

                -- Step 6: Defeat Saber Expert
                flyTo(Vector3.new(-1462, 44, 45) + Vector3.new(0, Config.FarmHeight, 0), "Saber: Saber Expert")
                equipWeapon(Config.FarmWeapon)
                local sw2 = os.clock() + 4
                while activeFlag() and not findNearestEnemy("Saber Expert") and os.clock() < sw2 do task.wait(0.25) end
                local dl2 = os.clock() + 60
                while activeFlag() and os.clock() < dl2 do
                    local boss = findNearestEnemy("Saber Expert")
                    if not boss then break end
                    if tweenTo(CFrame.new(boss.HumanoidRootPart.Position + Vector3.new(0, Config.FarmHeight, 0))) then
                        attackTarget(boss)
                    end
                    task.wait(0.05)
                end
                stopTween()
                notify("Saber Puzzle", "Finished Saber Puzzle routine!")
            end

            local function runPuzzleRoutine(targetPZ)
                if not targetPZ then return end
                if targetPZ.Name == "Jungle 5-Button & Saber Puzzle" then
                    runSaberPuzzle()
                    return
                end
                if targetPZ.Region ~= detectedRegion then
                    statusText = string.format("Puzzle is in Sea %d!", targetPZ.Region)
                    return
                end
                local function flyWait(pos, label)
                    local deadline = os.clock() + 30
                    while alive and (Config.RunPuzzle or Config.AutoAllPuzzles or Config.RunSecretQuest or Config.AutoAllSecretQuests) and os.clock() < deadline do
                        if enterPortalIfNeeded(pos) then task.wait(0.2) else
                            statusText = label
                            if tweenTo(CFrame.new(pos)) then return true end
                            task.wait(0.1)
                        end
                    end
                    return false
                end
                local function hasToolInInv(toolName)
                    if not toolName then return false end
                    local char = LocalPlayer.Character
                    local bp = LocalPlayer:FindFirstChild("Backpack")
                    for _, cont in ipairs({char, bp}) do
                        if cont then
                            for _, t in ipairs(cont:GetChildren()) do
                                if t:IsA("Tool") and string.find(t.Name, toolName, 1, true) then return true end
                            end
                        end
                    end
                    return false
                end
                local startFrom = (puzzleProgress[targetPZ.Name] or 0) + 1
                for idx, step in ipairs(targetPZ.Steps or {}) do
                    if not (Config.RunPuzzle or Config.AutoAllPuzzles or Config.RunSecretQuest or Config.AutoAllSecretQuests) then break end
                    if idx < startFrom then
                        -- Skip already completed step
                    else
                        statusText = string.format("Puzzle (%d/%d): %s", idx, #(targetPZ.Steps or {}), step.Type)
                        if step.Type == "TouchAll" then
                            local root = nil
                            local waitRoot = os.clock() + 3
                            while os.clock() < waitRoot do
                                root = workspace
                                for _, seg in ipairs(step.Path or {}) do
                                    root = root and root:FindFirstChild(seg)
                                end
                                if root then break end
                                task.wait(0.25)
                            end
                            if root then
                                for _, d in ipairs(root:GetDescendants()) do
                                    if not (Config.RunPuzzle or Config.AutoAllPuzzles or Config.RunSecretQuest or Config.AutoAllSecretQuests) then break end
                                    if d:IsA("BasePart") and not puzzleTouched[d] and (not step.Filter or string.find(d.Name, step.Filter, 1, true)) then
                                        flyWait(d.Position + Vector3.new(0, 2, 0), "Puzzle Touch: " .. d.Name)
                                        local _, hrp = getChar()
                                        if hrp then
                                            hrp.Anchored = false
                                            hrp.CFrame = d.CFrame
                                            if firetouchinterest then
                                                pcall(function() firetouchinterest(hrp, d, 0); task.wait(0.05); firetouchinterest(hrp, d, 1) end)
                                            end
                                            puzzleTouched[d] = true
                                        end
                                        task.wait(0.25)
                                    end
                                end
                            end
                        elseif step.Type == "MoveAndTouch" and step.Pos then
                            if not (step.ToolHint and hasToolInInv(step.ToolHint)) then
                                flyWait(step.Pos, "Puzzle: " .. (step.ToolHint or "Touch"))
                                local _, hrp = getChar()
                                if hrp and step.ToolHint then
                                    for _, d in ipairs(workspace:GetDescendants()) do
                                        if d:IsA("BasePart") and string.find(d.Name, step.ToolHint, 1, true) and (d.Position - hrp.Position).Magnitude <= 40 then
                                            if firetouchinterest then pcall(function() firetouchinterest(hrp, d, 0); firetouchinterest(hrp, d, 1) end) end
                                        end
                                    end
                                end
                                task.wait(0.35)
                            end
                        elseif step.Type == "EquipAndMove" and step.Pos then
                            local _, _, hum = getChar()
                            local bp = LocalPlayer:FindFirstChild("Backpack")
                            if hum and bp and step.Tool then
                                for _, t in ipairs(bp:GetChildren()) do
                                    if t:IsA("Tool") and string.find(t.Name, step.Tool, 1, true) then hum:EquipTool(t) break end
                                end
                            end
                            flyWait(step.Pos, "Puzzle Equip: " .. (step.Tool or "Item"))
                            task.wait(0.4)
                        elseif step.Type == "MoveAndRemote" and step.Pos then
                            flyWait(step.Pos, "Puzzle NPC...")
                            if step.Remote then pcall(function() CommF_:InvokeServer(unpack(step.Remote)) end) end
                            task.wait(0.35)
                        elseif step.Type == "KillMob" and step.Mob then
                            local sp = getLiveSpawnPos(step.Mob, step.Pos)
                            flyWait(sp + Vector3.new(0, Config.FarmHeight, 0), "Puzzle Boss: " .. step.Mob)
                            equipWeapon(Config.FarmWeapon)
                            local streamWait = os.clock() + 4
                            local mob = findNearestEnemy(step.Mob)
                            while not mob and alive and os.clock() < streamWait and (Config.RunPuzzle or Config.AutoAllPuzzles or Config.RunSecretQuest or Config.AutoAllSecretQuests) do
                                task.wait(0.25)
                                mob = findNearestEnemy(step.Mob)
                            end
                            local bossDeadAt = os.clock() + 60
                            while alive and (Config.RunPuzzle or Config.AutoAllPuzzles or Config.RunSecretQuest or Config.AutoAllSecretQuests) and os.clock() < bossDeadAt do
                                mob = findNearestEnemy(step.Mob)
                                if not mob then break end
                                local mHrp = mob:FindFirstChild("HumanoidRootPart")
                                if mHrp then
                                    tweenTo(CFrame.new(mHrp.Position + Vector3.new(0, Config.FarmHeight, 0)))
                                    local _, hrp = getChar()
                                    if hrp and (hrp.Position - mHrp.Position).Magnitude <= 40 then
                                        attackTarget(mob)
                                    end
                                end
                                task.wait(0.05)
                            end
                        end
                        if (Config.RunPuzzle or Config.AutoAllPuzzles or Config.RunSecretQuest or Config.AutoAllSecretQuests) then
                            puzzleProgress[targetPZ.Name] = idx
                        end
                    end
                end
                if (puzzleProgress[targetPZ.Name] or 0) >= #(targetPZ.Steps or {}) then
                    puzzleCompleted[targetPZ.Name] = true
                    notify("Puzzle Solver", "Completed: " .. targetPZ.Name)
                end
                stopTween()
            end

            if Config.AutoSaber then
                worked = true
                if findOwnedToolByName("Saber") or getInventoryItemInfo("Saber") then
                    Config.AutoSaber = false
                    pcall(function() CommF_:InvokeServer("LoadItem", "Saber") end)
                    notify("Auto Saber", "Saber Sword obtained & equipped!")
                    for _, r in ipairs(toggleRefreshers) do pcall(r) end
                elseif detectedRegion ~= 1 then
                    Config.AutoSaber = false
                    notify("Auto Saber", "Saber Puzzle is in Sea 1!")
                    for _, r in ipairs(toggleRefreshers) do pcall(r) end
                elseif lvl >= 200 then
                    runSaberPuzzle()
                    if findOwnedToolByName("Saber") or getInventoryItemInfo("Saber") then
                        Config.AutoSaber = false
                        notify("Auto Saber", "Saber Sword unlocked!")
                        for _, r in ipairs(toggleRefreshers) do pcall(r) end
                    end
                    return
                end
            end

            if Config.RunPuzzle or Config.AutoAllPuzzles then
                worked = true
                local targetPZ = nil
                for _, pz in ipairs(GameData.Puzzles or {}) do
                    if Config.AutoAllPuzzles then
                        if pz.Region == detectedRegion and not puzzleCompleted[pz.Name] then targetPZ = pz; break end
                    elseif pz.Name == Config.SelectedPuzzle then
                        targetPZ = pz; break
                    end
                end
                if targetPZ then
                    runPuzzleRoutine(targetPZ)
                else
                    Config.AutoAllPuzzles = false
                    notify("Puzzle Solver", "All Sea " .. detectedRegion .. " puzzles completed!")
                end
                Config.RunPuzzle = false
                for _, r in ipairs(toggleRefreshers) do pcall(r) end
                return
            end

            if Config.RunSecretQuest or Config.AutoAllSecretQuests then
                worked = true
                local targetSQ = nil
                for _, sq in ipairs(GameData.SecretQuests or {}) do
                    if Config.AutoAllSecretQuests then
                        if sq.Region == detectedRegion and lvl >= sq.MinLv then
                            if not sq.Mob or findNearestEnemy(sq.Mob) then
                                targetSQ = sq
                                break
                            end
                        end
                    elseif sq.Name == Config.SelectedSecretQuest then
                        targetSQ = sq
                        break
                    end
                end
                if targetSQ then
                    if targetSQ.Region ~= detectedRegion then
                        statusText = string.format("Secret Quest is in Sea %d!", targetSQ.Region)
                        return
                    end
                    -- If this secret quest requires a puzzle to unlock, run the puzzle steps FIRST!
                    for _, pz in ipairs(GameData.Puzzles or {}) do
                        if pz.LinkedSecret == targetSQ.Name then
                            runPuzzleRoutine(pz)
                            Config.RunSecretQuest = false
                            for _, r in ipairs(toggleRefreshers) do pcall(r) end
                            return
                        end
                    end
                    statusText = "Event Main: " .. targetSQ.Prize
                    for _, rArgs in ipairs(targetSQ.Remotes or {}) do
                        pcall(function() CommF_:InvokeServer(unpack(rArgs)) end)
                    end
                    if targetSQ.Mob then
                        local mob = findNearestEnemy(targetSQ.Mob)
                        if mob then
                            local hoverPos = mob.HumanoidRootPart.Position + Vector3.new(0, Config.FarmHeight, 0)
                            if tweenTo(CFrame.new(hoverPos)) then
                                attackTarget(mob)
                            end
                        else
                            local spPos = getLiveSpawnPos(targetSQ.Mob, targetSQ.Spawn)
                            if not enterPortalIfNeeded(spPos) then
                                tweenTo(CFrame.new(spPos + Vector3.new(0, Config.FarmHeight, 0)))
                            end
                        end
                    elseif targetSQ.NPC then
                        tweenTo(CFrame.new(targetSQ.NPC + Vector3.new(0, 4, 0)))
                    end
                else
                    statusText = "Event Main: Waiting for spawn..."
                end
                return
            end

            if Config.RunLegacyRoutine then
                worked = true
                local r = Config.LegacyRoutine
                statusText = "Legacy: " .. r
                if r == "Bartilo" then
                    pcall(function() CommF_:InvokeServer("BartiloQuestProgress", "Bartilo") end)
                elseif r == "Rip Indra" then
                    local b = findNearestEnemy("rip_indra True Form") or findNearestEnemy("rip_indra")
                    if b then tweenTo(b.HumanoidRootPart.CFrame * CFrame.new(0, 18, 0)); attackTarget(b) end
                elseif r == "Factory" then
                    local core = findNearestEnemy("Core")
                    if core then tweenTo(core.HumanoidRootPart.CFrame * CFrame.new(0, 12, 0)); attackTarget(core) end
                elseif r == "Shanks" then
                    local b = findNearestEnemy("Saber Expert")
                    if b then
                        tweenTo(b.HumanoidRootPart.CFrame * CFrame.new(0, 15, 0))
                        attackTarget(b)
                    else
                        local okP, prog = pcall(function() return CommF_:InvokeServer("ProQuestProgress") end)
                        if not (okP and type(prog) == "table" and prog.KilledShanks == true) then
                            Config.SelectedPuzzle = "Jungle 5-Button & Saber Puzzle"
                            Config.RunPuzzle = true
                            for _, rf in ipairs(toggleRefreshers) do pcall(rf) end
                        end
                    end
                elseif r == "Cake Prince" then
                    local b = findNearestEnemy("Cake Prince")
                    if b then tweenTo(b.HumanoidRootPart.CFrame * CFrame.new(0, 18, 0)); attackTarget(b) end
                elseif r == "Auto Law" then
                    pcall(function() CommF_:InvokeServer("BlackbeardReward", "Microchip", "2") end)
                    local b = findNearestEnemy("Order")
                    if b then tweenTo(b.HumanoidRootPart.CFrame * CFrame.new(0, 18, 0)); attackTarget(b) end
                elseif r == "Phoenix" then
                    pcall(function() CommF_:InvokeServer("RaidsNpc", "Select", "Phoenix") end)
                end
                return
            end

            if Config.AutoEliteHunter then
                worked = true
                pcall(function() CommF_:InvokeServer("EliteHunter") end)
                for _, en in ipairs({"Deandre", "Urban", "Diablo"}) do
                    local m = findNearestEnemy(en)
                    if m then
                        statusText = "Elite: " .. en
                        tweenTo(m.HumanoidRootPart.CFrame * CFrame.new(0, Config.FarmHeight, 0))
                        attackTarget(m)
                        return
                    end
                end
            end

            if Config.AutoPlayerHunter then
                worked = true
                pcall(function() CommF_:InvokeServer("PlayerHunter") end)
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                        local hum = p.Character:FindFirstChildOfClass("Humanoid")
                        if hum and hum.Health > 0 then
                            tweenTo(p.Character.HumanoidRootPart.CFrame * CFrame.new(0, 6, 4))
                            attackTarget(p.Character)
                            return
                        end
                    end
                end
            end

            if Config.KillAura then
                worked = true
                local e = findNearestEnemy(nil)
                if e then attackTarget(e) end
            end

            if Config.AutoBounty then
                worked = true
                local foundTarget = false
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer and (not Config.SkipFriends or not LocalPlayer:IsFriendsWith(p.UserId)) then
                        local pHrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                        local pHum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
                        if pHrp and pHum and pHum.Health > 0 then
                            foundTarget = true
                            statusText = "Bounty: " .. p.Name
                            tweenTo(pHrp.CFrame * CFrame.new(0, 6, 4))
                            attackTarget(p.Character)
                            break
                        end
                    end
                end
                if not foundTarget and Config.BountyHop then
                    serverHop(Config.MinServerPlayers)
                end
                return
            end

            if Config.AutoBossOnly and not snipingMapFruit and not isShopping then
                worked = true
                local targetBoss, targetBQ, targetName = nil, nil, nil
                local enemies = workspace:FindFirstChild("Enemies")
                if enemies then
                    for _, e in ipairs(enemies:GetChildren()) do
                        local bq = findBossQuest(e.Name)
                        if bq and bq.Region == detectedRegion then
                            local eHrp = e:FindFirstChild("HumanoidRootPart")
                            local eHum = e:FindFirstChildOfClass("Humanoid")
                            if eHrp and eHum and eHum.Health > 0 then
                                local canQuest = lvl >= bq.Min
                                if not targetBoss or (canQuest and (not targetBQ or bq.Min > targetBQ.Min)) then
                                    targetBoss = e
                                    targetBQ = bq
                                    targetName = e.Name
                                end
                            end
                        end
                    end
                end
                if not targetBoss then
                    for bName, bq in pairs(BOSS_QUESTS) do
                        if bq.Region == detectedRegion then
                            local repBoss = ReplicatedStorage:FindFirstChild(bName)
                            if repBoss then
                                local canQuest = lvl >= bq.Min
                                if not targetName or (canQuest and (not targetBQ or bq.Min > targetBQ.Min)) then
                                    targetBQ = bq
                                    targetName = bName
                                end
                            end
                        end
                    end
                end

                if targetBQ and targetName then
                    bossHopWaitingSince = nil
                    if Config.AutoQuest and lvl >= targetBQ.Min then
                        local bKey = targetBQ.Quest .. "_" .. tostring(targetBQ.Level)
                        local vis = isQuestWindowVisible()
                        local recentlyTried = (lastBossQuestTryKey == bKey and (os.clock() - (lastBossQuestTryAt or 0)) < 6)
                        if (not vis or acceptedQuestKey ~= bKey) and not recentlyTried then
                            if vis then
                                pcall(function() CommF_:InvokeServer("AbandonQuest") end)
                                acceptedQuestKey = nil
                                task.wait(0.2)
                            end
                            local _, hrp = getChar()
                            local npcPos = resolveLiveQuestNpcPos(targetBQ.Quest, targetBQ.NPC)
                            if enterPortalIfNeeded(npcPos) then statusText = "Entering Portal..."; return end
                            if hrp and (hrp.Position - npcPos).Magnitude > 14 then
                                statusText = string.format("Boss Quest NPC: %s (%dm)", targetName, math.floor((hrp.Position - npcPos).Magnitude))
                                tweenTo(CFrame.new(npcPos + Vector3.new(0, 4, 0)))
                                return
                            end
                            stopTween()
                            lastBossQuestTryKey = bKey
                            lastBossQuestTryAt = os.clock()
                            local okQ, resQ = pcall(function() return CommF_:InvokeServer("StartQuest", targetBQ.Quest, targetBQ.Level) end)
                            if okQ and resQ ~= false then acceptedQuestKey = bKey end
                            task.wait(0.25)
                        end
                    end

                    local flyPos = (targetBoss and targetBoss:FindFirstChild("HumanoidRootPart")) and targetBoss.HumanoidRootPart.Position or targetBQ.Spawn
                    if enterPortalIfNeeded(flyPos) then statusText = "Entering Portal..."; return end
                    local bHover = ensureClearHoverPos(flyPos + Vector3.new(0, Config.FarmHeight, 0))
                    local atBoss = tweenTo(CFrame.new(bHover))
                    if atBoss and targetBoss then
                        statusText = "Boss Farm: " .. targetName
                        attackTarget(targetBoss)
                    else
                        statusText = "Moving to Boss: " .. targetName
                    end
                else
                    bossHopWaitingSince = bossHopWaitingSince or os.clock()
                    local remHop = math.max(0, math.ceil(4 - (os.clock() - bossHopWaitingSince)))
                    statusText = string.format("Boss Farm: None left, hopping in %ds...", remHop)
                    if (os.clock() - bossHopWaitingSince) >= 4 then
                        bossHopWaitingSince = nil
                        serverHop(Config.MinServerPlayers)
                    end
                end
                return
            end

            if Config.AutoTreasureFruit and not snipingMapFruit and not isShopping then
                worked = true
                local _, hrp = getChar()
                if not hrp then return end

                -- 1) Priority: real physical fruits on the map
                local foundFruitObj, foundHandle = nil, nil
                for _, obj in ipairs(workspace:GetChildren()) do
                    if obj:IsA("Tool") or obj:IsA("Model") then
                        local handle = obj:FindFirstChild("Handle")
                        local hasFruitTag = string.find(obj.Name, "Fruit", 1, true) ~= nil or obj:FindFirstChild("Fruit") ~= nil or obj:FindFirstChild("EatRemote") ~= nil
                        if handle and handle:IsA("BasePart") and hasFruitTag then
                            local hasTouch = handle:FindFirstChildOfClass("TouchTransmitter") ~= nil
                            if obj:IsA("Tool") or hasTouch or not handle.Anchored then
                                foundFruitObj, foundHandle = obj, handle
                                break
                            end
                        end
                    end
                end
                if foundFruitObj and foundHandle then
                    treasureHopWaitSince = nil
                    if enterPortalIfNeeded(foundHandle.Position) then statusText = "Entering Portal..."; return end
                    local dist = (hrp.Position - foundHandle.Position).Magnitude
                    if dist > 20 then
                        statusText = string.format("Fruit Hunter: %s (%dm)", foundFruitObj.Name, math.floor(dist))
                        tweenTo(foundHandle.CFrame)
                    else
                        stopTween()
                        hrp.Anchored = false
                        hrp.CFrame = foundHandle.CFrame
                        if firetouchinterest then
                            pcall(function()
                                firetouchinterest(hrp, foundHandle, 0)
                                task.wait(0.05)
                                firetouchinterest(hrp, foundHandle, 1)
                            end)
                        end
                        local pp = foundFruitObj:FindFirstChildOfClass("ProximityPrompt", true)
                        if pp and type(fireproximityprompt) == "function" then pcall(fireproximityprompt, pp) end
                        task.wait(0.25)
                        notify("Treasure & Fruit", "Collected " .. foundFruitObj.Name .. "!")
                    end
                    return
                end

                -- 2) Next: Gold/Diamond/Silver Treasure Chests (prioritize Chest2 Gold & Chest3 Diamond)
                visitedChests = visitedChests or {}
                local bestChestPart, bestScore, bestChestName = nil, -1, nil
                local nowT = os.clock()
                local function considerChest(obj)
                    local n = obj.Name
                    if not (string.find(n, "Chest", 1, true)) then return end
                    if visitedChests[obj] and (nowT - visitedChests[obj]) < 25 then return end
                    local part = obj:IsA("BasePart") and obj or (obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")))
                    if not part then return end
                    local hasTouch = part:FindFirstChildOfClass("TouchTransmitter") ~= nil or obj:FindFirstChildWhichIsA("TouchTransmitter", true) ~= nil
                    if not hasTouch and obj.Parent ~= workspace:FindFirstChild("ChestModels") then return end
                    local tierBonus = (string.find(n, "Chest3", 1, true) and 30000) or (string.find(n, "Chest2", 1, true) and 20000) or 0
                    local dist = (hrp.Position - part.Position).Magnitude
                    local score = tierBonus - dist
                    if score > bestScore then
                        bestScore = score
                        bestChestPart = part
                        bestChestName = n
                    end
                end
                local cm = workspace:FindFirstChild("ChestModels")
                if cm then
                    for _, c in ipairs(cm:GetChildren()) do considerChest(c) end
                end
                local mapFolder = workspace:FindFirstChild("Map")
                if not bestChestPart and mapFolder then
                    for _, d in ipairs(mapFolder:GetDescendants()) do
                        if d:IsA("TouchTransmitter") and d.Parent and d.Parent:IsA("BasePart") and string.find(d.Parent.Name, "Chest", 1, true) then
                            considerChest(d.Parent)
                        end
                    end
                end

                if bestChestPart then
                    treasureHopWaitSince = nil
                    if enterPortalIfNeeded(bestChestPart.Position) then statusText = "Entering Portal..."; return end
                    local dist = (hrp.Position - bestChestPart.Position).Magnitude
                    if dist > 16 then
                        statusText = string.format("Treasure (%s): %dm", bestChestName or "Chest", math.floor(dist))
                        tweenTo(CFrame.new(bestChestPart.Position + Vector3.new(0, 3, 0)))
                    else
                        stopTween()
                        hrp.Anchored = false
                        hrp.CFrame = bestChestPart.CFrame
                        if firetouchinterest then
                            pcall(function()
                                firetouchinterest(hrp, bestChestPart, 0)
                                task.wait(0.05)
                                firetouchinterest(hrp, bestChestPart, 1)
                            end)
                        end
                        visitedChests[bestChestPart] = os.clock()
                        if bestChestPart.Parent then visitedChests[bestChestPart.Parent] = os.clock() end
                        task.wait(0.15)
                    end
                else
                    treasureHopWaitSince = treasureHopWaitSince or os.clock()
                    local remHop = math.max(0, math.ceil(4 - (os.clock() - treasureHopWaitSince)))
                    statusText = string.format("Treasure/Fruit: None left, hopping in %ds...", remHop)
                    if (os.clock() - treasureHopWaitSince) >= 4 then
                        treasureHopWaitSince = nil
                        serverHop(Config.MinServerPlayers)
                    end
                end
                return
            end

            if Config.AutoFarmLevel and not snipingMapFruit and not isShopping and not Config.AutoRaid then
                worked = true
                if lvl >= Config.MaxLevel then
                    Config.AutoFarmLevel = false
                    notify("Auto Farm", "Reached Max Level " .. Config.MaxLevel)
                    for _, r in ipairs(toggleRefreshers) do pcall(r) end
                    return
                end
                local bestQ = nil
                for _, q in ipairs(GameData.Quests) do
                    if q.Region == detectedRegion and lvl >= q.Min then
                        if not bestQ or q.Min > bestQ.Min then bestQ = q end
                    end
                end
                if bestQ then
                    if bestQ.Quest == "SkyExp1Quest" then
                        bestQ.NPC = (bestQ.Level == 1) and Vector3.new(-4309, 1086, -556) or Vector3.new(-5949, 5468, 2087)
                    elseif bestQ.Quest == "SkyExp2Quest" then
                        bestQ.NPC = Vector3.new(-7034, 5590, 1353)
                    end
                    local liveSpawn = getLiveSpawnPos(bestQ.Mob, bestQ.Spawn)

                    -- Check if any eligible boss is spawned first; if enough level, accept Boss Quest before killing it, otherwise farm normally
                    if Config.AutoBossFirst then
                        local boss = findIslandBoss(liveSpawn, lvl)
                        if boss and boss:FindFirstChild("HumanoidRootPart") then
                            if Config.AutoQuest then
                                local bq = findBossQuest(boss.Name)
                                if bq and lvl >= bq.Min then
                                    local bKey = bq.Quest .. "_" .. tostring(bq.Level)
                                    local vis = isQuestWindowVisible()
                                    local recentlyTried = (lastBossQuestTryKey == bKey and (os.clock() - (lastBossQuestTryAt or 0)) < 6)
                                    if (not vis or acceptedQuestKey ~= bKey) and not recentlyTried then
                                        if vis then
                                            pcall(function() CommF_:InvokeServer("AbandonQuest") end)
                                            acceptedQuestKey = nil
                                            task.wait(0.2)
                                        end
                                        local _, hrp = getChar()
                                        local npcPos = resolveLiveQuestNpcPos(bq.Quest, bq.NPC)
                                        if enterPortalIfNeeded(npcPos) then statusText = "Entering Portal..."; return end
                                        if hrp and (hrp.Position - npcPos).Magnitude > 14 then
                                            statusText = string.format("Boss Quest NPC: %s (%dm)", boss.Name, math.floor((hrp.Position - npcPos).Magnitude))
                                            tweenTo(CFrame.new(npcPos + Vector3.new(0, 4, 0)))
                                            return
                                        end
                                        stopTween()
                                        lastBossQuestTryKey = bKey
                                        lastBossQuestTryAt = os.clock()
                                        local okQ, resQ = pcall(function() return CommF_:InvokeServer("StartQuest", bq.Quest, bq.Level) end)
                                        if okQ and resQ ~= false then acceptedQuestKey = bKey end
                                        task.wait(0.25)
                                    end
                                end
                            end
                            local bHrp = boss.HumanoidRootPart
                            if enterPortalIfNeeded(bHrp.Position) then statusText = "Entering Portal..."; return end
                            local bGround = getSafeGroundPos(bHrp.Position)
                            local bHover = ensureClearHoverPos(bGround + Vector3.new(0, Config.FarmHeight, 0))
                            local atBoss = tweenTo(CFrame.new(bHover))
                            local _, myHrpB = getChar()
                            if atBoss or (myHrpB and (myHrpB.Position - bHrp.Position).Magnitude <= 26) then
                                statusText = "Island Boss: " .. boss.Name
                                lastFarmProgressAt = os.clock()
                                attackTarget(boss)
                            else
                                statusText = "Moving to Boss: " .. boss.Name
                            end
                            return
                        end
                    end

                    if Config.AutoQuest then
                        local qKey = bestQ.Quest .. "_" .. tostring(bestQ.Level)
                        local vis = isQuestWindowVisible()
                        local recentlyTried = (lastNormalQuestTryKey == qKey and (os.clock() - (lastNormalQuestTryAt or 0)) < 6)
                        if (not vis or acceptedQuestKey ~= qKey) and not recentlyTried then
                            if vis then
                                pcall(function() CommF_:InvokeServer("AbandonQuest") end)
                                acceptedQuestKey = nil
                                task.wait(0.2)
                            end
                            local _, hrp = getChar()
                            local npcPos = resolveLiveQuestNpcPos(bestQ.Quest, bestQ.NPC)
                            if enterPortalIfNeeded(npcPos) then statusText = "Entering Portal..."; return end
                            if hrp and (hrp.Position - npcPos).Magnitude > 14 then
                                statusText = string.format("Quest NPC: %s (%dm)", bestQ.Mob, math.floor((hrp.Position - npcPos).Magnitude))
                                tweenTo(CFrame.new(npcPos + Vector3.new(0, 4, 0)))
                                return
                            end
                            stopTween()
                            lastNormalQuestTryKey = qKey
                            lastNormalQuestTryAt = os.clock()
                            local okQ, resQ = pcall(function() return CommF_:InvokeServer("StartQuest", bestQ.Quest, bestQ.Level) end)
                            if okQ and resQ ~= false then acceptedQuestKey = qKey end
                            task.wait(0.08)
                        end
                    end
                    if enterPortalIfNeeded(liveSpawn) then statusText = "Entering Portal..."; return end

                    local e = findNearestEnemy(bestQ.Mob)
                    local surfaceFinish = e and shouldUseFruitFinish(e)
                    local dodgeOff = Vector3.zero
                    if Config.AutoDodge and e then
                        local _, _, hum = getChar()
                        if hum then
                            if (lastPlayerHP and hum.Health < lastPlayerHP) or (hum.MaxHealth > 0 and hum.Health < hum.MaxHealth * 0.45) then
                                dodgeEvadeUntil = os.clock() + 1.2
                            end
                            lastPlayerHP = hum.Health
                        end
                        if os.clock() < dodgeEvadeUntil then
                            dodgeOff = Vector3.new(0, 22, 0)
                        end
                    end
                    local farmAnchor = liveSpawn
                    if bestQ.Quest == "PrisonerQuest" then
                        farmAnchor = (bestQ.Level == 2) and Vector3.new(5285, 8, 980) or Vector3.new(5285, 8, 455)
                    end
                    local safeMobPos = getSafeGroundPos(farmAnchor)
                    local hoverPos = ensureClearHoverPos(safeMobPos + Vector3.new(0, Config.FarmHeight, 0) + dodgeOff)
                    if e and e:FindFirstChild("HumanoidRootPart") and (e.HumanoidRootPart.Position - safeMobPos).Magnitude > (Config.BringRange - 30) then
                        local eSafe = getSafeGroundPos(e.HumanoidRootPart.Position)
                        hoverPos = ensureClearHoverPos(eSafe + Vector3.new(0, Config.FarmHeight, 0) + dodgeOff)
                        safeMobPos = eSafe
                    end
                    local atSpot = tweenTo(CFrame.new(hoverPos))
                    if atSpot then
                        local pullPos = (surfaceFinish and Config.SkillReachAssist) and ensureClearHoverPos(Vector3.new(safeMobPos.X, hoverPos.Y - 10, safeMobPos.Z)) or safeMobPos
                        bringMobs(bestQ.Mob, pullPos)
                        if e and e:FindFirstChild("HumanoidRootPart") then
                            local _, myHrp = getChar()
                            if myHrp and (myHrp.Position - e.HumanoidRootPart.Position).Magnitude > 48 then
                                statusText = "Moving to " .. bestQ.Mob
                                tweenTo(CFrame.new(ensureClearHoverPos(e.HumanoidRootPart.Position + Vector3.new(0, Config.FarmHeight, 0))))
                            else
                                waitingSince = nil
                                statusText = surfaceFinish and ("Fruit Finisher: " .. bestQ.Mob) or ("Farming: " .. bestQ.Mob)
                                lastFarmProgressAt = os.clock()
                                attackTarget(e)
                            end
                        else
                            waitingSince = waitingSince or os.clock()
                            statusText = "Waiting: " .. bestQ.Mob
                            if Config.AutoHopOnBlocked and (os.clock() - waitingSince) > 30 then
                                waitingSince = nil
                                serverHop(Config.MinServerPlayers)
                            end
                        end
                    else
                        local _, hrp = getChar()
                        local rem = hrp and math.floor((hrp.Position - hoverPos).Magnitude) or 0
                        statusText = string.format("Moving to %s (%dm)", bestQ.Mob, rem)
                    end
                end
            end
        end)
        if not okLoop then
            warn("[AutoFarm]", errLoop)
            statusText = "Err: " .. tostring(errLoop)
        end
        task.wait(worked and (Config.FastAttack and 0.01 or 0.1) or 0.25)
    end
end)
end

farmLoopGen = 1
startMainFarmLoop(farmLoopGen)

-- Watchdog: if main farm loop stalls for >15s (hung remote) or >75s without movement/combat progress, recover cleanly
local consecutiveStalls = 0
task.spawn(function()
    while alive do
        task.wait(5)
        local activeFarm = Config.AutoFarmLevel or Config.AutoBossOnly
        if activeFarm then
            local _, wHrp = getChar()
            if wHrp then
                if not lastWatchdogPos or (wHrp.Position - lastWatchdogPos).Magnitude > 8 then
                    lastWatchdogPos = wHrp.Position
                    lastFarmProgressAt = os.clock()
                    consecutiveStalls = 0
                end
            end
            local heartbeatStalled = (os.clock() - lastFarmHeartbeat) > 15
            local progressStalled = (os.clock() - lastFarmProgressAt) > 75
            if heartbeatStalled or progressStalled then
                consecutiveStalls = consecutiveStalls + 1
                farmLoopGen = farmLoopGen + 1
                lastFarmHeartbeat = os.clock()
                lastFarmProgressAt = os.clock()
                snipingMapFruit = false
                isShopping = false
                isFlying = false
                steadyHoverPos = nil
                cachedGroundKey = nil
                cachedGroundPos = nil
                waitingSince = nil
                lastNormalQuestTryAt = 0
                lastBossQuestTryAt = 0
                lastNormalQuestTryKey = nil
                lastBossQuestTryKey = nil
                pcall(stopTween)
                if consecutiveStalls >= 3 and Config.AutoHopOnBlocked then
                    consecutiveStalls = 0
                    pcall(function() serverHop(Config.MinServerPlayers) end)
                end
                startMainFarmLoop(farmLoopGen)
            end
        else
            consecutiveStalls = 0
            lastFarmProgressAt = os.clock()
        end
    end
end)

-- Sea Events, Raids, Economy & Highlight ESP Loop
local lastDealerStockCheck = 0
local lastPruneAt = 0
task.spawn(function()
    local function ensureHL(obj, tag, color)
        if not obj or espHighlights[obj] then return end
        local hl = Instance.new("Highlight")
        hl.Name = tag
        hl.FillColor = color
        hl.OutlineColor = Color3.new(1, 1, 1)
        hl.FillTransparency = 0.55
        hl.Adornee = obj
        hl.Parent = ScreenGui
        espHighlights[obj] = hl
    end

    while alive do
        local raidFastTick = false
        pcall(function()
            if os.clock() - lastPruneAt >= 60 then
                lastPruneAt = os.clock()
                for obj, hl in pairs(espHighlights) do
                    if not obj or not obj.Parent then
                        pcall(function() hl:Destroy() end)
                        espHighlights[obj] = nil
                    end
                end
            end
            if Config.AutoRaid then
                if detectedRegion == 1 then
                    statusText = "Raids: Only in Sea 2 & Sea 3 (Lv.700+)"
                else
                    local pg = LocalPlayer:FindFirstChild("PlayerGui")
                    local mainGui = pg and pg:FindFirstChild("Main")
                    local topList = mainGui and mainGui:FindFirstChild("TopHUDList")
                    local raidTimer = topList and topList:FindFirstChild("RaidTimer")
                    local timerActive = raidTimer and raidTimer:IsA("GuiObject") and raidTimer.Visible

                    local _, myHrp, myHum = getChar()
                    local wo = workspace:FindFirstChild("_WorldOrigin")
                    local locs = wo and wo:FindFirstChild("Locations")
                    local raidIslands = {}
                    if locs and myHrp then
                        for idx = 5, 1, -1 do
                            local isl = locs:FindFirstChild("Island " .. idx)
                            if isl and isl:IsA("BasePart") and (isl.Position - myHrp.Position).Magnitude <= 8000 then
                                table.insert(raidIslands, {Index = idx, Part = isl})
                            end
                        end
                    end

                    local inRaid = false
                    if timerActive then
                        inRaid = true
                    elseif myHrp and math.abs(myHrp.Position.X) > 25000 then
                        inRaid = true
                    elseif #raidIslands > 0 and myHrp then
                        for _, ri in ipairs(raidIslands) do
                            if (myHrp.Position - ri.Part.Position).Magnitude <= 1800 then
                                inRaid = true
                                break
                            end
                        end
                    end

                    if inRaid then
                        -- Strictly pick enemies INSIDE our own raid instance (never open-world or other-party raids!)
                        local raidTarget, bestDist = nil, math.huge
                        local enemies = workspace:FindFirstChild("Enemies")
                        if enemies and myHrp then
                            for _, e in ipairs(enemies:GetChildren()) do
                                local eHrp = e:FindFirstChild("HumanoidRootPart")
                                local eHum = e:FindFirstChildOfClass("Humanoid")
                                if eHrp and eHum and eHum.Health > 0 and math.abs(eHrp.Position.X) > 25000 then
                                    local d = (eHrp.Position - myHrp.Position).Magnitude
                                    if d <= 3500 and d < bestDist then
                                        bestDist = d
                                        raidTarget = e
                                    end
                                end
                            end
                        end

                        if raidTarget and raidTarget:FindFirstChild("HumanoidRootPart") then
                            raidFastTick = true
                            statusText = "Raid Combat (Fast M1): " .. raidTarget.Name
                            local groundPos = getSafeGroundPos(raidTarget.HumanoidRootPart.Position)
                            local pullAnchor = groundPos
                            local normalHover = ensureClearHoverPos(pullAnchor + Vector3.new(0, 11, 0))
                            local evadeHover = ensureClearHoverPos(pullAnchor + Vector3.new(0, 95, 0))
                            getgenv()._raidPullAnchor = pullAnchor

                            local _, _, rHum = getChar()
                            local mobCasting = false
                            if enemies then
                                for _, re in ipairs(enemies:GetChildren()) do
                                    local reHrp = re:FindFirstChild("HumanoidRootPart")
                                    local reHum = re:FindFirstChildOfClass("Humanoid")
                                    local busy = re:FindFirstChild("Busy")
                                    if reHrp and reHum and reHum.Health > 0 and math.abs(reHrp.Position.X) > 25000 and busy and busy:IsA("BoolValue") and busy.Value == true then
                                        if (reHrp.Position - pullAnchor).Magnitude <= 100 or (myHrp and (reHrp.Position - myHrp.Position).Magnitude <= 100) then
                                            mobCasting = true
                                            break
                                        end
                                    end
                                end
                            end
                            if mobCasting then
                                getgenv()._raidEvadeUntil = math.max(getgenv()._raidEvadeUntil or 0, os.clock() + 0.85)
                            end
                            if rHum then
                                if getgenv()._lastRaidHP and rHum.Health < (getgenv()._lastRaidHP - 1) then
                                    getgenv()._raidEvadeUntil = math.max(getgenv()._raidEvadeUntil or 0, os.clock() + 0.95)
                                end
                                getgenv()._lastRaidHP = rHum.Health
                            end

                            Config.FastAttack = true
                            Config.AutoHaki = true
                            Config.AutoKenHaki = true
                            bringMobs(nil, pullAnchor, 3500)

                            local evading = os.clock() < (getgenv()._raidEvadeUntil or 0)
                            local targetHover = evading and evadeHover or normalHover
                            local horizDist = myHrp and Vector3.new(normalHover.X - myHrp.Position.X, 0, normalHover.Z - myHrp.Position.Z).Magnitude or 999
                            if horizDist > 65 then
                                tweenTo(CFrame.new(normalHover))
                            else
                                if activeTween then
                                    pcall(function() activeTween:Cancel() end)
                                    activeTween = nil
                                end
                                setFlightState(false)
                                steadyHoverPos = targetHover
                                if myHrp then
                                    myHrp.Anchored = true
                                    myHrp.CFrame = CFrame.new(targetHover)
                                    myHrp.AssemblyLinearVelocity = Vector3.zero
                                    myHrp.AssemblyAngularVelocity = Vector3.zero
                                end
                                if not evading then
                                    attackTarget(raidTarget)
                                end
                            end
                        elseif #raidIslands > 0 then
                            getgenv()._raidPullAnchor = nil
                            getgenv()._lastRaidHP = nil
                            steadyHoverPos = nil
                            raidFastTick = true
                            local nextIsl = raidIslands[1]
                            statusText = string.format("Raid: Moving to Island %d", nextIsl.Index)
                            local islDest = Vector3.new(nextIsl.Part.Position.X, math.max(nextIsl.Part.Position.Y + 60, 95), nextIsl.Part.Position.Z)
                            tweenTo(CFrame.new(islDest))
                        else
                            getgenv()._raidPullAnchor = nil
                            getgenv()._lastRaidHP = nil
                            steadyHoverPos = nil
                            statusText = "Raid: Waiting for wave..."
                        end
                    else
                        getgenv()._raidPullAnchor = nil
                        getgenv()._lastRaidHP = nil
                        -- Outside Raid: Buy chip (Lv.1100+), bypass 2h cooldown via physical fruit trade, unequip chip, enter Raid Tube/Platform
                        local lvl = getDataVal("Level", 1)
                        local chip = findOwnedToolByName("Microchip")
                        if chip and myHum and chip.Parent == LocalPlayer.Character then
                            pcall(function() myHum:UnequipTools() end)
                        end
                        if not chip and lvl >= 1100 and (os.clock() - (getgenv()._lastRaidChipTry or 0)) >= 4 then
                            getgenv()._lastRaidChipTry = os.clock()
                            local okBuy, resBuy = pcall(function() return CommF_:InvokeServer("RaidsNpc", "Select", Config.SelectedRaid) end)
                            task.wait(0.2)
                            chip = findOwnedToolByName("Microchip")
                            if not chip then
                                getgenv()._raidChipCooldownMsg = (type(resBuy) == "string" and resBuy ~= "") and resBuy or nil
                                -- Bypass 2-hour Beli/Frag cooldown by trading a physical fruit (Backpack or cheap Inventory fruit)
                                local physFruit = nil
                                for _, cont in ipairs({LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack")}) do
                                    if cont then
                                        for _, t in ipairs(cont:GetChildren()) do
                                            if t:IsA("Tool") and string.find(t.Name, "Fruit", 1, true) then
                                                physFruit = t; break
                                            end
                                        end
                                    end
                                    if physFruit then break end
                                end
                                if not physFruit then
                                    local isAdv = (Config.SelectedRaid == "Phoenix" or Config.SelectedRaid == "Dough")
                                    local okInv, inv = pcall(function() return CommF_:InvokeServer("getInventory") end)
                                    if okInv and type(inv) == "table" then
                                        local bestF, bestVal = nil, math.huge
                                        for _, it in ipairs(inv) do
                                            if type(it) == "table" and it.Type == "Blox Fruit" then
                                                local val = tonumber(it.Value) or 0
                                                if (not isAdv and val < 1000000) or (isAdv and val >= 1000000 and val < 2000000) then
                                                    if val < bestVal then bestVal = val; bestF = it.Name end
                                                end
                                            end
                                        end
                                        if bestF then
                                            pcall(function() CommF_:InvokeServer("LoadFruit", bestF) end)
                                            task.wait(0.25)
                                            for _, cont in ipairs({LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack")}) do
                                                if cont then
                                                    for _, t in ipairs(cont:GetChildren()) do
                                                        if t:IsA("Tool") and string.find(t.Name, "Fruit", 1, true) then
                                                            physFruit = t; break
                                                        end
                                                    end
                                                end
                                                if physFruit then break end
                                            end
                                        end
                                    end
                                end
                                if not physFruit and not (Config.SelectedRaid == "Phoenix" or Config.SelectedRaid == "Dough") and getDataVal("Beli", 0) >= 250000 then
                                    if (os.clock() - (getgenv()._lastRaidGachaTry or 0)) >= 15 then
                                        getgenv()._lastRaidGachaTry = os.clock()
                                        pcall(function() CommF_:InvokeServer("Cousin", "Buy") end)
                                        task.wait(0.35)
                                        for _, cont in ipairs({LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack")}) do
                                            if cont then
                                                for _, t in ipairs(cont:GetChildren()) do
                                                    if t:IsA("Tool") and string.find(t.Name, "Fruit", 1, true) then
                                                        physFruit = t; break
                                                    end
                                                end
                                            end
                                            if physFruit then break end
                                        end
                                    end
                                end
                                if physFruit and myHum then
                                    if physFruit.Parent ~= LocalPlayer.Character then
                                        pcall(function() myHum:EquipTool(physFruit) end)
                                        task.wait(0.15)
                                    end
                                    pcall(function() CommF_:InvokeServer("RaidsNpc", "Select", Config.SelectedRaid) end)
                                    task.wait(0.2)
                                    chip = findOwnedToolByName("Microchip")
                                    if chip then getgenv()._raidChipCooldownMsg = nil end
                                elseif getgenv()._raidChipCooldownMsg and (os.clock() - (getgenv()._lastRaidCdNotify or 0)) >= 20 then
                                    getgenv()._lastRaidCdNotify = os.clock()
                                    notify("Raid Cooldown", "Server 2h chip cooldown active (no spare physical fruit). Waiting in Raid Tube for host or fruit.")
                                end
                            else
                                getgenv()._raidChipCooldownMsg = nil
                            end
                        end
                        local lobbyPos = (detectedRegion == 3) and Vector3.new(-5017, 314, -2823) or Vector3.new(-6520, 317, -4654)
                        local map = workspace:FindFirstChild("Map")
                        local r2 = map and map:FindFirstChild("CircleIsland") and map.CircleIsland:FindFirstChild("RaidSummon2")
                        if detectedRegion == 2 and r2 and r2:FindFirstChild("MainRaid") and r2.MainRaid:FindFirstChild("Color") then
                            lobbyPos = r2.MainRaid.Color.Position + Vector3.new(0, 2, 0)
                        end
                        if chip then
                            statusText = "Raid: Chip Ready -> Starting in Tube"
                        elseif getgenv()._raidChipCooldownMsg then
                            statusText = "Raid: 2h Cooldown (Need Fruit / Host)"
                        else
                            statusText = (lvl >= 1100 and ("Raid: Buying " .. Config.SelectedRaid .. " Chip") or "Raid: Waiting in Tube for Host (Lv.700+)")
                        end
                        if tweenTo(CFrame.new(lobbyPos)) and chip then
                            local _, lHrp = getChar()
                            -- Touch the Raid Tube / Pad so the server registers us inside before clicking Start
                            if detectedRegion == 2 and r2 and lHrp and firetouchinterest then
                                for _, tubeName in ipairs({"MainRaid", "Raid1", "Raid2", "Raid3"}) do
                                    local tube = r2:FindFirstChild(tubeName)
                                    local col = tube and tube:FindFirstChild("Color")
                                    if col and col:IsA("BasePart") then
                                        pcall(function() firetouchinterest(lHrp, col, 0); task.wait(0.05); firetouchinterest(lHrp, col, 1) end)
                                        break
                                    end
                                end
                            end
                            task.wait(0.15)
                            -- Trigger Raid Start Button (RaidSummon2.Button.Main or CastleOnTheSea start button)
                            local startBtn = r2 and r2:FindFirstChild("Button") and r2.Button:FindFirstChild("Main")
                            local cd = startBtn and startBtn:FindFirstChildOfClass("ClickDetector")
                            if cd and type(fireclickdetector) == "function" then
                                pcall(fireclickdetector, cd)
                            elseif detectedRegion == 3 and map and map:FindFirstChild("CastleOnTheSea") then
                                for _, d in ipairs(map.CastleOnTheSea:GetDescendants()) do
                                    if d:IsA("TouchTransmitter") and d.Parent and d.Parent:IsA("BasePart") and lHrp and firetouchinterest then
                                        if (d.Parent.Position - lobbyPos).Magnitude < 120 then
                                            pcall(function() firetouchinterest(lHrp, d.Parent, 0); task.wait(0.05); firetouchinterest(lHrp, d.Parent, 1) end)
                                        end
                                    elseif d:IsA("ClickDetector") and d.Parent and string.find(string.lower(d.Parent.Name), "button", 1, true) then
                                        if type(fireclickdetector) == "function" then pcall(fireclickdetector, d) end
                                    end
                                end
                            end
                        end
                    end
                    if not inRaid and os.clock() - (getgenv()._lastAwakenCheck or 0) >= 5 then
                        getgenv()._lastAwakenCheck = os.clock()
                        pcall(function() CommF_:InvokeServer("Awakener", "Awaken") end)
                    end
                end
            end

            if Config.AutoSeaBeast then
                local sb = workspace:FindFirstChild("SeaBeasts") and workspace.SeaBeasts:FindFirstChildWhichIsA("Model")
                if sb and sb.PrimaryPart then
                    statusText = "Sea Beast: " .. sb.Name
                    tweenTo(sb.PrimaryPart.CFrame * CFrame.new(0, 35, 0))
                    attackTarget(sb)
                else
                    statusText = "Heading to Sea Zone"
                    tweenTo(CFrame.new(GameData.SeaEventsData.SeaZonePos or Vector3.new(-18000, 15, 2000)))
                end
            end

            if Config.AutoFarmFactory then
                local core = findNearestEnemy("Core")
                if core then
                    statusText = "Factory Core"
                    tweenTo(core.HumanoidRootPart.CFrame * CFrame.new(0, 12, 0))
                    attackTarget(core)
                elseif detectedRegion == 2 then
                    statusText = "Moving to Factory"
                    tweenTo(CFrame.new(448, 199, -441))
                end
            end

            if Config.AutoCakePrince then
                local cp = findNearestEnemy("Cake Prince")
                if cp then
                    statusText = "Cake Prince"
                    tweenTo(cp.HumanoidRootPart.CFrame * CFrame.new(0, 18, 0))
                    attackTarget(cp)
                end
            end

            if Config.AutoTerrorshark then
                local ts = findNearestEnemy("Terrorshark")
                if ts then
                    statusText = "Terrorshark"
                    tweenTo(ts.HumanoidRootPart.CFrame * CFrame.new(0, 28, 0))
                    attackTarget(ts)
                end
            end

            if Config.AutoShipRaid then
                local shipMob = findNearestEnemy("Brigade") or findNearestEnemy("PirateBrigade") or findNearestEnemy("GrandBrigade")
                if shipMob then
                    statusText = "Ship Raid: " .. shipMob.Name
                    tweenTo(shipMob.HumanoidRootPart.CFrame * CFrame.new(0, 25, 0))
                    attackTarget(shipMob)
                end
            end

            if Config.AutoLeviathan then
                local lev = findNearestEnemy("Leviathan")
                if lev then
                    statusText = "Leviathan"
                    tweenTo(lev.HumanoidRootPart.CFrame * CFrame.new(0, 35, 0))
                    attackTarget(lev)
                end
            end

            if Config.AutoMirageAzure then
                local map = workspace:FindFirstChild("Map")
                local mirage = map and map:FindFirstChild("Mirage Island")
                if mirage then
                    for _, d in ipairs(mirage:GetDescendants()) do
                        if d:IsA("BasePart") and (string.find(d.Name, "Gear", 1, true) or string.find(d.Name, "Azure", 1, true)) then
                            statusText = "Mirage/Azure: " .. d.Name
                            tweenTo(d.CFrame)
                            task.wait(0.3)
                        end
                    end
                end
            end

            if Config.FruitSniper then
                -- 1) Snipe real spawned physical fruits on the map (skip statue/map props)
                local _, hrp = getChar()
                local foundFruitObj, foundHandle = nil, nil
                if hrp then
                    for _, obj in ipairs(workspace:GetChildren()) do
                        if obj:IsA("Tool") or obj:IsA("Model") then
                            local handle = obj:FindFirstChild("Handle")
                            local hasFruitTag = string.find(obj.Name, "Fruit", 1, true) ~= nil or obj:FindFirstChild("Fruit") ~= nil or obj:FindFirstChild("EatRemote") ~= nil
                            if handle and handle:IsA("BasePart") and hasFruitTag then
                                local hasTouch = handle:FindFirstChildOfClass("TouchTransmitter") ~= nil
                                if obj:IsA("Tool") or hasTouch or not handle.Anchored then
                                    foundFruitObj, foundHandle = obj, handle
                                    break
                                end
                            end
                        end
                    end
                end
                if foundFruitObj and foundHandle and hrp then
                    if not snipingMapFruit then snipeStartedAt = os.clock() end
                    if os.clock() - (snipeStartedAt or os.clock()) > 25 then
                        snipingMapFruit = false
                    else
                        snipingMapFruit = true
                        statusText = "Sniping Map Fruit: " .. foundFruitObj.Name
                        local dist = (hrp.Position - foundHandle.Position).Magnitude
                        if dist > 20 then
                            tweenTo(foundHandle.CFrame)
                        else
                            stopTween()
                            hrp.Anchored = false
                            hrp.CFrame = foundHandle.CFrame
                            if firetouchinterest then
                                pcall(function()
                                    firetouchinterest(hrp, foundHandle, 0)
                                    task.wait(0.05)
                                    firetouchinterest(hrp, foundHandle, 1)
                                end)
                            end
                            local pp = foundFruitObj:FindFirstChildOfClass("ProximityPrompt", true)
                            if pp and type(fireproximityprompt) == "function" then
                                pcall(fireproximityprompt, pp)
                            end
                            task.wait(0.25)
                            if not foundFruitObj.Parent or foundFruitObj.Parent == LocalPlayer.Backpack or foundFruitObj.Parent == LocalPlayer.Character then
                                notify("Fruit Sniper", "Collected " .. foundFruitObj.Name .. " from map!")
                                snipingMapFruit = false
                            end
                        end
                    end
                else
                    snipingMapFruit = false
                end
                -- 2) Also watch Dealer Stock for target fruit (throttled to every 15s to prevent remote spam)
                if os.clock() - lastDealerStockCheck >= 15 then
                    lastDealerStockCheck = os.clock()
                    local ok, stock = pcall(function() return CommF_:InvokeServer("GetFruits") end)
                    if ok and type(stock) == "table" then
                        for _, entry in ipairs(stock) do
                            if entry.OnSale and string.find(string.lower(tostring(entry.Name)), string.lower(Config.SniperTargetFruit), 1, true) then
                                pcall(function() CommF_:InvokeServer("BuyFruit", entry.Name) end)
                                notify("Fruit Sniper", "Bought " .. tostring(entry.Name) .. " from Dealer!")
                            end
                        end
                    end
                end
            else
                snipingMapFruit = false
            end

            if Config.AutoStoreFruit or Config.AutoEatFruit or Config.DeleteRandomFruit then
                for _, cont in ipairs({LocalPlayer:FindFirstChild("Backpack"), LocalPlayer.Character}) do
                    if cont then
                        for _, t in ipairs(cont:GetChildren()) do
                            if t:IsA("Tool") and string.find(t.Name, "Fruit", 1, true) then
                                local fname = t:GetAttribute("OriginalName") or t.Name
                                if Config.AutoStoreFruit then
                                    pcall(function() CommF_:InvokeServer("StoreFruit", fname, t) end)
                                end
                                if Config.AutoEatFruit and string.find(string.lower(fname), string.lower(Config.SniperTargetFruit), 1, true) then
                                    local _, _, hum = getChar()
                                    if hum then hum:EquipTool(t); pcall(function() t:Activate() end) end
                                end
                                if Config.DeleteRandomFruit then
                                    for _, trash in ipairs({"Rocket", "Spin", "Chop", "Spring", "Bomb", "Smoke", "Spike"}) do
                                        if string.find(fname, trash, 1, true) then
                                            pcall(function() t:Destroy() end)
                                            break
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end

            if Config.AutoBuyStyles and not isShopping then
                local lv = getDataVal("Level", 1)
                local beli = getDataVal("Beli", 0)
                local frags = getDataVal("Fragments", 0)
                for sName, entry in pairs(SHOP_CATALOG.Melee) do
                    if entry.Sea == detectedRegion and lv >= (entry.MinLv or 1) and beli >= entry.Beli and frags >= entry.Frags and not entry.PreStyles then
                        local okChk, resChk = pcall(function() return CommF_:InvokeServer(entry.Args[1], true) end)
                        if okChk and resChk == 0 then
                            local bought = travelAndInvokeBuy(sName, entry)
                            if bought then
                                notify("Auto Buy Style", "Purchased & equipped " .. sName .. "!")
                            end
                            break
                        end
                    end
                end
            end

            if Config.AutoBuyItems and GameData.ItemUnlocks then
                for _, iu in pairs(GameData.ItemUnlocks) do
                    if iu.BuyArg then pcall(function() CommF_:InvokeServer(unpack(iu.BuyArg)) end) end
                end
            end

            if Config.InfiniteAbility and LocalPlayer.Character then
                local energy = LocalPlayer.Character:FindFirstChild("Energy")
                if energy and energy:IsA("NumberValue") then
                    energy.Value = energy.MaxValue or 10000
                end
            end

            if Config.ESPPlayers then
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer and p.Character then ensureHL(p.Character, "HL_Player", Color3.fromRGB(80, 180, 255)) end
                end
            end
            if Config.ESPNPCs and workspace:FindFirstChild("Enemies") then
                for _, e in ipairs(workspace.Enemies:GetChildren()) do ensureHL(e, "HL_NPC", Color3.fromRGB(255, 90, 90)) end
            end
            if Config.ESPFruits then
                for _, o in ipairs(workspace:GetChildren()) do
                    if (o:IsA("Tool") or (o:IsA("Model") and string.match(o.Name, "Fruit$"))) and string.find(o.Name, "Fruit", 1, true) then
                        ensureHL(o, "HL_Fruit", Color3.fromRGB(255, 210, 60))
                    end
                end
            end
            if Config.ESPChests and workspace:FindFirstChild("ChestModels") then
                for _, c in ipairs(workspace.ChestModels:GetChildren()) do ensureHL(c, "HL_Chest", Color3.fromRGB(80, 255, 140)) end
            end
        end)
        task.wait(raidFastTick and 0.01 or 0.8)
    end
end)

-- Remote Spy + Silent GetMouseLocation Aim Hook
if type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" and not getgenv()._BloxNamecallHooked then
    getgenv()._BloxNamecallHooked = true
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
        local method = getnamecallmethod()
        local aimPos = getgenv()._BloxAimTargetPos
        if aimPos and self == UserInputService and method == "GetMouseLocation" then
            local cam = workspace.CurrentCamera
            if cam then
                local sp, onScreen = cam:WorldToViewportPoint(aimPos)
                if onScreen then
                    local inset = GuiService:GetGuiInset()
                    return Vector2.new(sp.X + inset.X, sp.Y + inset.Y)
                end
            end
        end
        if Config.RemoteSpy and (method == "FireServer" or method == "InvokeServer") and typeof(self) == "Instance" then
            local args = {...}
            pcall(function()
                local argStr = {}
                for i = 1, math.min(#args, 4) do table.insert(argStr, tostring(args[i])) end
                print(string.format("[RemoteSpy] %s:%s(%s)", self.Name, method, table.concat(argStr, ", ")))
            end)
        end
        return oldNamecall(self, ...)
    end)
end

-- Raced Automation Loop (V3 Ability T Key, Reroll, Quest Race Unlocks, V2 Flower Quest, V3 Arowe / Draco)
local lastRaceV3T = 0
local alchemistPos = Vector3.new(-2777, 73, -3570)
local arowePos = Vector3.new(-1975, 123, -1575)
local experimicPos = Vector3.new(916, 125, 32970)
local dragonWizardPos = Vector3.new(5662, 1211, 865)
local raceV2Accepted = false
local raceV3Accepted = false

task.spawn(function()
    while alive do
        pcall(function()
            if os.clock() - lastPruneAt >= 60 then
                lastPruneAt = os.clock()
                for obj, hl in pairs(espHighlights) do
                    if not obj or not obj.Parent then
                        pcall(function() hl:Destroy() end)
                        espHighlights[obj] = nil
                    end
                end
            end
            -- Auto V3 Ability (T Key, 30s universal cooldown)
            if Config.AutoRaceV3Ability and (os.clock() - lastRaceV3T) >= 30.5 then
                if Config.AutoFarmLevel or Config.AutoBossOnly or Config.AutoBounty or Config.AutoRaid then
                    lastRaceV3T = os.clock()
                    pcall(function()
                        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.T, false, game)
                        task.wait(0.06)
                        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.T, false, game)
                    end)
                end
            end

            -- Auto Race Reroll (Starting races only: Human, Rabbit, Shark, Angel)
            if Config.AutoRaceReroll then
                local curRace = getCurrentRaceName()
                if curRace == Config.SelectedTargetRace then
                    Config.AutoRaceReroll = false
                    refreshRaceStatusLabel()
                    refreshAllToggles()
                    notify("Raced", "Rerolled target race: " .. curRace .. "!")
                elseif not STARTING_RACES[Config.SelectedTargetRace] then
                    Config.AutoRaceReroll = false
                    refreshAllToggles()
                    notify("Raced", Config.SelectedTargetRace .. " is a quest race, not in reroll! Use Auto Unlock Quest Race.")
                elseif getDataVal("Fragments", 0) >= 3000 then
                    pcall(function() CommF_:InvokeServer("BlackbeardReward", "Reroll", "2") end)
                    task.wait(0.5)
                    refreshRaceStatusLabel()
                else
                    statusText = "Raced: Need 3,000 Frags for Reroll"
                end
            end

            -- Auto Unlock Quest Race (Ghoul / Cyborg / Draco)
            if Config.AutoUnlockRace then
                local curRace = getCurrentRaceName()
                local tgt = Config.SelectedTargetRace
                if curRace == tgt then
                    Config.AutoUnlockRace = false
                    refreshAllToggles()
                    notify("Raced", "Unlocked & equipped " .. tgt .. "!")
                elseif tgt == "Ghoul" and detectedRegion == 2 then
                    local okE, ecto = pcall(function() return CommF_:InvokeServer("Ectoplasm", "Check") end)
                    local torch = findOwnedToolByName("Hellfire Torch")
                    if (okE and tonumber(ecto) and tonumber(ecto) >= 100) and torch then
                        statusText = "Raced: Buying Ghoul from Experimic"
                        if tweenTo(CFrame.new(experimicPos + Vector3.new(0, 3, 0))) then
                            pcall(function() CommF_:InvokeServer("Ectoplasm", "Buy", 3) end)
                        end
                    elseif not torch and findNearestEnemy("Cursed Captain") then
                        local cc = findNearestEnemy("Cursed Captain")
                        statusText = "Raced: Killing Cursed Captain (Hellfire Torch)"
                        if cc and cc:FindFirstChild("HumanoidRootPart") and tweenTo(CFrame.new(cc.HumanoidRootPart.Position + Vector3.new(0, Config.FarmHeight, 0))) then
                            attackTarget(cc)
                        end
                    else
                        statusText = "Raced: Farming Ectoplasm at Cursed Ship"
                        local shipMob = findNearestEnemy("Ship Deckhand") or findNearestEnemy("Ship Engineer") or findNearestEnemy("Ship Steward") or findNearestEnemy("Ship Officer")
                        if shipMob and shipMob:FindFirstChild("HumanoidRootPart") then
                            if tweenTo(CFrame.new(shipMob.HumanoidRootPart.Position + Vector3.new(0, Config.FarmHeight, 0))) then
                                bringMobs(shipMob.Name, shipMob.HumanoidRootPart.Position)
                                attackTarget(shipMob)
                            end
                        else
                            tweenTo(CFrame.new(Vector3.new(1185, 125, 32979)))
                        end
                    end
                elseif tgt == "Cyborg" and detectedRegion == 2 then
                    statusText = "Raced: Cyborg Puzzle / Order Boss"
                    local order = findNearestEnemy("Order")
                    if order and order:FindFirstChild("HumanoidRootPart") then
                        if tweenTo(CFrame.new(order.HumanoidRootPart.Position + Vector3.new(0, Config.FarmHeight, 0))) then
                            attackTarget(order)
                        end
                    else
                        pcall(function() CommF_:InvokeServer("CyborgTrainer", "Buy") end)
                    end
                elseif tgt == "Draco" and detectedRegion == 3 then
                    statusText = "Raced: Going to Dragon Wizard (Draco)"
                    if tweenTo(CFrame.new(dragonWizardPos + Vector3.new(0, 3, 0))) then
                        pcall(function() CommF_:InvokeServer("DragonWizard", "Check") end)
                    end
                end
            end

            -- Auto Race V2 (Shared Flower Quest in Sea 2 / Fire Flowers for Draco in Sea 3)
            if Config.AutoRaceV2 then
                local curRace = getCurrentRaceName()
                local lv = getDataVal("Level", 1)
                local beli = getDataVal("Beli", 0)
                if curRace == "Draco" then
                    if detectedRegion ~= 3 then
                        statusText = "Raced V2: Draco V2 requires Sea 3"
                    elseif lv < 2000 then
                        statusText = string.format("Raced V2: Draco needs Lv.2000 (%d/2000)", lv)
                    elseif beli < 1000000 then
                        statusText = string.format("Raced V2: Draco needs 1M Beli (%d)", beli)
                    else
                        local ff = getInventoryItemInfo("Fire Flower")
                        local count = ff and (ff.Count or 0) or 0
                        if count >= 5 then
                            statusText = "Raced V2: Returning to Dragon Wizard"
                            if tweenTo(CFrame.new(dragonWizardPos + Vector3.new(0, 3, 0))) then
                                pcall(function() CommF_:InvokeServer("DragonWizard", "UpgradeV2") end)
                                Config.AutoRaceV2 = false
                                refreshAllToggles()
                            end
                        else
                            statusText = string.format("Raced V2: Farming Fire Flowers (%d/5)", count)
                            local e = findNearestEnemy(nil)
                            if e and e:FindFirstChild("HumanoidRootPart") and tweenTo(CFrame.new(e.HumanoidRootPart.Position + Vector3.new(0, Config.FarmHeight, 0))) then
                                bringMobs(e.Name, e.HumanoidRootPart.Position)
                                attackTarget(e)
                            end
                        end
                    end
                elseif detectedRegion == 2 then
                    if lv < 850 then
                        statusText = string.format("Raced V2: Need Lv.850 (%d/850)", lv)
                    elseif not raceV2Accepted then
                        statusText = "Raced V2: Talking to Alchemist (Green Zone)"
                        if tweenTo(CFrame.new(alchemistPos + Vector3.new(0, 3, 0))) then
                            pcall(function() CommF_:InvokeServer("Alchemist", "1") end)
                            pcall(function() CommF_:InvokeServer("Alchemist", "2") end)
                            raceV2Accepted = true
                        end
                    else
                        local f1 = findOwnedToolByName("Flower 1")
                        local f2 = findOwnedToolByName("Flower 2")
                        local f3 = findOwnedToolByName("Flower 3")
                        if f1 and f2 and f3 then
                            if beli < 500000 then
                                statusText = "Raced V2: Need 500k Beli to finish at Alchemist"
                            else
                                statusText = "Raced V2: Returning Flowers to Alchemist"
                                if tweenTo(CFrame.new(alchemistPos + Vector3.new(0, 3, 0))) then
                                    local ok3, res3 = pcall(function() return CommF_:InvokeServer("Alchemist", "3") end)
                                    notify("Raced V2", "Alchemist: " .. tostring(res3 or ok3))
                                    raceV2Accepted = false
                                    Config.AutoRaceV2 = false
                                    refreshAllToggles()
                                end
                            end
                        else
                            local targetFlower = (not f1 and workspace:FindFirstChild("Flower1")) or (not f2 and workspace:FindFirstChild("Flower2"))
                            if targetFlower and targetFlower:IsA("BasePart") and targetFlower.Transparency < 0.9 then
                                statusText = "Raced V2: Collecting " .. targetFlower.Name
                                if tweenTo(targetFlower.CFrame) then
                                    local _, hrp = getChar()
                                    if hrp and firetouchinterest then
                                        pcall(function() firetouchinterest(hrp, targetFlower, 0); task.wait(0.05); firetouchinterest(hrp, targetFlower, 1) end)
                                    end
                                end
                            elseif not f3 then
                                statusText = "Raced V2: Farming Sea 2 NPCs for Yellow Flower"
                                local e = findNearestEnemy("Swan Pirate") or findNearestEnemy("Mercenary") or findNearestEnemy(nil)
                                if e and e:FindFirstChild("HumanoidRootPart") and tweenTo(CFrame.new(e.HumanoidRootPart.Position + Vector3.new(0, Config.FarmHeight, 0))) then
                                    bringMobs(e.Name, e.HumanoidRootPart.Position)
                                    attackTarget(e)
                                end
                            else
                                statusText = "Raced V2: Waiting for Day/Night Flower spawn"
                            end
                        end
                    end
                end
            else
                raceV2Accepted = false
            end

            -- Auto Race V3 (Arowe in Sea 2 / Draco Ancient Flame in Sea 3)
            if Config.AutoRaceV3 then
                local curRace = getCurrentRaceName()
                local lv = getDataVal("Level", 1)
                local beli = getDataVal("Beli", 0)
                if curRace == "Draco" then
                    if detectedRegion == 3 then
                        statusText = "Raced V3: Draco Ancient Flame (Horned Man + Terrorshark)"
                        if tweenTo(CFrame.new(dragonWizardPos + Vector3.new(0, 3, 0))) then
                            pcall(function() CommF_:InvokeServer("DragonWizard", "UpgradeV3") end)
                        end
                    end
                elseif detectedRegion == 2 then
                    if lv < 1000 then
                        statusText = string.format("Raced V3: Need Lv.1000 (%d/1000)", lv)
                    elseif beli < 2000000 then
                        statusText = string.format("Raced V3: Need 2M Beli Ready (%d/2000000)", beli)
                    elseif not raceV3Accepted then
                        statusText = "Raced V3: Talking to Arowe (Diamond Room)"
                        if tweenTo(CFrame.new(arowePos + Vector3.new(0, 3, 0))) then
                            pcall(function() CommF_:InvokeServer("Wenlocktoad", "1") end)
                            pcall(function() CommF_:InvokeServer("Wenlocktoad", "2") end)
                            raceV3Accepted = true
                        end
                    else
                        if curRace == "Human" then
                            local boss = findNearestEnemy("Diamond") or findNearestEnemy("Jeremy") or findNearestEnemy("Fajita") or findNearestEnemy("Orbitus")
                            if boss and boss:FindFirstChild("HumanoidRootPart") then
                                statusText = "Raced V3 (Human): Killing " .. boss.Name
                                if tweenTo(CFrame.new(boss.HumanoidRootPart.Position + Vector3.new(0, Config.FarmHeight, 0))) then
                                    attackTarget(boss)
                                end
                            else
                                statusText = "Raced V3 (Human): Waiting for Diamond/Jeremy/Orbitus"
                            end
                        elseif curRace == "Rabbit" then
                            statusText = "Raced V3 (Rabbit): Collecting 30 Sea 2 Chests"
                            Config.AutoTreasureFruit = true
                        elseif curRace == "Shark" then
                            local sb = workspace:FindFirstChild("SeaBeasts") and workspace.SeaBeasts:FindFirstChildWhichIsA("Model")
                            if sb and sb.PrimaryPart then
                                statusText = "Raced V3 (Shark): Killing Natural Sea Beast"
                                tweenTo(sb.PrimaryPart.CFrame * CFrame.new(0, 35, 0))
                                attackTarget(sb)
                            else
                                statusText = "Raced V3 (Shark): Waiting for Natural Sea Beast"
                            end
                        elseif curRace == "Cyborg" then
                            statusText = "Raced V3 (Cyborg): Handing Physical Fruit to Arowe"
                            if tweenTo(CFrame.new(arowePos + Vector3.new(0, 3, 0))) then
                                local okW, resW = pcall(function() return CommF_:InvokeServer("Wenlocktoad", "3") end)
                                notify("Raced V3", "Arowe: " .. tostring(resW or okW))
                                Config.AutoRaceV3 = false
                                refreshAllToggles()
                            end
                        else
                            statusText = "Raced V3 (" .. curRace .. "): Hunting Sea 2 Players"
                        end
                    end
                end
            else
                raceV3Accepted = false
            end
        end)
        task.wait(0.45)
    end
end)

-- Separate Mouse.Hit / Mouse.Target / Mouse.UnitRay Hook for Fruit Skill Aiming
if type(hookmetamethod) == "function" and not getgenv()._BloxMouseHookedV2 then
    getgenv()._BloxMouseHookedV2 = true
    local mouse = LocalPlayer:GetMouse()
    local oldIndex
    oldIndex = hookmetamethod(game, "__index", function(self, key)
        local aimPos = getgenv()._BloxAimTargetPos
        if aimPos and self == mouse then
            if key == "Hit" or key == "hit" then
                return CFrame.new(aimPos)
            elseif (key == "Target" or key == "target") and getgenv()._BloxAimTargetPart then
                return getgenv()._BloxAimTargetPart
            elseif key == "UnitRay" then
                local cam = workspace.CurrentCamera
                local origin = cam and cam.CFrame.Position or aimPos
                return Ray.new(origin, (aimPos - origin).Unit)
            end
        end
        return oldIndex(self, key)
    end)
end

getgenv()._BloxHubCleanup = function()
    alive = false
    stopAll("Cleaned up")
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    for _, h in pairs(espHighlights) do pcall(function() h:Destroy() end) end
    if ScreenGui then ScreenGui:Destroy() end
end

print("[Bloxfruit Hub] Loaded cleanly! Press RightShift to toggle UI.")
