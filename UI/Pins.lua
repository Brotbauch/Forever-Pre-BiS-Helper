-- Destination markers on the world map and the minimap.
local _, ns = ...

local T, Nav, Maps = ns.Theme, ns.Nav, ns.Maps
local sqrt, sin, cos, atan2, max, abs = math.sqrt, math.sin, math.cos, math.atan2, math.max, math.abs
local GetCVar = (C_CVar and C_CVar.GetCVar) or GetCVar

local PIN_TEMPLATE = "ForeverPreBiSPinTemplate"

-- Points to mark: the destination and, when different, the current leg's target.
local function points()
	local out = {}
	local target = Nav.target
	if not target then return out end
	out[1] = { p = target, title = target.title, main = true }
	local leg = Nav.state.point
	if leg and leg ~= target and leg.x and leg.kind ~= "goal" then
		out[2] = { p = leg, title = Nav.state.text }
	end
	return out
end

-- World point -> 0-1 coordinates on a map (nil when not on it).
local function onMap(mapID, p)
	local x, y = Maps.FromWorld(mapID, p.c, p.x, p.y)
	if not x and C_Map.GetMapPosFromWorldPos then
		local ok, uiMap, pos = pcall(C_Map.GetMapPosFromWorldPos, p.c, CreateVector2D(p.x, p.y), mapID)
		if ok and uiMap and pos then x, y = pos:GetXY() end
	end
	if x and x >= 0 and x <= 1 and y >= 0 and y <= 1 then return x, y end
end

---------------------------------------------------------------- world map

local provider

-- Created once the world map code is loaded (it can load on demand).
local function setupWorldMap()
	if provider or not (WorldMapFrame and WorldMapFrame.AddDataProvider and MapCanvasPinMixin and MapCanvasDataProviderMixin) then return end

	ForeverPreBiSPinMixin = CreateFromMixins(MapCanvasPinMixin)

	function ForeverPreBiSPinMixin:OnLoad()
		self:UseFrameLevelType("PIN_FRAME_LEVEL_WAYPOINT_LOCATION")
		self:SetScalingLimits(1, 1.0, 1.2)
	end

	function ForeverPreBiSPinMixin:OnAcquired(info, x, y)
		self.info = info
		local r, g, b = T.Accent()
		self.Icon:SetVertexColor(r, g, b, 1)
		self:SetSize(info.main and 24 or 18, info.main and 24 or 18)
		self:SetPosition(x, y)
	end

	function ForeverPreBiSPinMixin:OnMouseEnter()
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetText(self.info.title or "Waypoint", 1, 1, 1)
		if not self.info.main then GameTooltip:AddLine("Next stop on the way", 1, 1, 1, true) end
		GameTooltip:Show()
	end

	function ForeverPreBiSPinMixin:OnMouseLeave()
		GameTooltip:Hide()
	end

	provider = CreateFromMixins(MapCanvasDataProviderMixin)

	function provider:RemoveAllData()
		self:GetMap():RemoveAllPinsByTemplate(PIN_TEMPLATE)
	end

	function provider:RefreshAllData()
		self:RemoveAllData()
		if not ns.db.worldPin then return end
		local mapID = self:GetMap():GetMapID()
		if not mapID then return end
		for _, item in ipairs(points()) do
			local x, y = onMap(mapID, item.p)
			if x then self:GetMap():AcquirePin(PIN_TEMPLATE, item, x, y) end
		end
	end

	WorldMapFrame:AddDataProvider(provider)
end

local function refreshWorld()
	if provider and WorldMapFrame:IsShown() then provider:RefreshAllData() end
end

---------------------------------------------------------------- minimap

-- Yards across the minimap per zoom level.
local OUTDOOR = { [0] = 466 + 2 / 3, 400, 333 + 1 / 3, 266 + 2 / 3, 200, 133 + 1 / 3 }
local INDOOR = { [0] = 300, 240, 180, 120, 80, 50 }

local mini
local function buildMini()
	mini = CreateFrame("Frame", nil, Minimap)
	mini:SetSize(16, 16)
	mini:SetFrameLevel(Minimap:GetFrameLevel() + 6)
	mini.tex = mini:CreateTexture(nil, "OVERLAY")
	mini.tex:SetTexture(ns.MEDIA .. "Dot")
	mini.tex:SetAllPoints()
	local acc = 0
	mini:SetScript("OnUpdate", function(self, elapsed)
		acc = acc + elapsed
		if acc < 0.05 then return end
		acc = 0
		local p = ns.db.minimapPin and (Nav.state.point or Nav.target)
		local c, x, y
		if p then c, x, y = Maps.Player() end
		if not (p and c and p.x and c == p.c) then
			self.tex:Hide()
			return
		end
		local dx, dy = p.x - x, p.y - y
		local d = sqrt(dx * dx + dy * dy)
		local a = atan2(dy, dx)
		if GetCVar("rotateMinimap") == "1" then a = a - (GetPlayerFacing() or 0) end
		local zoom = Minimap:GetZoom()
		local radius = ((IsIndoors() and INDOOR[zoom]) or OUTDOOR[zoom] or 400) / 2
		local sx, sy = -sin(a) * d, cos(a) * d
		local edge = false
		local shape = GetMinimapShape and GetMinimapShape() or "ROUND"
		if shape == "SQUARE" then
			local m = max(abs(sx), abs(sy))
			if m > radius then sx, sy, edge = sx * radius / m, sy * radius / m, true end
		elseif d > radius then
			sx, sy, edge = sx * radius / d, sy * radius / d, true
		end
		local scale = Minimap:GetWidth() / 2 / radius
		self:ClearAllPoints()
		self:SetPoint("CENTER", Minimap, "CENTER", sx * scale, sy * scale)
		local r, g, b = T.Accent()
		self.tex:SetVertexColor(r, g, b, edge and 0.6 or 1)
		self.tex:Show()
	end)
end

---------------------------------------------------------------- setup

ns.Listen("LOGIN", function()
	setupWorldMap()
	buildMini()
end)
ns.On("ADDON_LOADED", function(_, name)
	if name == "Blizzard_WorldMap" then setupWorldMap() end
end)
ns.Listen("NAV_CHANGED", refreshWorld)

ns.Pins = { Refresh = refreshWorld }
