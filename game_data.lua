-- game_data.lua
-- Central data & config tables for Blox Fruits Auto Farm (All 3 Regions / Seas)

local GameData = {}

-- Region detection by PlaceId
GameData.PlaceToRegion = {
    [2753915549]      = 1, -- First Sea
    [127888232241302] = 1, -- First Sea (localized/instance)
    [4442272183]      = 2, -- Second Sea
    [7449423635]      = 3, -- Third Sea
}

-- Level-based quests across all 3 regions (1 -> Max)
-- RewardMoney: Beli reward on quest turn-in; EstHP: approx mob HP; ReqCount: kills per quest
GameData.Quests = {
    -- REGION 1 (Lv. 1 - 700)
    {Region = 1, Min = 1,    Max = 9,    Mob = "Bandit",             Quest = "BanditQuest1",     Level = 1, RewardMoney = 350,   EstHP = 100,   ReqCount = 5, NPC = Vector3.new(1060, 17, 1547),    Spawn = Vector3.new(1145, 17, 1634)},
    {Region = 1, Min = 10,   Max = 14,   Mob = "Monkey",             Quest = "JungleQuest",      Level = 1, RewardMoney = 800,   EstHP = 250,   ReqCount = 6, NPC = Vector3.new(-1601, 37, 153),    Spawn = Vector3.new(-1448, 67, 11)},
    {Region = 1, Min = 15,   Max = 29,   Mob = "Gorilla",            Quest = "JungleQuest",      Level = 2, RewardMoney = 1200,  EstHP = 450,   ReqCount = 6, NPC = Vector3.new(-1601, 37, 153),    Spawn = Vector3.new(-1142, 40, -515)},
    {Region = 1, Min = 30,   Max = 39,   Mob = "Pirate",             Quest = "BuggyQuest1",      Level = 1, RewardMoney = 3000,  EstHP = 800,   ReqCount = 8, NPC = Vector3.new(-1140, 5, 3829),    Spawn = Vector3.new(-1201, 14, 3915)},
    {Region = 1, Min = 40,   Max = 59,   Mob = "Brute",              Quest = "BuggyQuest1",      Level = 2, RewardMoney = 3500,  EstHP = 1200,  ReqCount = 8, NPC = Vector3.new(-1140, 5, 3829),    Spawn = Vector3.new(-1147, 15, 4305)},
    {Region = 1, Min = 60,   Max = 74,   Mob = "Desert Bandit",      Quest = "DesertQuest",      Level = 1, RewardMoney = 4000,  EstHP = 1800,  ReqCount = 8, NPC = Vector3.new(897, 7, 4388),      Spawn = Vector3.new(924, 7, 4481)},
    {Region = 1, Min = 75,   Max = 89,   Mob = "Desert Officer",     Quest = "DesertQuest",      Level = 2, RewardMoney = 4500,  EstHP = 2400,  ReqCount = 6, NPC = Vector3.new(897, 7, 4388),      Spawn = Vector3.new(1580, 10, 4366)},
    {Region = 1, Min = 90,   Max = 99,   Mob = "Snow Bandit",        Quest = "SnowQuest",        Level = 1, RewardMoney = 5000,  EstHP = 3000,  ReqCount = 7, NPC = Vector3.new(1386, 87, -1298),   Spawn = Vector3.new(1354, 106, -1392)},
    {Region = 1, Min = 100,  Max = 119,  Mob = "Snowman",            Quest = "SnowQuest",        Level = 2, RewardMoney = 5500,  EstHP = 3800,  ReqCount = 8, NPC = Vector3.new(1386, 87, -1298),   Spawn = Vector3.new(1201, 144, -1550)},
    {Region = 1, Min = 120,  Max = 149,  Mob = "Chief Petty Officer",Quest = "MarineQuest2",     Level = 1, RewardMoney = 6000,  EstHP = 4800,  ReqCount = 8, NPC = Vector3.new(-5035, 29, 4324),   Spawn = Vector3.new(-4881, 23, 4273)},
    {Region = 1, Min = 150,  Max = 174,  Mob = "Sky Bandit",         Quest = "SkyQuest",         Level = 1, RewardMoney = 7000,  EstHP = 6000,  ReqCount = 7, NPC = Vector3.new(-4842, 717, -2623), Spawn = Vector3.new(-4955, 295, -2899)},
    {Region = 1, Min = 175,  Max = 189,  Mob = "Dark Master",        Quest = "SkyQuest",         Level = 2, RewardMoney = 7500,  EstHP = 7200,  ReqCount = 8, NPC = Vector3.new(-4842, 717, -2623), Spawn = Vector3.new(-5259, 391, -2229)},
    {Region = 1, Min = 190,  Max = 209,  Mob = "Prisoner",           Quest = "PrisonerQuest",    Level = 1, RewardMoney = 7000,  EstHP = 8200,  ReqCount = 8, NPC = Vector3.new(5308, 2, 474),      Spawn = Vector3.new(5098, 1, 474)},
    {Region = 1, Min = 210,  Max = 249,  Mob = "Dangerous Prisoner", Quest = "PrisonerQuest",    Level = 2, RewardMoney = 7500,  EstHP = 9600,  ReqCount = 8, NPC = Vector3.new(5308, 2, 474),      Spawn = Vector3.new(5432, 1, 691)},
    {Region = 1, Min = 250,  Max = 274,  Mob = "Toga Warrior",       Quest = "ColosseumQuest",   Level = 1, RewardMoney = 7000,  EstHP = 11500, ReqCount = 7, NPC = Vector3.new(-1576, 8, -2985),   Spawn = Vector3.new(-1820, 51, -2743)},
    {Region = 1, Min = 275,  Max = 299,  Mob = "Gladiator",          Quest = "ColosseumQuest",   Level = 2, RewardMoney = 7500,  EstHP = 13500, ReqCount = 8, NPC = Vector3.new(-1576, 8, -2985),   Spawn = Vector3.new(-1292, 56, -3339)},
    {Region = 1, Min = 300,  Max = 324,  Mob = "Military Soldier",   Quest = "MagmaQuest",       Level = 1, RewardMoney = 8250,  EstHP = 15500, ReqCount = 7, NPC = Vector3.new(-5316, 12, 8517),   Spawn = Vector3.new(-5411, 11, 8454)},
    {Region = 1, Min = 325,  Max = 374,  Mob = "Military Spy",       Quest = "MagmaQuest",       Level = 2, RewardMoney = 8500,  EstHP = 18000, ReqCount = 8, NPC = Vector3.new(-5316, 12, 8517),   Spawn = Vector3.new(-5802, 86, 8828)},
    {Region = 1, Min = 375,  Max = 399,  Mob = "Fishman Warrior",    Quest = "FishmanQuest",     Level = 1, RewardMoney = 8750,  EstHP = 21000, ReqCount = 8, NPC = Vector3.new(61123, 19, 1569),   Spawn = Vector3.new(60878, 19, 1543)},
    {Region = 1, Min = 400,  Max = 449,  Mob = "Fishman Commando",   Quest = "FishmanQuest",     Level = 2, RewardMoney = 9000,  EstHP = 24000, ReqCount = 7, NPC = Vector3.new(61123, 19, 1569),   Spawn = Vector3.new(61922, 19, 1493)},
    {Region = 1, Min = 450,  Max = 474,  Mob = "God's Guard",        Quest = "SkyExp1Quest",     Level = 1, RewardMoney = 8750,  EstHP = 27000, ReqCount = 7, NPC = Vector3.new(-4721, 845, -1953), Spawn = Vector3.new(-4710, 846, -1927)},
    {Region = 1, Min = 475,  Max = 524,  Mob = "Shanda",             Quest = "SkyExp1Quest",     Level = 2, RewardMoney = 9000,  EstHP = 30000, ReqCount = 9, NPC = Vector3.new(-7861, 5545, -380), Spawn = Vector3.new(-7678, 5567, -497)},
    {Region = 1, Min = 525,  Max = 549,  Mob = "Royal Squad",        Quest = "SkyExp2Quest",     Level = 1, RewardMoney = 9500,  EstHP = 34000, ReqCount = 8, NPC = Vector3.new(-7903, 5636, -1412),Spawn = Vector3.new(-7624, 5638, -1465)},
    {Region = 1, Min = 550,  Max = 624,  Mob = "Royal Soldier",      Quest = "SkyExp2Quest",     Level = 2, RewardMoney = 9750,  EstHP = 38000, ReqCount = 8, NPC = Vector3.new(-7903, 5636, -1412),Spawn = Vector3.new(-7836, 5645, -1790)},
    {Region = 1, Min = 625,  Max = 649,  Mob = "Galley Pirate",      Quest = "FountainQuest",    Level = 1, RewardMoney = 10000, EstHP = 43000, ReqCount = 8, NPC = Vector3.new(5255, 39, 4050),    Spawn = Vector3.new(5551, 78, 3930)},
    {Region = 1, Min = 650,  Max = 699,  Mob = "Galley Captain",     Quest = "FountainQuest",    Level = 2, RewardMoney = 10000, EstHP = 48000, ReqCount = 9, NPC = Vector3.new(5255, 39, 4050),    Spawn = Vector3.new(5441, 78, 4950)},

    -- REGION 2 (Lv. 700 - 1499)
    {Region = 2, Min = 700,  Max = 724,  Mob = "Raider",             Quest = "Area1Quest",       Level = 1, RewardMoney = 10250, EstHP = 52000, ReqCount = 8, NPC = Vector3.new(-427, 73, 1835),    Spawn = Vector3.new(-737, 39, 2392)},
    {Region = 2, Min = 725,  Max = 774,  Mob = "Mercenary",          Quest = "Area1Quest",       Level = 2, RewardMoney = 10500, EstHP = 56000, ReqCount = 8, NPC = Vector3.new(-427, 73, 1835),    Spawn = Vector3.new(-973, 95, 1836)},
    {Region = 2, Min = 775,  Max = 799,  Mob = "Swan Pirate",        Quest = "Area2Quest",       Level = 1, RewardMoney = 10750, EstHP = 60000, ReqCount = 8, NPC = Vector3.new(635, 73, 917),      Spawn = Vector3.new(970, 142, 1217)},
    {Region = 2, Min = 800,  Max = 874,  Mob = "Factory Staff",      Quest = "Area2Quest",       Level = 2, RewardMoney = 11000, EstHP = 65000, ReqCount = 8, NPC = Vector3.new(635, 73, 917),      Spawn = Vector3.new(295, 73, -55)},
    {Region = 2, Min = 875,  Max = 899,  Mob = "Marine Lieutenant",  Quest = "MarineQuest3",     Level = 1, RewardMoney = 11250, EstHP = 70000, ReqCount = 8, NPC = Vector3.new(-2440, 73, -3217),  Spawn = Vector3.new(-2806, 73, -3038)},
    {Region = 2, Min = 900,  Max = 949,  Mob = "Marine Captain",     Quest = "MarineQuest3",     Level = 2, RewardMoney = 11500, EstHP = 75000, ReqCount = 9, NPC = Vector3.new(-2440, 73, -3217),  Spawn = Vector3.new(-1869, 73, -3320)},
    {Region = 2, Min = 950,  Max = 974,  Mob = "Zombie",             Quest = "ZombieQuest",      Level = 1, RewardMoney = 11750, EstHP = 80000, ReqCount = 8, NPC = Vector3.new(-5494, 48, -794),   Spawn = Vector3.new(-5634, 126, -697)},
    {Region = 2, Min = 975,  Max = 999,  Mob = "Vampire",            Quest = "ZombieQuest",      Level = 2, RewardMoney = 12000, EstHP = 85000, ReqCount = 8, NPC = Vector3.new(-5494, 48, -794),   Spawn = Vector3.new(-6030, 6, -1313)},
    {Region = 2, Min = 1000, Max = 1049, Mob = "Snow Trooper",       Quest = "SnowMountainQuest",Level = 1, RewardMoney = 12250, EstHP = 90000, ReqCount = 8, NPC = Vector3.new(607, 401, -5371),   Spawn = Vector3.new(535, 401, -5329)},
    {Region = 2, Min = 1050, Max = 1099, Mob = "Winter Warrior",     Quest = "SnowMountainQuest",Level = 2, RewardMoney = 12500, EstHP = 96000, ReqCount = 9, NPC = Vector3.new(607, 401, -5371),   Spawn = Vector3.new(1223, 454, -5170)},
    {Region = 2, Min = 1100, Max = 1124, Mob = "Lab Subordinate",    Quest = "IceSideQuest",     Level = 1, RewardMoney = 12250, EstHP = 102000,ReqCount = 8, NPC = Vector3.new(-6061, 15, -4902),  Spawn = Vector3.new(-5769, 37, -4468)},
    {Region = 2, Min = 1125, Max = 1174, Mob = "Horned Warrior",     Quest = "IceSideQuest",     Level = 2, RewardMoney = 12500, EstHP = 108000,ReqCount = 9, NPC = Vector3.new(-6061, 15, -4902),  Spawn = Vector3.new(-6400, 24, -5818)},
    {Region = 2, Min = 1175, Max = 1199, Mob = "Magma Ninja",        Quest = "FireSideQuest",    Level = 1, RewardMoney = 12250, EstHP = 114000,ReqCount = 8, NPC = Vector3.new(-5429, 15, -5297),  Spawn = Vector3.new(-5496, 58, -5929)},
    {Region = 2, Min = 1200, Max = 1249, Mob = "Lava Pirate",        Quest = "FireSideQuest",    Level = 2, RewardMoney = 12500, EstHP = 120000,ReqCount = 8, NPC = Vector3.new(-5429, 15, -5297),  Spawn = Vector3.new(-5169, 34, -4669)},
    {Region = 2, Min = 1250, Max = 1274, Mob = "Ship Deckhand",      Quest = "ShipQuest1",       Level = 1, RewardMoney = 12250, EstHP = 126000,ReqCount = 8, NPC = Vector3.new(1040, 125, 32911),  Spawn = Vector3.new(1185, 125, 32979)},
    {Region = 2, Min = 1275, Max = 1299, Mob = "Ship Engineer",      Quest = "ShipQuest1",       Level = 2, RewardMoney = 12500, EstHP = 132000,ReqCount = 8, NPC = Vector3.new(1040, 125, 32911),  Spawn = Vector3.new(916, 44, 32970)},
    {Region = 2, Min = 1300, Max = 1324, Mob = "Ship Steward",       Quest = "ShipQuest2",       Level = 1, RewardMoney = 12250, EstHP = 138000,ReqCount = 8, NPC = Vector3.new(971, 125, 33245),   Spawn = Vector3.new(915, 129, 33436)},
    {Region = 2, Min = 1325, Max = 1349, Mob = "Ship Officer",       Quest = "ShipQuest2",       Level = 2, RewardMoney = 12500, EstHP = 145000,ReqCount = 8, NPC = Vector3.new(971, 125, 33245),   Spawn = Vector3.new(916, 181, 33335)},
    {Region = 2, Min = 1350, Max = 1374, Mob = "Arctic Warrior",     Quest = "FrostQuest",       Level = 1, RewardMoney = 12250, EstHP = 152000,ReqCount = 8, NPC = Vector3.new(5668, 28, -6484),   Spawn = Vector3.new(5995, 57, -6183)},
    {Region = 2, Min = 1375, Max = 1424, Mob = "Snow Lurker",        Quest = "FrostQuest",       Level = 2, RewardMoney = 12500, EstHP = 160000,ReqCount = 8, NPC = Vector3.new(5668, 28, -6484),   Spawn = Vector3.new(5518, 60, -6828)},
    {Region = 2, Min = 1425, Max = 1449, Mob = "Sea Soldier",        Quest = "ForgottenQuest",   Level = 1, RewardMoney = 12250, EstHP = 168000,ReqCount = 8, NPC = Vector3.new(-3054, 236, -10147),Spawn = Vector3.new(-3028, 65, -9777)},
    {Region = 2, Min = 1450, Max = 1499, Mob = "Water Fighter",      Quest = "ForgottenQuest",   Level = 2, RewardMoney = 12500, EstHP = 176000,ReqCount = 8, NPC = Vector3.new(-3054, 236, -10147),Spawn = Vector3.new(-3262, 298, -10552)},

    -- REGION 3 (Lv. 1500 - Max)
    {Region = 3, Min = 1500, Max = 1524, Mob = "Pirate Millionaire", Quest = "PiratePortQuest",  Level = 1, NPC = Vector3.new(-290, 44, 5580),    Spawn = Vector3.new(-373, 75, 5550)},
    {Region = 3, Min = 1525, Max = 1574, Mob = "Pistol Billionaire", Quest = "PiratePortQuest",  Level = 2, NPC = Vector3.new(-290, 44, 5580),    Spawn = Vector3.new(-187, 86, 6013)},
    {Region = 3, Min = 1575, Max = 1599, Mob = "Dragon Crew Warrior",Quest = "AmazonQuest",      Level = 1, NPC = Vector3.new(5833, 52, -1103),   Spawn = Vector3.new(6241, 52, -1243)},
    {Region = 3, Min = 1600, Max = 1624, Mob = "Dragon Crew Archer", Quest = "AmazonQuest",      Level = 2, NPC = Vector3.new(5833, 52, -1103),   Spawn = Vector3.new(6619, 441, 446)},
    {Region = 3, Min = 1625, Max = 1649, Mob = "Female Islander",    Quest = "AmazonQuest2",     Level = 1, NPC = Vector3.new(5446, 602, 751),    Spawn = Vector3.new(5308, 819, 1047)},
    {Region = 3, Min = 1650, Max = 1699, Mob = "Giant Islander",     Quest = "AmazonQuest2",     Level = 2, NPC = Vector3.new(5446, 602, 751),    Spawn = Vector3.new(4530, 656, -131)},
    {Region = 3, Min = 1700, Max = 1724, Mob = "Marine Commodore",   Quest = "MarineTreeIsland", Level = 1, NPC = Vector3.new(2180, 29, -6737),   Spawn = Vector3.new(2490, 190, -7160)},
    {Region = 3, Min = 1725, Max = 1774, Mob = "Marine Rear Admiral",Quest = "MarineTreeIsland", Level = 2, NPC = Vector3.new(2180, 29, -6737),   Spawn = Vector3.new(3588, 229, -7085)},
    {Region = 3, Min = 1775, Max = 1799, Mob = "Fishman Raider",     Quest = "DeepForestIsland3",Level = 1, NPC = Vector3.new(-10583, 332, -8757),Spawn = Vector3.new(-10407, 331, -8368)},
    {Region = 3, Min = 1800, Max = 1824, Mob = "Fishman Captain",    Quest = "DeepForestIsland3",Level = 2, NPC = Vector3.new(-10583, 332, -8757),Spawn = Vector3.new(-10993, 331, -8940)},
    {Region = 3, Min = 1825, Max = 1849, Mob = "Forest Pirate",      Quest = "DeepForestIsland", Level = 1, NPC = Vector3.new(-13232, 332, -7626),Spawn = Vector3.new(-13486, 400, -7770)},
    {Region = 3, Min = 1850, Max = 1899, Mob = "Mythological Pirate",Quest = "DeepForestIsland", Level = 2, NPC = Vector3.new(-13232, 332, -7626),Spawn = Vector3.new(-13508, 582, -6985)},
    {Region = 3, Min = 1900, Max = 1924, Mob = "Jungle Pirate",      Quest = "DeepForestIsland2",Level = 1, NPC = Vector3.new(-12682, 391, -9901),Spawn = Vector3.new(-12266, 331, -10498)},
    {Region = 3, Min = 1925, Max = 1974, Mob = "Musketeer Pirate",   Quest = "DeepForestIsland2",Level = 2, NPC = Vector3.new(-12682, 391, -9901),Spawn = Vector3.new(-13457, 391, -9859)},
    {Region = 3, Min = 1975, Max = 1999, Mob = "Reborn Skeleton",    Quest = "HauntedQuest1",    Level = 1, NPC = Vector3.new(-9480, 142, 5564),  Spawn = Vector3.new(-8763, 165, 6159)},
    {Region = 3, Min = 2000, Max = 2024, Mob = "Living Zombie",      Quest = "HauntedQuest1",    Level = 2, NPC = Vector3.new(-9480, 142, 5564),  Spawn = Vector3.new(-10144, 138, 5855)},
    {Region = 3, Min = 2025, Max = 2049, Mob = "Demonic Soul",       Quest = "HauntedQuest2",    Level = 1, NPC = Vector3.new(-9515, 172, 6078),  Spawn = Vector3.new(-9505, 172, 6158)},
    {Region = 3, Min = 2050, Max = 2074, Mob = "Posessed Mummy",     Quest = "HauntedQuest2",    Level = 2, NPC = Vector3.new(-9515, 172, 6078),  Spawn = Vector3.new(-9582, 6, 6205)},
    {Region = 3, Min = 2075, Max = 2099, Mob = "Peanut Scout",       Quest = "NutsIslandQuest",  Level = 1, NPC = Vector3.new(-2104, 38, -10194), Spawn = Vector3.new(-2143, 47, -10029)},
    {Region = 3, Min = 2100, Max = 2124, Mob = "Peanut President",   Quest = "NutsIslandQuest",  Level = 2, NPC = Vector3.new(-2104, 38, -10194), Spawn = Vector3.new(-1859, 38, -10422)},
    {Region = 3, Min = 2125, Max = 2149, Mob = "Ice Cream Chef",     Quest = "IceCreamIslandQuest",Level = 1, NPC = Vector3.new(-819, 65, -10965), Spawn = Vector3.new(-872, 65, -10919)},
    {Region = 3, Min = 2150, Max = 2199, Mob = "Ice Cream Commander",Quest = "IceCreamIslandQuest",Level = 2, NPC = Vector3.new(-819, 65, -10965), Spawn = Vector3.new(-558, 112, -11290)},
    {Region = 3, Min = 2200, Max = 2224, Mob = "Cookie Crafter",     Quest = "CakeQuest1",       Level = 1, NPC = Vector3.new(-2021, 37, -12028), Spawn = Vector3.new(-2374, 37, -12125)},
    {Region = 3, Min = 2225, Max = 2249, Mob = "Cake Guard",         Quest = "CakeQuest1",       Level = 2, NPC = Vector3.new(-2021, 37, -12028), Spawn = Vector3.new(-1598, 43, -12244)},
    {Region = 3, Min = 2250, Max = 2274, Mob = "Baking Staff",       Quest = "CakeQuest2",       Level = 1, NPC = Vector3.new(-1927, 37, -12842), Spawn = Vector3.new(-1887, 77, -12998)},
    {Region = 3, Min = 2275, Max = 2299, Mob = "Head Baker",         Quest = "CakeQuest2",       Level = 2, NPC = Vector3.new(-1927, 37, -12842), Spawn = Vector3.new(-2216, 82, -12860)},
    {Region = 3, Min = 2300, Max = 2324, Mob = "Cocoa Warrior",      Quest = "ChocQuest1",       Level = 1, NPC = Vector3.new(233, 24, -12200),   Spawn = Vector3.new(-21, 80, -12352)},
    {Region = 3, Min = 2325, Max = 2349, Mob = "Chocolate Bar Battler",Quest = "ChocQuest1",     Level = 2, NPC = Vector3.new(233, 24, -12200),   Spawn = Vector3.new(647, 42, -12401)},
    {Region = 3, Min = 2350, Max = 2374, Mob = "Sweet Thief",        Quest = "ChocQuest2",       Level = 1, NPC = Vector3.new(150, 24, -12774),   Spawn = Vector3.new(165, 76, -12600)},
    {Region = 3, Min = 2375, Max = 2399, Mob = "Candy Rebel",        Quest = "ChocQuest2",       Level = 2, NPC = Vector3.new(150, 24, -12774),   Spawn = Vector3.new(134, 77, -12876)},
    {Region = 3, Min = 2400, Max = 2424, Mob = "Candy Pirate",       Quest = "CandyQuest1",      Level = 1, NPC = Vector3.new(-1150, 20, -14446), Spawn = Vector3.new(-1310, 20, -14495)},
    {Region = 3, Min = 2425, Max = 2449, Mob = "Snow Demon",         Quest = "CandyQuest1",      Level = 2, NPC = Vector3.new(-1150, 20, -14446), Spawn = Vector3.new(-880, 20, -14500)},
    {Region = 3, Min = 2450, Max = 2474, Mob = "Isle Outlaw",        Quest = "TikiQuest1",       Level = 1, NPC = Vector3.new(-16547, 55, -173),  Spawn = Vector3.new(-16479, 226, -300)},
    {Region = 3, Min = 2475, Max = 2499, Mob = "Island Boy",         Quest = "TikiQuest1",       Level = 2, NPC = Vector3.new(-16547, 55, -173),  Spawn = Vector3.new(-16849, 192, -150)},
    {Region = 3, Min = 2500, Max = 2524, Mob = "Sun-kissed Warrior", Quest = "TikiQuest2",       Level = 1, NPC = Vector3.new(-16539, 55, 1051),  Spawn = Vector3.new(-16347, 64, 984)},
    {Region = 3, Min = 2525, Max = 2549, Mob = "Isle Champion",      Quest = "TikiQuest2",       Level = 2, NPC = Vector3.new(-16539, 55, 1051),  Spawn = Vector3.new(-16602, 130, 1087)},
    {Region = 3, Min = 2550, Max = 9999, Mob = "Serpent Hunter",     Quest = "TikiQuest3",       Level = 1, NPC = Vector3.new(-16665, 105, 1579), Spawn = Vector3.new(-16650, 105, 1450)},
}

-- Bosses per region (RewardMoney, EstGold, SafeDist, Cooldown)
GameData.Bosses = {
    {Region = 1, Name = "The Gorilla King", Mob = "The Gorilla King", RewardMoney = 15000, EstGold = 0,   SafeDist = 14, Cooldown = 600, Spawn = Vector3.new(-1128, 40, -451)},
    {Region = 1, Name = "Bobby",            Mob = "Bobby",            RewardMoney = 18000, EstGold = 0,   SafeDist = 14, Cooldown = 600, Spawn = Vector3.new(-1131, 14, 4380)},
    {Region = 1, Name = "Yeti",             Mob = "Yeti",             RewardMoney = 20000, EstGold = 0,   SafeDist = 15, Cooldown = 600, Spawn = Vector3.new(1218, 138, -1488)},
    {Region = 1, Name = "Mob Leader",       Mob = "Mob Leader",       RewardMoney = 22000, EstGold = 0,   SafeDist = 15, Cooldown = 600, Spawn = Vector3.new(-2848, 7, 5342)},
    {Region = 1, Name = "Vice Admiral",     Mob = "Vice Admiral",     RewardMoney = 25000, EstGold = 0,   SafeDist = 15, Cooldown = 600, Spawn = Vector3.new(-5006, 29, 4324)},
    {Region = 1, Name = "Warden",           Mob = "Warden",           RewardMoney = 27000, EstGold = 0,   SafeDist = 15, Cooldown = 600, Spawn = Vector3.new(5278, 2, 944)},
    {Region = 1, Name = "Chief Warden",     Mob = "Chief Warden",     RewardMoney = 30000, EstGold = 0,   SafeDist = 15, Cooldown = 600, Spawn = Vector3.new(5206, 2, 814)},
    {Region = 1, Name = "Swan",             Mob = "Swan",             RewardMoney = 32000, EstGold = 0,   SafeDist = 15, Cooldown = 600, Spawn = Vector3.new(5230, 4, 749)},
    {Region = 1, Name = "Magma Admiral",    Mob = "Magma Admiral",    RewardMoney = 35000, EstGold = 0,   SafeDist = 16, Cooldown = 600, Spawn = Vector3.new(-5530, 12, 8867)},
    {Region = 1, Name = "Fishman Lord",     Mob = "Fishman Lord",     RewardMoney = 38000, EstGold = 0,   SafeDist = 16, Cooldown = 600, Spawn = Vector3.new(61351, 31, 1113)},
    {Region = 1, Name = "Wysper",           Mob = "Wysper",           RewardMoney = 40000, EstGold = 0,   SafeDist = 16, Cooldown = 600, Spawn = Vector3.new(-7925, 5545, -636)},
    {Region = 1, Name = "Thunder God",      Mob = "Thunder God",      RewardMoney = 42000, EstGold = 0,   SafeDist = 16, Cooldown = 600, Spawn = Vector3.new(-7917, 5616, -2277)},
    {Region = 1, Name = "Cyborg",           Mob = "Cyborg",           RewardMoney = 45000, EstGold = 0,   SafeDist = 16, Cooldown = 600, Spawn = Vector3.new(6094, 73, 3825)},

    {Region = 2, Name = "Diamond",          Mob = "Diamond",          RewardMoney = 50000, EstGold = 50,  SafeDist = 16, Cooldown = 600, Spawn = Vector3.new(-1736, 198, -236)},
    {Region = 2, Name = "Jeremy",           Mob = "Jeremy",           RewardMoney = 52000, EstGold = 50,  SafeDist = 16, Cooldown = 600, Spawn = Vector3.new(2316, 449, 787)},
    {Region = 2, Name = "Fajita",           Mob = "Fajita",           RewardMoney = 55000, EstGold = 60,  SafeDist = 16, Cooldown = 600, Spawn = Vector3.new(-2085, 73, -4208)},
    {Region = 2, Name = "Don Swan",         Mob = "Don Swan",         RewardMoney = 60000, EstGold = 150, SafeDist = 18, Cooldown = 1200,Spawn = Vector3.new(2288, 15, 863)},
    {Region = 2, Name = "Smoke Admiral",    Mob = "Smoke Admiral",    RewardMoney = 58000, EstGold = 75,  SafeDist = 16, Cooldown = 600, Spawn = Vector3.new(-5078, 24, -5352)},
    {Region = 2, Name = "Awakened Ice Admiral", Mob = "Awakened Ice Admiral", RewardMoney = 62000, EstGold = 100, SafeDist = 18, Cooldown = 600, Spawn = Vector3.new(6473, 297, -6944)},
    {Region = 2, Name = "Tide Keeper",      Mob = "Tide Keeper",      RewardMoney = 65000, EstGold = 125, SafeDist = 18, Cooldown = 600, Spawn = Vector3.new(-3711, 77, -11469)},

    {Region = 3, Name = "Stone",            Mob = "Stone",            RewardMoney = 70000, EstGold = 100, SafeDist = 16, Cooldown = 600, Spawn = Vector3.new(-1049, 40, 6791)},
    {Region = 3, Name = "Island Empress",   Mob = "Island Empress",   RewardMoney = 75000, EstGold = 120, SafeDist = 18, Cooldown = 600, Spawn = Vector3.new(5713, 601, 202)},
    {Region = 3, Name = "Kilo Admiral",     Mob = "Kilo Admiral",     RewardMoney = 78000, EstGold = 120, SafeDist = 18, Cooldown = 600, Spawn = Vector3.new(2889, 424, -7233)},
    {Region = 3, Name = "Captain Elephant", Mob = "Captain Elephant", RewardMoney = 82000, EstGold = 140, SafeDist = 18, Cooldown = 600, Spawn = Vector3.new(-13393, 319, -8423)},
    {Region = 3, Name = "Beautiful Pirate", Mob = "Beautiful Pirate", RewardMoney = 85000, EstGold = 150, SafeDist = 18, Cooldown = 600, Spawn = Vector3.new(5241, 23, 129)},
    {Region = 3, Name = "Cake Queen",       Mob = "Cake Queen",       RewardMoney = 90000, EstGold = 180, SafeDist = 20, Cooldown = 600, Spawn = Vector3.new(-678, 381, -11114)},
    {Region = 3, Name = "Longma",           Mob = "Longma",           RewardMoney = 95000, EstGold = 200, SafeDist = 20, Cooldown = 600, Spawn = Vector3.new(-10218, 332, -9444)},
}

-- Story progression gates (Region 1 -> 2, Region 2 -> 3)
GameData.StoryGates = {
    Region2Unlock = {
        RequiredLevel = 700,
        FromRegion = 1,
        DetectivePos = Vector3.new(-5245, 38, 860),
        IceDoorPos   = Vector3.new(1347, 37, -1325),
        IceBoss      = "Ice Admiral",
        CaptainPos   = Vector3.new(-1168, 8, 1730),
        CommArgs     = {
            {"DressrosaQuestProgress", "Detective"},
            {"DressrosaQuestProgress", "Dressrosa"},
            {"TravelDressrosa"},
        }
    },
    Region3Unlock = {
        RequiredLevel = 1500,
        FromRegion = 2,
        BartiloPos   = Vector3.new(-456, 73, 299),
        KingRedHead  = Vector3.new(-1927, 13, 1738),
        RipIndraBoss = "rip_indra",
        CaptainPos   = Vector3.new(-1168, 8, 1730),
        CommArgs     = {
            {"ZQuestProgress", "Check"},
            {"ZQuestProgress", "Begin"},
            {"TravelZou"},
        }
    }
}

-- Hidden / secret quests (used by Progression -> Auto-Quest Runner)
GameData.HiddenQuests = {
    {Name = "Saber Expert (Shanks)", Region = 1, Mob = "Saber Expert",     NPC = Vector3.new(-1402, 29, 8),      Remote = {"ProQuestProgress", "GetPlate"}},
    {Name = "Bartilo Quest",         Region = 2, Mob = "Swan Pirate",      NPC = Vector3.new(-456, 73, 299),   Remote = {"BartiloQuestProgress", "Bartilo"}},
    {Name = "Citizen Quest",         Region = 3, Mob = "Forest Pirate",    NPC = Vector3.new(-12443, 332, -7673), Remote = {"CitizenQuestProgress", "Citizen"}},
    {Name = "Rainbow Haki",          Region = 3, Mob = "Stone",            NPC = Vector3.new(-11892, 930, -8760), Remote = {"HornedMan", "Bet"}},
    {Name = "Tushita / Holy Torch",  Region = 3, Mob = "Longma",           NPC = Vector3.new(5713, 601, 202),  Remote = {"TushitaQuest", "Check"}},
    {Name = "Yama (30 Elite Hunters)",Region = 3, Mob = "Diablo",          NPC = Vector3.new(-5418, 314, -2823), Remote = {"EliteHunter"}},
}

-- Islands / Teleports grouped by Region
GameData.Islands = {
    [1] = {
        {Name = "Starter Pirate",  Pos = Vector3.new(1071, 16, 1426)},
        {Name = "Starter Marine",  Pos = Vector3.new(-2573, 7, 2046)},
        {Name = "Jungle",          Pos = Vector3.new(-1249, 11, 341)},
        {Name = "Pirate Village",  Pos = Vector3.new(-1122, 4, 3855)},
        {Name = "Desert",          Pos = Vector3.new(1094, 6, 4192)},
        {Name = "Frozen Village",  Pos = Vector3.new(1198, 27, -1211)},
        {Name = "Marine Fortress", Pos = Vector3.new(-4505, 20, 4260)},
        {Name = "Skylands",        Pos = Vector3.new(-4970, 717, -2622)},
        {Name = "Prison",          Pos = Vector3.new(4854, 5, 740)},
        {Name = "Colosseum",       Pos = Vector3.new(-1428, 7, -3014)},
        {Name = "Magma Village",   Pos = Vector3.new(-5231, 8, 8467)},
        {Name = "Underwater City", Pos = Vector3.new(61163, 11, 1819)},
        {Name = "Upper Skylands",  Pos = Vector3.new(-7894, 5547, -380)},
        {Name = "Fountain City",   Pos = Vector3.new(5132, 4, 4037)},
    },
    [2] = {
        {Name = "Kingdom of Rose (Cafe)", Pos = Vector3.new(-388, 73, 297)},
        {Name = "Green Zone",      Pos = Vector3.new(-2448, 73, -3210)},
        {Name = "Graveyard",       Pos = Vector3.new(-5411, 48, -721)},
        {Name = "Snow Mountain",   Pos = Vector3.new(609, 401, -5372)},
        {Name = "Hot and Cold",    Pos = Vector3.new(-5924, 15, -5096)},
        {Name = "Cursed Ship",     Pos = Vector3.new(923, 125, 32852)},
        {Name = "Ice Castle",      Pos = Vector3.new(6148, 294, -6741)},
        {Name = "Forgotten Island",Pos = Vector3.new(-3032, 317, -10075)},
        {Name = "Dark Arena",      Pos = Vector3.new(3780, 22, -3498)},
    },
    [3] = {
        {Name = "Port Town",       Pos = Vector3.new(-290, 6, 5343)},
        {Name = "Hydra Island",    Pos = Vector3.new(5228, 604, 345)},
        {Name = "Great Tree",      Pos = Vector3.new(2681, 1682, -7190)},
        {Name = "Floating Turtle", Pos = Vector3.new(-13274, 532, -7579)},
        {Name = "Castle on the Sea",Pos = Vector3.new(-5074, 314, -2991)},
        {Name = "Haunted Castle",  Pos = Vector3.new(-9515, 164, 5786)},
        {Name = "Peanut Island",   Pos = Vector3.new(-2062, 50, -10232)},
        {Name = "Ice Cream Island",Pos = Vector3.new(-902, 79, -10988)},
        {Name = "Cake Island",     Pos = Vector3.new(-1884, 19, -11666)},
        {Name = "Chocolate Island",Pos = Vector3.new(209, 24, -12194)},
        {Name = "Candy Cane",      Pos = Vector3.new(-1150, 20, -14446)},
        {Name = "Tiki Outpost",    Pos = Vector3.new(-16220, 9, 439)},
        {Name = "Temple of Time",  Pos = Vector3.new(28286, 14896, 102)},
    }
}

-- Raids & Dungeons
GameData.Raids = {
    Chips = {"Flame", "Ice", "Quake", "Light", "Dark", "Spider", "Rumble", "Magma", "Buddha", "Sand", "Phoenix", "Dough"},
    LabButtonPos = Vector3.new(-6438, 250, -4501), -- Region 2 Hot & Cold Lab
    CastleButtonPos = Vector3.new(-5017, 314, -2823), -- Region 3 Castle on the Sea
    DungeonEntrancePos = Vector3.new(-16220, 9, 439), -- Region 3 Dungeon/Tiki
}

-- World Events (Region 3)
GameData.WorldEvents = {
    WorldBosses = {"rip_indra True Form", "Dough King", "Cake Prince", "Soul Reaper", "Tyrant of the Skies"},
    SeaCreatures = {"SeaBeast", "Terrorshark", "Piranha", "Shark", "Fish Crew Member"},
    SeaZonePos = Vector3.new(-18000, 15, 2000),
    InteractiveObjects = {"Chest1", "Chest2", "Chest3", "DiamondChest", "Flower1", "Flower2", "Flower3", "Berry"},
    RareIslandName = "Mirage Island",
    RarePieceNames = {"BlueGear", "Gear", "MirageChest", "MysticPart"},
}

-- Race Stage 4 (V4) Trial Routines (Config-driven: fill in exact coordinates/sequences per race)
-- Step types supported by generic driver: "MoveTo", "Interact", "AttackNearest", "Wait", "TouchPart"
GameData.RaceTrials = {
    Human = {
        Description = "Defeat the trial boss inside the Human Trial room.",
        Steps = {
            {Type = "Wait", Duration = 1.0},
            {Type = "AttackNearest", Target = "TrialBoss", Timeout = 45},
        }
    },
    Rabbit = {
        Description = "Navigate the maze to the exit door.",
        Steps = {
            {Type = "Wait", Duration = 1.0},
            {Type = "TouchPart", Target = "FinishDoor", Timeout = 45},
        }
    },
    Shark = {
        Description = "Defeat the Sea Beast in the Shark Trial arena.",
        Steps = {
            {Type = "Wait", Duration = 1.0},
            {Type = "AttackNearest", Target = "SeaBeast", Timeout = 45},
        }
    },
    Angel = {
        Description = "Climb the cloud parkour to the top orb.",
        Steps = {
            {Type = "Wait", Duration = 1.0},
            {Type = "TouchPart", Target = "CloudOrb", Timeout = 45},
        }
    },
    Cyborg = {
        Description = "Dodge falling bombs until the timer finishes.",
        Steps = {
            {Type = "MoveTo", Target = Vector3.new(28650, 14920, 100)},
            {Type = "Wait", Duration = 30},
        }
    },
    Ghoul = {
        Description = "Defeat waves of enemies in the Ghoul Trial.",
        Steps = {
            {Type = "Wait", Duration = 1.0},
            {Type = "AttackNearest", Target = "TrialEnemy", Timeout = 45},
        }
    },
    Draco = {
        Description = "Complete the Draco Trial flame lantern sequence.",
        Steps = {
            {Type = "Wait", Duration = 1.0},
            {Type = "Interact", Target = "DragonLantern", Timeout = 45},
        }
    },
}

-- Configurable reward remotes for Misc tab
GameData.RewardRemotes = {
    {Remote = "CommF_", Args = {"Cousin", "Check"}},
    {Remote = "CommF_", Args = {"ClaimDailyReward"}},
    {Remote = "CommF_", Args = {"ClaimEventReward"}},
}

-- Fighting style & item unlock definitions
GameData.StyleUnlocks = {
    Superhuman = {
        RequiredStyles = {
            {Name = "Dark Step",     BuyArg = {"BuyBlackLeg"},      TargetMastery = 300},
            {Name = "Electric",      BuyArg = {"BuyElectro"},       TargetMastery = 300},
            {Name = "Water Kung Fu", BuyArg = {"BuyFishmanKarate"}, TargetMastery = 300},
            {Name = "Dragon Breath", BuyArg = {"BlackbeardReward", "DragonClaw", "2"}, TargetMastery = 300},
        },
        FinalBuyArg = {"BuySuperhuman"},
        NPC = Vector3.new(1375, 247, -5187),
    },
    DeathStep     = {BuyArg = {"BuyDeathStep"},     NPC = Vector3.new(6350, 297, -6788)},
    Sharkman      = {BuyArg = {"BuySharkmanKarate"},NPC = Vector3.new(-2604, 239, -10891)},
    ElectricClaw  = {BuyArg = {"BuyElectricClaw"},  NPC = Vector3.new(-10371, 331, -10131)},
    DragonTalon   = {BuyArg = {"BuyDragonTalon"},   NPC = Vector3.new(5662, 1211, 865)},
}

GameData.ItemUnlocks = {
    Saber      = {Region = 1, Boss = "Saber Expert",     Spawn = Vector3.new(-1402, 29, 8)},
    Pole       = {Region = 1, Boss = "Thunder God",      Spawn = Vector3.new(-7917, 5616, -2277)},
    Wando      = {Region = 2, Dealer = "Legendary Sword Dealer", BuyArg = {"LegendarySwordDealer", "1"}},
    Rengoku    = {Region = 2, Boss = "Awakened Ice Admiral", Spawn = Vector3.new(6473, 297, -6944)},
    Tushita    = {Region = 3, Boss = "Longma",           Spawn = Vector3.new(-10218, 332, -9444)},
    CDK        = {Region = 3, Remote = {"CDKQuest", "Progress", "Good"}},
    SoulGuitar = {Region = 3, Remote = {"soulGuitarPuzzle", "Check"}},
}

GameData.FruitTiers = {
    Good  = {"Kitsune", "Dragon", "Leopard", "Dough", "Venom", "Spirit", "Control", "T-Rex", "Mammoth", "Buddha", "Portal", "Rumble", "Magma", "Light"},
    Trash = {"Rocket", "Spin", "Chop", "Spring", "Bomb", "Smoke", "Spike"},
}

GameData.SeaEventsData = {
    HauntedCastleNPC = Vector3.new(-9515, 164, 5786),
    BoneMobNames     = {"Reborn Skeleton", "Living Zombie", "Demonic Soul", "Posessed Mummy"},
    EliteHunters     = {"Deandre", "Urban", "Diablo"},
    EliteNPC         = Vector3.new(-5418, 314, -2823),
    CakePrinceBoss   = "Cake Prince",
    DoughKingBoss    = "Dough King",
    RipIndraBoss     = "rip_indra True Form",
    FactoryCore      = "Core",
    FactoryPos       = Vector3.new(448, 199, -441),
    LeviathanName    = "Leviathan",
    LeviathanHeart   = "LeviathanHeart",
    LawBoss          = "Order",
    LawRoomPos       = Vector3.new(-5561, 313, -2966),
}

return GameData
