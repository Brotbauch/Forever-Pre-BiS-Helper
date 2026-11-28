-- Follows the active target: resolves locations, keeps the route current and tracks legs.
local _, ns = ...

local Nav = {}
ns.Nav = Nav

local Maps, Planner, Taxi = ns.Maps, ns.Planner, ns.Taxi
local Data = ns.Data
local GetTime, UnitOnTaxi = GetTime, UnitOnTaxi
local pairs, ipairs, select, format = pairs, ipairs, select, string.format

local TICK = 0.2          -- seconds between updates
local REPLAN_EVERY = 5    -- seconds between route checks while walking
local ARRIVE = 15         -- default arrival radius (yards)

Nav.state = { text = "", arrived = false }
local state = Nav.state

---------------------------------------------------------------- locations

local resolved = setmetatable({}, { __mode = "k" })

local function instanceID()
	return select(8, GetInstanceInfo())
end

-- Turns a parsed location into a world point: { c, x, y, radius, title, instance }.
function Nav.Resolve(loc)
	local r = resolved[loc]
	if loc.kind == "place" then
		if r and GetTime() - r.time < 20 then return r end
	elseif r then
		return r
	end
	local p
	if loc.kind == "point" then
		local c, x, y = Maps.ToWorld(loc.map, loc.x, loc.y)
		if c then p = { c = c, x = x, y = y, zone = Maps.ZoneOf(loc.map), radius = loc.radius or ARRIVE, title = Maps.Describe(loc) } end
	elseif loc.kind == "instance" then
		local d = Data.Instances[loc.key]
		local c, x, y = Maps.ToWorld(d[2], d[3], d[4])
		if c then p = { c = c, x = x, y = y, zone = Maps.ZoneOf(d[2]), radius = loc.radius or 30, title = loc.key, instance = d[1] } end
	elseif loc.kind == "place" then
		p = Nav.NearestPlace(loc.key)
	end
	if p then
		p.time = GetTime()
		resolved[loc] = p
	end
	return p
end

-- Closest place of a kind (e.g. auction house) for the player's faction, by travel time.
function Nav.NearestPlace(kind)
	local faction = ns.Faction()
	local cands = {}
	for _, pl in ipairs(Data.Places[kind] or {}) do
		if pl[4] == "N" or pl[4] == faction then
			local c, x, y = Maps.ToWorld(pl[1], pl[2], pl[3])
			if c then cands[#cands + 1] = { c = c, x = x, y = y, zone = Maps.ZoneOf(pl[1]), radius = 20, title = pl[5] } end
		end
	end
	if #cands == 0 then return nil end
	local start = Maps.PlayerPoint()
	if not start then return cands[1] end
	local costs = Planner.Costs(start, cands)
	local best, bestCost = cands[1], math.huge
	for i, p in ipairs(cands) do
		if costs[i] and costs[i] < bestCost then best, bestCost = p, costs[i] end
	end
	return best
end

-- True when the player stands at the location (or inside its instance).
function Nav.IsAt(loc)
	local p = Nav.Resolve(loc)
	if not p then return false end
	if p.instance and instanceID() == p.instance then return true end
	local c, x, y = Maps.Player()
	return c == p.c and Maps.Distance(x, y, p.x, p.y) <= p.radius
end

---------------------------------------------------------------- target and route

local target, route, leg, loc
local lastReplan, wasOnTaxi, arrivedFired = 0, false, false

local function setText(text, icon)
	state.text, state.icon = text, icon
end

local LEG_TEXT = {
	fly = "Fly to %s",
	boat = "Take the boat to %s",
	zeppelin = "Take the zeppelin to %s",
	airship = "Take the airship to %s",
	hearth = "Use your Hearthstone (%s)",
}

-- Updates the arrow point, instruction and remaining time from the current leg.
local function describe()
	state.point, state.eta = nil, nil
	if not target then return setText("") end
	if not route then
		state.point = target
		return setText(target.title or "", "goal")
	end
	local L = route.legs[leg]
	if not L then
		state.point = target
		return setText(target.title or "", "goal")
	end
	local remaining = 0
	for i = leg, #route.legs do remaining = remaining + route.legs[i].time end
	state.eta = remaining
	if L.mode == "walk" then
		local nextLeg = route.legs[leg + 1]
		state.point = L.to
		if nextLeg and LEG_TEXT[nextLeg.mode] and nextLeg.mode ~= "hearth" then
			setText(format(LEG_TEXT[nextLeg.mode], nextLeg.to.label or "?"), nextLeg.mode)
		elseif L.to.kind == "goal" then
			setText(target.title or "", "goal")
		else
			setText(L.to.label or "", "walk")
		end
	elseif L.mode == "hearth" then
		setText(format(LEG_TEXT.hearth, L.to.label or "?"), "hearth")
	else
		state.point = L.from
		setText(format(LEG_TEXT[L.mode] or "%s", L.to.label or "?"), L.mode)
	end
end

local function replan()
	lastReplan = GetTime()
	route, leg = nil, 1
	if not target then return end
	local start = Maps.PlayerPoint()
	if start then route = Planner.Route(start, target) end
	describe()
	ns.Fire("NAV_CHANGED")
end
Nav.Replan = replan

-- Sets the destination from a parsed location (nil clears it).
function Nav.SetTarget(newLoc, title)
	loc = newLoc
	-- wrap the cached point so title changes never touch the cache
	local p = newLoc and Nav.Resolve(newLoc)
	target = p and setmetatable({ title = title or p.title }, { __index = p }) or nil
	arrivedFired = false
	state.arrived = false
	Nav.target = target
	replan()
end

-- Manual waypoint from /prebis way; cleared when a task location is set again.
function Nav.SetManual(mapID, x, y, title)
	Nav.manual = { kind = "point", map = mapID, x = x, y = y }
	Nav.SetTarget(Nav.manual, title or Maps.Describe(Nav.manual))
end

function Nav.ClearManual()
	Nav.manual = nil
	Nav.Sync(true)
end

function Nav.Route()
	return route, leg
end

---------------------------------------------------------------- updates

local function arrive()
	state.arrived = true
	state.point = target
	setText(target.title or "", "arrived")
	if not arrivedFired then
		arrivedFired = true
		ns.Fire("NAV_ARRIVED")
		ns.Fire("NAV_CHANGED")
	end
end

local function nearPoint(c, x, y, p, radius)
	return p and c == p.c and Maps.Distance(x, y, p.x, p.y) <= radius
end

local speedCheck = 0
local function tick()
	if not target then return end
	local now = GetTime()
	if now - speedCheck > 2 then
		speedCheck = now
		if IsMounted() then
			local _, run = GetUnitSpeed("player")
			if run and run > (ns.char.speed or 0) and run < 30 then ns.char.speed = run end
		end
	end
	if target.instance and instanceID() == target.instance then return arrive() end
	local onTaxi = UnitOnTaxi("player")
	if onTaxi then
		wasOnTaxi = true
		local L = route and route.legs[leg]
		state.point = nil
		setText(L and L.mode == "fly" and format("Flying to %s", L.to.label or "?") or "Flying", "fly")
		return
	end
	if wasOnTaxi then
		wasOnTaxi = false
		return replan()
	end
	local c, x, y = Maps.Player()
	if not c then
		state.point = nil
		setText(target.title or "", "inside")
		return
	end
	if nearPoint(c, x, y, target, target.radius) then return arrive() end
	if state.arrived then
		state.arrived, arrivedFired = false, false
	end
	if route then
		local L = route.legs[leg]
		if L then
			local advance = false
			if L.mode == "walk" then
				advance = nearPoint(c, x, y, L.to, L.to.kind == "taxi" and 25 or (L.to.kind == "border" or L.to.kind == "town") and 80 or 40)
			elseif L.mode == "hearth" or L.mode == "boat" or L.mode == "zeppelin" or L.mode == "airship" then
				-- arrived at the far side (or crossed to its continent)
				advance = nearPoint(c, x, y, L.to, 300) or (c == L.to.c and c ~= L.from.c)
			end
			if advance then
				leg = leg + 1
				describe()
				ns.Fire("NAV_CHANGED")
				return
			end
		end
	end
	if now - lastReplan > REPLAN_EVERY then
		-- another goal of the step may be nearer now
		local before = target
		Nav.Sync()
		if target ~= before then return end
		-- the nearest place (e.g. auction house) can change on the way
		if loc and loc.kind == "place" then
			local p = Nav.Resolve(loc)
			if p and (p.x ~= target.x or p.y ~= target.y) then return Nav.SetTarget(loc) end
		end
		local old = route
		local fresh = Planner.Route(Maps.PlayerPoint(), target)
		lastReplan = now
		-- keep the current plan unless the new one is clearly better
		local remaining = 0
		if old then
			for i = leg, #old.legs do remaining = remaining + old.legs[i].time end
		end
		if fresh and (not old or fresh.time < remaining * 0.85) then
			route, leg = fresh, 1
			describe()
			ns.Fire("NAV_CHANGED")
		end
	end
end

local driver = CreateFrame("Frame")
local acc = 0
driver:SetScript("OnUpdate", function(_, elapsed)
	acc = acc + elapsed
	if acc >= TICK then
		acc = 0
		tick()
	end
end)

---------------------------------------------------------------- task glue

-- Points the navigator at the active task's current step (unless a manual waypoint is set).
function Nav.Sync(force)
	if Nav.manual then return end
	local t = ns.Tasks.Active()
	local newLoc, title
	if t then newLoc, title = ns.Tasks.Location(t) end
	-- places (e.g. the nearest auction house) keep their own name
	if newLoc and newLoc.kind == "place" then title = nil end
	if force or newLoc ~= loc then
		Nav.SetTarget(newLoc, title)
	elseif target and title and title ~= target.title then
		target.title = title
		describe()
	end
end

-- Travel seconds to each open task (for "nearest first"), cached briefly.
local costCache, costTime = nil, 0
function Nav.TaskCosts()
	local now = GetTime()
	if costCache and now - costTime < 3 then return costCache end
	local start = Maps.PlayerPoint()
	if not start then return costCache end
	local tasks, points = {}, {}
	for _, t in ipairs(ns.Tasks.list) do
		if t.state.available and not t.state.isDone then
			local l = ns.Tasks.Location(t)
			local p = l and Nav.Resolve(l)
			if p then
				tasks[#tasks + 1] = t
				points[#points + 1] = p
			end
		end
	end
	local costs = Planner.Costs(start, points)
	costCache, costTime = {}, now
	for i, t in ipairs(tasks) do costCache[t] = costs[i] end
	return costCache
end

-- Index of the nearest of several locations (by travel time from here), cached a few seconds
-- per key (the step they belong to). Falls back to the first one inside instances.
local nearCache = setmetatable({}, { __mode = "k" })
function Nav.Nearest(key, locs)
	local now = GetTime()
	local cached = nearCache[key]
	if cached and now - cached.time < 3 and cached.count == #locs then return cached.index end
	local best = 1
	local start = Maps.PlayerPoint()
	if start then
		local points, from = {}, {}
		for i, l in ipairs(locs) do
			local p = Nav.Resolve(l)
			if p then
				points[#points + 1] = p
				from[#points] = i
			end
		end
		local costs = Planner.Costs(start, points)
		local bestCost = math.huge
		for k = 1, #points do
			if costs[k] and costs[k] < bestCost then best, bestCost = from[k], costs[k] end
		end
	end
	nearCache[key] = { time = now, index = best, count = #locs }
	return best
end

ns.Listen("TASK_SELECTED", function() Nav.Sync() end)
ns.Listen("TASKS_UPDATED", function() Nav.Sync() end)
ns.Listen("FLIGHTS_CHANGED", function() if target then replan() end end)
ns.Listen("HEARTH_CHANGED", function() if target then replan() end end)
ns.On("PLAYER_ENTERING_WORLD", function()
	C_Timer.After(1, function() if target then replan() end end)
end)

---------------------------------------------------------------- commands

ns.Commands.way = function(rest)
	if rest:lower() == "clear" then
		Nav.ClearManual()
		return ns.Print("Waypoint cleared.")
	end
	local zone, x, y, title = rest:match("^(.-)%s+([%d%.]+)[,%s]+([%d%.]+)%s*(.*)$")
	local map = zone and Maps.Lookup(zone)
	if not map then return ns.Print("Usage: /prebis way <zone> <x> <y> [name]") end
	Nav.SetManual(map, tonumber(x), tonumber(y), title ~= "" and title or nil)
end

ns.Commands.route = function()
	if not target then return ns.Print("No destination.") end
	if not route then return ns.Print("No route to %s from here.", target.title or "?") end
	ns.Print("Route to %s (about %s):", target.title or "?", ns.FormatTime(route.time))
	for i, L in ipairs(route.legs) do
		local what = L.mode == "walk" and ("Go to " .. (L.to.label or (L.to.kind == "goal" and (target.title or "destination")) or "?"))
			or format(LEG_TEXT[L.mode] or "%s", L.to.label or "?")
		ns.Print("%s%d. %s (%s)", i == leg and "> " or "  ", i, what, ns.FormatTime(L.time))
	end
	if not ns.char.flightsScanned then ns.Print("Tip: open a flight master's map once so routes can use your flight paths.") end
end
