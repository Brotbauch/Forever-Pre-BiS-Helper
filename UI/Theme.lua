-- EllesmereUI-style look (used with permission); the accent color is the player's class color.
local _, ns = ...

local T = {}
ns.Theme = T

local MEDIA = ns.MEDIA
local CreateFrame, GetTime = CreateFrame, GetTime
local min, max, abs = math.min, math.max, math.abs

T.BG = { 0.069, 0.058, 0.047 }      -- window surfaces
T.CARD = { 0.077, 0.068, 0.058 }    -- popups and cards
T.BTN = { 0.089, 0.080, 0.072 }     -- buttons
T.DD = { 0.103, 0.095, 0.088 }      -- dropdowns and menus
T.BOX = { 0.112, 0.105, 0.098 }     -- checkboxes
T.DIM, T.SECTION = 0.53, 0.41       -- white text alphas
T.RED = { 1, 0.35, 0.35 }

local SLICE = (Enum.UITextureSliceMode and Enum.UITextureSliceMode.Stretched) or 0

function T.Accent()
	return ns.ClassColor()
end

local function lerp(a, b, t)
	return a + (b - a) * t
end
T.Lerp = lerp

---------------------------------------------------------------- fonts

local ELLES_FONT = "Interface\\AddOns\\EllesmereUI\\media\\fonts\\EUI Highway.ttf"
local fontPath

function T.FontPath()
	if not fontPath then
		local probe = UIParent:CreateFontString()
		fontPath = probe:SetFont(ELLES_FONT, 12, "") and ELLES_FONT or "Fonts\\ARIALN.TTF"
	end
	return fontPath
end

function T.Text(parent, size, alpha, layer)
	local fs = parent:CreateFontString(nil, layer or "OVERLAY")
	fs:SetFont(T.FontPath(), size, "")
	fs:SetTextColor(1, 1, 1, alpha or 1)
	fs:SetJustifyH("LEFT")
	return fs
end

---------------------------------------------------------------- surfaces

local function sliced(parent, file, margin, layer, sub)
	local tex = parent:CreateTexture(nil, layer or "BACKGROUND", nil, sub)
	tex:SetTexture(MEDIA .. file)
	tex:SetTextureSliceMargins(margin, margin, margin, margin)
	tex:SetTextureSliceMode(SLICE)
	return tex
end

-- Rounded fill covering the frame.
function T.Fill(frame, r, g, b, a, layer, sub)
	local tex = sliced(frame, "Rounded", 4, layer, sub)
	tex:SetAllPoints()
	tex:SetVertexColor(r, g, b, a)
	return tex
end

-- Rounded 1 px outline.
function T.Outline(frame, r, g, b, a, layer)
	local tex = sliced(frame, "Ring", 4, layer or "BORDER")
	tex:SetAllPoints()
	tex:SetVertexColor(r, g, b, a)
	return tex
end

-- Soft drop shadow around the frame.
function T.Shadow(frame, size)
	size = size or 14
	local tex = sliced(frame, "Shadow", 24, "BACKGROUND", -8)
	tex:SetPoint("TOPLEFT", -size, size)
	tex:SetPoint("BOTTOMRIGHT", size, -size)
	return tex
end

-- Window/popup body: shadow, dark fill, faint outline.
function T.Panel(frame, alpha, outlineAlpha)
	frame.shadow = T.Shadow(frame)
	frame.fill = T.Fill(frame, T.BG[1], T.BG[2], T.BG[3], alpha or 0.97)
	frame.outline = T.Outline(frame, 1, 1, 1, outlineAlpha or 0.07)
end

function T.Line(parent, alpha, layer)
	local tex = parent:CreateTexture(nil, layer or "ARTWORK")
	tex:SetColorTexture(1, 1, 1, alpha or 0.06)
	tex:SetHeight(1)
	return tex
end

function T.Icon(parent, file, size, alpha, layer)
	local tex = parent:CreateTexture(nil, layer or "ARTWORK")
	tex:SetTexture(MEDIA .. file)
	tex:SetSize(size, size)
	tex:SetVertexColor(1, 1, 1, alpha or 1)
	return tex
end

---------------------------------------------------------------- tooltip

function T.Tip(owner, title, ...)
	GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
	GameTooltip:SetText(title, 1, 1, 1)
	for i = 1, select("#", ...) do
		local line = select(i, ...)
		if line then GameTooltip:AddLine(line, 1, 1, 1, true) end
	end
	GameTooltip:Show()
end

function T.HideTip()
	GameTooltip:Hide()
end

local function tipScripts(frame, title, text)
	if not title then return end
	frame:HookScript("OnEnter", function(self) T.Tip(self, title, text) end)
	frame:HookScript("OnLeave", T.HideTip)
end

---------------------------------------------------------------- buttons

-- Styled button; primary buttons use the accent color.
function T.Button(parent, text, w, h, primary)
	local b = CreateFrame("Button", nil, parent)
	b:SetSize(w, h or 26)
	b.bg = T.Fill(b, T.BTN[1], T.BTN[2], T.BTN[3], 0.6)
	b.border = T.Outline(b, 1, 1, 1, 0.3)
	b.label = T.Text(b, 13, 0.55)
	b.label:SetPoint("CENTER")
	b.label:SetText(text or "")
	b.primary = primary
	function b:Paint(hover)
		local r, g, bl = 1, 1, 1
		if self.primary then r, g, bl = T.Accent() end
		local off = self:IsEnabled() and 1 or 0.4
		self.bg:SetVertexColor(T.BTN[1], T.BTN[2], T.BTN[3], hover and 0.65 or 0.6)
		if self.primary then
			self.border:SetVertexColor(r, g, bl, (hover and 1 or 0.7) * off)
			self.label:SetTextColor(r, g, bl, (hover and 1 or 0.8) * off)
		else
			self.border:SetVertexColor(1, 1, 1, (hover and 0.45 or 0.3) * off)
			self.label:SetTextColor(1, 1, 1, (hover and 0.75 or 0.55) * off)
		end
	end
	function b:SetText(t)
		self.label:SetText(t)
	end
	function b:SetPrimary(on)
		self.primary = on
		self:Paint(false)
	end
	b:SetScript("OnEnter", function(self) self:Paint(true) end)
	b:SetScript("OnLeave", function(self) self:Paint(false) end)
	b:SetScript("OnEnable", function(self) self:Paint(false) end)
	b:SetScript("OnDisable", function(self) self:Paint(false) end)
	b:SetMotionScriptsWhileDisabled(true)
	b:Paint(false)
	return b
end

-- Small glyph button (close, collapse, step arrows).
function T.IconButton(parent, file, size, title, text, rotation)
	local b = CreateFrame("Button", nil, parent)
	b:SetSize(size, size)
	b.icon = T.Icon(b, file, size, 0.5)
	b.icon:SetPoint("CENTER")
	if rotation then b.icon:SetRotation(rotation) end
	b:SetScript("OnEnter", function(self) self.icon:SetVertexColor(1, 1, 1, self:IsEnabled() and 1 or 0.2) end)
	b:SetScript("OnLeave", function(self) self.icon:SetVertexColor(1, 1, 1, self:IsEnabled() and 0.5 or 0.2) end)
	b:SetScript("OnDisable", function(self) self.icon:SetVertexColor(1, 1, 1, 0.2) end)
	b:SetScript("OnEnable", function(self) self.icon:SetVertexColor(1, 1, 1, 0.5) end)
	b:SetMotionScriptsWhileDisabled(true)
	tipScripts(b, title, text)
	return b
end

---------------------------------------------------------------- toggle

-- Pill switch (40x20) with an animated knob.
function T.Toggle(parent, get, set)
	local t = CreateFrame("Button", nil, parent)
	t:SetSize(40, 20)
	t.track = t:CreateTexture(nil, "ARTWORK")
	t.track:SetTexture(MEDIA .. "Pill")
	t.track:SetAllPoints()
	t.knob = t:CreateTexture(nil, "OVERLAY")
	t.knob:SetTexture(MEDIA .. "Circle")
	t.knob:SetSize(16, 16)
	local pos, goal = 0, 0
	local function paint(p)
		local r, g, b = T.Accent()
		t.track:SetVertexColor(lerp(0.267, r, p), lerp(0.267, g, p), lerp(0.267, b, p), lerp(0.65, 0.75, p))
		t.knob:SetVertexColor(1, 1, 1, lerp(0.5, 1, p))
		t.knob:ClearAllPoints()
		t.knob:SetPoint("LEFT", 2 + p * 20, 0)
	end
	local function animate(self, elapsed)
		local step = elapsed / 0.075
		pos = goal > pos and min(goal, pos + step) or max(goal, pos - step)
		paint(pos)
		if pos == goal then self:SetScript("OnUpdate", nil) end
	end
	function t:Refresh()
		goal = get() and 1 or 0
		pos = goal
		paint(pos)
	end
	t:SetScript("OnClick", function(self)
		set(not get())
		goal = get() and 1 or 0
		self:SetScript("OnUpdate", animate)
	end)
	t:Refresh()
	return t
end

---------------------------------------------------------------- slider

-- Thin track, accent fill and thumb, value text on the right.
function T.Slider(parent, width, minV, maxV, step, get, set, fmt)
	local s = CreateFrame("Slider", nil, parent)
	s:SetOrientation("HORIZONTAL")
	s:SetSize(width, 14)
	s:SetMinMaxValues(minV, maxV)
	s:SetValueStep(step)
	s:SetObeyStepOnDrag(true)
	local track = s:CreateTexture(nil, "BACKGROUND")
	track:SetColorTexture(1, 1, 1, 0.16)
	track:SetHeight(4)
	track:SetPoint("LEFT")
	track:SetPoint("RIGHT")
	local fill = s:CreateTexture(nil, "BORDER")
	fill:SetHeight(4)
	fill:SetPoint("LEFT")
	local r, g, b = T.Accent()
	fill:SetColorTexture(r, g, b, 0.75)
	local thumb = s:CreateTexture(nil, "OVERLAY")
	thumb:SetTexture(MEDIA .. "Circle")
	thumb:SetSize(14, 14)
	thumb:SetVertexColor(r, g, b, 1)
	s:SetThumbTexture(thumb)
	s.value = T.Text(s, 13, T.DIM)
	s.value:SetPoint("LEFT", s, "RIGHT", 10, 0)
	local function show(v)
		fill:SetWidth(max(1, (v - minV) / (maxV - minV) * width))
		s.value:SetText(fmt and fmt(v) or tostring(v))
	end
	s:SetScript("OnValueChanged", function(_, v, user)
		show(v)
		if user then set(v) end
	end)
	function s:Refresh()
		local v = get()
		self:SetValue(v)
		show(v)
	end
	s:Refresh()
	return s
end

---------------------------------------------------------------- menus

local catcher, menu
local function closeMenu()
	if menu then menu:Hide() end
	if catcher then catcher:Hide() end
end
T.CloseMenu = closeMenu

-- Popup list. items: { { text, value, checked, disabled, divider } }; anchor nil = cursor.
function T.Menu(anchor, items, onPick, width)
	if not menu then
		catcher = CreateFrame("Button", nil, UIParent)
		catcher:SetAllPoints(UIParent)
		catcher:SetFrameStrata("FULLSCREEN_DIALOG")
		catcher:RegisterForClicks("AnyUp")
		catcher:SetScript("OnClick", closeMenu)
		menu = CreateFrame("Frame", nil, catcher)
		menu:SetFrameStrata("FULLSCREEN_DIALOG")
		menu:SetFrameLevel(catcher:GetFrameLevel() + 10)
		menu:SetClampedToScreen(true)
		menu.shadow = T.Shadow(menu, 10)
		menu.fill = T.Fill(menu, T.DD[1], T.DD[2], T.DD[3], 0.98)
		menu.outline = T.Outline(menu, 1, 1, 1, 0.2)
		menu.rows = {}
		menu:EnableMouse(true)
	end
	width = width or 200
	local y = -4
	for i, item in ipairs(items) do
		local row = menu.rows[i]
		if not row then
			row = CreateFrame("Button", nil, menu)
			row:SetHeight(26)
			row.hl = row:CreateTexture(nil, "BACKGROUND")
			row.hl:SetAllPoints()
			row.hl:SetColorTexture(1, 1, 1, 0)
			row.label = T.Text(row, 13, T.DIM)
			row.label:SetPoint("LEFT", 10, 0)
			row.label:SetPoint("RIGHT", -22, 0)
			row.label:SetWordWrap(false)
			row.check = T.Icon(row, "Check", 14)
			row.check:SetPoint("RIGHT", -6, 0)
			row.line = T.Line(row, 0.1)
			row.line:SetPoint("LEFT", 6, 0)
			row.line:SetPoint("RIGHT", -6, 0)
			row:SetScript("OnEnter", function(self)
				if self.item.divider or self.item.disabled then return end
				self.hl:SetColorTexture(1, 1, 1, 0.08)
				self.label:SetTextColor(1, 1, 1, 1)
			end)
			row:SetScript("OnLeave", function(self)
				self.hl:SetColorTexture(1, 1, 1, self.item.checked and 0.04 or 0)
				self.label:SetTextColor(1, 1, 1, self.item.disabled and 0.25 or (self.item.checked and 1 or T.DIM))
			end)
			row:SetScript("OnClick", function(self)
				if self.item.divider or self.item.disabled then return end
				closeMenu()
				if menu.onPick then menu.onPick(self.item.value, self.item) end
			end)
			menu.rows[i] = row
		end
		row.item = item
		local h = item.divider and 9 or 26
		row:SetHeight(h)
		row:ClearAllPoints()
		row:SetPoint("TOPLEFT", 4, y)
		row:SetPoint("TOPRIGHT", -4, y)
		y = y - h
		row.label:SetShown(not item.divider)
		row.line:SetShown(item.divider == true)
		row.label:SetText(item.text or "")
		row.check:SetShown(item.checked == true)
		local r, g, b = T.Accent()
		row.check:SetVertexColor(r, g, b, 1)
		row.hl:SetColorTexture(1, 1, 1, item.checked and 0.04 or 0)
		row.label:SetTextColor(1, 1, 1, item.disabled and 0.25 or (item.checked and 1 or T.DIM))
		row:Show()
	end
	for i = #items + 1, #menu.rows do menu.rows[i]:Hide() end
	menu.onPick = onPick
	menu:SetSize(width, -y + 4)
	menu:ClearAllPoints()
	if anchor then
		menu:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -2)
	else
		local scale = UIParent:GetEffectiveScale()
		local cx, cy = GetCursorPosition()
		menu:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", cx / scale, cy / scale)
	end
	catcher:Show()
	menu:Show()
end

-- Closed dropdown button; items() builds the menu list when clicked.
function T.Dropdown(parent, width, items, onPick)
	local d = CreateFrame("Button", nil, parent)
	d:SetSize(width, 26)
	d.bg = T.Fill(d, T.DD[1], T.DD[2], T.DD[3], 0.9)
	d.border = T.Outline(d, 1, 1, 1, 0.2)
	d.label = T.Text(d, 13, 0.5)
	d.label:SetPoint("LEFT", 10, 0)
	d.label:SetPoint("RIGHT", -24, 0)
	d.label:SetWordWrap(false)
	d.arrow = T.Icon(d, "Chevron", 16, 0.5)
	d.arrow:SetPoint("RIGHT", -6, 0)
	d:SetScript("OnEnter", function(self)
		self.bg:SetVertexColor(T.DD[1], T.DD[2], T.DD[3], 0.98)
		self.border:SetVertexColor(1, 1, 1, 0.3)
		self.label:SetTextColor(1, 1, 1, 0.65)
	end)
	d:SetScript("OnLeave", function(self)
		self.bg:SetVertexColor(T.DD[1], T.DD[2], T.DD[3], 0.9)
		self.border:SetVertexColor(1, 1, 1, 0.2)
		self.label:SetTextColor(1, 1, 1, 0.5)
	end)
	d:SetScript("OnClick", function(self)
		T.Menu(self, items(), onPick, width)
	end)
	function d:SetText(text)
		self.label:SetText(text)
	end
	return d
end

---------------------------------------------------------------- headers and tabs

function T.Section(parent, text)
	local f = CreateFrame("Frame", nil, parent)
	f:SetHeight(28)
	f.label = T.Text(f, 12, T.SECTION)
	f.label:SetPoint("BOTTOMLEFT", 0, 7)
	f.label:SetText(text and text:upper() or "")
	f.line = T.Line(f, 0.06)
	f.line:SetPoint("BOTTOMLEFT")
	f.line:SetPoint("BOTTOMRIGHT")
	return f
end

-- Text tabs with an accent underline on the active one.
function T.Tabs(parent, defs, onSelect)
	local bar = CreateFrame("Frame", nil, parent)
	bar:SetHeight(30)
	bar.tabs = {}
	local x = 0
	for i, def in ipairs(defs) do
		local b = CreateFrame("Button", nil, bar)
		b.key = def.key
		b.label = T.Text(b, 14, T.DIM)
		b.label:SetPoint("CENTER")
		b.label:SetText(def.text)
		local w = b.label:GetStringWidth() + 24
		b:SetSize(w, 30)
		b:SetPoint("LEFT", x, 0)
		x = x + w
		b.line = b:CreateTexture(nil, "OVERLAY")
		b.line:SetHeight(2)
		b.line:SetPoint("BOTTOM")
		b.line:SetWidth(b.label:GetStringWidth() + 14)
		b:SetScript("OnEnter", function(self)
			if bar.active ~= self.key then self.label:SetTextColor(1, 1, 1, 0.86) end
		end)
		b:SetScript("OnLeave", function(self)
			if bar.active ~= self.key then self.label:SetTextColor(1, 1, 1, T.DIM) end
		end)
		b:SetScript("OnClick", function(self) onSelect(self.key) end)
		bar.tabs[i] = b
	end
	-- the bar needs a size of its own, or the client won't place the tabs anchored to it
	bar:SetWidth(x)
	function bar:SetActive(key)
		self.active = key
		local r, g, b = T.Accent()
		for _, tab in ipairs(self.tabs) do
			local on = tab.key == key
			tab.label:SetTextColor(1, 1, 1, on and 1 or T.DIM)
			tab.line:SetColorTexture(r, g, b, 1)
			tab.line:SetShown(on)
		end
	end
	return bar
end

---------------------------------------------------------------- scroll area

-- Scroll frame with a thin draggable bar and smooth wheel scrolling.
-- Call scroll:SetContentHeight(h) after laying out the child.
function T.Scroll(parent)
	local sf = CreateFrame("ScrollFrame", nil, parent)
	local child = CreateFrame("Frame", nil, sf)
	child:SetSize(1, 1)
	sf:SetScrollChild(child)
	sf.child = child
	local bar = CreateFrame("Frame", nil, sf)
	bar:SetWidth(4)
	bar:SetPoint("TOPRIGHT", -2, -2)
	bar:SetPoint("BOTTOMRIGHT", -2, 2)
	bar.bg = bar:CreateTexture(nil, "BACKGROUND")
	bar.bg:SetAllPoints()
	bar.bg:SetColorTexture(1, 1, 1, 0.02)
	local thumb = CreateFrame("Button", nil, bar)
	thumb:SetWidth(4)
	thumb.tex = thumb:CreateTexture(nil, "ARTWORK")
	thumb.tex:SetAllPoints()
	thumb.tex:SetColorTexture(1, 1, 1, 0.27)
	sf.bar, sf.thumb = bar, thumb

	local target = 0
	local function range()
		return max(0, child:GetHeight() - sf:GetHeight())
	end
	local function place()
		local r = range()
		bar:SetShown(r > 0)
		if r <= 0 then return end
		local h = bar:GetHeight()
		local th = max(30, h * sf:GetHeight() / child:GetHeight())
		thumb:SetHeight(th)
		thumb:ClearAllPoints()
		thumb:SetPoint("TOP", 0, -(h - th) * (sf:GetVerticalScroll() / r))
	end
	local function glide(self, elapsed)
		local cur = self:GetVerticalScroll()
		local nextV = cur + (target - cur) * min(1, elapsed * 12)
		if abs(target - nextV) < 0.5 then
			nextV = target
			self:SetScript("OnUpdate", nil)
		end
		self:SetVerticalScroll(nextV)
		place()
	end
	function sf:ScrollTo(v, instant)
		target = max(0, min(range(), v))
		if instant then
			self:SetVerticalScroll(target)
			place()
		else
			self:SetScript("OnUpdate", glide)
		end
	end
	sf:EnableMouseWheel(true)
	sf:SetScript("OnMouseWheel", function(self, delta)
		self:ScrollTo(target - delta * 60)
	end)
	sf:SetScript("OnSizeChanged", function(self, w)
		child:SetWidth(w)
		self:ScrollTo(target, true)
	end)
	thumb:SetScript("OnMouseDown", function(self)
		local _, cy = GetCursorPosition()
		local startY, startV = cy / self:GetEffectiveScale(), sf:GetVerticalScroll()
		self:SetScript("OnUpdate", function(s)
			local _, y = GetCursorPosition()
			local h = bar:GetHeight() - s:GetHeight()
			if h > 0 then sf:ScrollTo(startV + (startY - y / s:GetEffectiveScale()) / h * range(), true) end
		end)
	end)
	thumb:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
	function sf:SetContentHeight(h)
		child:SetHeight(max(1, h))
		self:ScrollTo(target, true)
	end
	return sf, child
end

---------------------------------------------------------------- frame placement

function T.SavePosition(frame, key)
	local p, _, rp, x, y = frame:GetPoint(1)
	ns.db.frames[key] = { p, rp, x, y }
end

function T.RestorePosition(frame, key, p, rp, x, y)
	local s = ns.db.frames[key]
	frame:ClearAllPoints()
	if s then
		frame:SetPoint(s[1], UIParent, s[2], s[3], s[4])
	else
		frame:SetPoint(p, UIParent, rp, x, y)
	end
end

-- Drag to move (unless windows are locked), position saved under key.
function T.Movable(frame, key, handle)
	handle = handle or frame
	frame:SetMovable(true)
	frame:SetClampedToScreen(true)
	handle:EnableMouse(true)
	handle:RegisterForDrag("LeftButton")
	handle:SetScript("OnDragStart", function()
		if not ns.db.lock then frame:StartMoving() end
	end)
	handle:SetScript("OnDragStop", function()
		frame:StopMovingOrSizing()
		T.SavePosition(frame, key)
	end)
end
