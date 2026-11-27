-- "Plans" tab: how to play (plan choice), choices made in tasks and hidden tasks.
local _, ns = ...

local T, Tasks = ns.Theme, ns.Tasks
local format, ipairs, pairs = string.format, ipairs, pairs

-- Label of a choice from the task text that offers it.
local function choiceLabel(key, value)
	for _, t in ipairs(Tasks.list) do
		for _, step in ipairs(t.steps) do
			for _, g in ipairs(step.goals) do
				if g.kind == "choose" and g.key == key and g.value == value then
					return t.title, (g.text ~= "" and g.text or value)
				end
			end
		end
	end
	return key, value
end

ns.UI.RegisterTab("plans", "Plans", function(parent)
	local f = CreateFrame("Frame", nil, parent)
	local scroll, child = T.Scroll(f)
	scroll:SetPoint("TOPLEFT", 0, -4)
	scroll:SetPoint("BOTTOMRIGHT", 0, 8)

	local roleHeader = T.Section(child, "Your role")
	local roleDrop = T.Dropdown(child, 240, function()
		local items = {}
		for _, p in ipairs(Tasks.ClassPacks()) do
			items[#items + 1] = {
				text = Tasks.RoleLabel(p) .. (p.spec and ("  -  " .. p.spec) or ""),
				value = p.id, checked = Tasks.pack == p,
			}
		end
		return items
	end, function(id) Tasks.SetPack(id) end)
	local planHeader = T.Section(child, "How do you want to play?")
	local planRows = {}
	local choiceHeader = T.Section(child, "Your choices")
	local choiceLines = {}
	local resetBtn = T.Button(child, "Reset choices", 130, 26)
	local unhideBtn = T.Button(child, "Show hidden tasks", 150, 26)
	local emptyText = T.Text(child, 12, T.DIM)
	local aboutHeader = T.Section(child, "About this pack")
	local noteLines = {}

	resetBtn:SetScript("OnClick", function() Tasks.ResetChoices() end)
	unhideBtn:SetScript("OnClick", function()
		for id in pairs(ns.char.hidden) do ns.char.hidden[id] = nil end
		Tasks.Refresh()
	end)

	local function getPlanRow(i)
		local row = planRows[i]
		if row then return row end
		row = CreateFrame("Button", nil, child)
		row.glow = row:CreateTexture(nil, "BACKGROUND")
		row.glow:SetAllPoints()
		row.glow:SetColorTexture(1, 1, 1, 1)
		row.hl = row:CreateTexture(nil, "BACKGROUND", nil, 1)
		row.hl:SetAllPoints()
		row.hl:SetColorTexture(1, 1, 1, 0)
		row.bar = row:CreateTexture(nil, "ARTWORK")
		row.bar:SetPoint("TOPLEFT")
		row.bar:SetPoint("BOTTOMLEFT")
		row.bar:SetWidth(3)
		row.title = T.Text(row, 14, 0.75)
		row.title:SetPoint("TOPLEFT", 16, -8)
		row.desc = T.Text(row, 12, T.DIM)
		row.desc:SetPoint("TOPLEFT", row.title, "BOTTOMLEFT", 0, -3)
		row.desc:SetSpacing(2)
		row:SetScript("OnEnter", function(self) self.hl:SetColorTexture(1, 1, 1, 0.05) end)
		row:SetScript("OnLeave", function(self) self.hl:SetColorTexture(1, 1, 1, 0) end)
		row:SetScript("OnClick", function(self)
			Tasks.SetPlan(self.plan.id)
			local nextTask = Tasks.Suggest()
			local active = Tasks.Active()
			if nextTask and (not active or active.state.isDone) then Tasks.Select(nextTask.id) end
		end)
		planRows[i] = row
		return row
	end

	function f:Refresh()
		local width = scroll:GetWidth()
		if width < 50 then
			C_Timer.After(0, function() if f:IsVisible() then f:Refresh() end end)
			return
		end
		child:SetWidth(width)
		local r, g, b = T.Accent()
		local y = -4
		local pack = Tasks.pack
		roleHeader:SetPoint("TOPLEFT", 16, y)
		roleHeader:SetPoint("TOPRIGHT", -16, y)
		y = y - 36
		roleDrop:ClearAllPoints()
		roleDrop:SetPoint("TOPLEFT", 16, y)
		roleDrop:SetText(pack and (Tasks.RoleLabel(pack) .. (pack.spec and ("  -  " .. pack.spec) or "")) or "Choose your role")
		y = y - 42
		planHeader:SetPoint("TOPLEFT", 16, y)
		planHeader:SetPoint("TOPRIGHT", -16, y)
		y = y - 34
		for i, plan in ipairs(Tasks.plans) do
			local row = getPlanRow(i)
			local on = plan.id == ns.char.plan
			row.plan = plan
			row.title:SetText(plan.title)
			row.title:SetTextColor(1, 1, 1, on and 1 or 0.75)
			row.desc:SetWidth(width - 32)
			row.desc:SetText(plan.desc or "")
			row.bar:SetColorTexture(r, g, b, 1)
			row.bar:SetShown(on)
			row.glow:SetGradient("HORIZONTAL", CreateColor(r, g, b, on and 0.15 or 0), CreateColor(r, g, b, 0))
			local h = 8 + row.title:GetStringHeight() + 3 + row.desc:GetStringHeight() + 10
			row:SetHeight(h)
			row:ClearAllPoints()
			row:SetPoint("TOPLEFT", 0, y)
			row:SetPoint("TOPRIGHT", 0, y)
			row:Show()
			y = y - h
		end
		for i = #Tasks.plans + 1, #planRows do planRows[i]:Hide() end

		y = y - 10
		choiceHeader:SetPoint("TOPLEFT", 16, y)
		choiceHeader:SetPoint("TOPRIGHT", -16, y)
		y = y - 38
		local n = 0
		for key, value in pairs(ns.char.choices) do
			n = n + 1
			local fs = choiceLines[n] or T.Text(child, 12, 0.8)
			choiceLines[n] = fs
			local task, label = choiceLabel(key, value)
			fs:SetText(format("%s:  |c%s%s|r", task, ns.UIColorHex(), label))
			fs:ClearAllPoints()
			fs:SetPoint("TOPLEFT", 16, y)
			fs:SetWidth(width - 32)
			fs:Show()
			y = y - fs:GetStringHeight() - 6
		end
		for i = n + 1, #choiceLines do choiceLines[i]:Hide() end
		emptyText:SetShown(n == 0)
		if n == 0 then
			emptyText:SetText("No choices made yet. Some tasks ask how you want to do them.")
			emptyText:ClearAllPoints()
			emptyText:SetPoint("TOPLEFT", 16, y)
			emptyText:SetWidth(width - 32)
			y = y - emptyText:GetStringHeight() - 6
		end
		y = y - 8
		resetBtn:ClearAllPoints()
		resetBtn:SetPoint("TOPLEFT", 16, y)
		resetBtn:SetEnabled(n > 0)
		local hidden = 0
		for _ in pairs(ns.char.hidden) do hidden = hidden + 1 end
		unhideBtn:SetText(format("Show hidden tasks (%d)", hidden))
		unhideBtn:SetEnabled(hidden > 0)
		unhideBtn:ClearAllPoints()
		unhideBtn:SetPoint("LEFT", resetBtn, "RIGHT", 10, 0)
		y = y - 40

		-- pack notes
		local notes = Tasks.pack and Tasks.pack.notes or {}
		aboutHeader:SetShown(#notes > 0)
		if #notes > 0 then
			aboutHeader:SetPoint("TOPLEFT", 16, y)
			aboutHeader:SetPoint("TOPRIGHT", -16, y)
			y = y - 38
		end
		for i, text in ipairs(notes) do
			local fs = noteLines[i] or T.Text(child, 12, 0.8)
			noteLines[i] = fs
			fs:SetSpacing(2)
			fs:SetWidth(width - 32)
			fs:SetText(text)
			fs:ClearAllPoints()
			fs:SetPoint("TOPLEFT", 16, y)
			fs:Show()
			y = y - fs:GetStringHeight() - 8
		end
		for i = #notes + 1, #noteLines do noteLines[i]:Hide() end
		scroll:SetContentHeight(-y + 8)
	end

	f:SetScript("OnShow", f.Refresh)
	return f
end)
