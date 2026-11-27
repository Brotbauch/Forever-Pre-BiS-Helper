-- Route planner: walking/riding, known flight paths, boats, zeppelins, airships and the hearthstone.
local _, ns = ...

local Planner = {}
ns.Planner = Planner

local Maps, Taxi = ns.Maps, ns.Taxi
local TRANSPORTS, NODES, BORDERS = ns.Data.Transports, ns.Data.TaxiNodes, ns.Data.Borders
local HUGE, sqrt, pairs, ipairs = math.huge, math.sqrt, pairs, ipairs

local WALK_FACTOR = 1.25     -- detours around hills and buildings
local HEARTH_TIME = 20       -- cast plus loading screen

function Planner.GroundSpeed()
	local s = ns.char.speed
	if s and s > 7 then return s end
	return (UnitLevel("player") or 1) >= 40 and 11.2 or 7
end

local function point(c, x, y, kind, label, ref, zone)
	return { c = c, x = x, y = y, land = Maps.Landmass(c, x), kind = kind, label = label, ref = ref, zone = zone or Maps.ZoneAt(c, x, y) }
end

-- Zone borders: open[a][b] = true for open borders; crossings are points that join two zones.
local open, crossings
local function loadBorders()
	open, crossings = {}, {}
	for _, b in ipairs(BORDERS) do
		local za, zb = Maps.Lookup(b[1]), Maps.Lookup(b[2])
		if za and zb then
			open[za], open[zb] = open[za] or {}, open[zb] or {}
			if b[3] then
				local c, x, y = Maps.ToWorld(za, b[3], b[4])
				local p = point(c, x, y, "border", b[5], nil, za)
				p.zone2 = zb
				crossings[#crossings + 1] = p
			else
				open[za][zb], open[zb][za] = true, true
			end
		end
	end
end

local function joined(za, zb)
	return za == zb or (open[za] and open[za][zb]) or false
end

-- True when two points connect on foot: same zone, an open border, or a crossing point that
-- belongs to both sides. Zones without border data connect only to themselves; points in
-- unknown zones are not restricted.
local function linked(a, b)
	local za, zb = a.zone, b.zone
	if not za or not zb or joined(za, zb) then return true end
	if not (open[za] and open[zb]) then return false end
	local a2, b2 = a.zone2, b.zone2
	return (a2 and (joined(a2, zb) or (b2 and joined(a2, b2)))) or (b2 and joined(za, b2)) or false
end

-- Zones of boat and zeppelin stops (piers can sit over water, where the map lookup fails).
local DOCK_ZONE = {
	["Ratchet"] = "The Barrens", ["Booty Bay"] = "Stranglethorn Vale", ["Grom'gol"] = "Stranglethorn Vale",
	["Orgrimmar"] = "Durotar", ["Undercity"] = "Tirisfal Glades", ["Menethil Harbor"] = "Wetlands",
	["Theramore"] = "Dustwallow Marsh", ["Rut'theran Village"] = "Teldrassil", ["Auberdine"] = "Darkshore",
	["Southshore"] = "Hillsbrad Foothills", ["Steamwheedle Port"] = "Tanaris", ["Powderfuse Port"] = "Riverglades",
	["Dalaran"] = "Alterac Mountains", ["Zephras Isle"] = "Zephras Isle", ["Mulgore"] = "Mulgore",
	["Stormwind Harbor"] = "Stormwind City",
}

-- Static nodes keep their zone between routes; hint is a zone name.
local zoneCache = {}
local function staticPoint(entry, c, x, y, kind, label, ref, hint)
	local z = zoneCache[entry]
	if z == nil then
		z = (hint and Maps.ZoneOf(Maps.Lookup(hint))) or Maps.ZoneAt(c, x, y) or false
		zoneCache[entry] = z
	end
	return point(c, x, y, kind, label, ref, z or nil)
end

-- Builds the travel graph shared by all queries from one start point.
local function graph(start)
	if not open then loadBorders() end
	local nodes, edges = { start }, {}
	local taxiIndex = {}
	local faction = ns.Faction()
	local function edge(from, to, cost, mode, label)
		local list = edges[from]
		if not list then list = {}; edges[from] = list end
		list[#list + 1] = { to = to, cost = cost, mode = mode, label = label }
	end
	-- Known flight points fly; other friendly flight point towns serve as waypoints on foot.
	for id, n in pairs(NODES) do
		local usable = Taxi.Usable(id)
		if usable or n[4] == "N" or n[4] == faction then
			nodes[#nodes + 1] = staticPoint(n, n[1], n[2], n[3], usable and "taxi" or "town", Taxi.ShortName(id), id, n[5]:match(", ([^,]+)$"))
			if usable then taxiIndex[id] = #nodes end
		end
	end
	for id, i in pairs(taxiIndex) do
		for to in pairs(Taxi.From(id)) do
			local j = taxiIndex[to]
			if j and j ~= i then edge(i, j, Taxi.FlightTime(id, to), "fly", Taxi.ShortName(to)) end
		end
	end
	for _, r in ipairs(TRANSPORTS) do
		if r.faction == "N" or r.faction == faction then
			local idx = {}
			for k, s in ipairs(r.stops) do
				nodes[#nodes + 1] = staticPoint(s, s[1], s[2], s[3], "dock", s[4], r, DOCK_ZONE[s[4]])
				idx[k] = #nodes
			end
			for _, l in ipairs(r.legs) do
				edge(idx[l[1]], idx[l[2]], r.wait + l[3], r.kind, r.stops[l[2]][4])
			end
		end
	end
	for _, p in ipairs(crossings) do nodes[#nodes + 1] = p end
	local hc, hx, hy, hname, hzone = Taxi.Hearth()
	if hc then
		nodes[#nodes + 1] = point(hc, hx, hy, "inn", hname, nil, hzone)
		edge(1, #nodes, HEARTH_TIME, "hearth", hname)
	end
	return nodes, edges
end

local function walkCost(a, b, speed)
	if a.land ~= b.land or not linked(a, b) then return nil end
	local dx, dy = b.x - a.x, b.y - a.y
	return sqrt(dx * dx + dy * dy) * WALK_FACTOR / speed
end

-- Dijkstra over the graph (dense; walking connects every pair on the same landmass).
local function search(nodes, edges, speed)
	local n = #nodes
	local dist, prev, how, done = {}, {}, {}, {}
	for i = 1, n do dist[i] = HUGE end
	dist[1] = 0
	for _ = 1, n do
		local u, best = nil, HUGE
		for i = 1, n do
			if not done[i] and dist[i] < best then u, best = i, dist[i] end
		end
		if not u then break end
		done[u] = true
		local a = nodes[u]
		for v = 1, n do
			if not done[v] then
				local w = walkCost(a, nodes[v], speed)
				if w and best + w < dist[v] then dist[v], prev[v], how[v] = best + w, u, false end
			end
		end
		local list = edges[u]
		if list then
			for k = 1, #list do
				local e = list[k]
				local d = best + e.cost
				if d < dist[e.to] then dist[e.to], prev[e.to], how[e.to] = d, u, e end
			end
		end
	end
	return dist, prev, how
end

-- Plans a route. start/goal: { c, x, y [, zone] }. Returns { legs = { ... }, time } or nil.
-- Leg: { mode = "walk"|"fly"|"boat"|"zeppelin"|"airship"|"hearth", from = node, to = node, time }
function Planner.Route(start, goal)
	local s = point(start.c, start.x, start.y, "start", nil, nil, start.zone)
	local g = point(goal.c, goal.x, goal.y, "goal", goal.title, nil, goal.zone)
	local nodes, edges = graph(s)
	nodes[#nodes + 1] = g
	local gi = #nodes
	local speed = Planner.GroundSpeed()
	local dist, prev, how = search(nodes, edges, speed)
	if dist[gi] == HUGE then return nil end
	local legs = {}
	local v = gi
	while prev[v] do
		local u = prev[v]
		local e = how[v]
		local time = dist[v] - dist[u]
		table.insert(legs, 1, { mode = e and e.mode or "walk", from = nodes[u], to = nodes[v], time = time })
		v = u
	end
	return { legs = legs, time = dist[gi] }
end

-- Travel seconds from start to each point (array of { c, x, y [, zone] }); nil entries when unreachable.
function Planner.Costs(start, points)
	local s = point(start.c, start.x, start.y, "start", nil, nil, start.zone)
	local nodes, edges = graph(s)
	local speed = Planner.GroundSpeed()
	local dist = search(nodes, edges, speed)
	local out = {}
	for i, p in ipairs(points) do
		local target = point(p.c, p.x, p.y, "goal", nil, nil, p.zone)
		local best = HUGE
		for k = 1, #nodes do
			if dist[k] < best then
				local w = walkCost(nodes[k], target, speed)
				if w and dist[k] + w < best then best = dist[k] + w end
			end
		end
		out[i] = best < HUGE and best or nil
	end
	return out
end
