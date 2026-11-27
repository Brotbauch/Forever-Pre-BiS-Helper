-- Parses task step text into steps and goals.
--
-- Format (one goal per line, modifiers after "|"):
--   step                              starts a step
--   talk Name##npcID                  accept Name##questID      turnin Name##questID
--   collect [N] Item##itemID          buy [N] Item##itemID      kill [N] Name##npcID
--   use Item##itemID                  goto Zone x,y             ding level
--   confirm [text]                    choose key=value Text     any other line is plain text
-- Modifiers: |goto Zone x,y [< radius]  |instance Name  |place auction  |q questID[/objective]
--            |complete expr  |only [if] expr  |tip text  |n (optional)  |confirm
-- A line starting with "|only" applies to the whole step, "|tip" to the goal above it.
local _, ns = ...

local Parser = {}
ns.Parser = Parser
Parser.errors = {}

local tonumber, tinsert = tonumber, table.insert

local GOALS = {
	talk = true, accept = true, turnin = true, collect = true, buy = true, kill = true,
	use = true, ["goto"] = true, ding = true, confirm = true, choose = true,
}

local function trim(s)
	return s:match("^%s*(.-)%s*$")
end

-- "[N] Name##id" -> count, name, id
local function parseObject(spec)
	local count, rest = spec:match("^(%d+)%s+(.+)$")
	if count then spec = rest end
	local name, id = spec:match("^(.-)##(%d+)$")
	if not name then name = spec end
	return tonumber(count), trim(name), tonumber(id)
end

-- "Zone x,y [< radius]" -> location table
local function parseLoc(params)
	local zone, x, y, rest = params:match("^(.-)%s+([%d%.]+)%s*,%s*([%d%.]+)%s*(.*)$")
	if not zone then return nil, "bad location '" .. params .. "'" end
	zone = zone:gsub("/%d+$", "")
	local map = ns.Maps.Lookup(zone)
	if not map then return nil, "unknown zone '" .. zone .. "'" end
	return { kind = "point", map = map, x = tonumber(x), y = tonumber(y), radius = tonumber(rest:match("^<%s*(%d+)")) }
end

local function compile(src)
	local fn, err = ns.Cond.Compile(src)
	if not fn then return nil, "bad condition '" .. src .. "': " .. tostring(err) end
	return fn
end

local function newGoal(chunk)
	local cmd, params = chunk:match("^(%S+)%s*(.-)$")
	local g = { tips = {} }
	if not GOALS[cmd] then
		g.kind, g.text = "text", chunk
		return g
	end
	g.kind = cmd
	if cmd == "talk" or cmd == "use" then
		local _, name, id = parseObject(params)
		g.name, g.id = name, id
	elseif cmd == "accept" or cmd == "turnin" then
		local _, name, id = parseObject(params)
		if not id then return nil, cmd .. " needs ##questID" end
		g.name, g.qid = name, id
	elseif cmd == "collect" or cmd == "buy" or cmd == "kill" then
		local count, name, id = parseObject(params)
		g.count, g.name, g.id = count or 1, name, id
	elseif cmd == "goto" then
		local loc, err = parseLoc(params)
		if not loc then return nil, err end
		g.loc = loc
	elseif cmd == "ding" then
		g.level = tonumber(params)
		if not g.level then return nil, "ding needs a level" end
	elseif cmd == "confirm" then
		g.confirm = true
		g.text = params ~= "" and params or nil
	elseif cmd == "choose" then
		local key, value, text = params:match("^([%w_]+)=([%w_]+)%s*(.*)$")
		if not key then return nil, "choose needs key=value" end
		g.key, g.value, g.text = key, value, text
	end
	return g
end

-- Applies one "|cmd params" modifier. Returns an error message or nil.
local function applyMod(step, goal, cmd, params, lineStart)
	if cmd == "tip" then
		tinsert((goal or step).tips, params)
	elseif cmd == "only" then
		local src = params:match("^if%s+(.+)$") or params
		local fn, err = compile(src)
		if not fn then return err end
		local target = (lineStart or not goal) and step or goal
		target.only, target.onlySrc = fn, src
	elseif not goal then
		return "|" .. cmd .. " has no goal above it"
	elseif cmd == "goto" then
		local loc, err = parseLoc(params)
		if not loc then return err end
		goal.loc = loc
	elseif cmd == "instance" then
		if not ns.Data.Instances[params] then return "unknown instance '" .. params .. "'" end
		goal.loc = { kind = "instance", key = params }
	elseif cmd == "place" then
		local key = params:lower()
		if not ns.Data.Places[key] then return "unknown place '" .. params .. "'" end
		goal.loc = { kind = "place", key = key }
	elseif cmd == "q" then
		local q, o = params:match("^(%d+)/?(%d*)$")
		if not q then return "bad |q '" .. params .. "'" end
		goal.qid, goal.obj = tonumber(q), tonumber(o)
	elseif cmd == "complete" then
		local fn, err = compile(params)
		if not fn then return err end
		goal.cond, goal.condSrc = fn, params
	elseif cmd == "n" then
		goal.optional = true
	elseif cmd == "confirm" then
		goal.confirm = true
	else
		return "unknown modifier |" .. cmd
	end
end

-- Parses step text. context names the task for error messages.
function Parser.Parse(text, context)
	local steps, step, goal = {}, nil, nil
	local lineNo = 0
	local function fail(msg)
		tinsert(Parser.errors, (context or "?") .. ":" .. lineNo .. ": " .. msg)
	end
	for raw in (text .. "\n"):gmatch("(.-)\r?\n") do
		lineNo = lineNo + 1
		local line = trim(raw)
		if line == "" then
			-- skip
		elseif line == "step" or line:match("^step%s") then
			step = { goals = {}, tips = {} }
			steps[#steps + 1] = step
			goal = nil
		elseif not step then
			fail("text before the first step")
		else
			local lineStart = line:sub(1, 1) == "|"
			local first = true
			for chunk in (line .. "|"):gmatch("(.-)|") do
				chunk = trim(chunk)
				if chunk ~= "" then
					if first and not lineStart then
						local g, err = newGoal(chunk)
						if g then
							g.line = lineNo
							step.goals[#step.goals + 1] = g
							goal = g
						else
							fail(err)
						end
					else
						local cmd, params = chunk:match("^(%S+)%s*(.-)$")
						local err = applyMod(step, goal, cmd, params, lineStart and first)
						if err then fail(err) end
					end
					first = false
				end
			end
		end
	end
	return steps
end
