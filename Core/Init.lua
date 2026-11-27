-- Namespace, saved variables, events, messages and shared helpers.
local ADDON, ns = ...

ns.ADDON = ADDON
ns.TITLE = "WoW Forever Pre-BiS Helper"
ns.Data = ns.Data or {}
ns.MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\Media\\"
ns.Templates = {}

local pcall, select, type, pairs, next = pcall, select, type, pairs, next
local floor, format = math.floor, string.format

---------------------------------------------------------------- defaults

local GLOBAL_DEFAULTS = {
	frames = {},        -- [key] = { point, relPoint, x, y, w, h }
	scale = 1,
	arrow = true,
	arrowScale = 1,
	minimapPin = true,
	worldPin = true,
	hearth = true,
	autoNext = true,
	lock = false,
	showDone = false,
	boardGroup = "group",
	minimap = { angle = 200, hide = false },
}

local CHAR_DEFAULTS = {
	pack = false,
	plan = "recommended",
	task = false,
	browse = {},        -- [taskId] = step index picked by hand
	confirmed = {},     -- [taskId] = { [step] = true }
	choices = {},       -- [key] = value
	manual = {},        -- [taskId] = true when marked done by hand
	hidden = {},        -- [taskId] = true
	flights = {},       -- [nodeID] = true (known flight points)
	flightsScanned = false,
	hearth = false,     -- { continent, worldX, worldY, name }
	speed = false,      -- fastest observed mounted speed
	shown = true,       -- main window open
	tab = "now",
}

local function copy(v)
	if type(v) ~= "table" then return v end
	local t = {}
	for k, x in pairs(v) do t[k] = copy(x) end
	return t
end

local function fill(db, defaults)
	for k, v in pairs(defaults) do
		if db[k] == nil then db[k] = copy(v) end
	end
	return db
end

---------------------------------------------------------------- events

local frame = CreateFrame("Frame")
local events, messages = {}, {}

local function dispatch(list, ...)
	for i = 1, #list do
		local ok, err = pcall(list[i], ...)
		if not ok then geterrorhandler()(err) end
	end
end

-- Registers a game event handler (several per event allowed).
function ns.On(event, fn)
	local list = events[event]
	if not list then
		list = {}
		events[event] = list
		frame:RegisterEvent(event)
	end
	list[#list + 1] = fn
end

frame:SetScript("OnEvent", function(_, event, ...)
	dispatch(events[event], event, ...)
end)

-- Internal messages between modules.
function ns.Listen(msg, fn)
	local list = messages[msg]
	if not list then
		list = {}
		messages[msg] = list
	end
	list[#list + 1] = fn
end

function ns.Fire(msg, ...)
	local list = messages[msg]
	if list then dispatch(list, msg, ...) end
end

-- Runs fn once after delay; repeated calls with the same key while pending are merged.
local pending = {}
function ns.Defer(key, delay, fn)
	if pending[key] then return end
	pending[key] = true
	C_Timer.After(delay, function()
		pending[key] = nil
		fn()
	end)
end

---------------------------------------------------------------- helpers

local issecret = issecretvalue or function() return false end
ns.IsSecret = issecret

function ns.ClassColor()
	local _, class = UnitClass("player")
	local c = (C_ClassColor and C_ClassColor.GetClassColor and C_ClassColor.GetClassColor(class))
		or (RAID_CLASS_COLORS and RAID_CLASS_COLORS[class])
	if c then return c.r, c.g, c.b end
	return 0.86, 0.65, 0.5
end

function ns.Hex(r, g, b)
	return format("ff%02x%02x%02x", floor(r * 255 + 0.5), floor(g * 255 + 0.5), floor(b * 255 + 0.5))
end

local accentHex
function ns.UIColorHex()
	if not accentHex then accentHex = ns.Hex(ns.ClassColor()) end
	return accentHex
end

function ns.Print(msg, ...)
	if select("#", ...) > 0 then msg = format(msg, ...) end
	local r, g, b = ns.ClassColor()
	DEFAULT_CHAT_FRAME:AddMessage("|c" .. ns.Hex(r, g, b) .. "Pre-BiS:|r " .. msg)
end

function ns.FormatTime(sec)
	if not sec then return "" end
	if sec < 60 then return format("%d s", floor(sec + 0.5)) end
	if sec < 3600 then return format("%d min", floor(sec / 60 + 0.5)) end
	return format("%d h %d min", floor(sec / 3600), floor(sec % 3600 / 60 + 0.5))
end

function ns.FormatYards(y)
	if not y then return "" end
	if y < 1000 then return format("%d yd", floor(y + 0.5)) end
	return format("%.1fk yd", y / 1000)
end

function ns.Faction()
	local f = UnitFactionGroup("player")
	return f == "Alliance" and "A" or (f == "Horde" and "H" or "N")
end

---------------------------------------------------------------- startup

ns.On("ADDON_LOADED", function(_, name)
	if name ~= ADDON then return end
	ForeverPreBiSDB = fill(type(ForeverPreBiSDB) == "table" and ForeverPreBiSDB or {}, GLOBAL_DEFAULTS)
	ForeverPreBiSCharDB = fill(type(ForeverPreBiSCharDB) == "table" and ForeverPreBiSCharDB or {}, CHAR_DEFAULTS)
	ns.db, ns.char = ForeverPreBiSDB, ForeverPreBiSCharDB
end)

ns.On("PLAYER_LOGIN", function()
	ns.Fire("LOGIN")
end)

---------------------------------------------------------------- slash commands

ns.Commands = {}

local function help()
	ns.Print("/prebis - open or close the window, /prebis show - open it")
	ns.Print("/prebis gear | tasks | plans | options - open a tab, /prebis role - change your role")
	ns.Print("/prebis way <zone> <x> <y> [name] - set a waypoint, /prebis way clear")
	ns.Print("/prebis route - print the current route")
	ns.Print("/prebis flights - list known flight points")
	ns.Print("/prebis hearth - save your current position as your hearthstone inn")
	ns.Print("/prebis arrow - show or hide the arrow, /prebis minimap - show or hide the minimap button")
	ns.Print("/prebis reset - reset window positions")
end

SLASH_FOREVERPREBIS1 = "/prebis"
SLASH_FOREVERPREBIS2 = "/pbh"
SlashCmdList.FOREVERPREBIS = function(input)
	local cmd, rest = (input or ""):match("^%s*(%S*)%s*(.-)%s*$")
	cmd = cmd:lower()
	if cmd == "" then
		if ns.UI then ns.UI.Toggle() end
	elseif cmd == "help" or cmd == "?" then
		help()
	elseif ns.Commands[cmd] then
		ns.Commands[cmd](rest)
	else
		help()
	end
end
