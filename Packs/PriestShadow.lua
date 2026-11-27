-- Priest (Shadow) pre-raid pack (sources: Icy Veins WoW Forever database, timesaver.gg Forever BiS).
local _, ns = ...

ns.RegisterClass({
	class = "PRIEST",

	-- Tier 0.5: Deliana (Ironforge) / Mokvar (Orgrimmar) stage quests and their reward choices.
	t05 = {
		stages = {
			{ A = 84151, H = 84158, rewards = {
				{ item = 226949, name = "Virtuous Bracers", roles = { "HEALER" } },
				{ item = 226953, name = "Virtuous Wraps", roles = { "DAMAGER" } },
			} },
			{ A = 84167, H = 84174, rewards = {
				{ item = 227346, name = "Dawn Gloves and Belt Set", roles = { "HEALER" } },
				{ item = 227347, name = "Twilight Gloves and Belt Set", roles = { "DAMAGER" } },
			} },
			{ A = 84183, H = 84190, rewards = {
				{ item = 227371, name = "Dawn Boots, Legs, and Shoulders Set", roles = { "HEALER" } },
				{ item = 227372, name = "Twilight Boots, Legs, and Shoulders Set", roles = { "DAMAGER" } },
			} },
			{ A = 84199, H = 84206, rewards = {
				{ item = 227393, name = "Dawn Helm and Chestpiece Set", roles = { "HEALER" } },
				{ item = 227394, name = "Twilight Helm and Chestpiece Set", roles = { "DAMAGER" } },
			} },
		},
		beads = {
			DAMAGER = "Beads of Ogre Mojo (12 Intellect, 7 Stamina, +13 spell damage and healing)",
			HEALER = "Beads of Ogre Mojo (12 Intellect, 7 Stamina, +13 spell damage and healing)",
		},
	},

	packs = {
		{
			role = "DAMAGER",
			spec = "Shadow",
			notes = {
				"Stat priority: Hit (to 17% with talents) > Spell Crit > Shadow Damage > Intellect > Spirit > Stamina.",
				"The Postmaster set (5 pieces) adds +23 spell power at 3 and 1% hit at 5 pieces.",
				"Tier 0.5 Twilight pieces are an option for any slot the questline covers.",
			},
			gear = {
				{ slot = "Head", rank = "bis", item = 13390, name = "The Postmaster's Band", source = "drop",
					instance = "Stratholme Main Gate", boss = "Postmaster Malown", bossID = 11143, chance = "4%",
					tip = "Malown appears after opening the Stratholme postboxes." },
				{ slot = "Head", rank = "alt", item = 16698, name = "Dreadmist Mask", source = "drop",
					instance = "Scholomance", boss = "Darkmaster Gandling", bossID = 1853, chance = "11%" },

				{ slot = "Neck", rank = "bis", item = 19426, name = "Orb of the Darkmoon", source = "vendor",
					npc = "Gelvas Grimegate", npcID = 14828, map = "Elwynn Forest", x = 41.5, y = 68.9,
					cost = "1,200 Darkmoon Prize Tickets", tip = "Sold at the Darkmoon Faire ticket redemption." },
				{ slot = "Neck", rank = "alt", item = 22403, name = "Nacreous Shell Necklace", source = "drop",
					instance = "Stratholme Main Gate", boss = "Cannon Master Willey", bossID = 10997, chance = "17%" },

				{ slot = "Shoulders", rank = "bis", item = 16701, name = "Dreadmist Mantle", source = "drop",
					instance = "Scholomance", boss = "Jandice Barov", bossID = 10503, chance = "19%" },
				{ slot = "Shoulders", rank = "alt", item = 16689, name = "Magister's Mantle", source = "drop",
					instance = "Scholomance", boss = "Ras Frostwhisper", bossID = 10508, chance = "17%" },

				{ slot = "Back", rank = "bis", item = 279269, name = "Fel Cape", source = "craft",
					profession = "Tailoring", skill = 300, boe = true, pattern = 279318,
					mats = "5 Bolt of Runecloth, 1 Mooncloth, 1 Malleable Essence of Nature" },
				{ slot = "Back", rank = "alt", item = 18350, name = "Amplifying Cloak", source = "drop",
					instance = "Dire Maul West", boss = "Magister Kalendris", bossID = 11487, chance = "21%" },

				{ slot = "Chest", rank = "bis", item = 13388, name = "The Postmaster's Tunic", source = "drop",
					instance = "Stratholme Main Gate", boss = "Postmaster Malown", bossID = 11143, chance = "16%" },
				{ slot = "Chest", rank = "alt", item = 16688, name = "Magister's Robes", source = "drop",
					instance = "Upper Blackrock Spire", boss = "General Drakkisath", bossID = 10363, chance = "10%" },

				{ slot = "Wrists", rank = "bis", item = 22313, name = "Ironweave Bracers", source = "drop",
					instance = "Upper Blackrock Spire", boss = "Halycon", bossID = 10220, chance = "25%" },
				{ slot = "Wrists", rank = "alt", item = 254067, name = "Netherpearl Cuffs", source = "craft",
					profession = "Tailoring", skill = 205, boe = false, pattern = 254068,
					patternFrom = "Jim'bek (The Barrens) or Mivin Shadowweave (Redridge Mountains), 60 Merchant's Favor" },

				{ slot = "Hands", rank = "bis", item = 16692, name = "Devout Gloves", source = "drop",
					instance = "Stratholme Main Gate", boss = "Archivist Galford", bossID = 10811, chance = "18%",
					tip = "Bind on equip, also on the Auction House; needed later for Tier 0.5." },
				{ slot = "Hands", rank = "alt", item = 18407, name = "Felcloth Gloves", source = "craft",
					profession = "Tailoring", skill = 280, boe = true, pattern = 18415,
					patternFrom = "Knot Thimblejack's Cache in Dire Maul" },

				{ slot = "Waist", rank = "bis", item = 18405, name = "Belt of the Archmage", source = "craft",
					profession = "Tailoring", skill = 295, boe = true, pattern = 18414,
					mats = "16 Bolt of Runecloth, 8 Mooncloth, 10 Essence of Fire, 10 Essence of Water, 6 Rune Thread, 4 Large Brilliant Shard, dyes" },
				{ slot = "Waist", rank = "alt", item = 22306, name = "Ironweave Belt", source = "drop",
					instance = "Lower Blackrock Spire", boss = "Mor Grayhoof", bossID = 16080, chance = "9%",
					tip = "Mor Grayhoof is a summoned Blackrock Spire boss." },

				{ slot = "Legs", rank = "bis", item = 13389, name = "The Postmaster's Trousers", source = "drop",
					instance = "Stratholme Main Gate", boss = "Postmaster Malown", bossID = 11143, chance = "20%" },
				{ slot = "Legs", rank = "alt", item = 16687, name = "Magister's Leggings", source = "drop",
					instance = "Stratholme Service Entrance", boss = "Baron Rivendare", bossID = 10440, chance = "7%" },

				{ slot = "Feet", rank = "bis", item = 13391, name = "The Postmaster's Treads", source = "drop",
					instance = "Stratholme Main Gate", boss = "Postmaster Malown", bossID = 11143, chance = "18%" },
				{ slot = "Feet", rank = "alt", item = 16704, name = "Dreadmist Sandals", source = "drop",
					instance = "Stratholme Service Entrance", boss = "Baroness Anastari", bossID = 10436, chance = "18%" },

				{ slot = "Ring", rank = "bis", item = 13392, name = "The Postmaster's Seal", source = "drop",
					instance = "Stratholme Main Gate", boss = "Postmaster Malown", bossID = 11143, chance = "15%" },
				{ slot = "Ring", rank = "bis", item = 22339, name = "Rune Band of Wizardry", source = "drop",
					instance = "Upper Blackrock Spire", boss = "Lord Valthalak", bossID = 16042, chance = "24%",
					tip = "Lord Valthalak is a summoned Blackrock Spire boss." },
				{ slot = "Ring", rank = "alt", item = 22433, name = "Don Mauricio's Band of Domination", source = "drop",
					instance = "Scholomance", boss = "Darkmaster Gandling", bossID = 1853, chance = "13%" },

				{ slot = "Trinket", rank = "bis", item = 274615, name = "Heart of the Primeval", source = "drop",
					instance = "The Drowned City", boss = "Primeval Elemental", bossID = 263886, chance = "35%" },
				{ slot = "Trinket", rank = "bis", item = 270276, name = "Cleansed Vilebranch Icon", source = "quest", faction = "A",
					quest = 2994, questName = "Saving Sharpbeak", npc = "Gryphon Master Talonaxe",
					map = "The Hinterlands", x = 9.8, y = 44.5,
					chain = "Witherbark Cages, The Altar of Zul, Thadius Grimshade, Nekrum's Medallion, The Divination, Return to the Hinterlands" },
				{ slot = "Trinket", rank = "bis", item = 270225, name = "Jewel of the Guard Captain", source = "quest", faction = "H",
					quest = 7862, questName = "Job Opening: Guard Captain of Revantusk Village", npc = "Call to Arms!",
					map = "The Hinterlands", x = 79.0, y = 79.1,
					endNpc = "Primal Torntusk", endMap = "The Hinterlands", endX = 78.2, endY = 81.3,
					tip = "Starts from the Call to Arms! sign in Revantusk Village." },
				{ slot = "Trinket", rank = "alt", item = 13213, name = "Smolderweb's Eye", source = "drop",
					instance = "Lower Blackrock Spire", boss = "Mother Smolderweb", bossID = 10596, chance = "25%" },

				{ slot = "Main Hand", rank = "bis", item = 18372, name = "Blade of the New Moon", source = "drop",
					instance = "Dire Maul West", boss = "Immol'thar", bossID = 11496, chance = "20%" },
				{ slot = "Main Hand", rank = "alt", item = 13349, name = "Scepter of the Unholy", source = "drop",
					instance = "Stratholme Service Entrance", boss = "Baron Rivendare", bossID = 10440, chance = "16%" },

				{ slot = "Off Hand", rank = "bis", item = 13353, name = "Book of the Dead", source = "drop",
					instance = "Stratholme Main Gate", boss = "Grand Crusader Dathrohan", bossID = 10812, chance = "2%" },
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
