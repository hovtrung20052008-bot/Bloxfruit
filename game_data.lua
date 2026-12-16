-- game_data.lua
-- Clean reference data for Blox Fruits (Seas 1, 2, 3)

local GameData = {}

GameData.PlaceToRegion = {
    [2753915549]      = 1,
    [127888232241302] = 1,
    [4442272183]      = 2,
    [79091703265657]  = 2,
    [7449423635]      = 3,
}

GameData.Quests = {
    -- Sea 1 (Lv. 1 - 699)
    {Region = 1, Min = 1,    Max = 9,    Mob = "Bandit",              Quest = "BanditQuest1",      Level = 1, NPC = Vector3.new(1060, 17, 1547),    Spawn = Vector3.new(1145, 17, 1634)},
    {Region = 1, Min = 10,   Max = 14,   Mob = "Monkey",              Quest = "JungleQuest",       Level = 1, NPC = Vector3.new(-1601, 37, 153),    Spawn = Vector3.new(-1448, 67, 11)},
    {Region = 1, Min = 15,   Max = 29,   Mob = "Gorilla",             Quest = "JungleQuest",       Level = 2, NPC = Vector3.new(-1601, 37, 153),    Spawn = Vector3.new(-1142, 40, -515)},
    {Region = 1, Min = 30,   Max = 39,   Mob = "Pirate",              Quest = "BuggyQuest1",       Level = 1, NPC = Vector3.new(-1140, 5, 3829),    Spawn = Vector3.new(-1201, 14, 3915)},
    {Region = 1, Min = 40,   Max = 59,   Mob = "Brute",               Quest = "BuggyQuest1",       Level = 2, NPC = Vector3.new(-1140, 5, 3829),    Spawn = Vector3.new(-1147, 15, 4305)},
    {Region = 1, Min = 60,   Max = 74,   Mob = "Desert Bandit",       Quest = "DesertQuest",       Level = 1, NPC = Vector3.new(897, 7, 4388),      Spawn = Vector3.new(924, 7, 4481)},
    {Region = 1, Min = 75,   Max = 89,   Mob = "Desert Officer",      Quest = "DesertQuest",       Level = 2, NPC = Vector3.new(897, 7, 4388),      Spawn = Vector3.new(1580, 10, 4366)},
    {Region = 1, Min = 90,   Max = 99,   Mob = "Snow Bandit",         Quest = "SnowQuest",         Level = 1, NPC = Vector3.new(1386, 87, -1298),   Spawn = Vector3.new(1354, 106, -1392)},
    {Region = 1, Min = 100,  Max = 119,  Mob = "Snowman",             Quest = "SnowQuest",         Level = 2, NPC = Vector3.new(1386, 87, -1298),   Spawn = Vector3.new(1201, 144, -1550)},
    {Region = 1, Min = 120,  Max = 149,  Mob = "Chief Petty Officer", Quest = "MarineQuest2",      Level = 1, NPC = Vector3.new(-5035, 29, 4324),   Spawn = Vector3.new(-4881, 23, 4273)},
    {Region = 1, Min = 150,  Max = 174,  Mob = "Sky Bandit",          Quest = "SkyQuest",          Level = 1, NPC = Vector3.new(-4821, 937, -1152), Spawn = Vector3.new(-5157, 281, -917)},
    {Region = 1, Min = 175,  Max = 189,  Mob = "Dark Master",         Quest = "SkyQuest",          Level = 2, NPC = Vector3.new(-4821, 937, -1152), Spawn = Vector3.new(-5207, 505, -348)},
    {Region = 1, Min = 190,  Max = 209,  Mob = "Prisoner",            Quest = "PrisonerQuest",     Level = 1, NPC = Vector3.new(5308, 2, 474),      Spawn = Vector3.new(5098, 1, 474)},
    {Region = 1, Min = 210,  Max = 249,  Mob = "Dangerous Prisoner",  Quest = "PrisonerQuest",     Level = 2, NPC = Vector3.new(5308, 2, 474),      Spawn = Vector3.new(5432, 1, 691)},
    {Region = 1, Min = 250,  Max = 274,  Mob = "Toga Warrior",        Quest = "ColosseumQuest",    Level = 1, NPC = Vector3.new(-1576, 8, -2985),   Spawn = Vector3.new(-1820, 51, -2743)},
    {Region = 1, Min = 275,  Max = 299,  Mob = "Gladiator",           Quest = "ColosseumQuest",    Level = 2, NPC = Vector3.new(-1576, 8, -2985),   Spawn = Vector3.new(-1292, 56, -3339)},
    {Region = 1, Min = 300,  Max = 324,  Mob = "Military Soldier",    Quest = "MagmaQuest",        Level = 1, NPC = Vector3.new(-5316, 12, 8517),   Spawn = Vector3.new(-5411, 11, 8454)},
    {Region = 1, Min = 325,  Max = 374,  Mob = "Military Spy",        Quest = "MagmaQuest",        Level = 2, NPC = Vector3.new(-5316, 12, 8517),   Spawn = Vector3.new(-5802, 86, 8828)},
    {Region = 1, Min = 375,  Max = 399,  Mob = "Fishman Warrior",     Quest = "FishmanQuest",      Level = 1, NPC = Vector3.new(61123, 19, 1569),   Spawn = Vector3.new(60716, 25, 1285)},
    {Region = 1, Min = 400,  Max = 449,  Mob = "Fishman Commando",    Quest = "FishmanQuest",      Level = 2, NPC = Vector3.new(61123, 19, 1569),   Spawn = Vector3.new(61873, 25, 1464)},
    {Region = 1, Min = 450,  Max = 474,  Mob = "God's Guard",         Quest = "SkyExp1Quest",      Level = 1, NPC = Vector3.new(-4309, 1086, -556), Spawn = Vector3.new(-4235, 1089, -267)},
    {Region = 1, Min = 475,  Max = 524,  Mob = "Shanda",              Quest = "SkyExp1Quest",      Level = 2, NPC = Vector3.new(-5949, 5468, 2087),Spawn = Vector3.new(-6040, 5468, 1734)},
    {Region = 1, Min = 525,  Max = 549,  Mob = "Royal Squad",         Quest = "SkyExp2Quest",      Level = 1, NPC = Vector3.new(-7034, 5590, 1353),Spawn = Vector3.new(-6690, 5551, 1318)},
    {Region = 1, Min = 550,  Max = 624,  Mob = "Royal Soldier",       Quest = "SkyExp2Quest",      Level = 2, NPC = Vector3.new(-7034, 5590, 1353),Spawn = Vector3.new(-7176, 5541, 947)},
    {Region = 1, Min = 625,  Max = 649,  Mob = "Galley Pirate",       Quest = "FountainQuest",     Level = 1, NPC = Vector3.new(5255, 39, 4050),    Spawn = Vector3.new(5551, 78, 3930)},
    {Region = 1, Min = 650,  Max = 699,  Mob = "Galley Captain",      Quest = "FountainQuest",     Level = 2, NPC = Vector3.new(5255, 39, 4050),    Spawn = Vector3.new(5441, 78, 4950)},

    -- Sea 2 (Lv. 700 - 1499)
    {Region = 2, Min = 700,  Max = 724,  Mob = "Raider",              Quest = "Area1Quest",        Level = 1, NPC = Vector3.new(-427, 73, 1835),    Spawn = Vector3.new(-917, 40, 2250)},
    {Region = 2, Min = 725,  Max = 774,  Mob = "Mercenary",           Quest = "Area1Quest",        Level = 2, NPC = Vector3.new(-427, 73, 1835),    Spawn = Vector3.new(-925, 73, 1788)},
    {Region = 2, Min = 775,  Max = 799,  Mob = "Swan Pirate",         Quest = "Area2Quest",        Level = 1, NPC = Vector3.new(635, 73, 917),      Spawn = Vector3.new(827, 72, 1326)},
    {Region = 2, Min = 800,  Max = 874,  Mob = "Factory Staff",       Quest = "Area2Quest",        Level = 2, NPC = Vector3.new(635, 73, 917),      Spawn = Vector3.new(-94, 72, -34)},
    {Region = 2, Min = 875,  Max = 899,  Mob = "Marine Lieutenant",   Quest = "MarineQuest3",      Level = 1, NPC = Vector3.new(-2440, 73, -3217),  Spawn = Vector3.new(-2806, 73, -3038)},
    {Region = 2, Min = 900,  Max = 949,  Mob = "Marine Captain",      Quest = "MarineQuest3",      Level = 2, NPC = Vector3.new(-2440, 73, -3217),  Spawn = Vector3.new(-1869, 73, -3320)},
    {Region = 2, Min = 950,  Max = 974,  Mob = "Zombie",              Quest = "ZombieQuest",       Level = 1, NPC = Vector3.new(-5494, 48, -794),   Spawn = Vector3.new(-5762, 49, -655)},
    {Region = 2, Min = 975,  Max = 999,  Mob = "Vampire",             Quest = "ZombieQuest",       Level = 2, NPC = Vector3.new(-5494, 48, -794),   Spawn = Vector3.new(-6030, 6, -1313)},
    {Region = 2, Min = 1000, Max = 1049, Mob = "Snow Trooper",        Quest = "SnowMountainQuest", Level = 1, NPC = Vector3.new(607, 401, -5371),   Spawn = Vector3.new(535, 401, -5329)},
    {Region = 2, Min = 1050, Max = 1099, Mob = "Winter Warrior",      Quest = "SnowMountainQuest", Level = 2, NPC = Vector3.new(607, 401, -5371),   Spawn = Vector3.new(1226, 428, -5216)},
    {Region = 2, Min = 1100, Max = 1124, Mob = "Lab Subordinate",     Quest = "IceSideQuest",      Level = 1, NPC = Vector3.new(-6061, 15, -4902),  Spawn = Vector3.new(-5999, 90, -4387)},
    {Region = 2, Min = 1125, Max = 1174, Mob = "Horned Warrior",      Quest = "IceSideQuest",      Level = 2, NPC = Vector3.new(-6061, 15, -4902),  Spawn = Vector3.new(-6400, 24, -5818)},
    {Region = 2, Min = 1175, Max = 1199, Mob = "Magma Ninja",         Quest = "FireSideQuest",     Level = 1, NPC = Vector3.new(-5429, 15, -5297),  Spawn = Vector3.new(-5886, 32, -5502)},
    {Region = 2, Min = 1200, Max = 1249, Mob = "Lava Pirate",         Quest = "FireSideQuest",     Level = 2, NPC = Vector3.new(-5429, 15, -5297),  Spawn = Vector3.new(-5169, 34, -4669)},
    {Region = 2, Min = 1250, Max = 1274, Mob = "Ship Deckhand",       Quest = "ShipQuest1",        Level = 1, NPC = Vector3.new(1040, 125, 32911),  Spawn = Vector3.new(1185, 125, 32979)},
    {Region = 2, Min = 1275, Max = 1299, Mob = "Ship Engineer",       Quest = "ShipQuest1",        Level = 2, NPC = Vector3.new(1040, 125, 32911),  Spawn = Vector3.new(916, 44, 32970)},
    {Region = 2, Min = 1300, Max = 1324, Mob = "Ship Steward",        Quest = "ShipQuest2",        Level = 1, NPC = Vector3.new(971, 125, 33245),   Spawn = Vector3.new(915, 129, 33436)},
    {Region = 2, Min = 1325, Max = 1349, Mob = "Ship Officer",        Quest = "ShipQuest2",        Level = 2, NPC = Vector3.new(971, 125, 33245),   Spawn = Vector3.new(916, 181, 33335)},
    {Region = 2, Min = 1350, Max = 1374, Mob = "Arctic Warrior",      Quest = "FrostQuest",        Level = 1, NPC = Vector3.new(5668, 28, -6484),   Spawn = Vector3.new(5832, 27, -6242)},
    {Region = 2, Min = 1375, Max = 1424, Mob = "Snow Lurker",         Quest = "FrostQuest",        Level = 2, NPC = Vector3.new(5668, 28, -6484),   Spawn = Vector3.new(5524, 27, -6584)},
    {Region = 2, Min = 1425, Max = 1449, Mob = "Sea Soldier",         Quest = "ForgottenQuest",    Level = 1, NPC = Vector3.new(-3054, 236, -10147),Spawn = Vector3.new(-2551, 28, -9840)},
    {Region = 2, Min = 1450, Max = 1499, Mob = "Water Fighter",       Quest = "ForgottenQuest",    Level = 2, NPC = Vector3.new(-3054, 236, -10147),Spawn = Vector3.new(-3658, 239, -10592)},

    -- Sea 3 (Lv. 1500 - Max)
    {Region = 3, Min = 1500, Max = 1524, Mob = "Pirate Millionaire",  Quest = "PiratePortQuest",   Level = 1, NPC = Vector3.new(-290, 44, 5580),    Spawn = Vector3.new(-373, 75, 5550)},
    {Region = 3, Min = 1525, Max = 1574, Mob = "Pistol Billionaire",  Quest = "PiratePortQuest",   Level = 2, NPC = Vector3.new(-290, 44, 5580),    Spawn = Vector3.new(-187, 86, 6013)},
    {Region = 3, Min = 1575, Max = 1599, Mob = "Dragon Crew Warrior", Quest = "AmazonQuest",       Level = 1, NPC = Vector3.new(5833, 52, -1103),   Spawn = Vector3.new(6241, 52, -1243)},
    {Region = 3, Min = 1600, Max = 1624, Mob = "Dragon Crew Archer",  Quest = "AmazonQuest",       Level = 2, NPC = Vector3.new(5833, 52, -1103),   Spawn = Vector3.new(6619, 441, 446)},
    {Region = 3, Min = 1625, Max = 1649, Mob = "Female Islander",     Quest = "AmazonQuest2",      Level = 1, NPC = Vector3.new(5446, 602, 751),    Spawn = Vector3.new(5308, 819, 1047)},
    {Region = 3, Min = 1650, Max = 1699, Mob = "Giant Islander",      Quest = "AmazonQuest2",      Level = 2, NPC = Vector3.new(5446, 602, 751),    Spawn = Vector3.new(4530, 656, -131)},
    {Region = 3, Min = 1700, Max = 1724, Mob = "Marine Commodore",    Quest = "MarineTreeIsland",  Level = 1, NPC = Vector3.new(2180, 29, -6737),   Spawn = Vector3.new(2490, 190, -7160)},
    {Region = 3, Min = 1725, Max = 1774, Mob = "Marine Rear Admiral", Quest = "MarineTreeIsland",  Level = 2, NPC = Vector3.new(2180, 29, -6737),   Spawn = Vector3.new(3588, 229, -7085)},
    {Region = 3, Min = 1775, Max = 1799, Mob = "Fishman Raider",      Quest = "DeepForestIsland3", Level = 1, NPC = Vector3.new(-10583, 332, -8757),Spawn = Vector3.new(-10407, 331, -8368)},
    {Region = 3, Min = 1800, Max = 1824, Mob = "Fishman Captain",     Quest = "DeepForestIsland3", Level = 2, NPC = Vector3.new(-10583, 332, -8757),Spawn = Vector3.new(-10993, 331, -8940)},
    {Region = 3, Min = 1825, Max = 1849, Mob = "Forest Pirate",       Quest = "DeepForestIsland",  Level = 1, NPC = Vector3.new(-13232, 332, -7626),Spawn = Vector3.new(-13486, 400, -7770)},
    {Region = 3, Min = 1850, Max = 1899, Mob = "Mythological Pirate", Quest = "DeepForestIsland",  Level = 2, NPC = Vector3.new(-13232, 332, -7626),Spawn = Vector3.new(-13508, 582, -6985)},
    {Region = 3, Min = 1900, Max = 1924, Mob = "Jungle Pirate",       Quest = "DeepForestIsland2", Level = 1, NPC = Vector3.new(-12682, 391, -9901),Spawn = Vector3.new(-12266, 331, -10498)},
    {Region = 3, Min = 1925, Max = 1974, Mob = "Musketeer Pirate",    Quest = "DeepForestIsland2", Level = 2, NPC = Vector3.new(-12682, 391, -9901),Spawn = Vector3.new(-13457, 391, -9859)},
    {Region = 3, Min = 1975, Max = 1999, Mob = "Reborn Skeleton",     Quest = "HauntedQuest1",     Level = 1, NPC = Vector3.new(-9480, 142, 5564),  Spawn = Vector3.new(-8763, 165, 6159)},
    {Region = 3, Min = 2000, Max = 2024, Mob = "Living Zombie",       Quest = "HauntedQuest1",     Level = 2, NPC = Vector3.new(-9480, 142, 5564),  Spawn = Vector3.new(-10144, 138, 5855)},
    {Region = 3, Min = 2025, Max = 2049, Mob = "Demonic Soul",        Quest = "HauntedQuest2",     Level = 1, NPC = Vector3.new(-9515, 172, 6078),  Spawn = Vector3.new(-9505, 172, 6158)},
    {Region = 3, Min = 2050, Max = 2074, Mob = "Posessed Mummy",      Quest = "HauntedQuest2",     Level = 2, NPC = Vector3.new(-9515, 172, 6078),  Spawn = Vector3.new(-9582, 6, 6205)},
    {Region = 3, Min = 2075, Max = 2099, Mob = "Peanut Scout",        Quest = "NutsIslandQuest",   Level = 1, NPC = Vector3.new(-2104, 38, -10194), Spawn = Vector3.new(-2143, 47, -10029)},
    {Region = 3, Min = 2100, Max = 2124, Mob = "Peanut President",    Quest = "NutsIslandQuest",   Level = 2, NPC = Vector3.new(-2104, 38, -10194), Spawn = Vector3.new(-1859, 38, -10422)},
    {Region = 3, Min = 2125, Max = 2149, Mob = "Ice Cream Chef",      Quest = "IceCreamIslandQuest",Level = 1,NPC = Vector3.new(-819, 65, -10965),  Spawn = Vector3.new(-872, 65, -10919)},
    {Region = 3, Min = 2150, Max = 2199, Mob = "Ice Cream Commander", Quest = "IceCreamIslandQuest",Level = 2,NPC = Vector3.new(-819, 65, -10965),  Spawn = Vector3.new(-558, 112, -11290)},
    {Region = 3, Min = 2200, Max = 2224, Mob = "Cookie Crafter",      Quest = "CakeQuest1",        Level = 1, NPC = Vector3.new(-2021, 37, -12028), Spawn = Vector3.new(-2374, 37, -12125)},
    {Region = 3, Min = 2225, Max = 2249, Mob = "Cake Guard",          Quest = "CakeQuest1",        Level = 2, NPC = Vector3.new(-2021, 37, -12028), Spawn = Vector3.new(-1598, 43, -12244)},
    {Region = 3, Min = 2250, Max = 2274, Mob = "Baking Staff",        Quest = "CakeQuest2",        Level = 1, NPC = Vector3.new(-1927, 37, -12842), Spawn = Vector3.new(-1887, 77, -12998)},
    {Region = 3, Min = 2275, Max = 2299, Mob = "Head Baker",          Quest = "CakeQuest2",        Level = 2, NPC = Vector3.new(-1927, 37, -12842), Spawn = Vector3.new(-2216, 82, -12860)},
    {Region = 3, Min = 2300, Max = 2324, Mob = "Cocoa Warrior",       Quest = "ChocQuest1",        Level = 1, NPC = Vector3.new(233, 24, -12200),   Spawn = Vector3.new(-21, 80, -12352)},
    {Region = 3, Min = 2325, Max = 2349, Mob = "Chocolate Bar Battler",Quest = "ChocQuest1",       Level = 2, NPC = Vector3.new(233, 24, -12200),   Spawn = Vector3.new(647, 42, -12401)},
    {Region = 3, Min = 2350, Max = 2374, Mob = "Sweet Thief",         Quest = "ChocQuest2",        Level = 1, NPC = Vector3.new(150, 24, -12774),   Spawn = Vector3.new(165, 76, -12600)},
    {Region = 3, Min = 2375, Max = 2399, Mob = "Candy Rebel",         Quest = "ChocQuest2",        Level = 2, NPC = Vector3.new(150, 24, -12774),   Spawn = Vector3.new(134, 77, -12876)},
    {Region = 3, Min = 2400, Max = 2424, Mob = "Candy Pirate",        Quest = "CandyQuest1",       Level = 1, NPC = Vector3.new(-1150, 20, -14446), Spawn = Vector3.new(-1310, 20, -14495)},
    {Region = 3, Min = 2425, Max = 2449, Mob = "Snow Demon",          Quest = "CandyQuest1",       Level = 2, NPC = Vector3.new(-1150, 20, -14446), Spawn = Vector3.new(-880, 20, -14500)},
    {Region = 3, Min = 2450, Max = 2474, Mob = "Isle Outlaw",         Quest = "TikiQuest1",        Level = 1, NPC = Vector3.new(-16547, 55, -173),  Spawn = Vector3.new(-16479, 226, -300)},
    {Region = 3, Min = 2475, Max = 2499, Mob = "Island Boy",          Quest = "TikiQuest1",        Level = 2, NPC = Vector3.new(-16547, 55, -173),  Spawn = Vector3.new(-16849, 192, -150)},
    {Region = 3, Min = 2500, Max = 2524, Mob = "Sun-kissed Warrior",  Quest = "TikiQuest2",        Level = 1, NPC = Vector3.new(-16539, 55, 1051),  Spawn = Vector3.new(-16347, 64, 984)},
    {Region = 3, Min = 2525, Max = 2549, Mob = "Isle Champion",       Quest = "TikiQuest2",        Level = 2, NPC = Vector3.new(-16539, 55, 1051),  Spawn = Vector3.new(-16602, 130, 1087)},
    {Region = 3, Min = 2550, Max = 9999, Mob = "Serpent Hunter",      Quest = "TikiQuest3",        Level = 1, NPC = Vector3.new(-16665, 105, 1579), Spawn = Vector3.new(-16650, 105, 1450)},
}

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
    },
    [3] = {
        {Name = "Port Town",       Pos = Vector3.new(-290, 6, 5343)},
        {Name = "Hydra Island",    Pos = Vector3.new(5228, 604, 345)},
        {Name = "Great Tree",      Pos = Vector3.new(2681, 1682, -7190)},
        {Name = "Floating Turtle", Pos = Vector3.new(-13274, 532, -7579)},
        {Name = "Castle on the Sea",Pos = Vector3.new(-5074, 314, -2991)},
        {Name = "Haunted Castle",  Pos = Vector3.new(-9515, 164, 5786)},
        {Name = "Cake Island",     Pos = Vector3.new(-1884, 19, -11666)},
        {Name = "Tiki Outpost",    Pos = Vector3.new(-16220, 9, 439)},
        {Name = "Temple of Time",  Pos = Vector3.new(28286, 14896, 102)},
    }
}

GameData.Raids = {
    Chips = {"Flame", "Ice", "Sand", "Dark", "Light", "Magma", "Quake", "Buddha", "Spider", "Phoenix", "Dough"},
    Info = {
        Flame   = {Type = "Basic",    Cost = "100k Beli / Any Fruit",     Boss = "Flame Master",    AwakenCost = "14,500 Frags"},
        Ice     = {Type = "Basic",    Cost = "100k Beli / Any Fruit",     Boss = "Ice Master",      AwakenCost = "14,500 Frags"},
        Sand    = {Type = "Basic",    Cost = "100k Beli / Any Fruit",     Boss = "Sand Master",     AwakenCost = "14,500 Frags"},
        Dark    = {Type = "Basic",    Cost = "100k Beli / Any Fruit",     Boss = "Darkness Master", AwakenCost = "14,500 Frags"},
        Light   = {Type = "Basic",    Cost = "100k Beli / Any Fruit",     Boss = "Light Master",    AwakenCost = "14,500 Frags"},
        Magma   = {Type = "Basic",    Cost = "100k Beli / Any Fruit",     Boss = "Magma Master",    AwakenCost = "14,500 Frags"},
        Quake   = {Type = "Basic",    Cost = "100k Beli / Any Fruit",     Boss = "Quake Master",    AwakenCost = "17,000 Frags"},
        Buddha  = {Type = "Basic",    Cost = "100k Beli / Any Fruit",     Boss = "Buddha Master",   AwakenCost = "14,500 Frags"},
        Spider  = {Type = "Basic",    Cost = "100k Beli / Any Fruit",     Boss = "Spider Master",   AwakenCost = "17,300 Frags"},
        Phoenix = {Type = "Advanced", Cost = "1k Frags / 1M+ Fruit",      Boss = "Phoenix Master",  AwakenCost = "18,500 Frags", Unlock = "400 Phoenix Mastery + Heal Sick Scientist (Cake Land)"},
        Dough   = {Type = "Advanced", Cost = "1k Frags / 1M+ Fruit",      Boss = "Dough Master",    AwakenCost = "18,500 Frags", Unlock = "Sweet Chalice -> Dough King -> Red Key -> Cake Scientist"},
    },
}

GameData.StoryGates = {
    Sea2 = {RequiredLevel = 700,  CommArgs = {{"DressrosaQuestProgress", "Detective"}, {"DressrosaQuestProgress", "Dressrosa"}, {"TravelDressrosa"}}},
    Sea3 = {RequiredLevel = 1500, CommArgs = {{"ZQuestProgress", "Check"}, {"ZQuestProgress", "Begin"}, {"TravelZou"}}},
}

GameData.RaceTrials = {
    Human  = {Steps = {{Type = "Wait", Duration = 1}, {Type = "AttackNearest", Target = "TrialBoss"}}},
    Rabbit = {Steps = {{Type = "Wait", Duration = 1}, {Type = "TouchPart", Target = "FinishDoor"}}},
    Shark  = {Steps = {{Type = "Wait", Duration = 1}, {Type = "AttackNearest", Target = "SeaBeast"}}},
    Angel  = {Steps = {{Type = "Wait", Duration = 1}, {Type = "TouchPart", Target = "CloudOrb"}}},
    Cyborg = {Steps = {{Type = "MoveTo", Target = Vector3.new(28650, 14920, 100)}, {Type = "Wait", Duration = 30}}},
    Ghoul  = {Steps = {{Type = "Wait", Duration = 1}, {Type = "AttackNearest", Target = "TrialEnemy"}}},
    Draco  = {Steps = {{Type = "Wait", Duration = 1}, {Type = "TouchPart", Target = "DragonLantern"}}},
}

GameData.StyleUnlocks = {
    Superhuman   = {BuyArgs = {{"BuyBlackLeg"}, {"BuyElectro"}, {"BuyFishmanKarate"}, {"BlackbeardReward", "DragonClaw", "2"}, {"BuySuperhuman"}}, NPC = Vector3.new(1375, 247, -5187)},
    DeathStep    = {BuyArgs = {{"BuyDeathStep"}}, NPC = Vector3.new(6350, 297, -6788)},
    Sharkman     = {BuyArgs = {{"BuySharkmanKarate"}}, NPC = Vector3.new(-2604, 239, -10891)},
    ElectricClaw = {BuyArgs = {{"BuyElectricClaw"}}, NPC = Vector3.new(-10371, 331, -10131)},
    DragonTalon  = {BuyArgs = {{"BuyDragonTalon"}}, NPC = Vector3.new(5662, 1211, 865)},
}

GameData.ItemUnlocks = {
    Saber      = {Boss = "Saber Expert",         Spawn = Vector3.new(-1402, 29, 8)},
    Pole       = {Boss = "Thunder God",          Spawn = Vector3.new(-7917, 5616, -2277)},
    Wando      = {BuyArg = {"LegendarySwordDealer", "1"}},
    Rengoku    = {Boss = "Awakened Ice Admiral", Spawn = Vector3.new(6473, 297, -6944)},
    Tushita    = {Boss = "Longma",               Spawn = Vector3.new(-10218, 332, -9444)},
    CDK        = {Remote = {"CDKQuest", "Progress", "Good"}},
    SoulGuitar = {Remote = {"soulGuitarPuzzle", "Check"}},
}

GameData.SeaEventsData = {
    SeaZonePos       = Vector3.new(-18000, 15, 2000),
    HauntedCastleNPC = Vector3.new(-9515, 164, 5786),
    BoneMobNames     = {"Reborn Skeleton", "Living Zombie", "Demonic Soul", "Posessed Mummy"},
    EliteHunters     = {"Deandre", "Urban", "Diablo"},
    CakePrinceBoss   = "Cake Prince",
    DoughKingBoss    = "Dough King",
    RipIndraBoss     = "rip_indra True Form",
    FactoryCore      = "Core",
    LeviathanName    = "Leviathan",
    RareIslandName   = "Mirage Island",
    RarePieceNames   = {"BlueGear", "Gear", "MirageChest", "MysticPart"},
}

GameData.SecretQuests = {
    {Name = "Saber Expert (Prize: Saber Sword)",         Region = 1, MinLv = 200,  Prize = "Saber",              NPC = Vector3.new(-1402, 29, 8),     Mob = "Saber Expert",         Spawn = Vector3.new(-1402, 29, 8),     Remotes = {{"ProQuestProgress", "GetPlate"}}},
    {Name = "Pole 1st Form (Prize: Pole)",             Region = 1, MinLv = 500,  Prize = "Pole (1st Form)",    NPC = Vector3.new(-7125, 5596, 111), Mob = "Thunder God",          Spawn = Vector3.new(-7125, 5596, 111)},
    {Name = "Saw / Shark Saw (Prize: Shark Saw)",      Region = 1, MinLv = 100,  Prize = "Shark Saw",          NPC = Vector3.new(-690, 15, 1580),   Mob = "The Saw",              Spawn = Vector3.new(-690, 15, 1580)},
    {Name = "Greybeard (Prize: Bisento v2)",           Region = 1, MinLv = 750,  Prize = "Bisento v2",         NPC = Vector3.new(-5006, 29, 4324),  Mob = "Greybeard",            Spawn = Vector3.new(-5006, 29, 4324)},
    {Name = "Bartilo Quest (Prize: Warrior Helmet)",   Region = 2, MinLv = 850,  Prize = "Warrior Helmet",     NPC = Vector3.new(-456, 73, 299),    Mob = "Jeremy",               Spawn = Vector3.new(2316, 449, 787),   Remotes = {{"BartiloQuestProgress", "Bartilo"}}},
    {Name = "Don Swan / Glasses (Prize: Swan Glasses)",Region = 2, MinLv = 1000, Prize = "Swan Glasses",       NPC = Vector3.new(2288, 15, 863),    Mob = "Don Swan",             Spawn = Vector3.new(2288, 15, 863)},
    {Name = "Darkbeard (Prize: Dark Coat)",            Region = 2, MinLv = 1000, Prize = "Dark Coat",          NPC = Vector3.new(3780, 22, -3498),  Mob = "Darkbeard",            Spawn = Vector3.new(3780, 22, -3498)},
    {Name = "Cursed Captain (Prize: Hellfire Torch)",  Region = 2, MinLv = 1000, Prize = "Ghoul Race / Torch", NPC = Vector3.new(923, 125, 32852),  Mob = "Cursed Captain",       Spawn = Vector3.new(923, 125, 32852)},
    {Name = "Citizen Quest (Prize: Musketeer Hat)",    Region = 3, MinLv = 1800, Prize = "Musketeer Hat",      NPC = Vector3.new(-12443, 332, -7673),Mob = "Forest Pirate",       Spawn = Vector3.new(-13486, 400, -7770),Remotes = {{"CitizenQuestProgress", "Citizen"}}},
    {Name = "Rainbow Haki (Prize: Rainbow Saviour)",   Region = 3, MinLv = 1950, Prize = "Rainbow Haki",       NPC = Vector3.new(-11892, 930, -8760),Mob = "Stone",               Spawn = Vector3.new(-1049, 40, 6791),  Remotes = {{"HornedMan", "Bet"}}},
    {Name = "Instinct v2 (Prize: Observation v2)",     Region = 3, MinLv = 1800, Prize = "Instinct v2",        NPC = Vector3.new(-13274, 532, -7579),Mob = nil,                   Spawn = Vector3.new(-13274, 532, -7579),Remotes = {{"KenTalk", "Buy"}}},
    {Name = "Yama (30 Elite Hunters)",                 Region = 3, MinLv = 2000, Prize = "Yama Sword",         NPC = Vector3.new(-5418, 314, -2823),Mob = "Diablo",               Spawn = Vector3.new(-5418, 314, -2823),Remotes = {{"EliteHunter"}}},
    {Name = "Tushita (Prize: Tushita Sword)",          Region = 3, MinLv = 2000, Prize = "Tushita Sword",      NPC = Vector3.new(5713, 601, 202),   Mob = "Longma",               Spawn = Vector3.new(-10218, 332, -9444),Remotes = {{"TushitaQuest", "Check"}}},
    {Name = "Cursed Dual Katana (Prize: CDK)",         Region = 3, MinLv = 2200, Prize = "Cursed Dual Katana", NPC = Vector3.new(-12370, 603, -6542),Mob = "Cursed Skeleton Boss",Spawn = Vector3.new(-12370, 603, -6542),Remotes = {{"CDKQuest", "Progress", "Good"}}},
    {Name = "Soul Guitar Puzzle (Prize: Soul Guitar)", Region = 3, MinLv = 2300, Prize = "Soul Guitar",        NPC = Vector3.new(-9680, 7, 6340),     Mob = "Living Zombie",        Spawn = Vector3.new(-10144, 138, 5855),Remotes = {{"soulGuitarPuzzle", "Check"}}},
    {Name = "Hallow Reaper (Prize: Hallow Scythe)",    Region = 3, MinLv = 2000, Prize = "Hallow Scythe",      NPC = Vector3.new(-9515, 164, 5786), Mob = "Soul Reaper",          Spawn = Vector3.new(-8932, 142, 6062)},
    {Name = "Dojo / Draco Belt (Prize: Dojo Belts)",   Region = 3, MinLv = 2400, Prize = "Dojo Belts",         NPC = Vector3.new(5860, 1208, 860),  Mob = nil,                    Spawn = Vector3.new(5860, 1208, 860),  Remotes = {{"DojoTrainer", "Claim"}}},
}

GameData.Puzzles = {
    {
        Name = "Jungle 5-Button & Saber Puzzle", Region = 1, Reward = "Saber Sword", LinkedSecret = "Saber Expert (Prize: Saber Sword)",
        Steps = {
            {Type = "MoveAndTouch",  Pos = Vector3.new(-1601, 37, 153)},                     -- Stream Jungle
            {Type = "TouchAll",      Path = {"Map", "Jungle", "QuestPlates"}, Filter = "Button"},
            {Type = "MoveAndTouch",  Pos = Vector3.new(-1679, 20, 171), ToolHint = "Torch"}, -- Underground Torch
            {Type = "EquipAndMove",  Tool = "Torch", Pos = Vector3.new(1113, 5, 4365)},       -- Burn Desert House door
            {Type = "MoveAndTouch",  Pos = Vector3.new(1113, 5, 4365), ToolHint = "Cup"},    -- Grab Cup
            {Type = "EquipAndMove",  Tool = "Cup",   Pos = Vector3.new(1330, 40, -1291)},     -- Fill Cup under icicle
            {Type = "MoveAndRemote", Pos = Vector3.new(1503, 77, -1298), Remote = {"ProQuestProgress", "SickMan"}},
            {Type = "MoveAndRemote", Pos = Vector3.new(-1140, 5, 3829),  Remote = {"ProQuestProgress", "RichSon"}},
            {Type = "KillMob",       Mob = "Mob Leader", Pos = Vector3.new(-2848, 7, 5342)},
            {Type = "MoveAndRemote", Pos = Vector3.new(-1140, 5, 3829),  Remote = {"ProQuestProgress", "RichSon"}},
            {Type = "EquipAndMove",  Tool = "Relic", Pos = Vector3.new(-1402, 29, 8)},        -- Open Saber door
            {Type = "KillMob",       Mob = "Saber Expert", Pos = Vector3.new(-1402, 29, 8)},
        },
    },
    {
        Name = "Ice Door & 2nd Sea Key Puzzle", Region = 1, Reward = "2nd Sea Access",
        Steps = {
            {Type = "MoveAndRemote", Pos = Vector3.new(-5245, 38, 860),  Remote = {"DressrosaQuestProgress", "Detective"}},
            {Type = "MoveAndTouch",  Pos = Vector3.new(1347, 37, -1325)},
            {Type = "KillMob",       Mob = "Ice Admiral", Pos = Vector3.new(1347, 37, -1325)},
            {Type = "MoveAndRemote", Pos = Vector3.new(-5245, 38, 860),  Remote = {"DressrosaQuestProgress", "Dressrosa"}},
            {Type = "MoveAndRemote", Pos = Vector3.new(-1168, 8, 1730),  Remote = {"TravelDressrosa"}},
        },
    },
    {
        Name = "Colosseum Code Puzzle (Bartilo)", Region = 2, Reward = "Warrior Helmet / 3rd Sea Req", LinkedSecret = "Bartilo Quest (Prize: Warrior Helmet)",
        Steps = {
            {Type = "MoveAndRemote", Pos = Vector3.new(-456, 73, 299),   Remote = {"BartiloQuestProgress", "Bartilo"}},
            {Type = "KillMob",       Mob = "Jeremy", Pos = Vector3.new(2316, 449, 787)},
            {Type = "TouchAll",      Path = {"Map", "Colosseum"}, Filter = "Plate"},
        },
    },
    {
        Name = "Race V2 Flower Puzzle (Alchemist)", Region = 2, Reward = "Race V2",
        Steps = {
            {Type = "MoveAndRemote", Pos = Vector3.new(-2779, 73, -3570), Remote = {"Alchemist", "1"}},
            {Type = "TouchAll",      Path = {}, Filter = "Flower1"},
            {Type = "TouchAll",      Path = {}, Filter = "Flower2"},
            {Type = "TouchAll",      Path = {}, Filter = "Flower3"},
            {Type = "MoveAndRemote", Pos = Vector3.new(-2779, 73, -3570), Remote = {"Alchemist", "2"}},
            {Type = "MoveAndRemote", Pos = Vector3.new(-2779, 73, -3570), Remote = {"Alchemist", "3"}},
        },
    },
    {
        Name = "Tushita 5-Torch Puzzle", Region = 3, Reward = "Tushita Sword", LinkedSecret = "Tushita (Prize: Tushita Sword)",
        Steps = {
            {Type = "MoveAndRemote", Pos = Vector3.new(5713, 601, 202), Remote = {"TushitaQuest", "Check"}},
            {Type = "TouchAll",      Path = {"Map", "Turtle"}, Filter = "Torch"},
            {Type = "KillMob",       Mob = "Longma", Pos = Vector3.new(-10218, 332, -9444)},
        },
    },
    {
        Name = "Soul Guitar Gravestone & Tile Puzzle", Region = 3, Reward = "Soul Guitar", LinkedSecret = "Soul Guitar Puzzle (Prize: Soul Guitar)",
        Steps = {
            {Type = "MoveAndRemote", Pos = Vector3.new(-8653, 142, 6160), Remote = {"gravestoneEvent", 2}},
            {Type = "TouchAll",      Path = {"Map", "Haunted Castle"}, Filter = "Trophy"},
            {Type = "TouchAll",      Path = {"Map", "Haunted Castle"}, Filter = "Tile"},
            {Type = "MoveAndRemote", Pos = Vector3.new(-9680, 7, 6340),   Remote = {"soulGuitarPuzzle", "Check"}},
        },
    },
    {
        Name = "CDK Scrolls & Skeleton Puzzle", Region = 3, Reward = "Cursed Dual Katana", LinkedSecret = "Cursed Dual Katana (Prize: CDK)",
        Steps = {
            {Type = "MoveAndRemote", Pos = Vector3.new(-12370, 603, -6542), Remote = {"CDKQuest", "Progress", "Good"}},
            {Type = "MoveAndRemote", Pos = Vector3.new(-12370, 603, -6542), Remote = {"CDKQuest", "Progress", "Evil"}},
            {Type = "KillMob",       Mob = "Cursed Skeleton Boss", Pos = Vector3.new(-12370, 603, -6542)},
        },
    },
    {
        Name = "Mirage & Temple of Time Gear Puzzle", Region = 3, Reward = "Race V4 Temple Access",
        Steps = {
            {Type = "TouchAll",      Path = {"Map", "Mirage Island"}, Filter = "Gear"},
            {Type = "MoveAndTouch",  Pos = Vector3.new(28286, 14896, 102)},
        },
    },
}

return GameData
