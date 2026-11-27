-- Dungeon entrances and service places (auction houses).
local _, ns = ...
ns.Data = ns.Data or {}

-- [name] = { instance map ID, uiMapID, x, y } (x, y = outdoor entrance in 0-100 map coordinates).
-- Single entrances: the game's own instance entrance points (Map.db2 corpse position).
ns.Data.Instances = {
	["Ragefire Chasm"] = { 389, 1454, 53.0, 48.9 },
	["Wailing Caverns"] = { 43, 1413, 47.7, 35.0 },
	["The Deadmines"] = { 36, 1436, 38.2, 77.5 },
	["Shadowfang Keep"] = { 33, 1421, 44.7, 67.8 },
	["Blackfathom Deeps"] = { 48, 1440, 16.5, 11.0 },
	["The Stockade"] = { 34, 1453, 50.4, 66.2 },
	["Gnomeregan"] = { 90, 1426, 17.7, 39.1 },
	["Razorfen Kraul"] = { 47, 1413, 42.3, 89.9 },
	["Scarlet Monastery"] = { 189, 1420, 85.1, 31.4 },
	["Razorfen Downs"] = { 129, 1413, 50.9, 92.9 },
	["Uldaman"] = { 70, 1418, 35.2, 10.3 },
	["Zul'Farrak"] = { 209, 1446, 38.7, 19.9 },
	["Maraudon"] = { 349, 1443, 29.1, 62.9 },
	["Sunken Temple"] = { 109, 1435, 77.3, 35.9 },
	["Blackrock Depths"] = { 230, 1427, 27.1, 72.5 },
	["Blackrock Spire"] = { 229, 1427, 40.8, 95.6 },
	["Lower Blackrock Spire"] = { 229, 1427, 40.8, 95.6 },
	["Upper Blackrock Spire"] = { 229, 1427, 40.8, 95.6 },
	["Scholomance"] = { 289, 1422, 69.0, 73.0 },
	["Zul'Gurub"] = { 309, 1434, 54.0, 17.6 },
	["Onyxia's Lair"] = { 249, 1445, 52.9, 77.7 },
	["Molten Core"] = { 409, 1427, 32.0, 94.8 },
	["Ruins of Ahn'Qiraj"] = { 509, 1451, 29.0, 92.8 },
	["Ahn'Qiraj Temple"] = { 531, 1451, 29.0, 92.7 },
	-- Dungeons with several doors.
	["Dire Maul"] = { 429, 1444, 62.0, 33.3 },
	["Dire Maul East"] = { 429, 1444, 64.9, 29.5 },
	["Dire Maul West"] = { 429, 1444, 59.5, 29.4 },
	["Dire Maul North"] = { 429, 1444, 62.8, 24.5 },
	["Stratholme"] = { 329, 1423, 31.3, 15.8 },
	["Stratholme Main Gate"] = { 329, 1423, 31.3, 15.8 },
	["Stratholme Service Entrance"] = { 329, 1423, 48.2, 21.9 },
	-- WoW Forever's new dungeons (instance IDs from the client's Map.db2).
	["City of Dalaran"] = { 2959, 1416, 8.5, 59.3 },
	["The Drowned City"] = { 2970, 1434, 21.4, 27.9 },
	["Krol'dok Stronghold"] = { 3039, 2548, 37.5, 37.3 },
	["Alcaz Prison"] = { 2994, 1445, 75.3, 14.1 },
	["Blackmaw Hold"] = { 2974, 1447, 38.6, 33.2 },
	["Shaper's Terrace"] = { 3001, 1449, 48.1, 6.1 },
	["Excavation Site: Wetlands"] = { 2998, 1437, 47.7, 56.2 },
	["Hall of Thanes"] = { 3065, 1455, 43.5, 52.0 },
	["Ruins of Lordaeron"] = { 2999, 1420, 63.4, 67.4 },
}

-- [kind] = { { uiMapID, x, y, faction (A/H/N), label }, ... }
ns.Data.Places = {
	auction = {
		{ 1454, 55.9, 62.7, "H", "Orgrimmar Auction House" },
		{ 1458, 67.5, 52.4, "H", "Undercity Auction House" },
		{ 1456, 40.4, 51.8, "H", "Thunder Bluff Auction House" },
		{ 1453, 60.8, 71.5, "A", "Stormwind Auction House" },
		{ 1455, 23.8, 71.8, "A", "Ironforge Auction House" },
		{ 1457, 56.4, 51.8, "A", "Darnassus Auction House" },
		{ 1446, 52.0, 29.7, "N", "Gadgetzan Auction House" },
		{ 1434, 27.8, 77.0, "N", "Booty Bay Auction House" },
		{ 1452, 61.4, 37.2, "N", "Everlook Auction House" },
	},
}
