-- Minimap button: a named Button parented to the Minimap (like MetashiForever and DungeonJournal),
-- so minimap button collectors such as EllesmereUI's pack it with the others.
local _, ns = ...

local T = ns.Theme
local rad, cos, sin, deg, min, max = math.rad, math.cos, math.sin, math.deg, math.min, math.max
local atan2 = math.atan2 or math.atan

local btn

local function position()
	if not btn then return end
	local angle = rad(ns.db.minimap.angle or 200)
	local w, h = Minimap:GetWidth() / 2 + 5, Minimap:GetHeight() / 2 + 5
	local x, y = cos(angle) * w, sin(angle) * h
	local shape = GetMinimapShape and GetMinimapShape() or "ROUND"
	if shape == "SQUARE" then
		x = max(-w, min(w, x * 1.4142))
		y = max(-h, min(h, y * 1.4142))
	end
	btn:ClearAllPoints()
	btn:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

local function tint()
	local r, g, b = T.Accent()
	btn.icon:SetVertexColor(r, g, b, 1)
end

local function build()
	btn = CreateFrame("Button", "ForeverPreBiSHelperMinimapButton", Minimap)
	btn:SetSize(32, 32)
	btn:SetFrameStrata("MEDIUM")
	btn:SetFrameLevel(8)
	btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	btn:RegisterForDrag("LeftButton")

	btn.bg = btn:CreateTexture(nil, "BACKGROUND")
	btn.bg:SetTexture(ns.MEDIA .. "Circle")
	btn.bg:SetSize(24, 24)
	btn.bg:SetPoint("CENTER")
	btn.bg:SetVertexColor(T.BG[1], T.BG[2], T.BG[3], 0.95)
	btn.icon = btn:CreateTexture(nil, "ARTWORK")
	btn.icon:SetTexture(ns.MEDIA .. "Icon")
	btn.icon:SetSize(20, 20)
	btn.icon:SetPoint("CENTER")
	btn.border = btn:CreateTexture(nil, "OVERLAY")
	btn.border:SetSize(54, 54)
	btn.border:SetPoint("TOPLEFT")
	btn.border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
	btn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
	tint()

	btn:SetScript("OnClick", function(_, button)
		if button == "RightButton" then
			ns.UI.Show("options")
		else
			ns.UI.Toggle()
		end
	end)
	btn:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:SetText(ns.TITLE, 1, 1, 1)
		GameTooltip:AddLine("Left-click: show or hide the window", 0.8, 0.8, 0.8)
		GameTooltip:AddLine("Right-click: options", 0.8, 0.8, 0.8)
		GameTooltip:AddLine("Drag: move the button", 0.5, 0.5, 0.5)
		GameTooltip:Show()
	end)
	btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
	btn:SetScript("OnDragStart", function(self)
		self:SetScript("OnUpdate", function()
			local mx, my = Minimap:GetCenter()
			local scale = Minimap:GetEffectiveScale()
			local cx, cy = GetCursorPosition()
			if not mx or ns.IsSecret(mx) or ns.IsSecret(my) or ns.IsSecret(scale) then return end
			ns.db.minimap.angle = deg(atan2(cy / scale - my, cx / scale - mx))
			position()
		end)
	end)
	btn:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
	Minimap:HookScript("OnSizeChanged", position)
end

local Button = {}
ns.MinimapButton = Button

function Button.Update()
	if not btn then return end
	btn:SetShown(not ns.db.minimap.hide)
	position()
end

ns.Listen("LOGIN", function()
	build()
	Button.Update()
	-- the minimap can get its final size after login
	C_Timer.After(1, position)
end)

ns.Commands.minimap = function()
	ns.db.minimap.hide = not ns.db.minimap.hide
	Button.Update()
	ns.Print("Minimap button %s.", ns.db.minimap.hide and "hidden (type /prebis minimap to show it again)" or "shown")
end
