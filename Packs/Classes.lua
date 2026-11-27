-- Class registration: turns class data (Tier 0, Tier 0.5, gear lists) into one pack per role.
-- Packs are built when the player picks them, so only one class's tasks exist at a time.
--
-- ns.RegisterClass({
--   class = "WARRIOR",
--   t0 = { { slot, item, name, boe, instance, boss, bossID, chance, farm }, ... },   -- 8 slots
--   t05 = { stages = { { A, H, rewards = { { item, name, roles = { "TANK" } } } }, ... }, beads = { TANK = "..." } },
--   packs = { { role, spec, notes, gear = { entries, see Templates.Gear }, tasks = { hand-written }, order }, ... },
-- })
-- Several files may register the same class; later t0/t05 tables replace earlier ones.
local _, ns = ...

local Templates = ns.Templates
local format, concat, ipairs, sort = string.format, table.concat, ipairs, table.sort

local CLASS_NAME = {
	WARRIOR = "Warrior", PALADIN = "Paladin", HUNTER = "Hunter", ROGUE = "Rogue", PRIEST = "Priest",
	SHAMAN = "Shaman", MAGE = "Mage", WARLOCK = "Warlock", DRUID = "Druid",
}
local ROLE_LABEL = { TANK = "Tank", HEALER = "Heal", DAMAGER = "DPS" }
ns.ROLE_LABEL = ROLE_LABEL

-- Tier 0 slots handed in at each stage, and the slot each stage is listed under.
local STAGE_SLOTS = { { "Wrists" }, { "Waist", "Hands" }, { "Feet", "Legs", "Shoulders" }, { "Head", "Chest" } }
local STAGE_SLOT = { "Wrists", "Hands", "Legs", "Head" }

local CHAIN = { "t05-distiller", "t05-ecto", "t05-revealer", "t05-s2", "t05-ysida", "t05-request", "t05-falrin",
	"t05-challenge", "t05-s3", "rep-argent", "shop-brazier", "t05-kings", "t05-left", "t05-right", "t05-valthalak", "t05-s4" }

local classes = {}

-- A reward fits a pack when it names the pack's role or its exact spec.
local function fits(roles, p)
	for _, r in ipairs(roles or {}) do
		if r == p.role or r == p.spec then return true end
	end
	return false
end

local function chooseText(names)
	if #names == 0 then return "Choose the reward that fits your role." end
	if #names > 1 then return "Choose one of: " .. concat(names, ", ") .. "." end
	local n = names[1]
	if n:find("Set$") then return "Choose the " .. n .. ", then open it." end
	return "Choose " .. n .. "."
end

-- Default "Recommended" order: quick buys, Pix, the questline start, quests, dungeon drops
-- batched by dungeon, the rest of the questline, then alternatives.
local KIND_RANK = { shop = 1, craft = 1, vendor = 2, quest = 3, dungeon = 4 }

local function autoOrder(tasks)
	local pos, gear, alts = {}, {}, {}
	for i, t in ipairs(tasks) do
		pos[t] = i
		if t.id:match("^g%d") then
			if t.rank == "alt" then alts[#alts + 1] = t else gear[#gear + 1] = t end
		end
	end
	local function before(a, b)
		local ka, kb = KIND_RANK[a.kind] or 9, KIND_RANK[b.kind] or 9
		if ka ~= kb then return ka < kb end
		if (a.zone or "") ~= (b.zone or "") then return (a.zone or "") < (b.zone or "") end
		return pos[a] < pos[b]
	end
	sort(gear, before)
	sort(alts, before)
	local order = {}
	local function push(id) order[#order + 1] = id end
	for _, t in ipairs(gear) do if t.kind == "shop" or t.kind == "craft" then push(t.id) end end
	push("pix-reals")
	for _, t in ipairs(gear) do if t.kind == "vendor" then push(t.id) end end
	push("t0-wrists")
	push("t05-s1")
	push("shop-mats")
	for _, t in ipairs(gear) do if (KIND_RANK[t.kind] or 9) > 2 then push(t.id) end end
	for _, id in ipairs(CHAIN) do push(id) end
	for _, t in ipairs(alts) do push(t.id) end
	return order
end

local function buildPack(c, p)
	local tasks, seen = {}, {}
	-- the same item can appear once per faction (different quests); other repeats are dropped
	local function add(t)
		local key = t and (t.id .. (t.faction or ""))
		if key and not seen[key] then
			seen[key] = true
			tasks[#tasks + 1] = t
		end
	end
	local t05 = c.t05
	if t05 and c.t0 then
		local bySlot = {}
		for _, piece in ipairs(c.t0) do bySlot[piece.slot] = piece end
		local beads = t05.beads and (t05.beads[p.spec or ""] or t05.beads[p.role])
		local profile = { stages = {}, beads = beads and ("Choose " .. beads .. ".") }
		for i, st in ipairs(t05.stages) do
			local pieces, items, names = {}, {}, {}
			for _, slot in ipairs(STAGE_SLOTS[i] or {}) do
				local piece = bySlot[slot]
				if piece then
					add(Templates.Piece(piece, format("completedq(%d,%d)", st.A, st.H)))
					pieces[#pieces + 1] = { piece.item, piece.name, task = "t0-" .. slot:lower() }
				end
			end
			for _, r in ipairs(st.rewards or {}) do
				if fits(r.roles, p) then
					items[#items + 1] = r.item
					names[#names + 1] = r.name
				end
			end
			profile.stages[i] = {
				A = st.A, H = st.H, offset = i == 1 and 1 or 0, slot = STAGE_SLOT[i], pieces = pieces, items = items,
				choose = st.fixed and ("Reward: " .. concat(names, ", ") .. ".") or chooseText(names),
			}
		end
		for _, t in ipairs(Templates.Tier05(profile)) do add(t) end
		for _, t in ipairs(Templates.ChainSupport()) do add(t) end
	end
	for _, t in ipairs(p.tasks or {}) do add(t) end
	for _, e in ipairs(p.gear or {}) do add(Templates.Gear(e)) end
	return { tasks = tasks, order = p.order or autoOrder(tasks), notes = p.notes, plans = p.plans }
end

function ns.RegisterClass(def)
	assert(type(def) == "table" and CLASS_NAME[def.class], "RegisterClass: unknown class")
	local c = classes[def.class]
	if not c then
		c = { class = def.class }
		classes[def.class] = c
	end
	c.t0 = def.t0 or c.t0
	c.t05 = def.t05 or c.t05
	for _, p in ipairs(def.packs or {}) do
		assert(ROLE_LABEL[p.role], "RegisterClass: role must be TANK, HEALER or DAMAGER")
		local spec = p.spec and p.spec:lower():gsub("[^%w]+", "")
		ns.RegisterPack({
			id = p.id or (def.class:lower() .. "-" .. p.role:lower() .. (spec and ("-" .. spec) or "")),
			class = def.class, role = p.role, spec = p.spec,
			title = format("%s: %s", CLASS_NAME[def.class], p.spec or ROLE_LABEL[p.role]),
			build = function() return buildPack(c, p) end,
		})
	end
end

ForeverPreBiS.RegisterClass = ns.RegisterClass
