-- Goal and step completion, plus display text.
local _, ns = ...

local Goals = {}
ns.Goals = Goals

local Cond = ns.Cond
local format = string.format

local function visible(obj)
	return not obj.only or Cond.Eval(obj.only, obj.onlySrc)
end
Goals.Visible = visible

-- Quest objective state: done, have, need (have/need only while the quest is in the log).
local function objective(qid, index)
	if Cond.QuestDone(qid) then return true end
	if not Cond.OnQuest(qid) then return false end
	if not index then return Cond.Ready(qid) end
	local finished, have, need = Cond.Objective(qid, index)
	return finished == true, have, need
end

local function isConfirmed(taskId, stepIndex)
	local t = ns.char.confirmed[taskId]
	return t and t[stepIndex] or false
end

-- Returns done, completable, have, need for one goal.
local function state(goal, taskId, stepIndex)
	local kind = goal.kind
	if goal.cond then
		local have, need
		if (kind == "collect" or kind == "buy") and goal.id then have, need = Cond.Have(goal.id), goal.count end
		return Cond.Eval(goal.cond, goal.condSrc), true, have, need
	end
	if goal.confirm then return isConfirmed(taskId, stepIndex), true end
	if kind == "accept" then
		return Cond.OnQuest(goal.qid) or Cond.QuestDone(goal.qid), true
	elseif kind == "turnin" then
		return Cond.QuestDone(goal.qid), true
	elseif kind == "ding" then
		return UnitLevel("player") >= goal.level, true
	elseif kind == "choose" then
		return ns.char.choices[goal.key] ~= nil, true
	end
	if goal.qid then
		local done, have, need = objective(goal.qid, goal.obj)
		if not have and goal.id and (kind == "collect" or kind == "buy") then
			have, need = Cond.Count(goal.id), goal.count
		end
		return done, true, have, need
	end
	if (kind == "collect" or kind == "buy") and goal.id then
		local have = Cond.Have(goal.id)
		return have >= goal.count, true, have, goal.count
	end
	return false, false
end

-- Evaluates a step. Fills goal.done/goal.required/goal.have/goal.need and returns
-- complete (bool), anyRequired (bool).
function Goals.EvalStep(task, stepIndex)
	local step = task.steps[stepIndex]
	local anyRequired, allDone, locations = false, true, nil
	for i = 1, #step.goals do
		local g = step.goals[i]
		g.visible = visible(g)
		g.required = false
		if g.visible then
			local done, completable, have, need = state(g, task.id, stepIndex)
			g.done, g.have, g.need = done, have, need
			if completable and not g.optional then
				g.required = true
				anyRequired = true
				if not done then allDone = false end
			elseif g.loc and not g.optional and (g.kind == "goto" or g.kind == "text") then
				locations = locations or {}
				locations[#locations + 1] = g
			end
		end
	end
	-- A step with only location goals completes on arrival.
	if not anyRequired and locations then
		for i = 1, #locations do
			local g = locations[i]
			g.done = ns.Nav.IsAt(g.loc)
			g.required = true
			if not g.done then allDone = false end
		end
		anyRequired = true
	end
	return anyRequired and allDone, anyRequired
end

---------------------------------------------------------------- text

local function name(s)
	return "|c" .. ns.UIColorHex() .. s .. "|r"
end

-- Turns _emphasis_ into accent colored text.
local function emphasis(s)
	return (s:gsub("_(.-)_", function(inner) return name(inner) end))
end
Goals.Emphasis = emphasis

-- Text without markup, for waypoint titles: "_Inside X:_" -> "Inside X".
function Goals.Plain(s)
	return (s:gsub("_(.-)_", "%1"):gsub("[:%s]+$", ""))
end

local VERB = { talk = "Talk to", accept = "Accept", turnin = "Turn in", collect = "Collect", buy = "Buy", kill = "Kill", use = "Use" }

function Goals.Text(goal)
	local kind = goal.kind
	local text
	if kind == "text" then
		text = emphasis(goal.text)
	elseif kind == "goto" then
		text = goal.loc and ("Go to " .. ns.Maps.Describe(goal.loc)) or "Go to the marked spot"
	elseif kind == "ding" then
		text = format("Reach level %d", goal.level)
	elseif kind == "confirm" then
		text = goal.text and emphasis(goal.text) or "Click here to continue"
	elseif kind == "choose" then
		text = emphasis(goal.text ~= "" and goal.text or goal.value)
	else
		local count = (goal.count or 1) > 1 and (goal.count .. " ") or ""
		text = VERB[kind] .. " " .. count .. name(goal.name or "?")
	end
	if goal.need and goal.need > 1 and not goal.done then
		text = format("%s (%d/%d)", text, goal.have or 0, goal.need)
	end
	return text
end
