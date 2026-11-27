-- Rogue pre-raid packs (sources: Icy Veins WoW Forever gear guides and database).
local _, ns = ...

ns.RegisterClass({
	class = "ROGUE",

	-- Tier 0: Shadowcraft Armor.
	t0 = {
		{ slot = "Wrists", item = 16710, name = "Shadowcraft Bracers", boe = true,
			instance = "Scholomance", boss = "Instructor Malicia", bossID = 10505, chance = "5%",
			farm = "Scholomance Occultists, Plague Ghouls and Risen Constructs in Scholomance drop it too." },
		{ slot = "Waist", item = 16713, name = "Shadowcraft Belt", boe = true,
			instance = "Lower Blackrock Spire", boss = "Quartermaster Zigris", bossID = 9736, chance = "10%",
			farm = "Blackhand Assassins and other Blackrock Spire trash drop it too." },
		{ slot = "Hands", item = 16712, name = "Shadowcraft Gloves", boe = true,
			instance = "Lower Blackrock Spire", boss = "Shadow Hunter Vosh'gajin", bossID = 9236, chance = "17%" },
		{ slot = "Feet", item = 16711, name = "Shadowcraft Boots", boe = false,
			instance = "Scholomance", boss = "Rattlegore", bossID = 11622, chance = "19%" },
		{ slot = "Legs", item = 16709, name = "Shadowcraft Pants", boe = false,
			instance = "Stratholme Service Entrance", boss = "Baron Rivendare", bossID = 10440, chance = "10%" },
		{ slot = "Shoulders", item = 16708, name = "Shadowcraft Spaulders", boe = false,
			instance = "Stratholme Main Gate", boss = "Cannon Master Willey", bossID = 10997, chance = "18%" },
		{ slot = "Head", item = 16707, name = "Shadowcraft Cap", boe = false,
			instance = "Scholomance", boss = "Darkmaster Gandling", bossID = 1853, chance = "9%" },
		{ slot = "Chest", item = 16721, name = "Shadowcraft Tunic", boe = false,
			instance = "Upper Blackrock Spire", boss = "General Drakkisath", bossID = 10363, chance = "8%" },
	},

	-- Tier 0.5: Darkmantle Armor. Every stage hands out all its pieces (no choice).
	t05 = {
		stages = {
			{ A = 84152, H = 84159, fixed = true, rewards = {
				{ item = 226830, name = "Darkmantle Bracers", roles = { "DAMAGER" } },
			} },
			{ A = 84168, H = 84175, fixed = true, rewards = {
				{ item = 226828, name = "Darkmantle Grips", roles = { "DAMAGER" } },
				{ item = 226832, name = "Darkmantle Belt", roles = { "DAMAGER" } },
			} },
			{ A = 84184, H = 84191, fixed = true, rewards = {
				{ item = 226831, name = "Darkmantle Footpads", roles = { "DAMAGER" } },
				{ item = 226827, name = "Darkmantle Pants", roles = { "DAMAGER" } },
				{ item = 226826, name = "Darkmantle Spaulders", roles = { "DAMAGER" } },
			} },
			{ A = 84200, H = 84207, fixed = true, rewards = {
				{ item = 226829, name = "Darkmantle Cap", roles = { "DAMAGER" } },
				{ item = 226825, name = "Darkmantle Tunic", roles = { "DAMAGER" } },
			} },
		},
		beads = { DAMAGER = "Beads of Ogre Might (1% hit, 24 attack power)" },
	},

	packs = {
		{
			role = "DAMAGER",
			spec = "Combat / Assassination / Subtlety",
			notes = {
				"Darkmantle Cap, Spaulders, Tunic, Bracers and Footpads (Tier 0.5) are best in slot for head, shoulders, chest, wrists and feet.",
				"Stat priority: hit up to 8%, then Agility, crit, Strength and attack power.",
				"Combat wants a slow sword or mace in the main hand; Assassination and Subtlety use daggers.",
			},
			gear = {
				-- Head (Darkmantle Cap is BiS)
				{ slot = "Head", rank = "bis", item = 13404, name = "Mask of the Unforgiven", source = "drop",
					instance = "Stratholme Main Gate", boss = "The Unforgiven", bossID = 10516, chance = "17%" },
				{ slot = "Head", rank = "alt", item = 12587, name = "Eye of Rend", source = "drop",
					instance = "Upper Blackrock Spire", boss = "Warchief Rend Blackhand", bossID = 10429, chance = "16%" },

				-- Neck (Beads of Ogre Might from the Tier 0.5 chain is the alternative)
				{ slot = "Neck", rank = "bis", item = 15411, name = "Mark of Fordring", source = "quest",
					quest = 5944, questName = "In Dreams", npc = "Highlord Taelan Fordring", npcID = 1842,
					map = "Western Plaguelands", x = 42.0, y = 14.8,
					endNpc = "Lord Tirion Fordring", endNpcID = 12126, endMap = "Western Plaguelands", endX = 53.9, endY = 24.5,
					tip = "Escort Taelan Fordring out of Hearthglen." },

				-- Shoulders (Darkmantle Spaulders are BiS)
				{ slot = "Shoulders", rank = "bis", item = 15058, name = "Stormshroud Shoulders", source = "craft",
					profession = "Leatherworking", skill = 270, boe = true },
				{ slot = "Shoulders", rank = "alt", item = 12927, name = "Truestrike Shoulders", source = "drop",
					instance = "Upper Blackrock Spire", boss = "Pyroguard Emberseer", bossID = 9816, chance = "20%" },

				-- Back
				{ slot = "Back", rank = "bis", item = 272414, name = "Howler's Furs", source = "pix", cost = 75 },
				{ slot = "Back", rank = "alt", item = 13340, name = "Cape of the Black Baron", source = "drop",
					instance = "Stratholme Service Entrance", boss = "Baron Rivendare", bossID = 10440, chance = "14%" },

				-- Chest (Darkmantle Tunic is BiS)
				{ slot = "Chest", rank = "bis", item = 252483, name = "Dawn Armor", source = "craft",
					profession = "Leatherworking", skill = 300, boe = true },
				{ slot = "Chest", rank = "alt", item = 252484, name = "Timbermaw Tunic", source = "craft",
					profession = "Leatherworking", skill = 300, boe = true },

				-- Wrists (Darkmantle Bracers are BiS)
				{ slot = "Wrists", rank = "bis", item = 18375, name = "Bracers of the Eclipse", source = "drop",
					instance = "Dire Maul West", boss = "Prince Tortheldrin", bossID = 11486, chance = "15%" },

				-- Hands
				{ slot = "Hands", rank = "bis", item = 15063, name = "Devilsaur Gauntlets", source = "craft",
					profession = "Leatherworking", skill = 265, boe = true },
				{ slot = "Hands", rank = "alt", item = 21278, name = "Stormshroud Gloves", source = "craft",
					profession = "Leatherworking", skill = 290, boe = true },

				-- Waist
				{ slot = "Waist", rank = "bis", item = 272395, name = "Assassin's Waistguard", source = "pix", cost = 100 },
				{ slot = "Waist", rank = "alt", item = 19044, name = "Might of the Timbermaw", source = "craft",
					profession = "Leatherworking", skill = 265, boe = true },

				-- Legs
				{ slot = "Legs", rank = "bis", item = 15062, name = "Devilsaur Leggings", source = "craft",
					profession = "Leatherworking", skill = 290, boe = true },
				{ slot = "Legs", rank = "alt", item = 15057, name = "Stormshroud Pants", source = "craft",
					profession = "Leatherworking", skill = 250, boe = true },

				-- Feet (Darkmantle Footpads are BiS)
				{ slot = "Feet", rank = "bis", item = 18506, name = "Mongoose Boots", source = "craft",
					profession = "Leatherworking", skill = 290, boe = true },
				{ slot = "Feet", rank = "alt", item = 13210, name = "Pads of the Dread Wolf", source = "drop",
					instance = "Upper Blackrock Spire", boss = "Halycon", bossID = 10220, chance = "22%" },

				-- Rings
				{ slot = "Ring", rank = "bis", item = 272408, name = "Cutthroat's Signet", source = "pix", cost = 75 },
				{ slot = "Ring", rank = "bis", item = 17713, name = "Blackstone Ring", source = "drop",
					instance = "Maraudon", boss = "Princess Theradras", bossID = 12201, chance = "48%" },
				{ slot = "Ring", rank = "alt", item = 18500, name = "Tarnished Elven Ring", source = "drop",
					instance = "Dire Maul North", farm = "Gordok Tribute chest after a tribute run (25%)." },

				-- Trinkets
				{ slot = "Trinket", rank = "bis", item = 11815, name = "Hand of Justice", source = "drop",
					instance = "Blackrock Depths", boss = "Emperor Dagran Thaurissan", bossID = 9019, chance = "17%" },
				{ slot = "Trinket", rank = "bis", item = 22321, name = "Heart of Wyrmthalak", source = "drop",
					instance = "Lower Blackrock Spire", boss = "Overlord Wyrmthalak", bossID = 9568, chance = "17%" },
				{ slot = "Trinket", rank = "alt", item = 272437, name = "Adaptive Combat Assistant", source = "pix", cost = 125 },

				-- Combat weapons
				{ slot = "Main Hand", rank = "bis", item = 6622, name = "Sword of Zeal", source = "boe",
					farm = "Rare world drop; Skarr the Unbreakable and The Razza drop it most often.",
					tip = "Combat." },
				{ slot = "Main Hand", rank = "alt", item = 1728, name = "Teebu's Blazing Longsword", source = "boe",
					tip = "Combat." },
				{ slot = "Off Hand", rank = "bis", item = 871, name = "Flurry Axe", source = "boe",
					farm = "Very rare world drop.", tip = "Combat." },
				{ slot = "Off Hand", rank = "alt", item = 12939, name = "Dal'Rend's Tribal Guardian", source = "drop",
					instance = "Upper Blackrock Spire", boss = "Warchief Rend Blackhand", bossID = 10429, chance = "19%",
					tip = "Combat." },

				-- Dagger weapons
				{ slot = "Main Hand", rank = "bis", item = 12590, name = "Felstriker", source = "drop",
					instance = "Upper Blackrock Spire", boss = "Warchief Rend Blackhand", bossID = 10429, chance = "2%",
					tip = "Assassination and Subtlety dagger." },
				{ slot = "Main Hand", rank = "alt", item = 12783, name = "Heartseeker", source = "craft",
					profession = "Blacksmithing", skill = 300, boe = true, tip = "Assassination dagger." },
				{ slot = "Off Hand", rank = "bis", item = 18392, name = "Distracting Dagger", source = "drop",
					instance = "Dire Maul West", boss = "Prince Tortheldrin", bossID = 11486, chance = "21%",
					tip = "Assassination and Subtlety dagger." },
				{ slot = "Off Hand", rank = "alt", item = 13368, name = "Bonescraper", source = "drop",
					instance = "Stratholme Service Entrance", boss = "Baron Rivendare", bossID = 10440, chance = "6%",
					tip = "Assassination dagger." },

				-- Ranged
				{ slot = "Ranged", rank = "bis", item = 2100, name = "Precisely Calibrated Boomstick", source = "boe",
					farm = "Very rare world drop." },
				{ slot = "Ranged", rank = "alt", item = 18323, name = "Satyr's Bow", source = "drop",
					instance = "Dire Maul East", boss = "Zevrim Thornhoof", bossID = 11490, chance = "23%" },
			},
		},
	},
})
