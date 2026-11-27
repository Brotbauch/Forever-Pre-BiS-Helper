-- Mage pre-raid packs (sources: Icy Veins WoW Forever gear guides and database).
local _, ns = ...

ns.RegisterClass({
	class = "MAGE",

	-- Tier 0: Magister's Regalia.
	t0 = {
		{ slot = "Wrists", item = 16683, name = "Magister's Bindings", boe = true,
			instance = "Lower Blackrock Spire", boss = "Quartermaster Zigris", bossID = 9736, chance = "11%",
			farm = "Rage Talon Fire Tongues, Firebrand Pyromancers and other Blackrock Spire trash drop it too." },
		{ slot = "Waist", item = 16685, name = "Magister's Belt", boe = true,
			instance = "Lower Blackrock Spire",
			farm = "Trash drop: Smolderthorn Mystics (LBRS), Scholomance Adepts, Crimson Sorcerers and Crimson Battle Mages (Stratholme)." },
		{ slot = "Hands", item = 16684, name = "Magister's Gloves", boe = true,
			instance = "Scholomance", boss = "Doctor Theolen Krastinov", bossID = 11261, chance = "19%" },
		{ slot = "Feet", item = 16682, name = "Magister's Boots", boe = false,
			instance = "Stratholme Main Gate", boss = "Hearthsinger Forresten", bossID = 10558, chance = "20%" },
		{ slot = "Legs", item = 16687, name = "Magister's Leggings", boe = false,
			instance = "Stratholme Service Entrance", boss = "Baron Rivendare", bossID = 10440, chance = "7%" },
		{ slot = "Shoulders", item = 16689, name = "Magister's Mantle", boe = false,
			instance = "Scholomance", boss = "Ras Frostwhisper", bossID = 10508, chance = "17%" },
		{ slot = "Head", item = 16686, name = "Magister's Crown", boe = false,
			instance = "Scholomance", boss = "Darkmaster Gandling", bossID = 1853, chance = "9%" },
		{ slot = "Chest", item = 16688, name = "Magister's Robes", boe = false,
			instance = "Upper Blackrock Spire", boss = "General Drakkisath", bossID = 10363, chance = "10%" },
	},

	-- Tier 0.5: Sorcerer's Regalia. Each stage hands out fixed rewards (no choice).
	t05 = {
		stages = {
			{ A = 84149, H = 84157, fixed = true, rewards = {
				{ item = 226929, name = "Sorcerer's Bindings", roles = { "DAMAGER" } },
			} },
			{ A = 84165, H = 84173, fixed = true, rewards = {
				{ item = 226934, name = "Sorcerer's Belt", roles = { "DAMAGER" } },
				{ item = 226930, name = "Sorcerer's Gauntlets", roles = { "DAMAGER" } },
			} },
			{ A = 84181, H = 84189, fixed = true, rewards = {
				{ item = 226931, name = "Sorcerer's Sandals", roles = { "DAMAGER" } },
				{ item = 226933, name = "Sorcerer's Leggings", roles = { "DAMAGER" } },
				{ item = 226936, name = "Sorcerer's Mantle", roles = { "DAMAGER" } },
			} },
			{ A = 84197, H = 84205, fixed = true, rewards = {
				{ item = 226935, name = "Sorcerer's Crown", roles = { "DAMAGER" } },
				{ item = 226932, name = "Sorcerer's Robes", roles = { "DAMAGER" } },
			} },
		},
		beads = { DAMAGER = "Beads of Ogre Mojo (12 Intellect, 7 Stamina, up to 13 spell damage and healing)" },
	},

	packs = {
		{
			role = "DAMAGER",
			spec = "Fire",
			notes = {
				"Based on the Icy Veins Fire gear guide; Icy names no single raid spec, Fire and Arcane are described as the most complete, Frost as the farm/PvP spec. Stats: hit (17% cap) > spell damage > crit.",
				"Sorcerer's Crown, Gauntlets, Mantle, Leggings, Sandals and Bindings (Tier 0.5) are BiS for head, hands, shoulders, legs, feet and wrists.",
				"Arcane and Frost use the same list except weapons: Arcane takes Ironbark Staff (Arathi Basin), Frost takes Wand of Biting Cold. For AoE, swap to a Revelation-enchanted weapon (Blade of Eternal Darkness + Obsidian Bauble).",
			},
			gear = {
				{ slot = "Head", rank = "alt", item = 22267, name = "Spellweaver's Turban", source = "drop", instance = "Upper Blackrock Spire", boss = "General Drakkisath", bossID = 10363, chance = "23%" },
				{ slot = "Neck", rank = "bis", item = 22403, name = "Nacreous Shell Necklace", source = "drop", instance = "Stratholme Main Gate", boss = "Cannon Master Willey", bossID = 10997, chance = "17%" },
				{ slot = "Neck", rank = "alt", item = 12103, name = "Star of Mystaria", source = "drop", instance = "Stratholme Main Gate", boss = "Grand Crusader Dathrohan", bossID = 10812, chance = "19%" },
				{ slot = "Shoulders", rank = "alt", item = 19050, name = "Mantle of the Timbermaw", source = "craft", profession = "Tailoring", skill = 290, boe = true, pattern = 19218 },
				{ slot = "Back", rank = "bis", item = 272411, name = "Arcanoweave Cloak", source = "pix", cost = 75 },
				{ slot = "Back", rank = "alt", item = 18350, name = "Amplifying Cloak", source = "drop", instance = "Dire Maul West", boss = "Magister Kalendris", bossID = 11487, chance = "21%" },
				{ slot = "Chest", rank = "bis", item = 14152, name = "Robe of the Archmage", source = "craft", profession = "Tailoring", skill = 295, boe = false, pattern = 14513,
					tip = "Binds on pickup: only a tailor can make and wear it." },
				{ slot = "Chest", rank = "alt", item = 13314, name = "Alanna's Embrace", source = "drop", instance = "Scholomance", boss = "Ras Frostwhisper", bossID = 10508, chance = "2%" },
				{ slot = "Wrists", rank = "alt", item = 18497, name = "Sublime Wristguards", source = "drop", instance = "Dire Maul North", boss = "Guard Slip'kik", bossID = 14323, chance = "12%" },
				{ slot = "Hands", rank = "alt", item = 13253, name = "Hands of Power", source = "drop", instance = "Lower Blackrock Spire", boss = "Quartermaster Zigris", bossID = 9736, chance = "9%" },
				{ slot = "Waist", rank = "bis", item = 18405, name = "Belt of the Archmage", source = "craft", profession = "Tailoring", skill = 295, boe = true, pattern = 18414 },
				{ slot = "Waist", rank = "alt", item = 272393, name = "Magician's Cord", source = "pix", cost = 100 },
				{ slot = "Legs", rank = "alt", item = 13170, name = "Skyshroud Leggings", source = "drop", instance = "Lower Blackrock Spire", boss = "Highlord Omokk", bossID = 9196, chance = "15%" },
				{ slot = "Feet", rank = "alt", item = 13369, name = "Fire Striders", source = "drop", instance = "Stratholme Main Gate", boss = "Grand Crusader Dathrohan", bossID = 10812, chance = "17%" },
				{ slot = "Ring", rank = "bis", item = 272406, name = "Channeler's Ring", source = "pix", cost = 75 },
				{ slot = "Ring", rank = "bis", item = 22339, name = "Rune Band of Wizardry", source = "drop", instance = "Upper Blackrock Spire", boss = "Lord Valthalak", bossID = 16042, chance = "24%" },
				{ slot = "Ring", rank = "alt", item = 13392, name = "The Postmaster's Seal", source = "drop", instance = "Stratholme Main Gate", boss = "Postmaster Malown", bossID = 11143, chance = "15%" },
				{ slot = "Trinket", rank = "bis", item = 272438, name = "Weakness Analyzer", source = "pix", cost = 125 },
				{ slot = "Trinket", rank = "bis", item = 13968, name = "Eye of the Beast", source = "quest", faction = "A",
					quest = 5102, questName = "General Drakkisath's Demise", npc = "Marshal Maxwell", map = "Burning Steppes", x = 84.7, y = 68.9,
					chain = "General Drakkisath's Command", instance = "Upper Blackrock Spire" },
				{ slot = "Trinket", rank = "bis", item = 13968, name = "Eye of the Beast", source = "quest", faction = "H",
					quest = 4974, questName = "For The Horde!", npc = "Thrall", map = "Orgrimmar", x = 32.0, y = 37.8,
					chain = "Warlord's Command, Eitrigg's Wisdom", instance = "Upper Blackrock Spire" },
				{ slot = "Trinket", rank = "alt", item = 12930, name = "Briarwood Reed", source = "drop", instance = "Upper Blackrock Spire", boss = "Jed Runewatcher", bossID = 10509, chance = "39%" },
				{ slot = "Two-Hand", rank = "bis", item = 944, name = "Elemental Mage Staff", source = "boe",
					farm = "Very rare world drop (under 0.2% from Blackrock Spire and Scholomance trash); buy it on the Auction House." },
				{ slot = "Two-Hand", rank = "alt", item = 13937, name = "Headmaster's Charge", source = "drop", instance = "Scholomance", boss = "Darkmaster Gandling", bossID = 1853, chance = "2%" },
				{ slot = "Wand", rank = "bis", item = 13938, name = "Bonecreeper Stylus", source = "drop", instance = "Scholomance", boss = "Darkmaster Gandling", bossID = 1853, chance = "11%" },
				{ slot = "Wand", rank = "alt", item = 22408, name = "Ritssyn's Wand of Bad Mojo", source = "drop", instance = "Stratholme Service Entrance", boss = "Baron Rivendare", bossID = 10440, chance = "17%" },
			},
		},
	},
})
