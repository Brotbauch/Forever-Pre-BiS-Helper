-- "Options" tab.
local _, ns = ...

local T = ns.Theme
local format = string.format

ns.UI.RegisterTab("options", "Options", function(parent)
	local f = CreateFrame("Frame", nil, parent)
	local scroll, child = T.Scroll(f)
	scroll:SetPoint("TOPLEFT", 0, -4)
	scroll:SetPoint("BOTTOMRIGHT", 0, 8)

	local controls = {}
	local y = -4

	local function section(text)
		local s = T.Section(child, text)
		s:SetPoint("TOPLEFT", 16, y)
		s:SetPoint("TOPRIGHT", -16, y)
		y = y - 36
	end

	local function label(text)
		local fs = T.Text(child, 13, 0.9)
		fs:SetPoint("TOPLEFT", 16, y - 4)
		fs:SetText(text)
		return fs
	end

	-- key is an ns.db field, or a { get, set } pair for settings stored elsewhere
	local function toggle(text, key, after)
		label(text)
		local get = type(key) == "table" and key[1] or function() return ns.db[key] end
		local set = type(key) == "table" and key[2] or function(v) ns.db[key] = v end
		local t = T.Toggle(child, get, function(v)
			set(v)
			if after then after(v) end
		end)
		t:SetPoint("TOPRIGHT", -16, y)
		controls[#controls + 1] = t
		y = y - 30
	end

	local function slider(text, key, minV, maxV, step, after)
		label(text)
		local s = T.Slider(child, 150, minV, maxV, step, function() return ns.db[key] end, function(v)
			ns.db[key] = v
			if after then after(v) end
		end, function(v) return format("%.2f", v) end)
		s:SetPoint("TOPRIGHT", -56, y - 3)
		controls[#controls + 1] = s
		y = y - 32
	end

	section("Window")
	slider("Window scale", "scale", 0.7, 1.5, 0.05, ns.UI.ApplyScale)
	toggle("Lock windows", "lock")
	toggle("Minimap button", {
		function() return not ns.db.minimap.hide end,
		function(v) ns.db.minimap.hide = not v end,
	}, function() ns.MinimapButton.Update() end)
	section("Guide")
	toggle("Start the next task automatically", "autoNext")
	section("Arrow and map")
	toggle("Show the arrow", "arrow", function() ns.Arrow.Update() end)
	slider("Arrow scale", "arrowScale", 0.6, 1.6, 0.05, function() ns.Arrow.Update() end)
	toggle("Minimap marker", "minimapPin")
	toggle("World map marker", "worldPin", function() ns.Pins.Refresh() end)
	toggle("Use your hearthstone in routes", "hearth", function() ns.Nav.Replan() end)

	section("Travel")
	local travelTop = y
	local flights = T.Text(child, 12, T.DIM)
	flights:SetPoint("TOPLEFT", 16, y)
	flights:SetPoint("RIGHT", -16, 0)
	local hearth = T.Text(child, 12, T.DIM)
	hearth:SetPoint("TOPLEFT", flights, "BOTTOMLEFT", 0, -10)
	hearth:SetPoint("RIGHT", -16, 0)
	local hearthBtn = T.Button(child, "My inn is here", 130, 26)
	hearthBtn:SetPoint("TOPLEFT", hearth, "BOTTOMLEFT", 0, -10)
	local resetBtn = T.Button(child, "Reset positions", 130, 26)
	resetBtn:SetPoint("LEFT", hearthBtn, "RIGHT", 10, 0)

	hearthBtn:SetScript("OnClick", function()
		ns.Commands.hearth()
		f:Refresh()
	end)
	resetBtn:SetScript("OnClick", function()
		wipe(ns.db.frames)
		for _, frame in ipairs({ ForeverPreBiSMain, ForeverPreBiSArrow }) do frame:ClearAllPoints() end
		ForeverPreBiSMain:SetPoint("RIGHT", UIParent, "RIGHT", -60, 60)
		ForeverPreBiSArrow:SetPoint("TOP", UIParent, "TOP", 0, -160)
	end)

	function f:Refresh()
		local width = scroll:GetWidth()
		if width < 50 then
			C_Timer.After(0, function() if f:IsVisible() then f:Refresh() end end)
			return
		end
		child:SetWidth(width)
		for _, c in ipairs(controls) do c:Refresh() end
		local n = ns.Taxi.Count()
		if n == 0 then
			flights:SetText("No flight points known yet. Open any flight master's map once so routes can use flights.")
		else
			flights:SetText(format("%d flight points known. They update each time you open a flight master's map.", n))
		end
		local bind, known = ns.Taxi.HearthStatus()
		if not bind then
			hearth:SetText("Hearthstone: not bound to an inn.")
		elseif known then
			hearth:SetText(format("Hearthstone: %s. Routes use it when it's ready.", bind))
		else
			hearth:SetText(format("Hearthstone: %s. Its spot is learned the next time you use it, or press the button while standing at that inn.", bind))
		end
		scroll:SetContentHeight(-travelTop + flights:GetStringHeight() + hearth:GetStringHeight() + 10 + 10 + 26 + 16)
	end

	f:SetScript("OnShow", f.Refresh)
	local function refreshIfShown() if f:IsVisible() then f:Refresh() end end
	ns.Listen("HEARTH_CHANGED", refreshIfShown)
	ns.Listen("FLIGHTS_CHANGED", refreshIfShown)
	return f
end)
