-- Warlock pre-raid packs (sources: Icy Veins WoW Forever database, picks from timesaver.gg Destruction list).
local _, ns = ...

ns.RegisterClass({
	class = "WARLOCK",

	-- Tier 0: Dreadmist Raiment.
	t0 = {
		{ slot = "Wrists", item = 16703, name = "Dreadmist Bracers", boe = true,
			instance = "Lower Blackrock Spire", boss = "Quartermaster Zigris", bossID = 9736, chance = "12%",
			farm = "Blackhand Dreadweavers, Firebrand Dreadweavers and Smolderthorn Seers in Blackrock Spire drop it too." },
		{ slot = "Waist", item = 16702, name = "Dreadmist Belt", boe = true,
			instance = "Scholomance",
			farm = "Trash only: Scholomance Necromancers, and Thuzadin Shadowcasters, Thuzadin Necromancers and Crimson Conjurors in Stratholme (about 2%)." },
		{ slot = "Hands", item = 16705, name = "Dreadmist Wraps", boe = true,
			instance = "Scholomance", boss = "Lorekeeper Polkelt", bossID = 10901, chance = "17%" },
		{ slot = "Feet", item = 16704, name = "Dreadmist Sandals", boe = false,
			instance = "Stratholme Service Entrance", boss = "Baroness Anastari", bossID = 10436, chance = "18%" },
		{ slot = "Legs", item = 16699, name = "Dreadmist Leggings", boe = false,
			instance = "Stratholme Service Entrance", boss = "Baron Rivendare", bossID = 10440, chance = "11%" },
		{ slot = "Shoulders", item = 16701, name = "Dreadmist Mantle", boe = false,
			instance = "Scholomance", boss = "Jandice Barov", bossID = 10503, chance = "19%" },
		{ slot = "Head", item = 16698, name = "Dreadmist Mask", boe = false,
			instance = "Scholomance", boss = "Darkmaster Gandling", bossID = 1853, chance = "11%" },
		{ slot = "Chest", item = 16700, name = "Dreadmist Robe", boe = false,
			instance = "Upper Blackrock Spire", boss = "General Drakkisath", bossID = 10363, chance = "11%" },
	},

	-- Tier 0.5: Deathmist Raiment. Every stage hands out its pieces outright.
	t05 = {
		stages = {
			{ A = 84153, H = 84161, fixed = true, rewards = {
				{ item = 226907, name = "Deathmist Bracers", roles = { "DAMAGER" } },
			} },
			{ A = 84169, H = 84177, fixed = true, rewards = {
				{ item = 226911, name = "Deathmist Wraps", roles = { "DAMAGER" } },
				{ item = 226905, name = "Deathmist Belt", roles = { "DAMAGER" } },
			} },
			{ A = 84185, H = 84193, fixed = true, rewards = {
				{ item = 226908, name = "Deathmist Sandals", roles = { "DAMAGER" } },
				{ item = 226910, name = "Deathmist Leggings", roles = { "DAMAGER" } },
				{ item = 226912, name = "Deathmist Mantle", roles = { "DAMAGER" } },
			} },
			{ A = 84201, H = 84209, fixed = true, rewards = {
				{ item = 226909, name = "Deathmist Mask", roles = { "DAMAGER" } },
				{ item = 226906, name = "Deathmist Robe", roles = { "DAMAGER" } },
			} },
		},
		beads = { DAMAGER = "Beads of Ogre Mojo (12 Intellect, 7 Stamina, up to 13 spell damage and healing)" },
	},

	packs = {
		{
			role = "DAMAGER",
			spec = "Destruction",
			notes = {
				"Stat priority: Hit up to 17% (spell hit cap) > Spell Power > Crit > Haste > Intellect / Spirit.",
				"The Postmaster set gives +23 spell power at 3 pieces and 1% hit at 5 pieces; the list is scored for Destruction, other specs can use it as caster gear.",
				"Deathmist Mask (Tier 0.5, 1% hit, 24 Intellect, 18 spell power) is a strong head choice once the questline is done.",
			},
			gear = {
				{ slot = "Head", rank = "bis", item = 13390, name = "The Postmaster's Band", source = "drop",
					instance = "Stratholme Main Gate", boss = "Postmaster Malown", bossID = 11143, chance = "4%" },
				{ slot = "Head", rank = "alt", item = 16686, name = "Magister's Crown", source = "drop",
					instance = "Scholomance", boss = "Darkmaster Gandling", bossID = 1853, chance = "9%" },

				{ slot = "Neck", rank = "bis", item = 19426, name = "Orb of the Darkmoon", source = "vendor",
					npc = "Gelvas Grimegate", npcID = 14828, map = "Elwynn Forest", x = 41.5, y = 68.9,
					cost = "1,200 Darkmoon Prize Tickets",
					tip = "Only while the Darkmoon Faire is in town." },
				{ slot = "Neck", rank = "alt", item = 22403, name = "Nacreous Shell Necklace", source = "drop",
					instance = "Stratholme Main Gate", boss = "Cannon Master Willey", bossID = 10997, chance = "17%" },

				{ slot = "Shoulders", rank = "bis", item = 273942, name = "Demonheart Spaulders", source = "craft",
					profession = "Tailoring", skill = 300, boe = true, pattern = 274010,
					mats = "16 Bolt of Runecloth, 8 Rune Thread, 2 Mooncloth, 3 Malleable Essence of Nature" },
				{ slot = "Shoulders", rank = "alt", item = 16689, name = "Magister's Mantle", source = "drop",
					instance = "Scholomance", boss = "Ras Frostwhisper", bossID = 10508, chance = "17%" },

				{ slot = "Back", rank = "bis", item = 15421, name = "Shroud of the Exile", source = "quest",
					quest = 5944, questName = "In Dreams", npc = "Highlord Taelan Fordring", npcID = 1842,
					map = "Western Plaguelands", x = 42.0, y = 14.8,
					endNpc = "Lord Tirion Fordring", endMap = "Western Plaguelands", endX = 53.9, endY = 24.5,
					tip = "Escort Taelan out of Hearthglen." },
				{ slot = "Back", rank = "alt", item = 11623, name = "Spritecaster Cape", source = "drop",
					instance = "Blackrock Depths", boss = "Houndmaster Grebmar", bossID = 9319, chance = "25%" },

				{ slot = "Chest", rank = "bis", item = 13388, name = "The Postmaster's Tunic", source = "drop",
					instance = "Stratholme Main Gate", boss = "Postmaster Malown", bossID = 11143, chance = "16%" },
				{ slot = "Chest", rank = "alt", item = 14153, name = "Robe of the Void", source = "craft",
					profession = "Tailoring", skill = 295, boe = false, pattern = 14514,
					patternFrom = "Darkmaster Gandling in Scholomance (9%)",
					mats = "40 Felcloth, 20 Demonic Rune, 12 Bolt of Runecloth, 8 Essence of Fire, 8 Essence of Undeath, 10 Viridian Dye, 2 Rune Thread" },

				{ slot = "Wrists", rank = "bis", item = 22313, name = "Ironweave Bracers", source = "drop",
					instance = "Upper Blackrock Spire", boss = "Halycon", bossID = 10220, chance = "25%" },
				{ slot = "Wrists", rank = "alt", item = 254123, name = "Runecloth Cuffs", source = "craft",
					profession = "Tailoring", skill = 250, boe = true, pattern = 254124,
					patternFrom = "Sold by Pexmit in Mount Hyjal, or quest Threading a Solution",
					mats = "5 Bolt of Runecloth, 1 Ironweb Spider Silk, 1 Rune Thread" },

				{ slot = "Hands", rank = "bis", item = 273941, name = "Demonheart Gloves", source = "craft",
					profession = "Tailoring", skill = 300, boe = true, pattern = 274009,
					mats = "16 Bolt of Runecloth, 8 Rune Thread, 2 Mooncloth, 3 Malleable Essence of Nature" },
				{ slot = "Hands", rank = "alt", item = 16692, name = "Devout Gloves", source = "drop",
					instance = "Stratholme Main Gate", boss = "Archivist Galford", bossID = 10811, chance = "18%",
					tip = "Bind on equip, also on the Auction House." },

				{ slot = "Waist", rank = "bis", item = 18405, name = "Belt of the Archmage", source = "craft",
					profession = "Tailoring", skill = 295, boe = true, pattern = 18414,
					mats = "16 Bolt of Runecloth, 8 Mooncloth, 6 Rune Thread, 4 Large Brilliant Shard, 10 Essence of Fire, 10 Essence of Water, 8 Ghost Dye, 10 Viridian Dye" },
				{ slot = "Waist", rank = "alt", item = 22306, name = "Ironweave Belt", source = "drop",
					instance = "Lower Blackrock Spire", boss = "Mor Grayhoof", bossID = 16080, chance = "9%" },

				{ slot = "Legs", rank = "bis", item = 13389, name = "The Postmaster's Trousers", source = "drop",
					instance = "Stratholme Main Gate", boss = "Postmaster Malown", bossID = 11143, chance = "20%" },
				{ slot = "Legs", rank = "alt", item = 273940, name = "Demonheart Leggings", source = "craft",
					profession = "Tailoring", skill = 300, boe = true, pattern = 274008,
					mats = "22 Bolt of Runecloth, 8 Rune Thread, 3 Mooncloth, 5 Malleable Essence of Nature" },

				{ slot = "Feet", rank = "bis", item = 13391, name = "The Postmaster's Treads", source = "drop",
					instance = "Stratholme Main Gate", boss = "Postmaster Malown", bossID = 11143, chance = "18%" },
				{ slot = "Feet", rank = "alt", item = 22311, name = "Ironweave Boots", source = "drop",
					instance = "Upper Blackrock Spire", boss = "The Beast", bossID = 10430, chance = "17%" },

				{ slot = "Ring", rank = "bis", item = 13392, name = "The Postmaster's Seal", source = "drop",
					instance = "Stratholme Main Gate", boss = "Postmaster Malown", bossID = 11143, chance = "15%" },
				{ slot = "Ring", rank = "bis", item = 22339, name = "Rune Band of Wizardry", source = "drop",
					instance = "Upper Blackrock Spire", boss = "Lord Valthalak", bossID = 16042, chance = "24%" },
				{ slot = "Ring", rank = "alt", item = 22433, name = "Don Mauricio's Band of Domination", source = "drop",
					instance = "Scholomance", boss = "Darkmaster Gandling", bossID = 1853, chance = "13%" },

				{ slot = "Trinket", rank = "bis", item = 274615, name = "Heart of the Primeval", source = "drop",
					instance = "The Drowned City", boss = "Primeval Elemental", bossID = 263886, chance = "35%" },
				{ slot = "Trinket", rank = "bis", item = 18354, name = "Pimgib's Collar", source = "drop",
					instance = "Dire Maul West", boss = "Pimgib", bossID = 14349, chance = "32%" },
				{ slot = "Trinket", rank = "alt", item = 13213, name = "Smolderweb's Eye", source = "drop",
					instance = "Lower Blackrock Spire", boss = "Mother Smolderweb", bossID = 10596, chance = "25%" },

				{ slot = "Main Hand", rank = "bis", item = 22383, name = "Sageblade", source = "craft",
					profession = "Blacksmithing", skill = 300, boe = true, pattern = 22389,
					patternFrom = "Rare drop from Blackrock Spire and Stratholme trash (Rookery Guardian, Smolderthorn Seer)",
					mats = "12 Arcanite Bar, 4 Enchanted Leather, 2 Flask of Supreme Power, 2 Nexus Crystal" },
				{ slot = "Main Hand", rank = "alt", item = 13964, name = "Witchblade", source = "drop",
					instance = "Scholomance", boss = "Darkmaster Gandling", bossID = 1853, chance = "13%" },

				{ slot = "Off Hand", rank = "bis", item = 22253, name = "Tome of the Lost", source = "drop",
					instance = "Upper Blackrock Spire", boss = "General Drakkisath", bossID = 10363, chance = "25%" },
				{ slot = "Off Hand", rank = "alt", item = 18316, name = "Obsidian Bauble", source = "drop",
					instance = "Dire Maul East", boss = "Pusillin", bossID = 14354, chance = "19%" },

				{ slot = "Wand", rank = "bis", item = 279246, name = "Torch of Light", source = "craft",
					profession = "Enchanting", skill = 300, boe = true, pattern = 279295,
					mats = "6 Large Brilliant Shard, 5 Lesser Eternal Essence, 1 Nexus Crystal, 2 Malleable Essence of Nature" },
				{ slot = "Wand", rank = "alt", item = 22408, name = "Ritssyn's Wand of Bad Mojo", source = "drop",
					instance = "Stratholme Service Entrance", boss = "Baron Rivendare", bossID = 10440, chance = "17%" },
			},
		},
	},
})
