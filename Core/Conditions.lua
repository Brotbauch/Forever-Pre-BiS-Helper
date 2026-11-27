-- Game state queries and the sandbox for |only / |complete / task conditions.
local _, ns = ...

local Cond = {}
ns.Cond = Cond

local C_QuestLog, C_Item = C_QuestLog, C_Item
local GetItemCount = C_Item.GetItemCount
local select, type, pcall, tostring = select, type, pcall, tostring
local loadstring, setfenv, setmetatable = loadstring, setfenv, setmetatable

---------------------------------------------------------------- quests

function Cond.QuestDone(id)
	return C_QuestLog.IsQuestFlaggedCompleted(id) == true
end

function Cond.OnQuest(id)
	return C_QuestLog.IsOnQuest(id) == true
end

function Cond.Ready(id)
	if not C_QuestLog.IsOnQuest(id) then return false end
	if C_QuestLog.ReadyForTurnIn then return C_QuestLog.ReadyForTurnIn(id) == true end
	return C_QuestLog.IsComplete(id) == true
end

-- Returns finished, have, need for objective index of a quest in the log.
function Cond.Objective(qid, index)
	local list = C_QuestLog.GetQuestObjectives(qid)
	local o = list and list[index]
	if not o then return nil end
	return o.finished, o.numFulfilled or 0, o.numRequired or 0
end

---------------------------------------------------------------- items

function Cond.Count(id)
	return GetItemCount(id) or 0
end

function Cond.Banked(id)
	return (GetItemCount(id, true) or 0) - (GetItemCount(id) or 0)
end

-- Owned anywhere: bags, bank or equipped.
function Cond.Have(id)
	local n = GetItemCount(id, true) or 0
	if n == 0 and C_Item.IsEquippedItem(id) then n = 1 end
	return n
end

---------------------------------------------------------------- reputation

local STANDINGS = { hated = 1, hostile = 2, unfriendly = 3, neutral = 4, friendly = 5, honored = 6, revered = 7, exalted = 8 }
Cond.STANDINGS = STANDINGS

function Cond.Standing(factionID)
	if C_Reputation and C_Reputation.GetFactionDataByID then
		local data = C_Reputation.GetFactionDataByID(factionID)
		if data and data.reaction then return data.reaction end
	end
	if GetFactionInfoByID then
		local _, _, standing = GetFactionInfoByID(factionID)
		if standing then return standing end
	end
	return 0
end

---------------------------------------------------------------- sandbox

local function any(test, ...)
	for i = 1, select("#", ...) do
		if test((select(i, ...))) then return true end
	end
	return false
end

local function sum(count, ...)
	local n = 0
	for i = 1, select("#", ...) do n = n + count((select(i, ...))) end
	return n
end

local CLASSES = { WARRIOR = 1, PALADIN = 1, HUNTER = 1, ROGUE = 1, PRIEST = 1, SHAMAN = 1, MAGE = 1, WARLOCK = 1, DRUID = 1 }

local env = {
	haveq = function(...) return any(Cond.OnQuest, ...) end,
	completedq = function(...) return any(Cond.QuestDone, ...) end,
	readyq = function(...) return any(Cond.Ready, ...) end,
	itemcount = function(...) return sum(Cond.Count, ...) end,
	itembanked = function(...) return sum(Cond.Banked, ...) end,
	have = function(...) return sum(Cond.Have, ...) end,
	equipped = function(id) return C_Item.IsEquippedItem(id) == true end,
	rep = function(factionID) return Cond.Standing(factionID) end,
	choice = function(key) return ns.char and ns.char.choices[key] end,
	done = function(taskId) return ns.Tasks and ns.Tasks.IsDoneId(taskId) or false end,
	gold = function() return (GetMoney() or 0) / 10000 end,
	GetMoney = GetMoney,
	math = math,
}

setmetatable(env, {
	__index = function(_, key)
		if key == "level" then return UnitLevel("player") end
		if key == "money" then return GetMoney() end
		local lower = key:lower()
		if STANDINGS[lower] then return STANDINGS[lower] end
		if lower == "alliance" or lower == "horde" then
			return (UnitFactionGroup("player") or ""):lower() == lower
		end
		local upper = key:upper()
		if CLASSES[upper] then return select(2, UnitClass("player")) == upper end
		return nil
	end,
})
Cond.env = env

local cache = {}

-- Compiles an expression into a function; returns nil and an error message on bad syntax.
function Cond.Compile(src)
	local fn = cache[src]
	if fn then return fn end
	local chunk, err = loadstring("return (" .. src .. ")", "condition")
	if not chunk then return nil, err end
	setfenv(chunk, env)
	cache[src] = chunk
	return chunk
end

local warned = {}

function Cond.Eval(fn, src)
	local ok, res = pcall(fn)
	if ok then return res and true or false end
	if not warned[fn] then
		warned[fn] = true
		ns.Print("condition error in '%s': %s", tostring(src), tostring(res))
	end
	return false
end
