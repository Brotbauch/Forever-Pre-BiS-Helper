-- "Tasks" tab: every task of the pack; pick any of them in any order.
local _, ns = ...

local T, Tasks = ns.Theme, ns.Tasks
local format, sort, ipairs = string.format, table.sort, ipairs

local ICON_FALLBACK = 134400
local ROW_H = 30

local KIND_LABEL = {
	shop = "Shopping", vendor = "Vendors", craft = "Crafting", rep = "Reputation", quest = "Quests",
	dungeon = "Dungeons", drop = "Drops", other = "Other",
}

local GROUPINGS = {
	{ value = "group", text = "By category" },
	{ value = "kind", text = "By type" },
	{ value = "zone", text = "By zone" },
	{ value = "plan", text = "Plan order" },
	{ value = "nearest", text = "Nearest first" },
}

local function groupingText(v)
	for _, g in ipairs(GROUPINGS) do
		if g.value == v then return g.text end
	end
	return GROUPINGS[1].text
end

local function groupKey(mode, t)
	if mode == "kind" then return KIND_LABEL[t.kind] or t.kind end
	if mode == "zone" then return t.zone or "Anywhere" end
	if mode == "plan" or mode == "nearest" then return "all" end
	return t.group
end

-- Builds { header, total, done } and { task } entries for the list.
local function layout(mode, showDone, costs)
	local out, visible, totals = {}, {}, {}
	for _, t in ipairs(Tasks.list) do
		if not Tasks.IsHidden(t) then
			local key = groupKey(mode, t)
			local c = totals[key] or { total = 0, done = 0 }
			totals[key] = c
			c.total = c.total + 1
			if t.state.isDone then c.done = c.done + 1 end
			if showDone or not t.state.isDone then visible[#visible + 1] = t end
		end
	end
	if mode == "plan" or mode == "nearest" then
		local plan = Tasks.planById[ns.char.plan]
		local order = {}
		for i, t in ipairs(plan and plan.list or Tasks.list) do order[t] = i end
		if mode == "nearest" then
			sort(visible, function(a, b)
				local ca, cb = costs[a] or math.huge, costs[b] or math.huge
				if ca ~= cb then return ca < cb end
				return a.order < b.order
			end)
		else
			sort(visible, function(a, b) return (order[a] or a.order) < (order[b] or b.order) end)
		end
		local c = totals.all or { total = 0, done = 0 }
		out[1] = { header = mode == "nearest" and "Closest trips first" or ((plan and plan.title or "Plan") .. " order"), total = c.total, done = c.done }
		for _, t in ipairs(visible) do out[#out + 1] = { task = t } end
		return out
	end
	local groups, names = {}, {}
	for _, t in ipairs(visible) do
		local key = groupKey(mode, t)
		if not groups[key] then
			groups[key] = { first = t.order }
			names[#names + 1] = key
		end
		local g = groups[key]
		g[#g + 1] = t
	end
	sort(names, function(a, b)
		if mode == "zone" then return a < b end
		return groups[a].first < groups[b].first
	end)
	for _, name in ipairs(names) do
		out[#out + 1] = { header = name, total = totals[name].total, done = totals[name].done }
		for _, t in ipairs(groups[name]) do out[#out + 1] = { task = t } end
	end
	return out
end

local function rowMenu(t)
	local items = {
		{ text = "Start this task", value = "start" },
		{ text = ns.char.manual[t.id] and "Undo 'done'" or "Mark as done", value = "done" },
		{ text = "Hide this task", value = "hide" },
	}
	T.Menu(nil, items, function(v)
		if v == "start" then
			Tasks.Select(t.id)
			ns.UI.ShowTab("now")
		elseif v == "done" then
			Tasks.SetManualDone(t, not ns.char.manual[t.id])
		elseif v == "hide" then
			Tasks.SetHidden(t, true)
		end
	end, 170)
end

local function tooltip(row)
	local t = row.task
	GameTooltip:SetOwner(row, "ANCHOR_LEFT")
	GameTooltip:SetText(t.title, 1, 1, 1)
	if t.note then GameTooltip:AddLine(t.note, 1, 1, 1, true) end
	if t.zone then GameTooltip:AddLine("Where: " .. t.zone, 0.7, 0.7, 0.7, true) end
	local open = {}
	for _, rid in ipairs(t.requires) do
		local r = Tasks.Get(rid)
		if r and not r.state.isDone then open[#open + 1] = r.title end
	end
	if #open > 0 then GameTooltip:AddLine("Needs first: " .. table.concat(open, ", "), 1, 0.6, 0.4, true) end
	if t.state.total and t.state.total > 0 then
		GameTooltip:AddLine(format("%d of %d steps done", t.state.done, t.state.total), 0.7, 0.7, 0.7)
	end
	GameTooltip:AddLine("Click to start, right-click for more.", 0.5, 0.5, 0.5)
	GameTooltip:Show()
end

ns.UI.RegisterTab("tasks", "Tasks", function(parent)
	local f = CreateFrame("Frame", nil, parent)

	local group = T.Dropdown(f, 160, function()
		local items = {}
		for _, g in ipairs(GROUPINGS) do
			items[#items + 1] = { text = g.text, value = g.value, checked = ns.db.boardGroup == g.value }
		end
		return items
	end, function(v)
		ns.db.boardGroup = v
		f:Refresh()
	end)
	group:SetPoint("TOPLEFT", 16, -12)

	local doneLabel = T.Text(f, 13, 0.75)
	doneLabel:SetText("Show done")
	local doneToggle = T.Toggle(f, function() return ns.db.showDone end, function(v)
		ns.db.showDone = v
		f:Refresh()
	end)
	doneToggle:SetPoint("TOPRIGHT", -16, -15)
	doneLabel:SetPoint("RIGHT", doneToggle, "LEFT", -8, 0)

	local scroll, child = T.Scroll(f)
	scroll:SetPoint("TOPLEFT", 0, -48)
	scroll:SetPoint("BOTTOMRIGHT", 0, 8)
	local top = T.Line(f, 0.06)
	top:SetPoint("TOPLEFT", 0, -47)
	top:SetPoint("TOPRIGHT", 0, -47)

	local headers, rows = {}, {}

	local function getHeader(i)
		local h = headers[i]
		if not h then
			h = T.Section(child, "")
			h.count = T.Text(h, 12, T.SECTION)
			h.count:SetPoint("BOTTOMRIGHT", 0, 7)
			headers[i] = h
		end
		return h
	end

	local function getRow(i)
		local row = rows[i]
		if row then return row end
		row = CreateFrame("Button", nil, child)
		row:SetHeight(ROW_H)
		row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
		row.glow = row:CreateTexture(nil, "BACKGROUND")
		row.glow:SetPoint("TOPLEFT")
		row.glow:SetPoint("BOTTOMRIGHT")
		row.glow:SetColorTexture(1, 1, 1, 1)
		row.bar = row:CreateTexture(nil, "ARTWORK")
		row.bar:SetPoint("TOPLEFT")
		row.bar:SetPoint("BOTTOMLEFT")
		row.bar:SetWidth(3)
		row.hl = row:CreateTexture(nil, "BACKGROUND", nil, 1)
		row.hl:SetAllPoints()
		row.hl:SetColorTexture(1, 1, 1, 0)
		row.status = T.Icon(row, "Circle", 8)
		row.status:SetPoint("LEFT", 16, 0)
		row.check = T.Icon(row, "Check", 14)
		row.check:SetPoint("CENTER", row.status)
		row.icon = row:CreateTexture(nil, "ARTWORK")
		row.icon:SetSize(20, 20)
		row.icon:SetPoint("LEFT", 32, 0)
		row.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
		row.title = T.Text(row, 13, 0.8)
		row.title:SetPoint("LEFT", row.icon, "RIGHT", 8, 0)
		row.title:SetPoint("RIGHT", -76, 0)
		row.title:SetWordWrap(false)
		row.right = T.Text(row, 12, T.DIM)
		row.right:SetPoint("RIGHT", -14, 0)
		row.right:SetJustifyH("RIGHT")
		row:SetScript("OnEnter", function(self)
			self.hl:SetColorTexture(1, 1, 1, 0.06)
			tooltip(self)
		end)
		row:SetScript("OnLeave", function(self)
			self.hl:SetColorTexture(1, 1, 1, 0)
			GameTooltip:Hide()
		end)
		row:SetScript("OnClick", function(self, button)
			if button == "RightButton" then
				rowMenu(self.task)
			else
				Tasks.Select(self.task.id)
				ns.UI.ShowTab("now")
			end
		end)
		rows[i] = row
		return row
	end

	local function paintRow(row, t, cost)
		local r, g, b = T.Accent()
		local active = Tasks.Active() == t
		local s = t.state
		row.task = t
		row.bar:SetColorTexture(r, g, b, 1)
		row.bar:SetShown(active)
		row.glow:SetGradient("HORIZONTAL", CreateColor(r, g, b, active and 0.15 or 0), CreateColor(r, g, b, 0))
		row.icon:SetTexture(type(t.icon) == "number" and (C_Item.GetItemIconByID(t.icon) or ICON_FALLBACK) or t.icon or ICON_FALLBACK)
		row.icon:SetDesaturated(s.isDone or not s.available)
		row.check:SetShown(s.isDone)
		row.status:SetShown(not s.isDone)
		row.check:SetVertexColor(r, g, b, 1)
		if s.available then
			row.status:SetVertexColor(r, g, b, 1)
		else
			row.status:SetVertexColor(1, 1, 1, 0.2)
		end
		row.title:SetText(t.title)
		local alpha = active and 1 or (s.isDone and 0.45 or (s.available and 0.8 or 0.4))
		row.title:SetTextColor(1, 1, 1, alpha)
		if s.isDone then
			row.right:SetText("done")
		elseif not s.available then
			row.right:SetText("locked")
		elseif cost then
			row.right:SetText(ns.FormatTime(cost))
		elseif s.total and s.total > 1 then
			row.right:SetText(format("%d/%d", s.done, s.total))
		else
			row.right:SetText("")
		end
	end

	function f:Refresh()
		local width = scroll:GetWidth()
		if width < 50 then
			C_Timer.After(0, function() if f:IsVisible() then f:Refresh() end end)
			return
		end
		child:SetWidth(width)
		group:SetText(groupingText(ns.db.boardGroup))
		doneToggle:Refresh()
		local mode = ns.db.boardGroup
		local costs = (mode == "nearest" or ns.char.plan == "nearest") and ns.Nav.TaskCosts() or nil
		local entries = layout(mode, ns.db.showDone, costs or {})
		local y, nh, nr = -4, 0, 0
		for _, e in ipairs(entries) do
			if e.header then
				nh = nh + 1
				local h = getHeader(nh)
				h.label:SetText(e.header:upper())
				h.count:SetText(e.total > 1 and format("%d/%d", e.done, e.total) or "")
				h:ClearAllPoints()
				h:SetPoint("TOPLEFT", 16, y)
				h:SetPoint("TOPRIGHT", -16, y)
				h:Show()
				y = y - 32
			else
				nr = nr + 1
				local row = getRow(nr)
				paintRow(row, e.task, costs and costs[e.task])
				row:ClearAllPoints()
				row:SetPoint("TOPLEFT", 0, y)
				row:SetPoint("TOPRIGHT", 0, y)
				row:Show()
				y = y - ROW_H
			end
		end
		for i = nh + 1, #headers do headers[i]:Hide() end
		for i = nr + 1, #rows do rows[i]:Hide() end
		scroll:SetContentHeight(-y + 8)
	end

	f:SetScript("OnShow", f.Refresh)
	return f
end)
