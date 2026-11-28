-- Packs (one per class), tasks, plans and "what next" suggestions.
local _, ns = ...

local Tasks = {}
ns.Tasks = Tasks

local Cond, Parser, Goals = ns.Cond, ns.Parser, ns.Goals
local ipairs, pairs, type, sort, tostring = ipairs, pairs, type, table.sort, tostring

local packs, packOrder = {}, {}
local list, byId, plans, planById = {}, {}, {}, {}
Tasks.list, Tasks.byId, Tasks.plans, Tasks.planById = list, byId, plans, planById

-- Registers a pack: { id, class, role, spec, title, notes, tasks = { taskDef, ... } or build = function,
--   order = { taskId, ... }, plans = { ... } }. build() returns { tasks, order, notes, plans } on first use.
function ns.RegisterPack(def)
	assert(type(def) == "table" and def.id and (type(def.tasks) == "table" or type(def.build) == "function"),
		"RegisterPack: id and tasks (or build) required")
	if not packs[def.id] then packOrder[#packOrder + 1] = def.id end
	packs[def.id] = def
end

function Tasks.Packs()
	local out = {}
	for _, id in ipairs(packOrder) do out[#out + 1] = packs[id] end
	return out
end

-- Packs for the player's class (packs without a class fit everyone).
function Tasks.ClassPacks()
	local _, class = UnitClass("player")
	local out = {}
	for _, id in ipairs(packOrder) do
		local p = packs[id]
		if not p.class or p.class == class then out[#out + 1] = p end
	end
	return out
end

-- Short role label for a pack: "Tank", "Heal" or "DPS".
function Tasks.RoleLabel(p)
	return ns.ROLE_LABEL[p.role] or "Guide"
end

---------------------------------------------------------------- plans

local SLOTS = { "Head", "Neck", "Shoulders", "Back", "Chest", "Wrists", "Hands", "Waist", "Legs", "Feet", "Ring",
	"Trinket", "Main Hand", "Off Hand", "Two-Hand", "Ranged", "Wand", "Relic" }
Tasks.SLOTS = SLOTS
local SLOT_RANK = {}
for i, s in ipairs(SLOTS) do SLOT_RANK[s] = i end
local GEAR_RANK = { bis = 1, alt = 2 }

local KIND_ORDER = {
	shopping = { "shop", "vendor", "craft", "rep", "quest", "dungeon", "drop" },
	quests = { "quest", "rep", "shop", "vendor", "craft", "dungeon", "drop" },
	dungeons = { "dungeon", "drop", "quest", "rep", "shop", "vendor", "craft" },
}

local BUILTIN_PLANS = {
	{ id = "recommended", title = "Recommended", desc = "The order this pack suggests: tasks that fit together, one trip at a time." },
	{ id = "shopping", title = "Buy everything first", desc = "Auction House, vendors and crafting first, then quests, then dungeon drops." },
	{ id = "items", title = "One item after another", desc = "Slot by slot, best in slot first. Anything an item needs comes up when it is due." },
	{ id = "quests", title = "Quests first", desc = "Questlines first, shopping when a quest needs it, dungeon farming last." },
	{ id = "dungeons", title = "Dungeons first", desc = "Farm the dungeon drops first, then everything else." },
	{ id = "nearest", title = "Nearest first", desc = "Always the open task with the shortest trip from where you are.", mode = "nearest" },
	{ id = "free", title = "Free choice", desc = "No suggestions. Pick any task you like from the task list.", mode = "free" },
}

-- Position of each task in the pack's recommended order; other plans use it to break ties.
local recRank = {}
local function before(a, b)
	return recRank[a] < recRank[b]
end

local function byKinds(order)
	local rank = {}
	for i, k in ipairs(order) do rank[k] = i end
	local out = {}
	for i = 1, #list do out[i] = list[i] end
	sort(out, function(a, b)
		local ra, rb = rank[a.kind] or 99, rank[b.kind] or 99
		if ra ~= rb then return ra < rb end
		return before(a, b)
	end)
	return out
end

local function bySlots()
	local gear, rest = {}, {}
	for _, t in ipairs(list) do
		if t.slot and SLOT_RANK[t.slot] then gear[#gear + 1] = t else rest[#rest + 1] = t end
	end
	sort(gear, function(a, b)
		if a.slot ~= b.slot then return SLOT_RANK[a.slot] < SLOT_RANK[b.slot] end
		local ra, rb = GEAR_RANK[a.rank] or 3, GEAR_RANK[b.rank] or 3
		if ra ~= rb then return ra < rb end
		return before(a, b)
	end)
	sort(rest, before)
	for _, t in ipairs(rest) do gear[#gear + 1] = t end
	return gear
end

local function byIds(ids)
	local out, seen = {}, {}
	for _, id in ipairs(ids or {}) do
		local t = byId[id]
		if t and not seen[t] then out[#out + 1], seen[t] = t, true end
	end
	for _, t in ipairs(list) do
		if not seen[t] then out[#out + 1] = t end
	end
	return out
end

local function buildPlans(pack)
	for i = #plans, 1, -1 do plans[i] = nil end
	for k in pairs(planById) do planById[k] = nil end
	for k in pairs(recRank) do recRank[k] = nil end
	for i, t in ipairs(byIds(pack.order)) do recRank[t] = i end
	local function add(p)
		local plan = { id = p.id, title = p.title, desc = p.desc, mode = p.mode or "list" }
		if plan.mode == "list" then
			if p.order then plan.list = byIds(p.order)
			elseif p.id == "recommended" then plan.list = byIds(pack.order)
			elseif p.id == "items" then plan.list = bySlots()
			else plan.list = byKinds(KIND_ORDER[p.id] or KIND_ORDER.shopping) end
		end
		if not planById[plan.id] then plans[#plans + 1] = plan end
		planById[plan.id] = plan
	end
	for _, p in ipairs(BUILTIN_PLANS) do add(p) end
	for _, p in ipairs(pack.plans or {}) do add(p) end
end

---------------------------------------------------------------- tasks

local function compile(src, where)
	if not src then return nil end
	local fn, err = Cond.Compile(src)
	if not fn then Parser.errors[#Parser.errors + 1] = where .. ": " .. tostring(err) end
	return fn
end

local function buildTask(def, index)
	local t = {
		id = def.id, title = def.title or def.id, group = def.group or "Other", kind = def.kind or "other",
		slot = def.slot, rank = def.rank, zone = def.zone, note = def.note,
		icon = def.icon or (def.items and def.items[1]), items = def.items,
		requires = def.requires or {}, order = index, state = {},
	}
	t.needs, t.needsSrc = compile(def.needs, def.id), def.needs
	t.doneFn, t.doneSrc = compile(def.done, def.id), def.done
	t.steps = Parser.Parse(def.steps or "", def.id)
	return t
end

-- Builds a pack's tasks on first use; a broken pack reports its error instead of stopping the addon.
local function ensureBuilt(pack)
	if pack.tasks then return true end
	local ok, built = pcall(pack.build)
	if not ok then
		Parser.errors[#Parser.errors + 1] = pack.id .. ": " .. tostring(built)
		ns.Print("Couldn't load %s: %s", pack.title or pack.id, tostring(built))
		return false
	end
	pack.tasks, pack.order = built.tasks, built.order
	pack.notes, pack.plans = pack.notes or built.notes, pack.plans or built.plans
	return true
end

-- Activates the chosen pack (or the only one for the class). With several packs and no choice
-- yet, Tasks.pack stays nil and the window asks for a role.
function Tasks.Activate()
	for i = #Parser.errors, 1, -1 do Parser.errors[i] = nil end
	local _, class = UnitClass("player")
	local choices = Tasks.ClassPacks()
	local pack = ns.char.pack and packs[ns.char.pack] or nil
	if pack and pack.class and pack.class ~= class then pack = nil end
	if not pack and #choices == 1 then pack = choices[1] end
	if pack and not ensureBuilt(pack) then pack = nil end
	Tasks.pack = pack
	for i = #list, 1, -1 do list[i] = nil end
	for k in pairs(byId) do byId[k] = nil end
	if not pack then return end
	ns.char.pack = pack.id
	local faction = ns.Faction()
	for i, def in ipairs(pack.tasks) do
		if def.faction and def.faction ~= faction then
			-- the other faction's version of a task
		elseif byId[def.id] then
			Parser.errors[#Parser.errors + 1] = "duplicate task id " .. def.id
		else
			local t = buildTask(def, i)
			list[#list + 1] = t
			byId[t.id] = t
		end
	end
	for _, t in ipairs(list) do
		for _, rid in ipairs(t.requires) do
			if not byId[rid] then Parser.errors[#Parser.errors + 1] = t.id .. ": unknown requirement " .. rid end
		end
	end
	buildPlans(pack)
	if not planById[ns.char.plan] then ns.char.plan = "recommended" end
	if #Parser.errors > 0 then
		ns.Print("%d problem(s) in the task data, first: %s", #Parser.errors, Parser.errors[1])
	end
end

-- Switches to another pack (role) and picks a task in it, like login does: a missing or
-- already finished task makes way for the plan's next one.
function Tasks.SetPack(id)
	if not packs[id] then return end
	ns.char.pack = id
	Tasks.Activate()
	Tasks.Refresh()
	local active = Tasks.Active()
	if not active or (active.state.isDone and ns.db.autoNext) then
		local first = Tasks.Suggest() or (not active and list[1])
		if first then Tasks.Select(first.id, true) end
	end
	ns.Fire("PACK_CHANGED", Tasks.pack)
end

local function evalTask(t)
	local s = t.state
	local total, done, first, last = 0, 0, nil, nil
	for i, step in ipairs(t.steps) do
		step.visible = Goals.Visible(step)
		if step.visible then
			total, last = total + 1, i
			step.complete = Goals.EvalStep(t, i)
			if step.complete then done = done + 1 elseif not first then first = i end
		end
	end
	s.total, s.done, s.step = total, done, first or last
	if ns.char.manual[t.id] then
		s.isDone = true
	elseif t.doneFn then
		s.isDone = Cond.Eval(t.doneFn, t.doneSrc)
	else
		s.isDone = total > 0 and done == total
	end
end

local function isAvailable(t)
	for _, rid in ipairs(t.requires) do
		local r = byId[rid]
		if r and not r.state.isDone then return false end
	end
	return not t.needs or Cond.Eval(t.needs, t.needsSrc)
end

function Tasks.IsDoneId(id)
	local t = byId[id]
	return t and t.state.isDone or false
end

function Tasks.Get(id)
	return byId[id]
end

function Tasks.IsHidden(t)
	return ns.char.hidden[t.id] == true
end

-- Re-evaluates all tasks; switches to the next task when the active one finishes.
function Tasks.Refresh()
	if not Tasks.pack then return end
	for _, t in ipairs(list) do evalTask(t) end
	for _, t in ipairs(list) do t.state.available = isAvailable(t) end
	local active = Tasks.Active()
	if active and active.state.isDone and active.wasDone == false then
		local nextTask = ns.db.autoNext and Tasks.Suggest()
		if nextTask and nextTask ~= active then
			Tasks.Select(nextTask.id, true)
			ns.Print("Done: %s. Next task: %s", active.title, nextTask.title)
		else
			ns.Print("Done: %s.", active.title)
		end
	end
	for _, t in ipairs(list) do t.wasDone = t.state.isDone end
	ns.Fire("TASKS_UPDATED")
end

function Tasks.Queue()
	ns.Defer("tasks", 0.2, Tasks.Refresh)
end

---------------------------------------------------------------- suggestions

-- First open task that has to happen before t (or t itself); never returns skip.
local function resolve(t, seen, skip)
	if seen[t] then return nil end
	seen[t] = true
	for _, rid in ipairs(t.requires) do
		local r = byId[rid]
		if r and not r.state.isDone then
			local x = resolve(r, seen, skip)
			if x then return x end
		end
	end
	if t ~= skip and t.state.available and not t.state.isDone and not ns.char.hidden[t.id] then return t end
end

-- Next task for the plan (skipping one task, e.g. the active one) and, when it is a
-- prerequisite, the task it leads to.
function Tasks.Suggest(planId, skip)
	local plan = planById[planId or ns.char.plan]
	if not plan or plan.mode == "free" then return nil end
	if plan.mode == "nearest" then
		local best, bestCost
		local costs = ns.Nav and ns.Nav.TaskCosts and ns.Nav.TaskCosts()
		for _, t in ipairs(list) do
			if t ~= skip and t.state.available and not t.state.isDone and not ns.char.hidden[t.id] then
				local c = costs and costs[t] or math.huge
				if not best or c < bestCost then best, bestCost = t, c end
			end
		end
		return best
	end
	for _, t in ipairs(plan.list) do
		if not t.state.isDone and not ns.char.hidden[t.id] then
			local x = resolve(t, {}, skip)
			if x then return x, x ~= t and t or nil end
		end
	end
end

---------------------------------------------------------------- active task and steps

function Tasks.Active()
	local id = ns.char.task
	return id and byId[id] or nil
end

-- Goal picked in the step list as the arrow's target this session: { task, step, goal }.
local focus

function Tasks.Select(id, auto)
	local t = byId[id]
	if not t then return end
	if focus and focus.task ~= id then focus = nil end
	ns.char.task = id
	ns.char.browse[id] = nil
	ns.Fire("TASK_SELECTED", t, auto)
end

-- Points the arrow at one goal of a task; picking the same goal again lets the guide choose.
function Tasks.SetFocus(t, stepIndex, goalIndex)
	if Tasks.IsFocus(t, stepIndex, goalIndex) then
		focus = nil
	else
		focus = { task = t.id, step = stepIndex, goal = goalIndex }
	end
	ns.Fire("TASK_SELECTED", t)
end

function Tasks.IsFocus(t, stepIndex, goalIndex)
	return focus ~= nil and focus.task == t.id and focus.step == stepIndex and focus.goal == goalIndex
end

function Tasks.SetPlan(id)
	if not planById[id] then return end
	ns.char.plan = id
	ns.Fire("PLAN_CHANGED", planById[id])
	Tasks.Refresh()
end

-- Step shown for a task: the one picked by hand, else the first open one.
function Tasks.StepIndex(t)
	local b = ns.char.browse[t.id]
	if b and t.steps[b] and t.steps[b].visible then return b end
	return t.state.step
end

function Tasks.Browse(t, delta)
	local i = Tasks.StepIndex(t) or 1
	repeat
		i = i + delta
	until not t.steps[i] or t.steps[i].visible
	if not t.steps[i] then return end
	ns.char.browse[t.id] = (i ~= t.state.step) and i or nil
	ns.Fire("TASK_SELECTED", t)
end

-- Shows a step picked from the full step list (the first open step clears the pick).
function Tasks.BrowseTo(t, index)
	if not (t.steps[index] and t.steps[index].visible) then return end
	ns.char.browse[t.id] = (index ~= t.state.step) and index or nil
	ns.Fire("TASK_SELECTED", t)
end

function Tasks.VisibleStepNumber(t, index)
	local n, total = 0, 0
	for i, step in ipairs(t.steps) do
		if step.visible then
			total = total + 1
			if i <= index then n = total end
		end
	end
	return n, total
end

function Tasks.Confirm(t, index)
	local c = ns.char.confirmed[t.id] or {}
	c[index] = true
	ns.char.confirmed[t.id] = c
	ns.char.browse[t.id] = nil
	Tasks.Refresh()
end

function Tasks.Choose(key, value)
	ns.char.choices[key] = value
	Tasks.Refresh()
end

function Tasks.ResetChoices()
	for k in pairs(ns.char.choices) do ns.char.choices[k] = nil end
	Tasks.Refresh()
end

function Tasks.SetManualDone(t, on)
	ns.char.manual[t.id] = on or nil
	Tasks.Refresh()
end

function Tasks.SetHidden(t, on)
	ns.char.hidden[t.id] = on or nil
	Tasks.Refresh()
end

-- Title for a goal's waypoint: the NPC talked to before it in the step, else the goal's name or text.
local function goalTitle(t, step, goalIndex)
	local npc
	for i = 1, goalIndex do
		local g = step.goals[i]
		if g.kind == "talk" and g.visible ~= false then npc = g.name end
	end
	local g = step.goals[goalIndex]
	return npc or g.name or (g.kind == "text" and Goals.Plain(g.text)) or t.title
end

-- Where the task's current step wants you to go: loc, title. A goal picked with Tasks.SetFocus
-- wins until it is done.
function Tasks.Location(t, index)
	if not index and focus and focus.task == t.id then
		local step = t.steps[focus.step]
		local g = step and step.visible and step.goals[focus.goal]
		if g and g.loc and g.visible ~= false and not g.done then
			return g.loc, goalTitle(t, step, focus.goal)
		end
		focus = nil
	end
	index = index or Tasks.StepIndex(t)
	local step = index and t.steps[index]
	if not step then return nil end
	-- open goals with a place: the nearest one by travel time (most steps have just one)
	local open, locs, fallback, fallbackIndex = {}, {}, nil, nil
	for i, g in ipairs(step.goals) do
		if g.visible ~= false and g.loc then
			if not g.done then
				open[#open + 1] = i
				locs[#locs + 1] = g.loc
			end
			fallback, fallbackIndex = fallback or g.loc, fallbackIndex or i
		end
	end
	if #open > 0 then
		local pick = #open > 1 and ns.Nav and ns.Nav.Nearest and ns.Nav.Nearest(step, locs) or 1
		return locs[pick], goalTitle(t, step, open[pick])
	end
	return fallback, fallback and goalTitle(t, step, fallbackIndex) or t.title
end

---------------------------------------------------------------- startup

local REFRESH_EVENTS = {
	"QUEST_LOG_UPDATE", "QUEST_ACCEPTED", "QUEST_TURNED_IN", "QUEST_REMOVED", "BAG_UPDATE_DELAYED",
	"PLAYER_MONEY", "PLAYER_LEVEL_UP", "UPDATE_FACTION", "PLAYER_EQUIPMENT_CHANGED", "CURRENCY_DISPLAY_UPDATE",
}

ns.Listen("LOGIN", function()
	Tasks.Activate()
	Tasks.Refresh()
	-- no task yet, or the saved one was finished while logged out
	local active = Tasks.Active()
	if not active or (active.state.isDone and ns.db.autoNext) then
		local first = Tasks.Suggest() or (not active and list[1])
		if first then Tasks.Select(first.id, true) end
	end
	for _, ev in ipairs(REFRESH_EVENTS) do ns.On(ev, Tasks.Queue) end
	ns.Listen("NAV_ARRIVED", Tasks.Queue)
end)

-- Public API for packs shipped as separate addons.
ForeverPreBiS = {
	RegisterPack = ns.RegisterPack,
	Templates = ns.Templates,
	version = 1,
}
