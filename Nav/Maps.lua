-- Map names, map <-> world coordinates, player position and landmasses.
-- World coordinates: x grows north, y grows west (as UnitPosition and the client's map data).
local _, ns = ...

local Maps = {}
ns.Maps = Maps

local MAPS = ns.Data.Maps
local sqrt, tonumber, type = math.sqrt, tonumber, type
local issecret = ns.IsSecret

-- Phased copies of a continent use the parent continent's coordinates.
local CONTINENT_ALIAS = { [2868] = 0, [2980] = 0 }

local byName = {}
for id, m in pairs(MAPS) do
	local key = m[1]:lower()
	if not byName[key] or m[7] == 3 then byName[key] = id end
end
-- Short names used by flight points and slash commands.
for alias, name in pairs({ stranglethorn = "stranglethorn vale", hillsbrad = "hillsbrad foothills", arathi = "arathi highlands",
	elwynn = "elwynn forest", redridge = "redridge mountains", tirisfal = "tirisfal glades" }) do
	byName[alias] = byName[name]
end

function Maps.Lookup(name)
	return byName[name:lower()] or tonumber(name)
end

function Maps.Name(id)
	local m = MAPS[id]
	if m then return m[1] end
	local info = C_Map.GetMapInfo(id)
	return info and info.name or ("map " .. id)
end

-- Runtime rects for maps missing from the static data.
local runtime = {}
local function rect(id)
	local m = MAPS[id]
	if m then return m[2], m[3], m[4], m[5], m[6] end
	local r = runtime[id]
	if r == nil then
		r = false
		local ok, c, p1 = pcall(C_Map.GetWorldPosFromMapPos, id, CreateVector2D(0, 0))
		local ok2, _, p2 = pcall(C_Map.GetWorldPosFromMapPos, id, CreateVector2D(1, 1))
		if ok and ok2 and c and p1 and p2 then
			local maxX, maxY = p1:GetXY()
			local minX, minY = p2:GetXY()
			r = { c, minX, minY, maxX, maxY }
		end
		runtime[id] = r
	end
	if r then return r[1], r[2], r[3], r[4], r[5] end
end

-- Map coordinates (0-100) to continent, world x, world y.
function Maps.ToWorld(id, x, y)
	local c, minX, minY, maxX, maxY = rect(id)
	if not c then return nil end
	return c, maxX - y / 100 * (maxX - minX), maxY - x / 100 * (maxY - minY)
end

-- World coordinates to map coordinates (0-1) on the given map, nil when on another continent.
function Maps.FromWorld(id, c, wx, wy)
	local mc, minX, minY, maxX, maxY = rect(id)
	if not mc or mc ~= c then return nil end
	return (maxY - wy) / (maxY - minY), (maxX - wx) / (maxX - minX)
end

-- Player continent and world position, nil inside instances.
function Maps.Player()
	local wx, wy, _, inst = UnitPosition("player")
	if not wx or issecret(wx) or issecret(inst) then return nil end
	return CONTINENT_ALIAS[inst] or inst, wx, wy
end

-- The zone a map belongs to: itself for zones, the parent zone for subzone maps.
function Maps.ZoneOf(id)
	for _ = 1, 6 do
		if not id or issecret(id) then return nil end
		local m = MAPS[id]
		if m then return m[7] == 3 and id or nil end
		local info = C_Map.GetMapInfo(id)
		id = info and info.parentMapID
	end
end

-- Player position as a route start { c, x, y, zone }, nil inside instances.
function Maps.PlayerPoint()
	local c, x, y = Maps.Player()
	if not c then return nil end
	return { c = c, x = x, y = y, zone = Maps.ZoneOf(C_Map.GetBestMapForUnit("player")) }
end

function Maps.Distance(x1, y1, x2, y2)
	local dx, dy = x2 - x1, y2 - y1
	return sqrt(dx * dx + dy * dy)
end

-- Walkable area: the continent, except islands that need a boat.
function Maps.Landmass(c, wx)
	if c == 1 and wx > 8400 then return "teldrassil" end
	return c
end

local CONTINENT_MAP = {}
for id, m in pairs(MAPS) do
	if m[7] == 2 then CONTINENT_MAP[m[2]] = id end
end

-- Zone at a world point: the client's lookup on the continent map, else the smallest zone
-- rectangle that contains the point.
function Maps.ZoneAt(c, wx, wy)
	local cont = CONTINENT_MAP[c]
	if cont and C_Map.GetMapInfoAtPosition then
		local u, v = Maps.FromWorld(cont, c, wx, wy)
		local info = u and C_Map.GetMapInfoAtPosition(cont, u, v)
		if info and MAPS[info.mapID] and MAPS[info.mapID][7] == 3 then return info.mapID end
	end
	local best, area
	for id, m in pairs(MAPS) do
		if m[7] == 3 and m[2] == c and wx >= m[3] and wx <= m[5] and wy >= m[4] and wy <= m[6] then
			local a = (m[5] - m[3]) * (m[6] - m[4])
			if not best or a < area then best, area = id, a end
		end
	end
	return best
end

function Maps.Describe(loc)
	if loc.kind == "point" then
		return string.format("%s %.1f, %.1f", Maps.Name(loc.map), loc.x, loc.y)
	elseif loc.kind == "instance" then
		return loc.key
	end
	return loc.key
end
