-- Hunter pre-raid packs (sources: Icy Veins WoW Forever gear guides and database).
local _, ns = ...

-- Gear shared by both packs (Icy Veins lists the same armor, rings and trinkets for every Hunter spec).
local function shared(gear)
	local common = {
		{ slot = "Head", rank = "bis", item = 252605, name = "Black Dragonscale Helm", source = "craft", profession = "Leatherworking", skill = 300, boe = true,
			pattern = 252939, patternFrom = "Blackhand Assassin in Upper Blackrock Spire (8%)",
			mats = "20 Rugged Leather, 12 Enchanted Leather, 2 Rune Thread, 4 Cured Rugged Hide, 40 Black Dragonscale, 20 Fel Leather, 10 Pristine Scale" },
		{ slot = "Head", rank = "alt", item = 18421, name = "Backwood Helm", source = "quest", quest = 7462, questName = "The Treasure of the Shen'dralar",
			instance = "Dire Maul West", tip = "Choose it from the Treasure of the Shen'dralar chest under the Athenaeum stairs." },
		{ slot = "Neck", rank = "bis", item = 15411, name = "Mark of Fordring", source = "quest", quest = 5944, questName = "In Dreams",
			npc = "Highlord Taelan Fordring", map = "Western Plaguelands", x = 42.0, y = 14.8,
			endNpc = "Lord Tirion Fordring", endMap = "Western Plaguelands", endX = 53.9, endY = 24.5,
			chain = "End of the Scarlet Crusade / Tirion Fordring chain; escort Taelan out of Hearthglen." },
		{ slot = "Neck", rank = "alt", item = 22403, name = "Nacreous Shell Necklace", source = "drop", instance = "Stratholme Main Gate",
			boss = "Cannon Master Willey", bossID = 10997, chance = "17%" },
		{ slot = "Back", rank = "bis", item = 13340, name = "Cape of the Black Baron", source = "drop", instance = "Stratholme Service Entrance",
			boss = "Baron Rivendare", bossID = 10440, chance = "14%" },
		{ slot = "Chest", rank = "bis", item = 252483, name = "Dawn Armor", source = "craft", profession = "Leatherworking", skill = 300, boe = true,
			pattern = 252892, patternFrom = "Gordok Ogre-Mage in Dire Maul North (4%)",
			mats = "20 Essence of Water, 10 Guardian Stone, 6 Enchanted Leather, 10 Rune Thread, 4 Cured Rugged Hide, 20 Fel Leather, 10 Pristine Scale" },
		{ slot = "Chest", rank = "alt", item = 18530, name = "Ogre Forged Hauberk", source = "drop", instance = "Dire Maul North",
			farm = "Gordok Tribute chest after a tribute run." },
		{ slot = "Wrists", rank = "bis", item = 18375, name = "Bracers of the Eclipse", source = "drop", instance = "Dire Maul West",
			boss = "Prince Tortheldrin", bossID = 11486, chance = "15%" },
		{ slot = "Wrists", rank = "alt", item = 13211, name = "Slashclaw Bracers", source = "drop", instance = "Upper Blackrock Spire",
			boss = "Halycon", bossID = 10220, chance = "22%" },
		{ slot = "Hands", rank = "bis", item = 15063, name = "Devilsaur Gauntlets", source = "craft", profession = "Leatherworking", skill = 265, boe = true,
			pattern = 15758, patternFrom = "Devilsaur in Un'Goro Crater (1%); needs Tribal Leatherworking",
			mats = "30 Rugged Leather, 1 Rune Thread, 8 Devilsaur Leather" },
		{ slot = "Waist", rank = "bis", item = 272397, name = "Ranger's Belt", source = "pix", cost = 100 },
		{ slot = "Waist", rank = "alt", item = 22232, name = "Marksman's Girdle", source = "drop", instance = "Lower Blackrock Spire",
			boss = "Urok Doomhowl", bossID = 10584, chance = "23%" },
		{ slot = "Legs", rank = "bis", item = 15062, name = "Devilsaur Leggings", source = "craft", profession = "Leatherworking", skill = 290, boe = true,
			pattern = 15772, patternFrom = "Oozes in Un'Goro Crater (about 1%); needs Tribal Leatherworking",
			mats = "30 Rugged Leather, 1 Rune Thread, 1 Cured Rugged Hide, 14 Devilsaur Leather" },
		{ slot = "Feet", rank = "bis", item = 13967, name = "Windreaver Greaves", source = "drop", instance = "Scholomance",
			boss = "Kirtonos the Herald", bossID = 10506, chance = "19%" },
		{ slot = "Feet", rank = "alt", item = 11731, name = "Savage Gladiator Greaves", source = "drop", instance = "Blackrock Depths",
			boss = "Anub'shiah", bossID = 9031, chance = "28%" },
		{ slot = "Ring", rank = "bis", item = 272408, name = "Cutthroat's Signet", source = "pix", cost = 75 },
		{ slot = "Ring", rank = "bis", item = 18500, name = "Tarnished Elven Ring", source = "drop", instance = "Dire Maul North",
			farm = "Gordok Tribute chest after a tribute run." },
		{ slot = "Ring", rank = "alt", item = 13392, name = "The Postmaster's Seal", source = "drop", instance = "Stratholme Service Entrance",
			boss = "Postmaster Malown", bossID = 11143, chance = "15%" },
		{ slot = "Trinket", rank = "bis", item = 13965, name = "Blackhand's Breadth", source = "quest", faction = "A", quest = 5102,
			questName = "General Drakkisath's Demise", npc = "Marshal Maxwell", map = "Burning Steppes", x = 84.7, y = 68.9,
			chain = "General Drakkisath's Command", instance = "Upper Blackrock Spire" },
		{ slot = "Trinket", rank = "bis", item = 13965, name = "Blackhand's Breadth", source = "quest", faction = "H", quest = 4974,
			questName = "For The Horde!", npc = "Thrall", map = "Orgrimmar", x = 31.4, y = 38.1,
			chain = "Warlord's Command, Eitrigg's Wisdom", instance = "Upper Blackrock Spire" },
		{ slot = "Trinket", rank = "bis", item = 22321, name = "Heart of Wyrmthalak", source = "drop", instance = "Lower Blackrock Spire",
			boss = "Overlord Wyrmthalak", bossID = 9568, chance = "17%" },
		{ slot = "Trinket", rank = "alt", item = 13213, name = "Smolderweb's Eye", source = "drop", instance = "Lower Blackrock Spire",
			boss = "Mother Smolderweb", bossID = 10596, chance = "25%" },
		{ slot = "Ranged", rank = "bis", item = 18323, name = "Satyr's Bow", source = "drop", instance = "Dire Maul East",
			boss = "Zevrim Thornhoof", bossID = 11490, chance = "23%" },
		{ slot = "Ranged", rank = "alt", item = 12651, name = "Blackcrow", source = "drop", instance = "Lower Blackrock Spire",
			boss = "Shadow Hunter Vosh'gajin", bossID = 9236, chance = "13%" },
	}
	for _, e in ipairs(common) do gear[#gear + 1] = e end
	return gear
end

ns.RegisterClass({
	class = "HUNTER",

	-- Tier 0: Beaststalker Armor.
	t0 = {
		{ slot = "Wrists", item = 16681, name = "Beaststalker's Bindings", boe = true,
			instance = "Upper Blackrock Spire", farm = "Rage Talon Dragonspawn (8%); also Stratholme trash such as Fleshflayer Ghoul and Ghoul Ravener." },
		{ slot = "Waist", item = 16680, name = "Beaststalker's Belt", boe = true,
			instance = "Lower Blackrock Spire", boss = "Quartermaster Zigris", bossID = 9736, chance = "10%",
			farm = "Rage Talon Dragon Guard and other Blackrock Spire trash drop it too." },
		{ slot = "Hands", item = 16676, name = "Beaststalker's Gloves", boe = true,
			instance = "Lower Blackrock Spire", boss = "War Master Voone", bossID = 9237, chance = "14%" },
		{ slot = "Feet", item = 16675, name = "Beaststalker's Boots", boe = false,
			instance = "Stratholme Service Entrance", boss = "Nerub'enkan", bossID = 10437, chance = "18%" },
		{ slot = "Legs", item = 16678, name = "Beaststalker's Pants", boe = false,
			instance = "Stratholme Service Entrance", boss = "Baron Rivendare", bossID = 10440, chance = "10%" },
		{ slot = "Shoulders", item = 16679, name = "Beaststalker's Mantle", boe = false,
			instance = "Lower Blackrock Spire", boss = "Overlord Wyrmthalak", bossID = 9568, chance = "15%" },
		{ slot = "Head", item = 16677, name = "Beaststalker's Cap", boe = false,
			instance = "Scholomance", boss = "Darkmaster Gandling", bossID = 1853, chance = "9%" },
		{ slot = "Chest", item = 16674, name = "Beaststalker's Tunic", boe = false,
			instance = "Upper Blackrock Spire", boss = "General Drakkisath", bossID = 10363, chance = "11%" },
	},

	-- Tier 0.5: Beastmaster Armor. Every stage hands out its pieces directly.
	t05 = {
		stages = {
			{ A = 84148, H = 84156, fixed = true, rewards = {
				{ item = 226885, name = "Beastmaster's Bindings", roles = { "DAMAGER" } },
			} },
			{ A = 84164, H = 84172, fixed = true, rewards = {
				{ item = 226883, name = "Beastmaster's Gauntlets", roles = { "DAMAGER" } },
				{ item = 226888, name = "Beastmaster's Belt", roles = { "DAMAGER" } },
			} },
			{ A = 84180, H = 84188, fixed = true, rewards = {
				{ item = 226881, name = "Beastmaster's Treads", roles = { "DAMAGER" } },
				{ item = 226882, name = "Beastmaster's Pants", roles = { "DAMAGER" } },
				{ item = 226884, name = "Beastmaster's Mantle", roles = { "DAMAGER" } },
			} },
			{ A = 84196, H = 84204, fixed = true, rewards = {
				{ item = 226887, name = "Beastmaster's Cap", roles = { "DAMAGER" } },
				{ item = 226886, name = "Beastmaster's Tunic", roles = { "DAMAGER" } },
			} },
		},
		beads = { DAMAGER = "Beads of Ogre Might (+24 Attack Power, 1% hit, 7 Stamina)" },
	},

	packs = {
		{
			role = "DAMAGER",
			spec = "Marksmanship / Beast Mastery",
			notes = {
				"Beastmaster's Bindings and Beastmaster's Treads (Tier 0.5) are the BiS wrists and feet; the items listed for those slots are the fallbacks.",
				"Beast Mastery uses the same list; its Two-Hand pick is Beastslayer's Trident instead of Legionite Glaive.",
				"Icy Veins' Bloodseeker ranged pick is a PvP reward and is left out; Satyr's Bow replaces it.",
			},
			gear = shared({
				{ slot = "Shoulders", rank = "bis", item = 272106, name = "Darkspear Epaulets", source = "vendor",
					npc = "Creeg Bothunk", npcID = 263570, map = "Durotar", x = 39.6, y = 71.4,
					cost = "Exalted with Darkspear Raiders, 18 gold 96 silver", rep = "Darkspear Raiders" },
				{ slot = "Shoulders", rank = "alt", item = 18742, name = "Stratholme Militia Shoulderguard", source = "drop",
					instance = "Stratholme Service Entrance", farm = "Rare trash drop (under 1%) from Rockwing Screecher, Shrieking Banshee and other Stratholme mobs; bind on equip." },
				{ slot = "Two-Hand", rank = "bis", item = 250619, name = "Legionite Glaive", source = "craft", profession = "Blacksmithing", skill = 300, boe = false,
					pattern = 251471, patternFrom = "Gor'mak (The Barrens) or Stondry Darkhammer (Redridge Mountains)",
					mats = "4 Torbernite, 1 Death Lotus, 10 Azerothium Bar, 15 Legionite Bar, 8 Heavy Thorium Bar" },
				{ slot = "Two-Hand", rank = "alt", item = 279910, name = "Beastslayer's Trident", source = "quest", faction = "A", quest = 95925,
					questName = "Mapping the Way Forward", npc = "Curator Thorius", map = "Ironforge", x = 63.8, y = 6.0, instance = "Shaper's Terrace" },
				{ slot = "Two-Hand", rank = "alt", item = 279910, name = "Beastslayer's Trident", source = "quest", faction = "H", quest = 95926,
					questName = "The Dark Crystal", npc = "Master Apothecary Faranell", map = "Undercity", x = 45.3, y = 72.0, instance = "Shaper's Terrace" },
			}),
		},
		{
			role = "DAMAGER",
			spec = "Survival",
			notes = {
				"Survival fights in melee: dual-wield Sword of Zeal and Distracting Dagger.",
				"Beastmaster's Treads (Tier 0.5) are the BiS feet; Icy Veins' Bloodseeker ranged pick is PvP and left out.",
			},
			gear = shared({
				{ slot = "Shoulders", rank = "bis", item = 272106, name = "Darkspear Epaulets", source = "vendor",
					npc = "Creeg Bothunk", npcID = 263570, map = "Durotar", x = 39.6, y = 71.4,
					cost = "Exalted with Darkspear Raiders, 18 gold 96 silver", rep = "Darkspear Raiders" },
				{ slot = "Shoulders", rank = "alt", item = 12927, name = "Truestrike Shoulders", source = "drop", instance = "Upper Blackrock Spire",
					boss = "Pyroguard Emberseer", bossID = 9816, chance = "20%" },
				{ slot = "Main Hand", rank = "bis", item = 6622, name = "Sword of Zeal", source = "boe",
					farm = "The Razza and Skarr the Unbreakable in the Dire Maul arena (about 7%)." },
				{ slot = "Main Hand", rank = "alt", item = 12940, name = "Dal'Rend's Sacred Charge", source = "drop", instance = "Upper Blackrock Spire",
					boss = "Warchief Rend Blackhand", bossID = 10429, chance = "16%" },
				{ slot = "Off Hand", rank = "bis", item = 18392, name = "Distracting Dagger", source = "drop", instance = "Dire Maul West",
					boss = "Prince Tortheldrin", bossID = 11486, chance = "21%" },
				{ slot = "Off Hand", rank = "alt", item = 12939, name = "Dal'Rend's Tribal Guardian", source = "drop", instance = "Upper Blackrock Spire",
					boss = "Warchief Rend Blackhand", bossID = 10429, chance = "19%" },
			}),
		},
	},
})
