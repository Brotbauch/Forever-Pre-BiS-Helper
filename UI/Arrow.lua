-- Floating waypoint arrow with the current travel instruction.
local _, ns = ...

local T, Nav, Maps = ns.Theme, ns.Nav, ns.Maps
local atan2, abs, pi = math.atan2, math.abs, math.pi
local GetPlayerFacing, format = GetPlayerFacing, string.format

local arrow
local TEXT_EVERY = 0.2

local ICON_TEXT = { fly = "Flight", boat = "Boat", zeppelin = "Zeppelin", airship = "Airship", hearth = "Hearthstone" }

local function routeTooltip(self)
	local route, leg = Nav.Route()
	local target = Nav.target
	if not target then return end
	GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
	GameTooltip:SetText(target.title or "Destination", 1, 1, 1)
	if route then
		GameTooltip:AddLine(format("About %s", ns.FormatTime(route.time)), 1, 1, 1, true)
		for i, L in ipairs(route.legs) do
			local name = L.to.label or (L.to.kind == "goal" and target.title) or "?"
			local verb = L.mode == "walk" and "Go to" or (ICON_TEXT[L.mode] or L.mode) .. " to"
			local done = i < leg
			GameTooltip:AddDoubleLine(format("%d. %s %s", i, verb, name), ns.FormatTime(L.time), 1, 1, 1, 0.6, 0.6, 0.6)
			if done then
				local n = GameTooltip:NumLines()
				_G["GameTooltipTextLeft" .. n]:SetTextColor(0.5, 0.5, 0.5)
			end
		end
	else
		GameTooltip:AddLine("No route found from here.", 1, 1, 1, true)
	end
	if not ns.char.flightsScanned then
		GameTooltip:AddLine("Open any flight master's map once so routes can use your flight paths.", 1, 0.82, 0, true)
	end
	GameTooltip:AddLine("Right-click for options.", 0.6, 0.6, 0.6)
	GameTooltip:Show()
end

local function menu()
	local items = {
		{ text = "Print route in chat", value = "route" },
		{ text = "Hide arrow", value = "hide" },
	}
	if Nav.manual then items[#items + 1] = { text = "Clear waypoint", value = "clear" } end
	T.Menu(nil, items, function(v)
		if v == "route" then ns.Commands.route()
		elseif v == "hide" then ns.db.arrow = false; ns.Arrow.Update()
		elseif v == "clear" then Nav.ClearManual() end
	end, 170)
end

local function build()
	arrow = CreateFrame("Button", "ForeverPreBiSArrow", UIParent)
	arrow:SetSize(180, 120)
	arrow:SetFrameStrata("MEDIUM")
	arrow:RegisterForClicks("RightButtonUp")
	T.Movable(arrow, "arrow")
	T.RestorePosition(arrow, "arrow", "TOP", "TOP", 0, -160)

	arrow.tex = arrow:CreateTexture(nil, "ARTWORK")
	arrow.tex:SetTexture(ns.MEDIA .. "Arrow")
	arrow.tex:SetSize(68, 68)
	arrow.tex:SetPoint("TOP", 0, -2)

	arrow.done = arrow:CreateTexture(nil, "ARTWORK")
	arrow.done:SetTexture(ns.MEDIA .. "Arrived")
	arrow.done:SetSize(46, 46)
	arrow.done:SetPoint("CENTER", arrow.tex)

	arrow.plate = CreateFrame("Frame", nil, arrow)
	arrow.plate:SetPoint("TOP", arrow.tex, "BOTTOM", 0, -2)
	T.Fill(arrow.plate, T.BG[1], T.BG[2], T.BG[3], 0.78)
	T.Outline(arrow.plate, 1, 1, 1, 0.06)

	arrow.title = T.Text(arrow.plate, 13, 1)
	arrow.title:SetPoint("TOP", 0, -6)
	arrow.title:SetJustifyH("CENTER")
	arrow.title:SetWidth(220)
	arrow.title:SetMaxLines(2)

	arrow.sub = T.Text(arrow.plate, 12, T.DIM)
	arrow.sub:SetPoint("TOP", arrow.title, "BOTTOM", 0, -2)
	arrow.sub:SetJustifyH("CENTER")

	arrow:SetScript("OnEnter", routeTooltip)
	arrow:SetScript("OnLeave", T.HideTip)
	arrow:SetScript("OnClick", menu)

	local textAcc = TEXT_EVERY
	arrow:SetScript("OnUpdate", function(self, elapsed)
		local st = Nav.state
		local p = st.point
		local c, x, y = Maps.Player()
		local facing = GetPlayerFacing()
		if ns.IsSecret(facing) then facing = nil end
		local showArrow = p and c and c == p.c and facing and not st.arrived
		self.tex:SetShown(showArrow and true or false)
		self.done:SetShown(st.arrived)
		local dist
		if showArrow then
			local dx, dy = p.x - x, p.y - y
			local rel = atan2(dy, dx) - facing
			self.tex:SetRotation(rel)
			-- accent when on course, red when facing away
			rel = abs((rel + pi) % (2 * pi) - pi) / pi
			local r, g, b = T.Accent()
			self.tex:SetVertexColor(T.Lerp(r, 1, rel), T.Lerp(g, 0.35, rel), T.Lerp(b, 0.35, rel))
			dist = Maps.Distance(x, y, p.x, p.y)
		elseif st.arrived then
			local r, g, b = T.Accent()
			self.done:SetVertexColor(r, g, b)
		end
		textAcc = textAcc + elapsed
		if textAcc < TEXT_EVERY then return end
		textAcc = 0
		self.title:SetText(st.arrived and ("Arrived: " .. (st.text or "")) or (st.text or ""))
		local sub
		if dist and st.eta and st.eta > dist / 10 + 20 then
			sub = format("%s  -  %s total", ns.FormatYards(dist), ns.FormatTime(st.eta))
		elseif dist then
			sub = ns.FormatYards(dist)
		elseif st.icon == "inside" then
			sub = "Inside a dungeon"
		end
		self.sub:SetText(sub or "")
		local w = math.max(self.title:GetStringWidth(), self.sub:GetStringWidth()) + 20
		self.plate:SetSize(math.min(240, math.max(80, w)), self.title:GetStringHeight() + (sub and self.sub:GetStringHeight() + 2 or 0) + 12)
	end)
end

ns.Arrow = {}

function ns.Arrow.Update()
	if not arrow then return end
	arrow:SetScale(ns.db.arrowScale or 1)
	arrow:SetShown(ns.db.arrow and Nav.target ~= nil)
end

ns.Listen("LOGIN", function()
	build()
	ns.Arrow.Update()
end)
ns.Listen("NAV_CHANGED", ns.Arrow.Update)

ns.Commands.arrow = function()
	ns.db.arrow = not ns.db.arrow
	ns.Arrow.Update()
	ns.Print("Arrow %s.", ns.db.arrow and "shown" or "hidden")
end
