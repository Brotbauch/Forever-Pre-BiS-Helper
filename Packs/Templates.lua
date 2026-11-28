-- Shared task builders for class packs.
--
-- A task is a table: { id, title, group, kind, slot, rank, zone, icon, items, note,
--   requires = { taskId, ... }, needs = "condition", done = "condition", steps = "step text" }
-- kind: shop, vendor, craft, rep, quest, dungeon, drop (used by the plans).
-- slot/rank ("bis" or "alt") put gear tasks in "One item after another" order.
-- Step text format: see Core/Parser.lua.
local _, ns = ...

local Templates = ns.Templates
local format, concat, ipairs = string.format, table.concat, ipairs

local GROUP = "Tier 0.5 questline"
local DELIANA = "talk Deliana##230319"
local MOKVAR = "talk Mokvar##230317"
local AT_DELIANA = "|goto Ironforge 43.4,52.2"
local AT_MOKVAR = "|goto Orgrimmar 34.9,38.1"
local AT_MUX = "|goto Tanaris 52.5,27.3"
local AT_ANTHION = "|goto Eastern Plaguelands 26.1,11.7"
local AT_BODLEY = "|goto Searing Gorge 39.9,96.3"
local MUX = "talk Mux Manascrambler##16014"
local REVEALER = "use Extra-Dimensional Ghost Revealer##22115"
local ANTHION = "talk Anthion Harmon##16016"
local BODLEY = "talk Bodley##16033"

local function lines(...)
	return concat({ ... }, "\n")
end

-- Steps for handing in Tier 0 pieces: one Alliance and one Horde step.
local function pieceSteps(st)
	local out = {}
	for _, side in ipairs({ "A", "H" }) do
		out[#out + 1] = "step"
		for i, piece in ipairs(st.pieces) do
			out[#out + 1] = format("collect %s##%d |q %d/%d", piece[2], piece[1], st[side], i + (st.offset or 0))
			out[#out + 1] = "|tip See the task \"" .. piece[2] .. "\" for where it drops."
		end
		out[#out + 1] = side == "A" and "|only if Alliance" or "|only if Horde"
	end
	return concat(out, "\n")
end

local function acceptSteps(name, st, tip)
	return lines(
		"step", DELIANA, "|tip The High Seat, Ironforge.",
		format("accept %s##%d %s", name, st.A, AT_DELIANA), tip or "", "|only if Alliance",
		"step", MOKVAR, "|tip Grommash Hold, Valley of Wisdom.",
		format("accept %s##%d %s", name, st.H, AT_MOKVAR), tip or "", "|only if Horde")
end

local function turninSteps(name, st)
	return lines(
		"step", DELIANA, format("turnin %s##%d %s", name, st.A, AT_DELIANA), "|tip " .. st.choose, "|only if Alliance",
		"step", MOKVAR, format("turnin %s##%d %s", name, st.H, AT_MOKVAR), "|tip " .. st.choose, "|only if Horde")
end

local function pieceTasks(st)
	local ids = {}
	for _, piece in ipairs(st.pieces) do
		if piece.task then ids[#ids + 1] = piece.task end
	end
	return ids
end

local function with(list, ...)
	local out = {}
	for _, v in ipairs(list) do out[#out + 1] = v end
	for i = 1, select("#", ...) do out[#out + 1] = (select(i, ...)) end
	return out
end

local function doneQ(st)
	return format("completedq(%d,%d)", st.A, st.H)
end

-- Tier 0 -> Tier 0.5 questline.
-- p.stages[1..4] = { A = questID, H = questID, choose = "reward tip", items = { itemIDs }, slot = "Wrists",
--   pieces = { { itemID, "Name", task = "t0-..." } }, offset = objective index before the first piece }
-- p.beads = tip for Falrin's Vendetta reward.
function Templates.Tier05(p)
	local s1, s2, s3, s4 = p.stages[1], p.stages[2], p.stages[3], p.stages[4]
	local tasks = {}
	local function add(def)
		def.group = def.group or GROUP
		def.kind = def.kind or "quest"
		tasks[#tasks + 1] = def
	end

	add({
		id = "t05-s1", title = "Stage 1: An Earnest Proposition", slot = s1.slot, rank = "bis", items = s1.items,
		icon = s1.items[1], zone = "Capital city", requires = pieceTasks(s1), needs = "level >= 58", done = doneQ(s1),
		note = "Trade your Tier 0 bracers for the Tier 0.5 version. Every quest of the chain needs level 58.",
		steps = lines(
			acceptSteps("An Earnest Proposition", s1),
			"step", "Kill Frostsaber and Shardtooth enemies around this area",
			format("collect 15 Winterspring Blood Sample##21928 |q %d/1 |goto Winterspring 53.7,16.2", s1.A), "|only if Alliance",
			"step", "Kill Stonelash scorpions and Sand Skitterers around this area",
			format("collect 15 Silithus Venom Sample##22381 |q %d/1 |goto Silithus 41.0,52.0", s1.H), "|only if Horde",
			pieceSteps(s1),
			"step", format("Have 20 gold for the turn-in |complete GetMoney() >= 200000 or %s", doneQ(s1)),
			turninSteps("An Earnest Proposition", s1)),
	})

	add({
		id = "t05-distiller", title = "Mux: the Ectoplasmic Distiller", zone = "Tanaris", icon = 21946,
		requires = { "t05-s1" }, done = "completedq(8921)",
		note = "Mux in Gadgetzan builds a ghost-finding device. Buy the materials early (see the shopping task).",
		steps = lines(
			"step", DELIANA, format("accept A Supernatural Device##8922 %s", AT_DELIANA), "|only if Alliance",
			"step", MOKVAR, format("accept A Supernatural Device##8923 %s", AT_MOKVAR), "|only if Horde",
			"step", MUX,
			format("turnin A Supernatural Device##8922 %s |only if Alliance", AT_MUX),
			format("turnin A Supernatural Device##8923 %s |only if Horde", AT_MUX),
			format("accept The Ectoplasmic Distiller##8921 %s", AT_MUX),
			"step",
			"collect Delicate Arcanite Converter##16006 |q 8921/1 |place auction",
			"|tip Engineering (needs an Arcanite Bar) or the Auction House.",
			"collect 4 Greater Eternal Essence##16203 |q 8921/2",
			"collect 10 Stonescale Oil##13423 |q 8921/3",
			"collect 25 Volcanic Ash##22338 |q 8921/4 |goto Burning Steppes 59.1,43.6",
			"|tip Loot the Volcanic Ash piles near the lava pools all over Burning Steppes. Quest-only item.",
			"Have 40 gold for the turn-in |complete GetMoney() >= 400000 or completedq(8921)",
			"step", MUX, format("turnin The Ectoplasmic Distiller##8921 %s", AT_MUX)),
	})

	add({
		id = "t05-ecto", title = "Mux: Hunting for Ectoplasm", zone = "Silithus, Winterspring, Eastern Plaguelands", icon = 21936,
		requires = { "t05-distiller" }, done = "completedq(8924)",
		note = "Ghosts in three zones. Any order works: use the step arrows to switch zones.",
		steps = lines(
			"step", MUX, format("accept Hunting for Ectoplasm##8924 %s", AT_MUX),
			"|tip Open Mux's Quality Goods. Every Ectoplasmic Distiller use needs Goblin Rocket Fuel (Alchemy or the Auction House), so carry spares.",
			"step", "Kill Tortured Druids and Tortured Sentinels around this area",
			"|tip Place the Ectoplasmic Distiller near them first; ghosts killed far from it give nothing.",
			"collect 12 Scorched Ectoplasm##21937 |q 8924/1 |goto Silithus 62.2,52.5",
			"step", "Kill Anguished Highborne and Suffering Highborne around this area",
			"|tip Place the Ectoplasmic Distiller near them first.",
			"collect 12 Frozen Ectoplasm##21936 |q 8924/2 |goto Winterspring 53.2,42.6",
			"step", "Kill Eyeless Watchers, Death Singers and other ghosts around this area",
			"|tip They are spread over eastern Eastern Plaguelands. Place the Ectoplasmic Distiller near them first.",
			"collect 12 Stable Ectoplasm##21935 |q 8924/3 |goto Eastern Plaguelands 72.0,36.0",
			"step", MUX, format("turnin Hunting for Ectoplasm##8924 %s", AT_MUX)),
	})

	add({
		id = "t05-revealer", title = "Mux: Magma Core, Fel Rod and the Ghost Revealer", zone = "Burning Steppes, Winterspring", icon = 22115,
		requires = { "t05-ecto" }, done = "completedq(8977,8978)",
		steps = lines(
			"step", MUX, format("accept A Portable Power Source##8925 %s", AT_MUX),
			"step", "kill Magma Lord Bokk##16043", "|tip He wanders the area around 33-37, 55-59.",
			"collect Magma Core##21938 |q 8925/1 |goto Burning Steppes 35.5,57.0",
			"step", MUX, format("turnin A Portable Power Source##8925 %s", AT_MUX), format("accept A Shifty Merchant##8928 %s", AT_MUX),
			"step", "talk Vi'el##16015", "|tip Imp in a cave at the entrance of Darkwhisper Gorge.",
			"buy Fel Elemental Rod##21939 |q 8928/1 |goto Winterspring 58.9,78.3", "|tip Costs 40 gold.",
			"step", MUX, format("turnin A Shifty Merchant##8928 %s", AT_MUX),
			format("accept Return to Deliana##8977 %s |only if Alliance", AT_MUX),
			format("accept Return to Mokvar##8978 %s |only if Horde", AT_MUX),
			"|tip Mux hands you the Extra-Dimensional Ghost Revealer. You need it for Anthion and Bodley.",
			"step", DELIANA, format("turnin Return to Deliana##8977 %s", AT_DELIANA), "|only if Alliance",
			"step", MOKVAR, format("turnin Return to Mokvar##8978 %s", AT_MOKVAR), "|only if Horde"),
	})

	add({
		id = "t05-s2", title = "Stage 2: Just Compensation", slot = s2.slot, rank = "bis", items = s2.items, icon = s2.items[1],
		zone = "Capital city", requires = with(pieceTasks(s2), "t05-revealer"), done = doneQ(s2),
		steps = lines(acceptSteps("Just Compensation", s2), pieceSteps(s2), turninSteps("Just Compensation", s2)),
	})

	add({
		id = "t05-ysida", title = "Anthion: Dead Man's Plea", zone = "Stratholme", icon = 22137,
		requires = { "t05-s2" }, done = "completedq(8946)",
		note = "Timed Stratholme run: kill Baron Rivendare before the timer runs out.",
		steps = lines(
			"step", DELIANA, format("accept In Search of Anthion##8929 %s", AT_DELIANA), "|only if Alliance",
			"step", MOKVAR, format("accept In Search of Anthion##8930 %s", AT_MOKVAR), "|only if Horde",
			"step", REVEALER, "|tip Use it outside the Stratholme main gate.", ANTHION,
			format("turnin In Search of Anthion##8929 %s |only if Alliance", AT_ANTHION),
			format("turnin In Search of Anthion##8930 %s |only if Horde", AT_ANTHION),
			format("accept Dead Man's Plea##8945 %s", AT_ANTHION),
			"step", "_Inside Stratholme (Undead side):_ |instance Stratholme Service Entrance",
			"Rescue Ysida Harmon from Baron Rivendare |q 8945/1",
			"|tip Timed: kill Baron Rivendare before the 45 minute timer runs out, then talk to Ysida. A failed run can be repeated.",
			"step", "talk Ysida Harmon##16031", "turnin Dead Man's Plea##8945", "accept Proof of Life##8946",
			"|tip Ysida's Locket comes with the quest.",
			"step", REVEALER, ANTHION, format("turnin Proof of Life##8946 %s", AT_ANTHION)),
	})

	add({
		id = "t05-request", title = "Anthion's Strange Request", zone = "Eastern Plaguelands", icon = 14342,
		requires = { "t05-ysida" }, done = "completedq(8947)",
		note = "Crafting materials. Buy them early in the shopping task.",
		steps = lines(
			"step", REVEALER, ANTHION, format("accept Anthion's Strange Request##8947 %s", AT_ANTHION),
			"step",
			"collect 3 Dark Iron Bar##11371 |q 8947/1 |place auction",
			"|tip Smelted at the Black Forge in Blackrock Depths, or the Auction House.",
			"collect 20 Enchanted Leather##12810 |q 8947/2",
			"collect 3 Mooncloth##14342 |q 8947/3",
			"collect 4 Cured Rugged Hide##15407 |q 8947/4",
			"step", REVEALER, ANTHION, format("turnin Anthion's Strange Request##8947 %s", AT_ANTHION)),
	})

	add({
		id = "t05-falrin", title = "Falrin's Banner", zone = "Dire Maul", icon = 21983,
		requires = { "t05-request" }, done = "completedq(8950)",
		steps = lines(
			"step", REVEALER, ANTHION, format("accept Anthion's Old Friend##8948 %s", AT_ANTHION),
			"|tip Anthion gives you the Incomplete Banner of Provocation.",
			"step", "_Inside Dire Maul West (needs a Crescent Key in the group):_ |instance Dire Maul West",
			"talk Falrin Treeshaper##16032", "turnin Anthion's Old Friend##8948", "accept Falrin's Vendetta##8949",
			"step", "collect 25 Ogre Warbeads##21982 |q 8949/1 |instance Dire Maul North",
			"|tip Gordok ogres in Dire Maul North drop them most often; Blackrock Spire ogres too.",
			"step", "_Inside Dire Maul West:_ |instance Dire Maul West",
			"talk Falrin Treeshaper##16032", "turnin Falrin's Vendetta##8949", "|tip " .. (p.beads or "Choose the beads that suit you."),
			"accept The Instigator's Enchantment##8950",
			"step", "collect Jeering Spectre's Essence##22224 |q 8950/1 |instance Dire Maul West",
			"|tip Eldreth ghosts in Dire Maul West.",
			"collect 4 Dark Rune##20520 |q 8950/2", "|tip Scourge in Scholomance and Stratholme, or the Auction House.",
			"collect 8 Large Brilliant Shard##14344 |q 8950/3",
			"step", "_Inside Dire Maul West:_ |instance Dire Maul West",
			"talk Falrin Treeshaper##16032", "turnin The Instigator's Enchantment##8950"),
	})

	add({
		id = "t05-challenge", title = "The Challenge", zone = "Blackrock Depths", icon = 21986,
		requires = { "t05-falrin" }, done = "completedq(9015)",
		steps = lines(
			"step", "_Inside Dire Maul West:_ |instance Dire Maul West",
			"talk Falrin Treeshaper##16032", "accept The Challenge##9015",
			"|tip Falrin gives it right after The Instigator's Enchantment.",
			"step", "_Inside Blackrock Depths, Ring of Law:_ |instance Blackrock Depths",
			"Plant the Banner of Provocation in the middle of the ring as High Justice Grimstone sentences you |q 9015/1",
			"|tip Theldren and his gladiators come out instead of the usual arena boss. Kill their healer first.",
			"collect Top Piece of Lord Valthalak's Amulet##22047 |q 9015/2",
			"step", REVEALER, ANTHION, format("turnin The Challenge##9015 %s", AT_ANTHION)),
	})

	add({
		id = "t05-s3", title = "Stage 3: Anthion's Parting Words", slot = s3.slot, rank = "bis", items = s3.items, icon = s3.items[1],
		zone = "Capital city", requires = with(pieceTasks(s3), "t05-challenge"), done = doneQ(s3),
		steps = lines(
			"step", REVEALER, ANTHION,
			format("accept Anthion's Parting Words##%d %s |only if Alliance", s3.A, AT_ANTHION),
			format("accept Anthion's Parting Words##%d %s |only if Horde", s3.H, AT_ANTHION),
			pieceSteps(s3), turninSteps("Anthion's Parting Words", s3)),
	})

	add({
		id = "t05-kings", title = "Bodley: Three Kings of Flame", zone = "Blackrock Mountain", icon = 22014,
		requires = { "t05-s3" }, done = "completedq(8961)",
		note = "Needs Argent Dawn Honored for the Hallowed Brazier, a group for Executor Asharell, and BRD and UBRS runs.",
		steps = lines(
			"step", DELIANA, "Accept Bodley's Unfortunate Fate |complete haveq(8960,9032) or completedq(8960,9032) " .. AT_DELIANA, "|only if Alliance",
			"step", MOKVAR, "Accept Bodley's Unfortunate Fate |complete haveq(8960,9032) or completedq(8960,9032) " .. AT_MOKVAR, "|only if Horde",
			"step", REVEALER, "|tip Bodley is a ghost inside Blackrock Mountain, right next to the Blackrock Spire entrance.", BODLEY,
			"Turn in Bodley's Unfortunate Fate |complete completedq(8960,9032) " .. AT_BODLEY,
			"accept Three Kings of Flame##8961 " .. AT_BODLEY,
			"step", "Reach Honored with the Argent Dawn |complete rep(529) >= Honored",
			"collect Hallowed Brazier##22014 |q 8961/4",
			"|tip See the task \"Hallowed Brazier\". Bought from Argent Dawn quartermasters at Honored.",
			"step", "kill Executor Asharell##270451", "|tip Elite added in Forever, in southern Burning Steppes. Bring a full group.",
			"collect Ash of Asharell##279415 |q 8961/3 |goto Burning Steppes 72.8,68.7",
			"step", "_Inside Blackrock Depths:_ |instance Blackrock Depths",
			"kill Lord Incendius##9017", "collect Incendicite of Incendius##21987 |q 8961/1",
			"step", "_Inside Upper Blackrock Spire:_ |instance Upper Blackrock Spire",
			"kill Pyroguard Emberseer##9816", "collect Ember of Emberseer##21988 |q 8961/2",
			"step", REVEALER, BODLEY, "turnin Three Kings of Flame##8961 " .. AT_BODLEY),
	})

	-- Bodley's relic and summon quests come in class-locked versions; steps follow the one you get.
	local function relicSteps(ids)
		local relic = {
			{ ids[1], "Kill Hive'Regal silithid around this area", "collect Druidical Remains##22226 |q %d/1 |goto Silithus 55.0,72.0" },
			{ ids[2], "Kill Frostmaul Giants and Frostmaul Preservers around this area", "collect Starbreeze Village Relic##22227 |q %d/1 |goto Winterspring 61.0,69.0" },
			{ ids[3], "Kill Scarlet Praetorians at Tyr's Hand", "collect Brilliant Sword of Zealotry##22228 |q %d/1 |goto Eastern Plaguelands 75.5,72.0" },
			{ ids[4], "Kill the Condemned and Cursed undead on Purgation Isle", "collect Soul Ashes of the Banished##22229 |q %d/1 |goto Hillsbrad Foothills 19.3,77.5" },
		}
		local out = {}
		for _, r in ipairs(relic) do
			out[#out + 1] = lines("step", r[2], format(r[3], r[1]), format("|only if haveq(%d) or completedq(%d)", r[1], r[1]))
		end
		return concat(out, "\n")
	end

	local function summonSteps(ids, collectLine)
		local where = {
			{ ids[1], "Lower Blackrock Spire", "War Master Voone's room", "use Brazier of Beckoning##22049", "kill Mor Grayhoof##16080 |q %d/1" },
			{ ids[2], "Dire Maul East", "Alzzin the Wildshaper's room", "use Brazier of Beckoning##22050", "kill Isalien##16097 |q %d/1" },
			{ ids[3], "Stratholme Main Gate", "Balnazzar's room (Scarlet side)", "use Brazier of Beckoning##22051", "kill Jarien##16101 |q %d/1\nkill Sothos##16102 |q %d/2" },
			{ ids[4], "Scholomance", "Ras Frostwhisper's room", "use Brazier of Beckoning##22052", "kill Kormok##16118 |q %d/1" },
		}
		local out = {}
		for _, w in ipairs(where) do
			local q = w[1]
			local objective = q == ids[3] and 3 or 2
			out[#out + 1] = lines("step",
				format("_Inside %s, %s:_ |instance %s", w[2], w[3], w[2]),
				w[4], format(w[5], q, q), format(collectLine, q, objective),
				format("|only if haveq(%d) or completedq(%d)", q, q))
		end
		return concat(out, "\n")
	end

	local function turninAny(name, ids, extra)
		local out = { "step", REVEALER, BODLEY }
		for _, q in ipairs(ids) do
			out[#out + 1] = format("turnin %s##%d %s |only if haveq(%d) or completedq(%d)", name, q, AT_BODLEY, q, q)
		end
		if extra then out[#out + 1] = extra end
		return concat(out, "\n")
	end

	add({
		id = "t05-left", title = "Bodley: relic and Left Piece", zone = "Various", icon = 21984,
		requires = { "t05-kings" }, done = "completedq(8966,8967,8968,8969)",
		note = "Bodley picks one relic and one dungeon for your class.",
		steps = lines(
			"step", REVEALER, BODLEY,
			"Accept Components of Importance |complete haveq(8962,8963,8964,8965) or completedq(8962,8963,8964,8965) " .. AT_BODLEY,
			"|tip Bodley gives one of four versions, depending on your class. The next steps follow the one you get.",
			relicSteps({ 8962, 8963, 8964, 8965 }),
			turninAny("Components of Importance", { 8962, 8963, 8964, 8965 },
				"Accept The Left Piece of Lord Valthalak's Amulet |complete haveq(8966,8967,8968,8969) or completedq(8966,8967,8968,8969) " .. AT_BODLEY ..
				"\n|tip Clear the summon room first: the summoned boss fights the whole group."),
			summonSteps({ 8966, 8967, 8968, 8969 }, "collect Left Piece of Lord Valthalak's Amulet##21984 |q %d/%d"),
			turninAny("The Left Piece of Lord Valthalak's Amulet", { 8966, 8967, 8968, 8969 })),
	})

	add({
		id = "t05-right", title = "Bodley: Alcaz Island and Right Piece", zone = "Various", icon = 22046,
		requires = { "t05-left" }, done = "completedq(8989,8990,8991,8992)",
		steps = lines(
			"step", REVEALER, BODLEY, "accept I See Alcaz Island In Your Future...##8970 " .. AT_BODLEY,
			"step", "Kill Strashaz naga on Alcaz Island", "|tip Baskets of Bloodkelp on the island count too.",
			"collect 20 Bloodkelp##22094 |q 8970/1 |goto Dustwallow Marsh 76.5,18.5",
			"step", REVEALER, BODLEY, "turnin I See Alcaz Island In Your Future...##8970 " .. AT_BODLEY,
			"Accept More Components of Importance |complete haveq(8985,8986,8987,8988) or completedq(8985,8986,8987,8988) " .. AT_BODLEY,
			relicSteps({ 8986, 8985, 8987, 8988 }),
			turninAny("More Components of Importance", { 8985, 8986, 8987, 8988 },
				"|tip The reward is 3 Bloodkelp Elixirs of your choice (Dodging or Resistance).\n" ..
				"Accept The Right Piece of Lord Valthalak's Amulet |complete haveq(8989,8990,8991,8992) or completedq(8989,8990,8991,8992) " .. AT_BODLEY),
			summonSteps({ 8989, 8990, 8991, 8992 }, "collect Lord Valthalak's Amulet##22048 |q %d/%d"),
			turninAny("The Right Piece of Lord Valthalak's Amulet", { 8989, 8990, 8991, 8992 })),
	})

	add({
		id = "t05-valthalak", title = "Lord Valthalak", zone = "Upper Blackrock Spire", icon = 22048,
		requires = { "t05-right" }, done = "completedq(8996)",
		steps = lines(
			"step", REVEALER, BODLEY, "accept Final Preparations##8994 " .. AT_BODLEY,
			"step", "collect 40 Blackrock Bracer##22138 |q 8994/1 |instance Blackrock Spire",
			"|tip Blackhand orcs in Upper Blackrock Spire drop most of them; some Lower Blackrock Spire orcs too.",
			"collect Flask of Supreme Power##13512 |q 8994/2", "|tip Alchemy or the Auction House.",
			"step", REVEALER, BODLEY, "turnin Final Preparations##8994 " .. AT_BODLEY, "accept Mea Culpa, Lord Valthalak##8995 " .. AT_BODLEY,
			"step", "_Inside Upper Blackrock Spire, after The Beast:_ |instance Upper Blackrock Spire",
			"use Brazier of Beckoning##22056", "kill Lord Valthalak##16042 |q 8995/1",
			"|tip The hardest fight of the chain: he calls Spectral Assassins and the Shadow of Lord Valthalak. Pick up adds fast and save cooldowns for the second half.",
			"use Lord Valthalak's Amulet##22048", "|tip Use it on his corpse.",
			"step", "talk Spirit of Lord Valthalak##16073", "turnin Mea Culpa, Lord Valthalak##8995", "accept Return to Bodley##8996",
			"step", REVEALER, BODLEY, "turnin Return to Bodley##8996 " .. AT_BODLEY,
			"|tip You get the Brazier of Invocation and its User's Manual. It summons the chain's bosses again."),
	})

	add({
		id = "t05-s4", title = "Stage 4: Saving the Best for Last", slot = s4.slot, rank = "bis", items = s4.items, icon = s4.items[1],
		zone = "Capital city", requires = with(pieceTasks(s4), "t05-valthalak"), done = doneQ(s4),
		note = "Finishing the chain also earns the account-wide achievement Lord Valthalak Laid to Rest (1 Legacy Point).",
		steps = lines(
			"step", REVEALER, BODLEY,
			"accept Back to the Beginning##8997 " .. AT_BODLEY .. " |only if Alliance",
			"accept Back to the Beginning##8998 " .. AT_BODLEY .. " |only if Horde",
			"step", DELIANA, "turnin Back to the Beginning##8997 " .. AT_DELIANA,
			format("accept Saving the Best for Last##%d %s", s4.A, AT_DELIANA), "|only if Alliance",
			"step", MOKVAR, "turnin Back to the Beginning##8998 " .. AT_MOKVAR,
			format("accept Saving the Best for Last##%d %s", s4.H, AT_MOKVAR), "|only if Horde",
			pieceSteps(s4), turninSteps("Saving the Best for Last", s4)),
	})

	return tasks
end

-- Item from a dungeon boss (or its trash when there is no boss).
-- d = { id, title, item, name, instance, boss, bossID, chance, farm, slot, rank, group, tips, requires, done, faction }
function Templates.Drop(d)
	local out = { "step", format("_Inside %s:_ |instance %s", d.instance, d.instance) }
	if d.boss then
		out[#out + 1] = d.bossID and format("kill %s##%d", d.boss, d.bossID) or ("kill " .. d.boss)
	elseif d.farm then
		out[#out + 1] = d.farm
	end
	for _, tip in ipairs(d.tips or {}) do out[#out + 1] = "|tip " .. tip end
	out[#out + 1] = format("collect %s##%d |complete have(%d) > 0", d.name, d.item, d.item)
	if d.chance then out[#out + 1] = "|tip Drop chance about " .. d.chance .. "." end
	if d.boss and d.farm then out[#out + 1] = "|tip " .. d.farm end
	return {
		id = d.id, title = d.title or d.name, group = d.group, kind = "dungeon", slot = d.slot, rank = d.rank,
		zone = d.zone or d.instance, icon = d.item, items = { d.item }, requires = d.requires, note = d.note,
		faction = d.faction, done = d.done or format("have(%d) > 0", d.item), steps = concat(out, "\n"),
	}
end

-- Item bought from a vendor. v = { id, title, item, name, npc, npcID, map, x, y, cost, rep, slot, rank, group, tips, zone, faction }
function Templates.Vendor(v)
	local out = { "step", v.npcID and format("talk %s##%d", v.npc, v.npcID) or ("talk " .. v.npc) }
	for _, tip in ipairs(v.tips or {}) do out[#out + 1] = "|tip " .. tip end
	out[#out + 1] = format("buy %s##%d |goto %s %s,%s", v.name, v.item, v.map, v.x, v.y)
	if v.cost then out[#out + 1] = "|tip Costs " .. v.cost .. "." end
	if v.rep then out[#out + 1] = "|tip Needs " .. v.rep .. "." end
	return {
		id = v.id, title = v.title or v.name, group = v.group, kind = "vendor", slot = v.slot, rank = v.rank,
		zone = v.zone or v.map, icon = v.item, items = { v.item }, requires = v.requires, note = v.note,
		faction = v.faction, done = format("have(%d) > 0", v.item), steps = concat(out, "\n"),
	}
end

-- Bought from Pix Xizzix in Booty Bay for Tarnished Undermine Real.
local PIX = { npc = "Pix Xizzix", npcID = 227853, map = "Stranglethorn Vale", x = 28.5, y = 75.8, zone = "Booty Bay" }
Templates.PIX_TIP = "You can carry at most 250 Tarnished Undermine Real, so spend them as you go."
function Templates.Pix(v)
	for k, val in pairs(PIX) do v[k] = v[k] or val end
	if type(v.cost) == "number" then v.cost = v.cost .. " Tarnished Undermine Real" end
	v.tips = v.tips or {}
	v.tips[#v.tips + 1] = Templates.PIX_TIP
	return Templates.Vendor(v)
end

-- Bind-on-equip item: buy it on the Auction House, or farm it when a place is known.
-- b = { id, item, name, instance, farm, key, slot, rank, group, tips, done, zone, title, faction }
function Templates.Boe(b)
	local key = b.key or ("g" .. b.item)
	local out = {}
	local canFarm = b.instance ~= nil
	if canFarm then
		out[#out + 1] = "step"
		out[#out + 1] = "How do you want to get " .. b.name .. "?"
		out[#out + 1] = format("choose %s=ah Buy it on the Auction House", key)
		out[#out + 1] = format("choose %s=farm Farm it in %s", key, b.instance)
	end
	out[#out + 1] = "step"
	out[#out + 1] = format("collect %s##%d |complete have(%d) > 0 |place auction", b.name, b.item, b.item)
	out[#out + 1] = "|tip Binds when equipped, so it is sold on the Auction House."
	if not canFarm and b.farm then out[#out + 1] = "|tip " .. b.farm end
	for _, tip in ipairs(b.tips or {}) do out[#out + 1] = "|tip " .. tip end
	if canFarm then
		out[#out + 1] = format("|only if choice('%s') == 'ah'", key)
		out[#out + 1] = "step"
		out[#out + 1] = format("_Inside %s:_ |instance %s", b.instance, b.instance)
		if b.farm then out[#out + 1] = b.farm end
		out[#out + 1] = format("collect %s##%d |complete have(%d) > 0", b.name, b.item, b.item)
		out[#out + 1] = format("|only if choice('%s') == 'farm'", key)
	end
	return {
		id = b.id, title = b.title or b.name, group = b.group, kind = "shop", slot = b.slot, rank = b.rank,
		zone = b.zone or (canFarm and ("Auction House / " .. b.instance) or "Auction House"), icon = b.item,
		items = { b.item }, faction = b.faction, note = b.note, done = b.done or format("have(%d) > 0", b.item),
		steps = concat(out, "\n"),
	}
end

-- Crafted item. c = { id, item, name, profession, skill, boe, pattern, patternFrom, mats, slot, rank, group, tips, faction }
function Templates.Craft(c)
	local key = "g" .. c.item
	local out = {}
	if c.boe then
		out[#out + 1] = "step"
		out[#out + 1] = "How do you want to get " .. c.name .. "?"
		out[#out + 1] = format("choose %s=buy Buy it on the Auction House", key)
		out[#out + 1] = format("choose %s=craft Craft it with %s", key, c.profession)
		out[#out + 1] = "step"
		out[#out + 1] = format("collect %s##%d |complete have(%d) > 0 |place auction", c.name, c.item, c.item)
		out[#out + 1] = format("|only if choice('%s') == 'buy'", key)
	end
	out[#out + 1] = "step"
	if c.pattern then
		out[#out + 1] = "Learn the pattern"
		out[#out + 1] = "|tip " .. (c.patternFrom or ("Pattern: item " .. c.pattern .. "."))
	end
	out[#out + 1] = format("Craft %s |complete have(%d) > 0", c.name, c.item)
	out[#out + 1] = format("|tip %s%s.", c.profession, c.skill and (" " .. c.skill) or "")
	if c.mats then out[#out + 1] = "|tip " .. c.mats end
	for _, tip in ipairs(c.tips or {}) do out[#out + 1] = "|tip " .. tip end
	if c.boe then out[#out + 1] = format("|only if choice('%s') == 'craft'", key) end
	return {
		id = c.id, title = c.name, group = c.group, kind = "craft", slot = c.slot, rank = c.rank,
		zone = c.boe and "Auction House" or c.profession, icon = c.item, items = { c.item }, faction = c.faction,
		note = c.boe and (c.profession .. " item that binds when equipped.") or (c.profession .. " item."),
		done = format("have(%d) > 0", c.item), steps = concat(out, "\n"),
	}
end

-- Quest reward. q = { id, item, name, quest, questName, npc, npcID, map, x, y, endNpc, endNpcID, endMap, endX, endY,
--   chain, instance, slot, rank, group, tips, faction }
-- Quests started from an item have no npc; quests given inside a dungeon may only have an instance.
function Templates.Quest(q)
	local function talk(npc, id)
		if not npc then return nil end
		return id and format("talk %s##%d", npc, id) or ("talk " .. npc)
	end
	local function where(map, x, y)
		if map and x and y then return format(" |goto %s %s,%s", map, x, y) end
		if q.instance then return " |instance " .. q.instance end
		return ""
	end
	local out = { "step" }
	out[#out + 1] = talk(q.npc, q.npcID)
	out[#out + 1] = format("accept %s##%d", q.questName, q.quest) .. where(q.map, q.x, q.y)
	if q.chain then out[#out + 1] = "|tip First: " .. q.chain end
	out[#out + 1] = "step"
	if q.instance then out[#out + 1] = format("_Inside %s:_ |instance %s", q.instance, q.instance) end
	out[#out + 1] = format("Complete %s |q %d", q.questName, q.quest)
	for _, tip in ipairs(q.tips or {}) do out[#out + 1] = "|tip " .. tip end
	out[#out + 1] = "step"
	out[#out + 1] = talk(q.endNpc or q.npc, q.endNpc and q.endNpcID or q.npcID)
	if q.endMap then
		out[#out + 1] = format("turnin %s##%d", q.questName, q.quest) .. where(q.endMap, q.endX, q.endY)
	else
		out[#out + 1] = format("turnin %s##%d", q.questName, q.quest) .. where(q.map, q.x, q.y)
	end
	out[#out + 1] = "|tip Reward: " .. q.name .. "."
	return {
		id = q.id, title = q.name, group = q.group, kind = "quest", slot = q.slot, rank = q.rank,
		zone = q.instance or q.map, icon = q.item, items = { q.item }, faction = q.faction,
		note = "Reward of " .. q.questName .. ".", done = format("have(%d) > 0 or completedq(%d)", q.item, q.quest),
		steps = concat(out, "\n"),
	}
end

-- Gear list entry (see the class files) to a task.
local GEAR_GROUP = { bis = "Best in slot", alt = "Alternatives" }
function Templates.Gear(e)
	local d = {}
	for k, v in pairs(e) do d[k] = v end
	d.id = "g" .. e.item
	d.group = GEAR_GROUP[e.rank] or GEAR_GROUP.bis
	d.tips = e.tip and { e.tip } or nil
	local src = e.source
	if src == "drop" then return Templates.Drop(d)
	elseif src == "boe" then return Templates.Boe(d)
	elseif src == "craft" then return Templates.Craft(d)
	elseif src == "quest" then return Templates.Quest(d)
	elseif src == "vendor" then return Templates.Vendor(d)
	elseif src == "pix" then return Templates.Pix(d)
	end
	error(format("gear entry %s: unknown source %s", tostring(e.item), tostring(src)))
end

-- Tier 0 piece. p = { slot, item, name, boe, instance, boss, bossID, chance, farm }; stageDone = condition.
function Templates.Piece(p, stageDone)
	local slot = p.slot:lower()
	local d = {
		id = "t0-" .. slot, key = "t0_" .. slot, item = p.item, name = p.name, instance = p.instance, boss = p.boss,
		bossID = p.bossID, chance = p.chance, farm = p.farm, group = "Tier 0 pieces",
		done = format("have(%d) > 0 or %s", p.item, stageDone),
	}
	if p.boe then
		d.note = "Binds when equipped: buy it or farm it."
		-- farm step: the best boss (with its chance), then other sources
		local farm = {}
		if d.boss then
			farm[#farm + 1] = "kill " .. (d.bossID and format("%s##%d", d.boss, d.bossID) or d.boss)
			if d.chance then farm[#farm + 1] = "|tip Drop chance about " .. d.chance .. "." end
			if p.farm then farm[#farm + 1] = "|tip " .. p.farm end
		elseif p.farm then
			farm[#farm + 1] = p.farm
		end
		d.farm = #farm > 0 and concat(farm, "\n") or nil
		return Templates.Boe(d)
	end
	return Templates.Drop(d)
end

-- Tasks every Tier 0.5 pack shares: materials, Argent Dawn reputation, the Hallowed Brazier and Pix's Reals.
function Templates.ChainSupport()
	return {
		{
			id = "shop-mats", title = "Questline materials", group = "Shopping", kind = "shop", zone = "Auction House", icon = 16203,
			note = "Everything the Tier 0.5 questline asks you to bring. Lines tick off when you have them or the quest is done.",
			steps = lines(
				"step",
				"collect Delicate Arcanite Converter##16006 |complete have(16006) >= 1 or completedq(8921) |place auction",
				"|tip Engineering, needs an Arcanite Bar.",
				"collect 4 Greater Eternal Essence##16203 |complete have(16203) >= 4 or completedq(8921)",
				"collect 10 Stonescale Oil##13423 |complete have(13423) >= 10 or completedq(8921)",
				"collect 5 Goblin Rocket Fuel##9061 |complete have(9061) >= 5 or completedq(8924)",
				"|tip Fuel for the Ectoplasmic Distiller; take a few spares.",
				"collect 3 Dark Iron Bar##11371 |complete have(11371) >= 3 or completedq(8947)",
				"collect 20 Enchanted Leather##12810 |complete have(12810) >= 20 or completedq(8947)",
				"collect 3 Mooncloth##14342 |complete have(14342) >= 3 or completedq(8947)",
				"collect 4 Cured Rugged Hide##15407 |complete have(15407) >= 4 or completedq(8947)",
				"collect 4 Dark Rune##20520 |complete have(20520) >= 4 or completedq(8950)",
				"collect 8 Large Brilliant Shard##14344 |complete have(14344) >= 8 or completedq(8950)",
				"collect Flask of Supreme Power##13512 |complete have(13512) >= 1 or completedq(8994)",
				"|tip Volcanic Ash and the ectoplasms can't be bought; the questline shows where to get them."),
		},
		{
			id = "rep-argent", title = "Argent Dawn: Honored", group = "Reputation and currency", kind = "rep",
			zone = "Eastern Plaguelands", icon = 12844, done = "rep(529) >= Honored",
			note = "Needed to buy the Hallowed Brazier for the Tier 0.5 questline.",
			steps = lines(
				"step",
				"Reach Honored with the Argent Dawn |complete rep(529) >= Honored |goto Eastern Plaguelands 71.7,50.2",
				"|tip Undead in Stratholme, Scholomance and the Plaguelands give Argent Dawn reputation.",
				"|tip Turn in the Scourgestones they drop at Light's Hope Chapel."),
		},
		{
			id = "shop-brazier", title = "Hallowed Brazier", group = "Shopping", kind = "vendor", zone = "Light's Hope Chapel",
			icon = 22014, requires = { "rep-argent" }, done = "have(22014) > 0 or completedq(8961)",
			note = "For Three Kings of Flame. About 133 gold, a little less with a reputation discount.",
			steps = lines(
				"step",
				"talk Quartermaster Miranda Breechlock##11536",
				"buy Hallowed Brazier##22014 |goto Eastern Plaguelands 71.7,50.2",
				"|tip Argent Quartermaster Lightspark (Western Plaguelands 42.9, 83.8) and Argent Quartermaster Hasana (Tirisfal Glades 83.2, 68.2) sell it too."),
		},
		{
			id = "pix-reals", title = "Pix Xizzix and Undermine Reals", group = "Reputation and currency", kind = "vendor",
			zone = "Booty Bay", icon = 226404, done = "completedq(83934)",
			note = "Pix sells pre-raid gear for Tarnished Undermine Real.",
			steps = lines(
				"step",
				"talk Pix Xizzix##227853",
				"|tip Undermine Trader in Booty Bay.",
				"accept Show Me the Money!##83934 |goto Stranglethorn Vale 28.5,75.8",
				"step",
				"Get 1 Tarnished Undermine Real |complete readyq(83934) or completedq(83934)",
				"|tip The game data doesn't say where Reals drop; players report them from bosses in level 55+ dungeons.",
				"step",
				"talk Pix Xizzix##227853",
				"turnin Show Me the Money!##83934 |goto Stranglethorn Vale 28.5,75.8"),
		},
	}
end
