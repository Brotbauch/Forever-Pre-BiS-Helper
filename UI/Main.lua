-- Main window: header, tab bar, tab pages and the collapsed one-line view.
local _, ns = ...

local T = ns.Theme
local UI = {}
ns.UI = UI

local WIDTH, HEIGHT, HEADER, TABBAR = 380, 540, 54, 30
local defs, pages = {}, {}
local main, tabbar, line

-- Tab files call this at load time; build(parent) returns a frame with :Refresh().
function UI.RegisterTab(key, text, build)
	defs[#defs + 1] = { key = key, text = text, build = build }
end

local function summary()
	local t = ns.Tasks.Active()
	if not t then return "No task selected" end
	local index = ns.Tasks.StepIndex(t)
	local step = index and t.steps[index]
	if step then
		for _, g in ipairs(step.goals) do
			if g.visible and g.required and not g.done then
				return t.title .. ":  " .. ns.Goals.Text(g)
			end
		end
	end
	return t.title
end

local function refreshHeader()
	local pack = ns.Tasks.pack
	local plan = ns.Tasks.planById[ns.char.plan]
	if ns.char.collapsed then
		main.sub:SetText(summary())
	elseif pack then
		main.sub:SetText(pack.title .. (plan and ("  -  " .. plan.title) or ""))
	else
		main.sub:SetText(#ns.Tasks.ClassPacks() > 0 and "Choose your role to start" or "No guide for your class yet")
	end
	-- role switch: only when the class has more than one pack
	local several = #ns.Tasks.ClassPacks() > 1
	main.role:SetShown(several and pack ~= nil and not ns.char.collapsed)
	if pack then main.role:SetText(ns.Tasks.RoleLabel(pack)) end
end

-- Menu of the class's packs; picking one switches the role.
function UI.RoleMenu(anchor)
	local items = {}
	for _, p in ipairs(ns.Tasks.ClassPacks()) do
		items[#items + 1] = {
			text = ns.Tasks.RoleLabel(p) .. (p.spec and ("  -  " .. p.spec) or ""),
			value = p.id, checked = ns.Tasks.pack == p,
		}
	end
	T.Menu(anchor, items, function(id) ns.Tasks.SetPack(id) end, 220)
end

function UI.Refresh()
	if not (main and main:IsShown()) then return end
	refreshHeader()
	local page = pages[ns.char.tab]
	if page and page:IsShown() then page:Refresh() end
end

local function queue()
	ns.Defer("ui", 0.05, UI.Refresh)
end

function UI.ShowTab(key)
	if not pages[key] then key = defs[1].key end
	ns.char.tab = key
	for k, page in pairs(pages) do page:SetShown(k == key and not ns.char.collapsed) end
	tabbar:SetActive(key)
	UI.Refresh()
end

function UI.SetCollapsed(on)
	ns.char.collapsed = on and true or nil
	tabbar:SetShown(not on)
	line:SetShown(not on)
	main:SetHeight(on and HEADER or HEIGHT)
	main.sub:SetWidth(on and (WIDTH - 70) or 0)
	main.collapse.icon:SetTexture(ns.MEDIA .. (on and "Chevron" or "Minus"))
	UI.ShowTab(ns.char.tab)
end

local function build()
	main = CreateFrame("Frame", "ForeverPreBiSMain", UIParent)
	main:SetSize(WIDTH, HEIGHT)
	main:SetFrameStrata("MEDIUM")
	main:SetToplevel(true)
	main:EnableMouse(true)
	main:SetScale(ns.db.scale or 1)
	T.Panel(main)
	T.RestorePosition(main, "main", "RIGHT", "RIGHT", -60, 60)
	tinsert(UISpecialFrames, "ForeverPreBiSMain")

	local header = CreateFrame("Frame", nil, main)
	header:SetPoint("TOPLEFT")
	header:SetPoint("TOPRIGHT")
	header:SetHeight(HEADER)
	T.Movable(main, "main", header)

	main.title = T.Text(header, 16, 1)
	main.title:SetPoint("TOPLEFT", 16, -12)
	main.title:SetText("Pre-BiS Helper")
	main.sub = T.Text(header, 12, T.DIM)
	main.sub:SetPoint("TOPLEFT", main.title, "BOTTOMLEFT", 0, -4)
	main.sub:SetWordWrap(false)

	local close = T.IconButton(header, "Close", 16, "Close")
	close:SetPoint("TOPRIGHT", -10, -12)
	close:SetScript("OnClick", function() UI.Hide() end)
	main.collapse = T.IconButton(header, "Minus", 16, "Collapse")
	main.collapse:SetPoint("RIGHT", close, "LEFT", -6, 0)
	main.collapse:SetScript("OnClick", function() UI.SetCollapsed(not ns.char.collapsed) end)
	main.role = T.Button(header, "", 64, 22)
	main.role:SetPoint("RIGHT", main.collapse, "LEFT", -10, 0)
	main.role:SetScript("OnClick", function(self) UI.RoleMenu(self) end)
	main.role:HookScript("OnEnter", function(self) T.Tip(self, "Role", "Switch to another role's gear list.") end)
	main.role:HookScript("OnLeave", T.HideTip)

	tabbar = T.Tabs(main, defs, UI.ShowTab)
	tabbar:SetPoint("TOPLEFT", 8, -HEADER)
	line = T.Line(main, 0.06)
	line:SetPoint("TOPLEFT", 0, -(HEADER + TABBAR))
	line:SetPoint("TOPRIGHT", 0, -(HEADER + TABBAR))

	for _, def in ipairs(defs) do
		local page = def.build(main)
		page:SetPoint("TOPLEFT", 0, -(HEADER + TABBAR + 1))
		page:SetPoint("BOTTOMRIGHT")
		page:Hide()
		pages[def.key] = page
	end

	main:SetScript("OnShow", function()
		ns.char.shown = true
		UI.Refresh()
	end)
	main:SetScript("OnHide", function()
		ns.char.shown = false
		T.CloseMenu()
	end)
	UI.SetCollapsed(ns.char.collapsed)
	main:SetShown(ns.char.shown)
end

function UI.Show(tab)
	if not main then return end
	if ns.char.collapsed and tab then UI.SetCollapsed(false) end
	main:Show()
	if tab then UI.ShowTab(tab) end
end

function UI.Hide()
	if main then main:Hide() end
end

function UI.Toggle()
	if not main then return end
	if main:IsShown() then UI.Hide() else UI.Show() end
end

function UI.ApplyScale()
	if main then main:SetScale(ns.db.scale or 1) end
end

ns.Listen("LOGIN", build)
ns.Listen("TASKS_UPDATED", queue)
ns.Listen("TASK_SELECTED", queue)
ns.Listen("PLAN_CHANGED", queue)
ns.Listen("NAV_CHANGED", queue)
ns.Listen("PACK_CHANGED", queue)

ns.Commands.show = function() UI.Show() end
ns.Commands.gear = function() UI.Show("gear") end
ns.Commands.tasks = function() UI.Show("tasks") end
ns.Commands.plans = function() UI.Show("plans") end
ns.Commands.options = function() UI.Show("options") end
ns.Commands.role = function() UI.Show("plans") end
ns.Commands.reset = function()
	wipe(ns.db.frames)
	ns.Print("Window positions reset. Type /reload to apply.")
end
