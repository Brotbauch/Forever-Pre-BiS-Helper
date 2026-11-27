-- "Gear" tab: every slot with its best-in-slot and alternatives, what you own and where it comes from.
local _, ns = ...

local T, Tasks, Cond = ns.Theme, ns.Tasks, ns.Cond
local format, ipairs = string.format, ipairs

local ICON_FALLBACK = 134400
local ROW_H = 38

local KIND_TEXT = {
	shop = "Auction House", vendor = "Vendor", craft = "Crafted", quest = "Quest", dungeon = "Dungeon",
	rep = "Reputation",
}

-- Tier 0.5 stage tasks and the slots of the pieces they give.
local STAGE_SLOTS = {
	["t05-s1"] = { "Wrists" }, ["t05-s2"] = { "Waist", "Hands" },
	["t05-s3"] = { "Feet", "Legs", "Shoulders" }, ["t05-s4"] = { "Head", "Chest" },
}

-- Owned: any of the task's items in bags, bank or worn; Tier 0.5 stages count when turned in.
local function owned(t)
	for _, id in ipairs(t.items or {}) do
		if Cond.Have(id) > 0 then return true end
	end
	return t.id:match("^t05%-s") ~= nil and t.state.isDone
end

local function source(t)
	local kind = KIND_TEXT[t.kind] or "Questline"
	if t.id:match("^t05%-s") then kind = "Tier 0.5 questline" end
	if t.zone and t.zone ~= kind then return kind .. "  -  " .. t.zone end
	return kind
end

local function rowMenu(t)
	T.Menu(nil, {
		{ text = "Start this task", value = "start" },
		{ text = ns.char.manual[t.id] and "Undo 'done'" or "Mark as done", value = "done" },
		{ text = "Hide this task", value = "hide" },
	}, function(v)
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

ns.UI.RegisterTab("gear", "Gear", function(parent)
	local f = CreateFrame("Frame", nil, parent)

	local summary = T.Text(f, 12, T.DIM)
	summary:SetPoint("TOPLEFT", 16, -16)
	summary:SetPoint("RIGHT", -16, 0)
	summary:SetWordWrap(false)

	local scroll, child = T.Scroll(f)
	scroll:SetPoint("TOPLEFT", 0, -40)
	scroll:SetPoint("BOTTOMRIGHT", 0, 8)
	local top = T.Line(f, 0.06)
	top:SetPoint("TOPLEFT", 0, -39)
	top:SetPoint("TOPRIGHT", 0, -39)

	local empty = T.Text(child, 13, T.DIM)
	empty:SetPoint("TOPLEFT", 16, -14)
	empty:SetPoint("RIGHT", -16, 0)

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
		row.hl = row:CreateTexture(nil, "BACKGROUND")
		row.hl:SetAllPoints()
		row.hl:SetColorTexture(1, 1, 1, 0)
		row.icon = row:CreateTexture(nil, "ARTWORK")
		row.icon:SetSize(26, 26)
		row.icon:SetPoint("LEFT", 16, 0)
		row.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
		row.check = T.Icon(row, "Check", 14)
		row.check:SetPoint("BOTTOMRIGHT", row.icon, 4, -4)
		row.name = T.Text(row, 13, 0.9)
		row.name:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 10, 1)
		row.name:SetPoint("RIGHT", -56, 0)
		row.name:SetWordWrap(false)
		row.src = T.Text(row, 11, T.DIM)
		row.src:SetPoint("BOTTOMLEFT", row.icon, "BOTTOMRIGHT", 10, -1)
		row.src:SetPoint("RIGHT", -56, 0)
		row.src:SetWordWrap(false)
		row.rank = T.Text(row, 11, T.SECTION)
		row.rank:SetPoint("RIGHT", -16, 0)
		row.rank:SetJustifyH("RIGHT")
		row:SetScript("OnEnter", function(self)
			self.hl:SetColorTexture(1, 1, 1, 0.06)
			local t = self.task
			GameTooltip:SetOwner(self, "ANCHOR_LEFT")
			if type(t.icon) == "number" then
				GameTooltip:SetItemByID(t.icon)
			else
				GameTooltip:SetText(t.title, 1, 1, 1)
			end
			GameTooltip:AddLine(source(t), 0.7, 0.7, 0.7, true)
			GameTooltip:AddLine("Click to start, right-click for more.", 0.5, 0.5, 0.5)
			GameTooltip:Show()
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

	function f:Refresh()
		local width = scroll:GetWidth()
		if width < 50 then
			C_Timer.After(0, function() if f:IsVisible() then f:Refresh() end end)
			return
		end
		child:SetWidth(width)
		-- slot -> gear tasks; a Tier 0.5 stage fills the slots of its pieces that have no other best in slot
		local bySlot = {}
		local function add(slot, t)
			local s = bySlot[slot]
			if not s then
				s = {}
				bySlot[slot] = s
			end
			s[#s + 1] = t
		end
		for _, t in ipairs(Tasks.list) do
			if t.slot and not STAGE_SLOTS[t.id] and not Tasks.IsHidden(t) then add(t.slot, t) end
		end
		for id, stageSlots in pairs(STAGE_SLOTS) do
			local t = Tasks.Get(id)
			if t and not Tasks.IsHidden(t) then
				for _, slot in ipairs(stageSlots) do
					local hasBis = false
					for _, o in ipairs(bySlot[slot] or {}) do
						if o.rank ~= "alt" then hasBis = true end
					end
					if not hasBis then add(slot, t) end
				end
			end
		end
		local r, g, b = T.Accent()
		local y, nh, nr, slots, ownedSlots = -4, 0, 0, 0, 0
		for _, slot in ipairs(Tasks.SLOTS) do
			local list = bySlot[slot]
			if list then
				table.sort(list, function(a, c)
					if (a.rank == "alt") ~= (c.rank == "alt") then return c.rank == "alt" end
					return a.order < c.order
				end)
				local have, bisHave = 0, false
				for _, t in ipairs(list) do
					if owned(t) then
						have = have + 1
						if t.rank ~= "alt" then bisHave = true end
					end
				end
				slots = slots + 1
				if bisHave then ownedSlots = ownedSlots + 1 end
				nh = nh + 1
				local h = getHeader(nh)
				h.label:SetText(slot:upper())
				h.count:SetText(have > 0 and format("%d owned", have) or "")
				h:ClearAllPoints()
				h:SetPoint("TOPLEFT", 16, y)
				h:SetPoint("TOPRIGHT", -16, y)
				h:Show()
				y = y - 30
				for _, t in ipairs(list) do
					nr = nr + 1
					local row = getRow(nr)
					local has = owned(t)
					row.task = t
					row.icon:SetTexture(type(t.icon) == "number" and (C_Item.GetItemIconByID(t.icon) or ICON_FALLBACK) or t.icon or ICON_FALLBACK)
					row.icon:SetDesaturated(not has and t.rank == "alt")
					row.check:SetShown(has)
					row.check:SetVertexColor(r, g, b, 1)
					row.name:SetText(t.title)
					row.name:SetTextColor(1, 1, 1, has and 0.55 or (t.rank == "alt" and 0.7 or 0.95))
					row.src:SetText(source(t))
					local tier = STAGE_SLOTS[t.id] ~= nil
					row.rank:SetText(tier and "T0.5" or (t.rank == "alt" and "ALT" or "BIS"))
					row.rank:SetTextColor(r, g, b, t.rank == "alt" and 0.45 or 1)
					row:ClearAllPoints()
					row:SetPoint("TOPLEFT", 0, y)
					row:SetPoint("TOPRIGHT", 0, y)
					row:Show()
					y = y - ROW_H
				end
				y = y - 6
			end
		end
		for i = nh + 1, #headers do headers[i]:Hide() end
		for i = nr + 1, #rows do rows[i]:Hide() end
		if slots == 0 then
			empty:SetText(Tasks.pack and "This pack has no gear list." or "Choose your role in the Now tab first.")
			empty:Show()
			summary:SetText("")
			y = -40
		else
			empty:Hide()
			summary:SetText(format("Best in slot owned in %d of %d slots", ownedSlots, slots))
		end
		scroll:SetContentHeight(-y + 8)
	end

	f:SetScript("OnShow", f.Refresh)
	return f
end)
