-- Warrior pre-raid packs (sources: Icy Veins WoW Forever gear guides and database).
local _, ns = ...

ns.RegisterClass({
	class = "WARRIOR",

	-- Tier 0: Battlegear of Valor.
	t0 = {
		{ slot = "Wrists", item = 16735, name = "Bracers of Valor", boe = true,
			instance = "Lower Blackrock Spire", boss = "Quartermaster Zigris", bossID = 9736, chance = "9%",
			farm = "Blackhand Iron Guards and other Blackrock Spire trash drop it too." },
		{ slot = "Waist", item = 16736, name = "Belt of Valor", boe = true,
			instance = "Lower Blackrock Spire",
			farm = "Smolderthorn Berserkers in Blackrock Spire; Patchwork Horrors, Venom Belchers and Bile Spewers in Stratholme." },
		{ slot = "Hands", item = 16737, name = "Gauntlets of Valor", boe = true,
			instance = "Stratholme Service Entrance", boss = "Ramstein the Gorger", bossID = 10439, chance = "18%" },
		{ slot = "Feet", item = 16734, name = "Boots of Valor", boe = false,
			instance = "Scholomance", boss = "Kirtonos the Herald", bossID = 10506, chance = "24%" },
		{ slot = "Legs", item = 16732, name = "Legplates of Valor", boe = false,
			instance = "Stratholme Service Entrance", boss = "Baron Rivendare", bossID = 10440, chance = "11%" },
		{ slot = "Shoulders", item = 16733, name = "Spaulders of Valor", boe = false,
			instance = "Upper Blackrock Spire", boss = "Warchief Rend Blackhand", bossID = 10429, chance = "18%" },
		{ slot = "Head", item = 16731, name = "Helm of Valor", boe = false,
			instance = "Scholomance", boss = "Darkmaster Gandling", bossID = 1853, chance = "9%" },
		{ slot = "Chest", item = 16730, name = "Breastplate of Valor", boe = false,
			instance = "Upper Blackrock Spire", boss = "General Drakkisath", bossID = 10363, chance = "10%" },
	},

	-- Tier 0.5: Immoveable (tank) and Unstoppable (damage) Heroism pieces.
	t05 = {
		stages = {
			{ A = 84154, H = 84162, rewards = {
				{ item = 226865, name = "Wristguards of Heroism", roles = { "TANK" } },
				{ item = 226863, name = "Bracers of Heroism", roles = { "DAMAGER" } },
			} },
			{ A = 84170, H = 84178, rewards = {
				{ item = 227356, name = "Immoveable Gloves and Belt Set", roles = { "TANK" } },
				{ item = 227357, name = "Unstoppable Gloves and Belt Set", roles = { "DAMAGER" } },
			} },
			{ A = 84186, H = 84194, rewards = {
				{ item = 227381, name = "Immoveable Boots, Legs, and Shoulders Set", roles = { "TANK" } },
				{ item = 227382, name = "Unstoppable Boots, Legs, and Shoulders Set", roles = { "DAMAGER" } },
			} },
			{ A = 84202, H = 84210, rewards = {
				{ item = 227403, name = "Immoveable Helm and Chestpiece Set", roles = { "TANK" } },
				{ item = 227404, name = "Unstoppable Helm and Chestpiece Set", roles = { "DAMAGER" } },
			} },
		},
		beads = {
			TANK = "Beads of Ogre Might (+24 Attack Power, +7 Stamina, 1% Hit)",
			DAMAGER = "Beads of Ogre Might (+24 Attack Power, +7 Stamina, 1% Hit)",
		},
	},

	packs = {
		{
			role = "TANK",
			spec = "Protection",
			notes = {
				"Balanced BiS uses the Immoveable Heroism pieces (Faceguard, Handguards, Waistguard, Pauldrons, Sabatons, Breastplate) from the Tier 0.5 questline.",
				"Stack Hit, Expertise and Defense; Stamina and Armor for hard-hitting bosses.",
				"Persuader and Blackskull Shield trade survivability for threat.",
			},
			gear = {
				{ slot = "Head", rank = "bis", item = 12640, name = "Lionheart Helm", source = "craft", profession = "Blacksmithing", skill = 300, boe = true,
					mats = "40 Wicked Claw, 80 Thorium Bar, 12 Arcanite Bar" },
				{ slot = "Head", rank = "alt", item = 22411, name = "Helm of the Executioner", source = "drop",
					instance = "Stratholme Service Entrance", boss = "Baron Rivendare", bossID = 10440, chance = "17%" },

				{ slot = "Neck", rank = "bis", item = 275736, name = "Horn of Ve'han", source = "quest",
					quest = 93848, questName = "Work Well Done", npc = "Tiala Whitemane", map = "Mount Hyjal", x = 68.8, y = 50.5,
					endNpc = "Ketharas", endMap = "Mount Hyjal", endX = 73.3, endY = 81.8,
					chain = "Mount Hyjal chain: A Clever Creature, Ashes of the Legion Ascent, The Staff of the Mountain, Paying Back the Pact, Ve'han's Fall." },
				{ slot = "Neck", rank = "alt", item = 15411, name = "Mark of Fordring", source = "quest",
					quest = 5944, questName = "In Dreams", npc = "Highlord Taelan Fordring", npcID = 1842, map = "Western Plaguelands", x = 42.0, y = 14.8,
					endNpc = "Lord Tirion Fordring", endMap = "Western Plaguelands", endX = 53.9, endY = 24.5,
					tip = "Escort quest; the same quest offers Ornate Adamantium Breastplate instead." },

				{ slot = "Shoulders", rank = "bis", item = 287022, name = "Spaulders of Containment", source = "boe",
					farm = "Very rare world drop (Slavering Hounds, Strashaz Enchantresses, Alcaz Jailers); buy it on the Auction House." },
				{ slot = "Shoulders", rank = "alt", item = 12557, name = "Ebonsteel Spaulders", source = "drop",
					instance = "Blackrock Depths", boss = "Princess Moira Bronzebeard", bossID = 8929, chance = "21%" },

				{ slot = "Back", rank = "bis", item = 272415, name = "Stalwart Cloak", source = "pix", cost = 75 },
				{ slot = "Back", rank = "alt", item = 13340, name = "Cape of the Black Baron", source = "drop",
					instance = "Stratholme Service Entrance", boss = "Baron Rivendare", bossID = 10440, chance = "14%" },

				{ slot = "Chest", rank = "bis", item = 18503, name = "Kromcrush's Chestplate", source = "drop",
					instance = "Dire Maul North", boss = "Captain Kromcrush", bossID = 14325, chance = "33%" },
				{ slot = "Chest", rank = "alt", item = 11726, name = "Savage Gladiator Chain", source = "drop",
					instance = "Blackrock Depths", boss = "Gorosh the Dervish", bossID = 9027, chance = "9%" },

				{ slot = "Wrists", rank = "bis", item = 13951, name = "Vigorsteel Vambraces", source = "drop",
					instance = "Scholomance", boss = "Darkmaster Gandling", bossID = 1853, chance = "13%" },
				{ slot = "Wrists", rank = "alt", item = 12936, name = "Battleborn Armbraces", source = "drop",
					instance = "Upper Blackrock Spire", boss = "Warchief Rend Blackhand", bossID = 10429, chance = "18%" },

				{ slot = "Hands", rank = "bis", item = 12639, name = "Stronghold Gauntlets", source = "craft", profession = "Blacksmithing", skill = 300, boe = true,
					mats = "10 Essence of Earth, 15 Arcanite Bar, 4 Blue Sapphire" },
				{ slot = "Hands", rank = "alt", item = 13162, name = "Reiver Claws", source = "drop",
					instance = "Lower Blackrock Spire", boss = "Overlord Wyrmthalak", bossID = 9568, chance = "16%" },

				{ slot = "Waist", rank = "bis", item = 272403, name = "Valiant's Waistguard", source = "pix", cost = 100 },
				{ slot = "Waist", rank = "alt", item = 13142, name = "Brigam Girdle", source = "drop",
					instance = "Upper Blackrock Spire", boss = "General Drakkisath", bossID = 10363, chance = "23%" },

				{ slot = "Legs", rank = "bis", item = 13498, name = "Handcrafted Mastersmith Leggings", source = "drop",
					instance = "Upper Blackrock Spire", boss = "Goraluk Anvilcrack", bossID = 10899, chance = "19%" },
				{ slot = "Legs", rank = "alt", item = 12935, name = "Warmaster Legguards", source = "drop",
					instance = "Upper Blackrock Spire", boss = "Warchief Rend Blackhand", bossID = 10429, chance = "17%" },

				{ slot = "Feet", rank = "bis", item = 287033, name = "Furbolg Berserker's Boots", source = "boe",
					farm = "Very rare world drop (Swarming Imps, Blackmaw Druids, Blackmaw Spearfishers); buy it on the Auction House." },
				{ slot = "Feet", rank = "alt", item = 11787, name = "Shalehusk Boots", source = "drop",
					instance = "Blackrock Depths", boss = "Panzor the Invincible", bossID = 8923, chance = "23%",
					tip = "Panzor is a rare spawn." },

				{ slot = "Ring", rank = "bis", item = 272408, name = "Cutthroat's Signet", source = "pix", cost = 75 },
				{ slot = "Ring", rank = "bis", item = 272409, name = "Ring of Awareness", source = "pix", cost = 75 },
				{ slot = "Ring", rank = "alt", item = 17713, name = "Blackstone Ring", source = "drop",
					instance = "Maraudon", boss = "Princess Theradras", bossID = 12201, chance = "48%" },

				{ slot = "Trinket", rank = "bis", item = 272437, name = "Adaptive Combat Assistant", source = "pix", cost = 125 },
				{ slot = "Trinket", rank = "bis", item = 13965, name = "Blackhand's Breadth", source = "quest", faction = "A",
					quest = 5102, questName = "General Drakkisath's Demise", npc = "Marshal Maxwell", npcID = 9560, map = "Burning Steppes", x = 84.7, y = 68.9,
					chain = "General Drakkisath's Command", instance = "Upper Blackrock Spire" },
				{ slot = "Trinket", rank = "bis", item = 13965, name = "Blackhand's Breadth", source = "quest", faction = "H",
					quest = 4974, questName = "For The Horde!", npc = "Thrall", npcID = 4949, map = "Orgrimmar", x = 31.4, y = 38.1,
					chain = "Warlord's Command, Eitrigg's Wisdom", instance = "Upper Blackrock Spire" },
				{ slot = "Trinket", rank = "alt", item = 11815, name = "Hand of Justice", source = "drop",
					instance = "Blackrock Depths", boss = "Emperor Dagran Thaurissan", bossID = 9019, chance = "17%" },

				{ slot = "Main Hand", rank = "bis", item = 280022, name = "Scaleguard Scimitar", source = "drop",
					instance = "Shaper's Terrace", boss = "Direhorn Matriarch", bossID = 262127, chance = "29%" },
				{ slot = "Main Hand", rank = "alt", item = 22384, name = "Persuader", source = "craft", profession = "Blacksmithing", skill = 300, boe = true,
					mats = "10 Dark Iron Bar, 15 Arcanite Bar, 2 Skin of Shadow", tip = "More threat, no Block Value." },

				{ slot = "Off Hand", rank = "bis", item = 18499, name = "Barrier Shield", source = "drop",
					instance = "Dire Maul North", farm = "Gordok Tribute chest after a tribute run (11%).",
					tip = "The Immovable Object (Alterac Valley Exalted) is the PvP BiS." },
				{ slot = "Off Hand", rank = "alt", item = 12602, name = "Draconian Deflector", source = "drop",
					instance = "Upper Blackrock Spire", boss = "General Drakkisath", bossID = 10363, chance = "23%" },

				{ slot = "Ranged", rank = "bis", item = 18323, name = "Satyr's Bow", source = "drop",
					instance = "Dire Maul East", boss = "Zevrim Thornhoof", bossID = 11490, chance = "23%" },
				{ slot = "Ranged", rank = "alt", item = 12651, name = "Blackcrow", source = "drop",
					instance = "Lower Blackrock Spire", boss = "Shadow Hunter Vosh'gajin", bossID = 9236, chance = "13%" },
			},
		},
		{
			role = "DAMAGER",
			spec = "Fury / Arms",
			notes = {
				"Unstoppable Heroism pieces from the Tier 0.5 questline are optional; Battleboots of Heroism are Arms BiS for Feet.",
				"Dual wield (Fury): Persuader + Flurry Axe. Two-hander (Arms): Destiny or Arcanite Reaper.",
				"Prioritize Hit and Expertise, then Crit and Strength; Don Julio's Band and Bloodseeker (Alterac Valley) are the PvP BiS ring and ranged.",
			},
			gear = {
				{ slot = "Head", rank = "bis", item = 12640, name = "Lionheart Helm", source = "craft", profession = "Blacksmithing", skill = 300, boe = true,
					mats = "40 Wicked Claw, 80 Thorium Bar, 12 Arcanite Bar" },
				{ slot = "Head", rank = "alt", item = 12587, name = "Eye of Rend", source = "drop",
					instance = "Upper Blackrock Spire", boss = "Warchief Rend Blackhand", bossID = 10429, chance = "16%" },

				{ slot = "Neck", rank = "bis", item = 15411, name = "Mark of Fordring", source = "quest",
					quest = 5944, questName = "In Dreams", npc = "Highlord Taelan Fordring", npcID = 1842, map = "Western Plaguelands", x = 42.0, y = 14.8,
					endNpc = "Lord Tirion Fordring", endMap = "Western Plaguelands", endX = 53.9, endY = 24.5 },
				{ slot = "Neck", rank = "alt", item = 11933, name = "Imperial Jewel", source = "drop",
					instance = "Blackrock Depths", boss = "Emperor Dagran Thaurissan", bossID = 9019, chance = "20%" },

				{ slot = "Shoulders", rank = "bis", item = 22241, name = "Dark Warder's Pauldrons", source = "drop",
					instance = "Blackrock Depths", boss = "Warder Stilgiss", bossID = 9041, chance = "28%" },
				{ slot = "Shoulders", rank = "alt", item = 12927, name = "Truestrike Shoulders", source = "drop",
					instance = "Upper Blackrock Spire", boss = "Pyroguard Emberseer", bossID = 9816, chance = "20%" },

				{ slot = "Back", rank = "bis", item = 272414, name = "Howler's Furs", source = "pix", cost = 75 },
				{ slot = "Back", rank = "alt", item = 13340, name = "Cape of the Black Baron", source = "drop",
					instance = "Stratholme Service Entrance", boss = "Baron Rivendare", bossID = 10440, chance = "14%" },

				{ slot = "Chest", rank = "bis", item = 252484, name = "Timbermaw Tunic", source = "craft", profession = "Leatherworking", skill = 300, boe = true,
					mats = "20 Living Essence, 20 Powerful Mojo, 6 Enchanted Leather" },
				{ slot = "Chest", rank = "alt", item = 11726, name = "Savage Gladiator Chain", source = "drop",
					instance = "Blackrock Depths", boss = "Gorosh the Dervish", bossID = 9027, chance = "9%" },

				{ slot = "Wrists", rank = "bis", item = 12936, name = "Battleborn Armbraces", source = "drop",
					instance = "Upper Blackrock Spire", boss = "Warchief Rend Blackhand", bossID = 10429, chance = "18%" },
				{ slot = "Wrists", rank = "alt", item = 13400, name = "Vambraces of the Sadist", source = "drop",
					instance = "Stratholme Main Gate", boss = "Timmy the Cruel", bossID = 10808, chance = "18%" },

				{ slot = "Hands", rank = "bis", item = 15063, name = "Devilsaur Gauntlets", source = "craft", profession = "Leatherworking", skill = 265, boe = true,
					mats = "30 Rugged Leather, 1 Rune Thread, 8 Devilsaur Leather", tip = "With Devilsaur Leggings: +2% Hit." },
				{ slot = "Hands", rank = "alt", item = 13957, name = "Gargoyle Slashers", source = "drop",
					instance = "Scholomance", boss = "Kirtonos the Herald", bossID = 10506, chance = "18%" },

				{ slot = "Waist", rank = "bis", item = 272403, name = "Valiant's Waistguard", source = "pix", cost = 100 },
				{ slot = "Waist", rank = "alt", item = 13142, name = "Brigam Girdle", source = "drop",
					instance = "Upper Blackrock Spire", boss = "General Drakkisath", bossID = 10363, chance = "23%" },

				{ slot = "Legs", rank = "bis", item = 15062, name = "Devilsaur Leggings", source = "craft", profession = "Leatherworking", skill = 290, boe = true,
					mats = "30 Rugged Leather, 1 Rune Thread, 1 Cured Rugged Hide" },
				{ slot = "Legs", rank = "alt", item = 13498, name = "Handcrafted Mastersmith Leggings", source = "drop",
					instance = "Upper Blackrock Spire", boss = "Goraluk Anvilcrack", bossID = 10899, chance = "19%" },

				{ slot = "Feet", rank = "bis", item = 287033, name = "Furbolg Berserker's Boots", source = "boe",
					farm = "Very rare world drop (Swarming Imps, Blackmaw Druids, Blackmaw Spearfishers); buy it on the Auction House." },
				{ slot = "Feet", rank = "alt", item = 14616, name = "Bloodmail Boots", source = "drop",
					instance = "Scholomance", farm = "Minibosses before Darkmaster Gandling (Lord Alexei Barov 4%, Doctor Theolen Krastinov 2%)." },

				{ slot = "Ring", rank = "bis", item = 272408, name = "Cutthroat's Signet", source = "pix", cost = 75 },
				{ slot = "Ring", rank = "bis", item = 17713, name = "Blackstone Ring", source = "drop",
					instance = "Maraudon", boss = "Princess Theradras", bossID = 12201, chance = "48%" },
				{ slot = "Ring", rank = "alt", item = 13098, name = "Painweaver Band", source = "drop",
					instance = "Upper Blackrock Spire", boss = "General Drakkisath", bossID = 10363, chance = "23%" },

				{ slot = "Trinket", rank = "bis", item = 13965, name = "Blackhand's Breadth", source = "quest", faction = "A",
					quest = 5102, questName = "General Drakkisath's Demise", npc = "Marshal Maxwell", npcID = 9560, map = "Burning Steppes", x = 84.7, y = 68.9,
					chain = "General Drakkisath's Command", instance = "Upper Blackrock Spire" },
				{ slot = "Trinket", rank = "bis", item = 13965, name = "Blackhand's Breadth", source = "quest", faction = "H",
					quest = 4974, questName = "For The Horde!", npc = "Thrall", npcID = 4949, map = "Orgrimmar", x = 31.4, y = 38.1,
					chain = "Warlord's Command, Eitrigg's Wisdom", instance = "Upper Blackrock Spire" },
				{ slot = "Trinket", rank = "bis", item = 22321, name = "Heart of Wyrmthalak", source = "drop",
					instance = "Lower Blackrock Spire", boss = "Overlord Wyrmthalak", bossID = 9568, chance = "17%" },
				{ slot = "Trinket", rank = "alt", item = 11815, name = "Hand of Justice", source = "drop",
					instance = "Blackrock Depths", boss = "Emperor Dagran Thaurissan", bossID = 9019, chance = "17%" },

				{ slot = "Main Hand", rank = "bis", item = 22384, name = "Persuader", source = "craft", profession = "Blacksmithing", skill = 300, boe = true,
					mats = "10 Dark Iron Bar, 15 Arcanite Bar, 2 Skin of Shadow" },
				{ slot = "Main Hand", rank = "alt", item = 12940, name = "Dal'Rend's Sacred Charge", source = "drop",
					instance = "Upper Blackrock Spire", boss = "Warchief Rend Blackhand", bossID = 10429, chance = "16%",
					tip = "+50 Attack Power with Dal'Rend's Tribal Guardian." },

				{ slot = "Off Hand", rank = "bis", item = 871, name = "Flurry Axe", source = "boe",
					farm = "Very rare world drop; buy it on the Auction House." },
				{ slot = "Off Hand", rank = "alt", item = 12939, name = "Dal'Rend's Tribal Guardian", source = "drop",
					instance = "Upper Blackrock Spire", boss = "Warchief Rend Blackhand", bossID = 10429, chance = "19%" },

				{ slot = "Two-Hand", rank = "bis", item = 647, name = "Destiny", source = "boe",
					farm = "Very rare world drop (Necrofiends, Risen Bonewarders); buy it on the Auction House." },
				{ slot = "Two-Hand", rank = "alt", item = 12784, name = "Arcanite Reaper", source = "craft", profession = "Blacksmithing", skill = 300, boe = true,
					mats = "20 Arcanite Bar, 2 Dense Grinding Stone, 6 Enchanted Leather" },

				{ slot = "Ranged", rank = "bis", item = 18323, name = "Satyr's Bow", source = "drop",
					instance = "Dire Maul East", boss = "Zevrim Thornhoof", bossID = 11490, chance = "23%" },
				{ slot = "Ranged", rank = "alt", item = 12651, name = "Blackcrow", source = "drop",
					instance = "Lower Blackrock Spire", boss = "Shadow Hunter Vosh'gajin", bossID = 9236, chance = "13%" },
			},
		},
	},
})
