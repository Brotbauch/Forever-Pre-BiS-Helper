-- Known flight points (read at flight masters), flight times and the hearthstone inn.
local _, ns = ...

local Taxi = {}
ns.Taxi = Taxi

local NODES, PATHS = ns.Data.TaxiNodes, ns.Data.TaxiPaths
local FLIGHT_SPEED = 32      -- yards per second
local FLIGHT_OVERHEAD = 15   -- talking to the flight master, take-off and landing
local HEARTHSTONE = 6948
local pairs, ipairs, type, pcall = pairs, ipairs, type, pcall
local issecret = ns.IsSecret

local adjacency = {}
for _, p in ipairs(PATHS) do
	local a, b, d = p[1], p[2], p[3]
	local row = adjacency[a]
	if not row then row = {}; adjacency[a] = row end
	if not row[b] or d < row[b] then row[b] = d end
end

function Taxi.Usable(id)
	local n = NODES[id]
	if not n or not ns.char.flights[id] then return false end
	return n[4] == "N" or n[4] == ns.Faction()
end

function Taxi.Node(id)
	return NODES[id]
end

-- Shortest flight distances (yards) from one node over known nodes; cached until flights change.
local cache = {}
function Taxi.From(src)
	local dist = cache[src]
	if dist then return dist end
	dist = { [src] = 0 }
	local done = {}
	while true do
		local u, best
		for k, d in pairs(dist) do
			if not done[k] and (not best or d < best) then u, best = k, d end
		end
		if not u then break end
		done[u] = true
		for v, w in pairs(adjacency[u] or {}) do
			if Taxi.Usable(v) then
				local nd = best + w
				if not dist[v] or nd < dist[v] then dist[v] = nd end
			end
		end
	end
	cache[src] = dist
	return dist
end

-- Seconds for a flight, or nil when there is no known route.
function Taxi.FlightTime(a, b)
	local d = Taxi.From(a)[b]
	return d and (d / FLIGHT_SPEED + FLIGHT_OVERHEAD)
end

function Taxi.Count()
	local n = 0
	for id in pairs(ns.char.flights) do
		if NODES[id] then n = n + 1 end
	end
	return n
end

-- Short name: "Orgrimmar, Durotar" -> "Orgrimmar"
function Taxi.ShortName(id)
	local n = NODES[id]
	return n and (n[5]:match("^(.-),") or n[5]) or "?"
end

---------------------------------------------------------------- flight master

local function forget()
	for k in pairs(cache) do cache[k] = nil end
	ns.Fire("FLIGHTS_CHANGED")
end

-- Flight points are only ever added: a node that shows as unreachable from one flight master
-- can still be known and reachable from another network.
local function recordByID()
	if not (GetTaxiMapID and C_TaxiMap and C_TaxiMap.GetAllTaxiNodes) then return false end
	local ok, nodes = pcall(C_TaxiMap.GetAllTaxiNodes, GetTaxiMapID())
	if not ok or type(nodes) ~= "table" or #nodes == 0 then return false end
	for _, n in ipairs(nodes) do
		-- 0 = current, 1 = reachable
		if NODES[n.nodeID] and (n.state == 0 or n.state == 1) then ns.char.flights[n.nodeID] = true end
	end
	return true
end

local function recordByName()
	local ids = {}
	for id, n in pairs(NODES) do ids[n[5]:lower()] = id end
	for i = 1, NumTaxiNodes() do
		local name, kind = TaxiNodeName(i), TaxiNodeGetType(i)
		if type(name) == "string" and not issecret(name) and not issecret(kind) then
			local id = ids[name:lower()]
			if id and (kind == "CURRENT" or kind == "REACHABLE") then ns.char.flights[id] = true end
		end
	end
end

ns.On("TAXIMAP_OPENED", function()
	C_Timer.After(0, function()
		if not recordByID() then recordByName() end
		ns.char.flightsScanned = true
		forget()
	end)
end)

---------------------------------------------------------------- hearthstone

-- The game only tells addons the inn's name, so its spot is learned: when you bind at an
-- innkeeper, and where you land after using the Hearthstone (or Astral Recall).
local HOME_SPELLS = { [8690] = true, [556] = true }
ns.Listen("LOGIN", function()
	local ok, _, spellID = pcall(C_Item.GetItemSpell, HEARTHSTONE)
	if ok and type(spellID) == "number" then HOME_SPELLS[spellID] = true end
end)

local function saveHearth(p)
	local bind = GetBindLocation()
	if not (p and bind and bind ~= "") then return false end
	ns.char.hearth = { p.c, p.x, p.y, bind, p.zone }
	ns.Fire("HEARTH_CHANGED")
	return true
end

local pendingBind
ns.On("CONFIRM_BINDER", function()
	pendingBind = ns.Maps.PlayerPoint()
end)

ns.On("HEARTHSTONE_BOUND", function()
	if pendingBind then
		saveHearth(pendingBind)
		pendingBind = nil
	end
end)

-- After a home teleport, the first position away from where the cast started is the inn.
local castFrom, landing
local function checkLanding()
	if not landing then return end
	local p = ns.Maps.PlayerPoint()
	local from = landing.from
	if p and (not from or p.c ~= from.c or ns.Maps.Distance(p.x, p.y, from.x, from.y) > 100) then
		landing = nil
		saveHearth(p)
	elseif GetTime() < landing.expires then
		C_Timer.After(0.5, checkLanding)
	else
		landing = nil
	end
end

local caster = CreateFrame("Frame")
caster:RegisterUnitEvent("UNIT_SPELLCAST_START", "player")
caster:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
caster:SetScript("OnEvent", function(_, event, _, _, spellID)
	if issecret(spellID) or not HOME_SPELLS[spellID] then return end
	if event == "UNIT_SPELLCAST_START" then
		castFrom = ns.Maps.PlayerPoint()
	else
		landing = { from = castFrom or ns.Maps.PlayerPoint(), expires = GetTime() + 60 }
		castFrom = nil
		C_Timer.After(0.5, checkLanding)
	end
end)

-- Saves the player's position as the inn; only works where the hearthstone is bound.
function Taxi.SetHearthHere()
	local bind = GetBindLocation()
	if not bind or bind == "" then return false, "Your hearthstone isn't bound to an inn." end
	if bind ~= GetMinimapZoneText() and bind ~= GetSubZoneText() and bind ~= GetZoneText() then
		return false, string.format("Your hearthstone is bound to %s. Go to that inn and try again.", bind)
	end
	local p = ns.Maps.PlayerPoint()
	if not p then return false, "Can't read your position here." end
	return saveHearth(p)
end

-- Name of the inn the hearthstone is bound to, and whether its spot is known.
function Taxi.HearthStatus()
	local bind = GetBindLocation()
	if not bind or bind == "" then return nil, false end
	local h = ns.char.hearth
	return bind, (h and h[4] == bind) or false
end

-- Hearthstone destination when the stone is ready: continent, x, y, name, zone.
function Taxi.Hearth()
	local h = ns.char.hearth
	if not (ns.db.hearth and h and h[4] == GetBindLocation()) then return nil end
	if (C_Item.GetItemCount(HEARTHSTONE) or 0) == 0 then return nil end
	local start, duration = C_Container.GetItemCooldown(HEARTHSTONE)
	if start and start > 0 and start + duration - GetTime() > 1 then return nil end
	return h[1], h[2], h[3], h[4], h[5]
end

---------------------------------------------------------------- commands

ns.Commands.flights = function()
	local names = {}
	for id in pairs(ns.char.flights) do
		if NODES[id] then names[#names + 1] = NODES[id][5] end
	end
	table.sort(names)
	if #names == 0 then
		ns.Print("No flight points known yet. Open any flight master's map once.")
	else
		ns.Print("%d known flight points: %s", #names, table.concat(names, "; "))
	end
end

ns.Commands.hearth = function()
	local ok, err = Taxi.SetHearthHere()
	if ok then
		ns.Print("Hearthstone inn saved: %s", GetBindLocation())
	else
		ns.Print(err)
	end
end
