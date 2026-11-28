-- "Now" tab: the active task with all of its steps (the current one highlighted), the plan's
-- next suggestion, and the role picker on first start.
local _, ns = ...

local T, Tasks, Goals = ns.Theme, ns.Tasks, ns.Goals
local format, concat = string.format, table.concat

local ICON_FALLBACK = 134400 -- question mark

local function itemIcon(id)
	if type(id) == "number" then return C_Item.GetItemIconByID(id) or ICON_FALLBACK end
	return id or ICON_FALLBACK
end

---------------------------------------------------------------- role picker

-- Shown while the class has several packs and none is chosen yet.
local function buildPicker(f)
	local p = CreateFrame("Frame", nil, f)
	p:SetAllPoints()
	p:Hide()
	local title = T.Text(p, 16, 1)
	title:SetPoint("TOPLEFT", 16, -18)
	title:SetText("Choose your role")
	local desc = T.Text(p, 12, T.DIM)
	desc:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)
	desc:SetPoint("RIGHT", -16, 0)
	desc:SetSpacing(2)
	desc:SetText("Each role has its own gear list and Tier 0.5 rewards. You can switch any time with the role button at the top or in the Plans tab.")
	local rows = {}

	function p:Refresh()
		local packs = Tasks.ClassPacks()
		local r, g, b = T.Accent()
		local y = -(40 + desc:GetStringHeight() + 18)
		for i, pack in ipairs(packs) do
			local row = rows[i]
			if not row then
				row = CreateFrame("Button", nil, p)
				row:SetHeight(48)
				row.bg = T.Fill(row, T.BTN[1], T.BTN[2], T.BTN[3], 0.6)
				row.border = T.Outline(row, 1, 1, 1, 0.12)
				row.bar = row:CreateTexture(nil, "ARTWORK")
				row.bar:SetPoint("TOPLEFT")
				row.bar:SetPoint("BOTTOMLEFT")
				row.bar:SetWidth(3)
				row.role = T.Text(row, 15, 1)
				row.role:SetPoint("TOPLEFT", 16, -8)
				row.spec = T.Text(row, 12, T.DIM)
				row.spec:SetPoint("TOPLEFT", row.role, "BOTTOMLEFT", 0, -3)
				row:SetScript("OnEnter", function(self) self.border:SetVertexColor(1, 1, 1, 0.3) end)
				row:SetScript("OnLeave", function(self) self.border:SetVertexColor(1, 1, 1, 0.12) end)
				row:SetScript("OnClick", function(self) Tasks.SetPack(self.pack.id) end)
				rows[i] = row
			end
			row.pack = pack
			row.bar:SetColorTexture(r, g, b, 1)
			row.role:SetText(Tasks.RoleLabel(pack))
			row.spec:SetText(pack.spec or pack.title or "")
			row:ClearAllPoints()
			row:SetPoint("TOPLEFT", 16, y)
			row:SetPoint("TOPRIGHT", -16, y)
			row:Show()
			y = y - 56
		end
		for i = #packs + 1, #rows do rows[i]:Hide() end
		if #packs == 0 then
			title:SetText("No guide for your class yet")
			desc:SetText("")
		end
	end
	return p
end

ns.UI.RegisterTab("now", "Now", function(parent)
	local f = CreateFrame("Frame", nil, parent)
	local body = CreateFrame("Frame", nil, f)
	body:SetAllPoints()
	local picker = buildPicker(f)

	---------------------------------------------------------------- task card
	local icon = body:CreateTexture(nil, "ARTWORK")
	icon:SetSize(36, 36)
	icon:SetPoint("TOPLEFT", 16, -14)
	icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	local iconFrame = CreateFrame("Frame", nil, body)
	iconFrame:SetPoint("TOPLEFT", icon, -1, 1)
	iconFrame:SetPoint("BOTTOMRIGHT", icon, 1, -1)
	T.Outline(iconFrame, 1, 1, 1, 0.15)

	local title = T.Text(body, 15, 1)
	title:SetPoint("TOPLEFT", icon, "TOPRIGHT", 10, 0)
	title:SetPoint("RIGHT", -16, 0)
	title:SetMaxLines(2)
	local meta = T.Text(body, 12, T.DIM)
	meta:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -3)
	meta:SetPoint("RIGHT", -16, 0)
	meta:SetWordWrap(false)

	local barBg = body:CreateTexture(nil, "ARTWORK")
	barBg:SetColorTexture(1, 1, 1, 0.12)
	barBg:SetHeight(4)
	barBg:SetPoint("TOPLEFT", 16, -64)
	barBg:SetPoint("TOPRIGHT", -150, -64)
	local barFill = body:CreateTexture(nil, "OVERLAY")
	barFill:SetHeight(4)
	barFill:SetPoint("LEFT", barBg)

	local nextBtn = T.IconButton(body, "ChevronRight", 18, "Next step")
	nextBtn:SetPoint("TOPRIGHT", -12, -57)
	local prevBtn = T.IconButton(body, "ChevronRight", 18, "Previous step", nil, math.pi)
	prevBtn:SetPoint("RIGHT", nextBtn, "LEFT", -2, 0)
	local stepText = T.Text(body, 12, T.DIM)
	stepText:SetPoint("RIGHT", prevBtn, "LEFT", -6, 0)

	---------------------------------------------------------------- step list
	local scroll, child = T.Scroll(body)
	scroll:SetPoint("TOPLEFT", 0, -80)
	scroll:SetPoint("BOTTOMRIGHT", 0, 132)
	local topLine = T.Line(body, 0.06)
	topLine:SetPoint("TOPLEFT", 0, -79)
	topLine:SetPoint("TOPRIGHT", 0, -79)

	-- current step highlight: accent bar and a fading glow behind the block
	local curGlow = child:CreateTexture(nil, "BACKGROUND")
	local curBar = child:CreateTexture(nil, "ARTWORK")
	curBar:SetWidth(3)

	local current -- task shown
	local lastShown -- "taskId:step", to scroll only when the step changes

	-- Click: choose, confirm the shown step, or point the arrow at the goal's place.
	local function rowClick(self)
		local g = self.goal
		if not (g and current) then return end
		if g.kind == "choose" then
			Tasks.Choose(g.key, g.value)
		elseif g.confirm and not g.done and self.stepIndex == Tasks.StepIndex(current) then
			Tasks.Confirm(current, self.stepIndex)
		elseif g.loc and not g.done then
			Tasks.SetFocus(current, self.stepIndex, self.goalIndex)
		end
	end

	local function rowEnter(self)
		local g = self.goal
		if self.clickable then self.hl:SetColorTexture(1, 1, 1, 0.05) end
		if not (g and current) then return end
		local item = g.id and (g.kind == "collect" or g.kind == "buy" or g.kind == "use")
		local nav = g.loc and not g.done
		if not (item or nav) then return end
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		if item then
			GameTooltip:SetItemByID(g.id)
		else
			GameTooltip:SetText(Goals.Text(g), 1, 1, 1, 1, true)
		end
		if nav then
			local picked = Tasks.IsFocus(current, self.stepIndex, self.goalIndex)
			GameTooltip:AddLine(picked and "Click to let the guide pick the arrow's target again."
				or "Click to point the arrow here.", 0.6, 0.6, 0.6, true)
		end
		GameTooltip:Show()
	end

	local function rowLeave(self)
		self.hl:SetColorTexture(1, 1, 1, 0)
		GameTooltip:Hide()
	end

	local rows, heads, notes = {}, {}, {}

	local function getRow(i)
		local row = rows[i]
		if row then return row end
		row = CreateFrame("Button", nil, child)
		row.hl = row:CreateTexture(nil, "BACKGROUND")
		row.hl:SetAllPoints()
		row.hl:SetColorTexture(1, 1, 1, 0)
		row.box = T.Icon(row, "Rounded", 14)
		row.box:SetPoint("TOPLEFT", 16, -1)
		row.ring = T.Icon(row, "Ring", 14)
		row.ring:SetPoint("CENTER", row.box)
		row.check = T.Icon(row, "Check", 12)
		row.check:SetPoint("CENTER", row.box)
		row.check:SetVertexColor(0, 0, 0, 0.85)
		row.dot = T.Icon(row, "Circle", 6, 0.35)
		row.dot:SetPoint("CENTER", row.box)
		row.radio = T.Icon(row, "Circle", 14)
		row.radio:SetPoint("CENTER", row.box)
		row.text = T.Text(row, 13, 0.9)
		row.text:SetPoint("TOPLEFT", 40, 0)
		row.text:SetSpacing(2)
		row.tips = T.Text(row, 12, T.DIM)
		row.tips:SetPoint("TOPLEFT", row.text, "BOTTOMLEFT", 0, -3)
		row.tips:SetSpacing(2)
		-- pin: the goal has a place; accent when the arrow points there
		row.pin = T.Icon(row, "Pin", 13)
		row.pin:SetPoint("TOPRIGHT", -14, 0)
		row:SetScript("OnClick", rowClick)
		row:SetScript("OnEnter", rowEnter)
		row:SetScript("OnLeave", rowLeave)
		rows[i] = row
		return row
	end

	-- Step header: "STEP 3" plus its state; click to make it the shown step.
	local function getHead(i)
		local h = heads[i]
		if h then return h end
		h = CreateFrame("Button", nil, child)
		h:SetHeight(22)
		h.label = T.Text(h, 11, T.SECTION)
		h.label:SetPoint("LEFT", 16, 0)
		h.state = T.Text(h, 11, T.SECTION)
		h.state:SetPoint("RIGHT", -16, 0)
		h:SetScript("OnClick", function(self)
			if current then Tasks.BrowseTo(current, self.stepIndex) end
		end)
		h:SetScript("OnEnter", function(self) self.label:SetTextColor(1, 1, 1, 0.86) end)
		h:SetScript("OnLeave", function(self) self.label:SetTextColor(1, 1, 1, self.alpha or T.SECTION) end)
		heads[i] = h
		return h
	end

	local function getNote(i)
		local fs = notes[i]
		if not fs then
			fs = T.Text(child, 12, T.DIM)
			fs:SetSpacing(2)
			notes[i] = fs
		end
		return fs
	end

	local function paintStatus(row, g)
		local r, gr, b = T.Accent()
		row.box:Hide(); row.ring:Hide(); row.check:Hide(); row.dot:Hide(); row.radio:Hide()
		if g.kind == "choose" then
			row.radio:Show()
			if ns.char.choices[g.key] == g.value then
				row.radio:SetVertexColor(r, gr, b, 1)
			else
				row.radio:SetVertexColor(0.267, 0.267, 0.267, 0.9)
			end
		elseif g.required then
			row.box:Show()
			if g.done then
				row.box:SetVertexColor(r, gr, b, 1)
				row.check:Show()
			else
				row.box:SetVertexColor(T.BOX[1], T.BOX[2], T.BOX[3], 1)
				row.ring:Show()
				row.ring:SetVertexColor(1, 1, 1, 0.25)
			end
		else
			row.dot:Show()
		end
	end

	---------------------------------------------------------------- up next
	local nextSection = T.Section(body, "Up next")
	nextSection:SetPoint("BOTTOMLEFT", 16, 96)
	nextSection:SetPoint("BOTTOMRIGHT", -16, 96)
	local nextIcon = body:CreateTexture(nil, "ARTWORK")
	nextIcon:SetSize(26, 26)
	nextIcon:SetPoint("TOPLEFT", nextSection, "BOTTOMLEFT", 0, -8)
	nextIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	local nextTitle = T.Text(body, 13, 0.9)
	nextTitle:SetPoint("TOPLEFT", nextIcon, "TOPRIGHT", 8, 0)
	nextTitle:SetPoint("RIGHT", -104, 0)
	nextTitle:SetWordWrap(false)
	local nextWhy = T.Text(body, 12, T.DIM)
	nextWhy:SetPoint("TOPLEFT", nextTitle, "BOTTOMLEFT", 0, -2)
	nextWhy:SetPoint("RIGHT", -104, 0)
	nextWhy:SetWordWrap(false)
	local startBtn = T.Button(body, "Start", 80, 24, true)
	startBtn:SetPoint("TOPRIGHT", nextSection, "BOTTOMRIGHT", 0, -9)

	---------------------------------------------------------------- footer
	local allBtn = T.Button(body, "All tasks", 112, 26)
	allBtn:SetPoint("BOTTOMLEFT", 16, 14)
	allBtn:SetScript("OnClick", function() ns.UI.ShowTab("tasks") end)
	local doneBtn = T.Button(body, "Mark done", 112, 26)
	doneBtn:SetPoint("BOTTOMRIGHT", -16, 14)
	local footLine = T.Line(body, 0.06)
	footLine:SetPoint("BOTTOMLEFT", 0, 52)
	footLine:SetPoint("BOTTOMRIGHT", 0, 52)

	local suggestion

	-- Lays out every visible step; returns the top and bottom of the shown step.
	-- targetLoc: the place the arrow points to, so its goal's pin lights up.
	local function layoutSteps(t, index, listWidth, targetLoc)
		local r, g, b = T.Accent()
		local y, nr, nh, nn, number = -8, 0, 0, 0, 0
		local curTop, curBottom
		for i, step in ipairs(t.steps) do
			if step.visible then
				number = number + 1
				local isCur = i == index
				local alpha = isCur and 1 or (step.complete and 0.45 or 0.75)
				if isCur then curTop = y end

				nh = nh + 1
				local h = getHead(nh)
				h.stepIndex, h.alpha = i, isCur and 0.86 or T.SECTION
				h.label:SetText(format("STEP %d", number))
				h.label:SetTextColor(1, 1, 1, h.alpha)
				h.state:SetText(step.complete and "DONE" or (isCur and "NOW" or ""))
				h:ClearAllPoints()
				h:SetPoint("TOPLEFT", 0, y)
				h:SetPoint("TOPRIGHT", 0, y)
				h:Show()
				y = y - 24

				if #step.tips > 0 then
					nn = nn + 1
					local fs = getNote(nn)
					fs:SetWidth(listWidth - 56)
					fs:SetText(Goals.Emphasis(concat(step.tips, "\n")))
					fs:SetAlpha(alpha)
					fs:ClearAllPoints()
					fs:SetPoint("TOPLEFT", 40, y)
					fs:Show()
					y = y - fs:GetStringHeight() - 8
				end

				local anyRequired = false
				for gi, goal in ipairs(step.goals) do
					if goal.visible then
						if goal.required then anyRequired = true end
						nr = nr + 1
						local row = getRow(nr)
						local nav = goal.loc ~= nil and not goal.done
						row.goal, row.stepIndex, row.goalIndex = goal, i, gi
						row.clickable = goal.kind == "choose" or (isCur and goal.confirm and not goal.done) or nav
						row:SetWidth(listWidth)
						row.text:SetWidth(listWidth - 72)
						row.tips:SetWidth(listWidth - 72)
						row.text:SetText(Goals.Text(goal))
						row.text:SetTextColor(1, 1, 1, goal.done and 0.5 or 0.9)
						row.pin:SetShown(nav)
						if nav and goal.loc == targetLoc then
							row.pin:SetVertexColor(r, g, b, 1)
						else
							row.pin:SetVertexColor(1, 1, 1, 0.3)
						end
						if #goal.tips > 0 then
							row.tips:SetText(Goals.Emphasis(concat(goal.tips, "\n")))
							row.tips:Show()
						else
							row.tips:SetText("")
							row.tips:Hide()
						end
						paintStatus(row, goal)
						row:SetAlpha(alpha)
						local rh = row.text:GetStringHeight() + (#goal.tips > 0 and (row.tips:GetStringHeight() + 3) or 0)
						row:SetHeight(rh + 2)
						row:ClearAllPoints()
						row:SetPoint("TOPLEFT", 0, y)
						row:Show()
						y = y - rh - 10
					end
				end
				if isCur and not anyRequired then
					nn = nn + 1
					local fs = getNote(nn)
					fs:SetWidth(listWidth - 56)
					fs:SetText("No automatic check here. Use the arrow at the top right when you're done.")
					fs:SetAlpha(1)
					fs:ClearAllPoints()
					fs:SetPoint("TOPLEFT", 40, y)
					fs:Show()
					y = y - fs:GetStringHeight() - 10
				end
				if isCur then curBottom = y end
				y = y - 6
			end
		end
		for i = nr + 1, #rows do rows[i]:Hide() end
		for i = nh + 1, #heads do heads[i]:Hide() end
		for i = nn + 1, #notes do notes[i]:Hide() end
		return y, curTop, curBottom
	end

	function f:Refresh()
		if not Tasks.pack then
			body:Hide()
			picker:Show()
			picker:Refresh()
			return
		end
		picker:Hide()
		body:Show()
		local listWidth = scroll:GetWidth()
		if listWidth < 50 then
			-- not laid out yet; try again next frame
			C_Timer.After(0, function() if f:IsVisible() then f:Refresh() end end)
			return
		end
		child:SetWidth(listWidth)
		local t = Tasks.Active()
		current = t
		local r, g, b = T.Accent()
		barFill:SetColorTexture(r, g, b, 0.75)
		curBar:SetColorTexture(r, g, b, 1)
		if not t then
			icon:SetTexture(ICON_FALLBACK)
			title:SetText("Pick a task to start")
			meta:SetText("Open the Tasks or Gear tab, or choose a plan.")
			stepText:SetText("")
			barFill:SetWidth(1)
			prevBtn:Disable(); nextBtn:Disable(); doneBtn:Disable()
			layoutSteps({ steps = {} }, nil, listWidth)
			curGlow:Hide(); curBar:Hide()
			scroll:SetContentHeight(10)
		else
			icon:SetTexture(itemIcon(t.icon))
			title:SetText(t.state.isDone and (t.title .. "  |c" .. ns.UIColorHex() .. "(done)|r") or t.title)
			local metaText = t.group
			if t.zone then metaText = metaText .. "  -  " .. t.zone end
			meta:SetText(metaText)
			local index = Tasks.StepIndex(t)
			local n, total = 0, 0
			if index then n, total = Tasks.VisibleStepNumber(t, index) end
			stepText:SetText(total > 0 and format("Step %d of %d", n, total) or "")
			local width = math.max(0, f:GetWidth() - 166)
			barFill:SetWidth(math.max(1, width * (total > 0 and t.state.done / total or 0)))
			prevBtn:SetEnabled(n > 1)
			nextBtn:SetEnabled(n < total)
			doneBtn:Enable()
			doneBtn:SetText(ns.char.manual[t.id] and "Undo done" or "Mark done")

			local y, curTop, curBottom = layoutSteps(t, index, listWidth, (Tasks.Location(t)))
			if curTop then
				curGlow:ClearAllPoints()
				curGlow:SetPoint("TOPLEFT", 0, curTop + 2)
				curGlow:SetPoint("BOTTOMRIGHT", child, "TOPRIGHT", 0, curBottom)
				curGlow:SetColorTexture(1, 1, 1, 1)
				curGlow:SetGradient("HORIZONTAL", CreateColor(r, g, b, 0.10), CreateColor(r, g, b, 0))
				curBar:ClearAllPoints()
				curBar:SetPoint("TOPLEFT", 0, curTop + 2)
				curBar:SetPoint("BOTTOMLEFT", child, "TOPLEFT", 0, curBottom)
				curGlow:Show(); curBar:Show()
			else
				curGlow:Hide(); curBar:Hide()
			end
			scroll:SetContentHeight(-y)
			-- keep the shown step in view when it changes
			local key = t.id .. ":" .. tostring(index)
			if key ~= lastShown and curTop then
				lastShown = key
				scroll:ScrollTo(-curTop - 8)
			end
		end

		-- plan suggestion (skipping the active task)
		local plan = Tasks.planById[ns.char.plan]
		local nextTask, forTask = Tasks.Suggest(nil, t)
		suggestion = nextTask
		if plan and plan.mode == "free" then
			nextIcon:SetTexture(ICON_FALLBACK)
			nextTitle:SetText("Free choice")
			nextWhy:SetText("Pick whatever you like in the Tasks tab.")
			startBtn:SetText("Tasks")
			startBtn:Enable()
		elseif nextTask then
			nextIcon:SetTexture(itemIcon(nextTask.icon))
			nextTitle:SetText(nextTask.title)
			nextWhy:SetText(forTask and ("Needed for " .. forTask.title) or (plan and plan.title or ""))
			startBtn:SetText("Start")
			startBtn:Enable()
		else
			nextIcon:SetTexture(ICON_FALLBACK)
			nextTitle:SetText("Nothing else open")
			nextWhy:SetText("Every task in this plan is done or locked.")
			startBtn:SetText("Start")
			startBtn:Disable()
		end
		startBtn:SetPrimary(t == nil or t.state.isDone)
	end

	startBtn:SetScript("OnClick", function()
		local plan = Tasks.planById[ns.char.plan]
		if plan and plan.mode == "free" then
			ns.UI.ShowTab("tasks")
		elseif suggestion then
			Tasks.Select(suggestion.id)
		end
	end)
	prevBtn:SetScript("OnClick", function() if current then Tasks.Browse(current, -1) end end)
	nextBtn:SetScript("OnClick", function() if current then Tasks.Browse(current, 1) end end)
	doneBtn:SetScript("OnClick", function()
		if current then Tasks.SetManualDone(current, not ns.char.manual[current.id]) end
	end)

	f:SetScript("OnShow", f.Refresh)
	return f
end)
