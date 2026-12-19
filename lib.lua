-- Solar UI. One clipped window, Fluent rows, motion on the controls.
-- API matches the Rayfield calls solar.lua already makes.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local QUICK = TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local SMOOTH = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local OPEN = TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local WIN_W = 800
local WIN_H = 540
local TITLE_H = 58
local SIDE_W = 176

local Theme = {
	Window = Color3.fromRGB(14, 16, 20),
	Row = Color3.fromRGB(10, 12, 16),
	RowHover = Color3.fromRGB(22, 28, 36),
	Text = Color3.fromRGB(248, 248, 250),
	SubText = Color3.fromRGB(198, 204, 214),
	Muted = Color3.fromRGB(156, 164, 176),
	Accent = Color3.fromRGB(96, 205, 255),
	AccentInk = Color3.fromRGB(12, 22, 30),
	ToggleOff = Color3.fromRGB(72, 76, 86),
	Field = Color3.fromRGB(18, 20, 26),
	Danger = Color3.fromRGB(255, 118, 118),
	Line = Color3.fromRGB(255, 255, 255),
}

local FONT = Enum.Font.Gotham
local FONT_MED = Enum.Font.GothamMedium
local FONT_BOLD = Enum.Font.GothamBold

local function tween(inst, info, props)
	local ok, anim = pcall(function()
		return TweenService:Create(inst, info, props)
	end)
	if ok and anim then
		anim:Play()
	end
	return anim
end

local function guiParent()
	local ok, parent = pcall(function()
		return gethui()
	end)
	if ok and typeof(parent) == "Instance" then
		return parent
	end
	local core = game:GetService("CoreGui")
	if core then
		return core
	end
	return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function corner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
	return c
end

local function stroke(parent, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color or Theme.Line
	s.Thickness = thickness or 1
	s.Transparency = transparency or 0.86
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function pad(parent, left, right, top, bottom)
	local p = Instance.new("UIPadding")
	p.PaddingLeft = UDim.new(0, left or 0)
	p.PaddingRight = UDim.new(0, right or left or 0)
	p.PaddingTop = UDim.new(0, top or 0)
	p.PaddingBottom = UDim.new(0, bottom or top or 0)
	p.Parent = parent
	return p
end

local function list(parent, padding)
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, padding or 8)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = parent
	return l
end

local function label(parent, text, size, font, color)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Font = font or FONT
	t.TextSize = size or 14
	t.TextColor3 = color or Theme.Text
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextYAlignment = Enum.TextYAlignment.Center
	t.Text = tostring(text or "")
	t.Parent = parent
	return t
end

local function shade(t, amount)
	t.TextStrokeColor3 = Color3.new(0, 0, 0)
	t.TextStrokeTransparency = amount or 0.55
end

local function canUseFiles()
	return type(isfile) == "function" and type(readfile) == "function" and type(writefile) == "function"
end

local SolarUI = {}
SolarUI.__index = SolarUI

function SolarUI.new()
	return setmetatable({
		windows = {},
	}, SolarUI)
end

function SolarUI:CreateWindow(options)
	options = options or {}
	local config = options.configuration or {}
	local folder = config.customFolder or "SolarUI"
	local fileName = (config.fileName or "config") .. ".json"
	local configPath = folder .. "/" .. fileName
	local flags = {}

	local function loadFlags()
		if config.autoLoad == false or not canUseFiles() then
			return
		end
		local ok, exists = pcall(isfile, configPath)
		if not ok or not exists then
			return
		end
		local okRead, raw = pcall(readfile, configPath)
		if not okRead or type(raw) ~= "string" or raw == "" then
			return
		end
		local okDecode, data = pcall(function()
			return HttpService:JSONDecode(raw)
		end)
		if okDecode and type(data) == "table" then
			flags = data
		end
	end

	local function saveFlags()
		if config.autoSave == false or not canUseFiles() then
			return
		end
		pcall(function()
			if type(makefolder) == "function" and isfolder and not isfolder(folder) then
				makefolder(folder)
			end
			writefile(configPath, HttpService:JSONEncode(flags))
		end)
	end

	loadFlags()

	local parent = guiParent()
	for _, child in ipairs(parent:GetChildren()) do
		if child.Name == "SolarUI" then
			child:Destroy()
		end
	end

	local screen = Instance.new("ScreenGui")
	screen.Name = "SolarUI"
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	screen.DisplayOrder = 200
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.Parent = parent

	-- One shape. The picture, the tint, and the chrome are children of this
	-- group, so they clip to the same rounded edge.
	local window = Instance.new("CanvasGroup")
	window.Name = "Window"
	window.AnchorPoint = Vector2.new(0, 0)
	window.Size = UDim2.fromOffset(WIN_W, WIN_H)
	window.Position = UDim2.new(0.5, -WIN_W / 2, 0.5, -WIN_H / 2 + 18)
	window.BackgroundColor3 = Theme.Window
	window.BackgroundTransparency = 1
	window.BorderSizePixel = 0
	window.GroupTransparency = 1
	window.ZIndex = 2
	window.Parent = screen
	corner(window, 16)
	local windowStroke = stroke(window, Theme.Line, 1, 0.78)

	local backgroundImage = Instance.new("ImageLabel")
	backgroundImage.Name = "Background"
	backgroundImage.Size = UDim2.fromOffset(WIN_W, WIN_H)
	backgroundImage.Position = UDim2.fromOffset(0, 0)
	backgroundImage.BackgroundTransparency = 1
	backgroundImage.BorderSizePixel = 0
	backgroundImage.ScaleType = Enum.ScaleType.Crop
	backgroundImage.Image = ""
	backgroundImage.Visible = false
	backgroundImage.ZIndex = 1
	backgroundImage.Parent = window

	local tint = Instance.new("Frame")
	tint.Name = "Tint"
	tint.Size = UDim2.fromOffset(WIN_W, WIN_H)
	tint.Position = UDim2.fromOffset(0, 0)
	tint.BackgroundColor3 = Color3.fromRGB(8, 12, 18)
	tint.BackgroundTransparency = 1
	tint.BorderSizePixel = 0
	tint.ZIndex = 2
	tint.Parent = window

	local glassOn = false
	local panels = {}
	local function markPanel(inst, amount)
		inst:SetAttribute("SolarPanel", true)
		inst:SetAttribute("Glass", amount or 0.24)
		table.insert(panels, inst)
		if glassOn then
			inst.BackgroundTransparency = inst:GetAttribute("Glass")
		end
		return inst
	end

	local function applyGlass(on)
		glassOn = on and true or false
		window.BackgroundTransparency = glassOn and 1 or 0
		for _, inst in ipairs(panels) do
			if inst.Parent then
				inst.BackgroundTransparency = glassOn and (inst:GetAttribute("Glass") or 0.24) or 0
			end
		end
	end

	local function resolveImage(source)
		if source == nil or source == false or source == "" then
			return ""
		end
		if type(source) == "number" then
			return "rbxassetid://" .. tostring(source)
		end
		local text = tostring(source)
		if text:match("^rbxasset") then
			return text
		end
		if text:match("^https?://") then
			local requestFn = (type(request) == "function" and request)
				or (type(http_request) == "function" and http_request)
				or (syn and type(syn.request) == "function" and syn.request)
				or (http and type(http.request) == "function" and http.request)
			if requestFn and type(getcustomasset) == "function" and type(writefile) == "function" then
				local ok, response = pcall(requestFn, { Url = text, Method = "GET" })
				local body = ok and type(response) == "table" and (response.Body or response.body)
				if type(body) == "string" and #body > 32 then
					local ext = text:match("%.(%a+)[%?#]?$") or "png"
					if ext ~= "png" and ext ~= "jpg" and ext ~= "jpeg" and ext ~= "webp" then
						ext = "png"
					end
					local path = "SolarUI/background." .. ext
					pcall(function()
						if type(makefolder) == "function" then
							makefolder("SolarUI")
						end
						writefile(path, body)
					end)
					local okAsset, asset = pcall(getcustomasset, path)
					if okAsset and type(asset) == "string" and asset ~= "" then
						return asset
					end
				end
			end
			return text
		end
		if type(getcustomasset) == "function" then
			local okAsset, asset = pcall(getcustomasset, text)
			if okAsset and type(asset) == "string" and asset ~= "" then
				return asset
			end
		end
		return text
	end

	local titleBar = Instance.new("Frame")
	titleBar.Name = "TitleBar"
	titleBar.Size = UDim2.new(1, 0, 0, TITLE_H)
	titleBar.BackgroundTransparency = 1
	titleBar.BorderSizePixel = 0
	titleBar.Active = true
	titleBar.ZIndex = 6
	titleBar.Parent = window

	local titleText = label(titleBar, options.name or "Solar", 18, FONT_BOLD, Theme.Text)
	titleText.Position = UDim2.fromOffset(20, 8)
	titleText.Size = UDim2.new(1, -150, 0, 22)
	titleText.ZIndex = 7
	shade(titleText, 0.45)

	if options.subtitle and options.subtitle ~= "" then
		local sub = label(titleBar, options.subtitle, 12, FONT, Theme.SubText)
		sub.Position = UDim2.fromOffset(20, 30)
		sub.Size = UDim2.new(1, -150, 0, 16)
		sub.ZIndex = 7
		shade(sub, 0.5)
	else
		titleText.Position = UDim2.fromOffset(20, 0)
		titleText.Size = UDim2.new(1, -150, 1, 0)
	end

	local function chromeButton(text, order)
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(28, 28)
		b.Position = UDim2.new(1, -14 - order * 32, 0.5, -14)
		b.BackgroundColor3 = Theme.Line
		b.BackgroundTransparency = 1
		b.Font = FONT
		b.TextSize = 16
		b.TextColor3 = Theme.SubText
		b.Text = text
		b.AutoButtonColor = false
		b.ZIndex = 8
		b.Parent = titleBar
		corner(b, 8)
		shade(b, 0.55)
		b.MouseEnter:Connect(function()
			tween(b, QUICK, { BackgroundTransparency = 0.86, TextColor3 = Theme.Text })
		end)
		b.MouseLeave:Connect(function()
			tween(b, QUICK, { BackgroundTransparency = 1, TextColor3 = Theme.SubText })
		end)
		return b
	end

	local closeButton = chromeButton("×", 1)
	local minButton = chromeButton("–", 2)

	local body = Instance.new("Frame")
	body.Name = "Body"
	body.Position = UDim2.fromOffset(0, TITLE_H)
	body.Size = UDim2.new(1, 0, 1, -TITLE_H)
	body.BackgroundTransparency = 1
	body.ClipsDescendants = true
	body.ZIndex = 4
	body.Parent = window

	local hLine = Instance.new("Frame")
	hLine.Size = UDim2.new(1, 0, 0, 1)
	hLine.BackgroundColor3 = Theme.Line
	hLine.BackgroundTransparency = 0.86
	hLine.BorderSizePixel = 0
	hLine.ZIndex = 7
	hLine.Parent = body

	local vLine = Instance.new("Frame")
	vLine.Size = UDim2.new(0, 1, 1, 0)
	vLine.Position = UDim2.fromOffset(SIDE_W, 0)
	vLine.BackgroundColor3 = Theme.Line
	vLine.BackgroundTransparency = 0.86
	vLine.BorderSizePixel = 0
	vLine.ZIndex = 7
	vLine.Parent = body

	local sidebar = Instance.new("Frame")
	sidebar.Name = "Sidebar"
	sidebar.BackgroundTransparency = 1
	sidebar.Size = UDim2.new(0, SIDE_W, 1, 0)
	sidebar.ZIndex = 5
	sidebar.Parent = body

	local search = Instance.new("TextBox")
	search.Name = "Search"
	search.Size = UDim2.new(1, -24, 0, 32)
	search.Position = UDim2.fromOffset(12, 12)
	search.BackgroundColor3 = Theme.Field
	search.BackgroundTransparency = 0.15
	search.Text = ""
	search.PlaceholderText = "Search"
	search.PlaceholderColor3 = Theme.Muted
	search.TextColor3 = Theme.Text
	search.Font = FONT
	search.TextSize = 13
	search.ClearTextOnFocus = false
	search.TextXAlignment = Enum.TextXAlignment.Left
	search.ZIndex = 6
	search.Parent = sidebar
	corner(search, 8)
	pad(search, 10, 10, 0, 0)
	local searchStroke = stroke(search, Theme.Line, 1, 0.86)
	search.Focused:Connect(function()
		tween(searchStroke, QUICK, { Color = Theme.Accent, Transparency = 0.35 })
	end)
	search.FocusLost:Connect(function()
		tween(searchStroke, QUICK, { Color = Theme.Line, Transparency = 0.86 })
	end)

	local sideList = Instance.new("Frame")
	sideList.BackgroundTransparency = 1
	sideList.Position = UDim2.fromOffset(8, 52)
	sideList.Size = UDim2.new(1, -16, 1, -64)
	sideList.ZIndex = 5
	sideList.Parent = sidebar
	list(sideList, 4)

	local indicator = Instance.new("Frame")
	indicator.Name = "Indicator"
	indicator.Size = UDim2.fromOffset(SIDE_W - 16, 36)
	indicator.BackgroundColor3 = Theme.Accent
	indicator.BackgroundTransparency = 0.86
	indicator.BorderSizePixel = 0
	indicator.Visible = false
	indicator.ZIndex = 3
	indicator.Parent = sidebar
	corner(indicator, 8)
	local indicatorBar = Instance.new("Frame")
	indicatorBar.Size = UDim2.new(0, 3, 1, -14)
	indicatorBar.Position = UDim2.fromOffset(0, 7)
	indicatorBar.BackgroundColor3 = Theme.Accent
	indicatorBar.BorderSizePixel = 0
	indicatorBar.ZIndex = 4
	indicatorBar.Parent = indicator
	corner(indicatorBar, 2)

	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Position = UDim2.fromOffset(SIDE_W, 0)
	content.Size = UDim2.new(1, -SIDE_W, 1, 0)
	content.BackgroundTransparency = 1
	content.ClipsDescendants = true
	content.ZIndex = 5
	content.Parent = body

	local homePos = UDim2.new(0.5, -WIN_W / 2, 0.5, -WIN_H / 2)
	local dragging = false
	local dragStart, startPos
	titleBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = window.Position
		end
	end)
	titleBar.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
			homePos = window.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if not dragging then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		local delta = input.Position - dragStart
		window.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end)

	local minimized = false
	local shown = true
	minButton.MouseButton1Click:Connect(function()
		minimized = not minimized
		if minimized then
			tween(window, SMOOTH, { Size = UDim2.fromOffset(WIN_W, TITLE_H) })
			task.delay(0.16, function()
				if minimized then
					body.Visible = false
				end
			end)
		else
			body.Visible = true
			tween(window, SMOOTH, { Size = UDim2.fromOffset(WIN_W, WIN_H) })
		end
	end)

	local notifyHolder = Instance.new("Frame")
	notifyHolder.Name = "Notices"
	notifyHolder.Size = UDim2.fromScale(1, 1)
	notifyHolder.BackgroundTransparency = 1
	notifyHolder.ZIndex = 30
	notifyHolder.Parent = screen

	local api = {}
	local tabs = {}
	local selected
	local notices = {}
	local popups = {}

	local function closePopups(except)
		for _, popup in ipairs(popups) do
			if popup ~= except and popup.Visible then
				popup:SetAttribute("Open", false)
				tween(popup, QUICK, { GroupTransparency = 1 })
				task.delay(0.18, function()
					if popup:GetAttribute("Open") ~= true then
						popup.Visible = false
					end
				end)
			end
		end
	end

	local function placeIndicator(button, instant)
		local function step(tries)
			if not button.Parent then
				return
			end
			if button.AbsoluteSize.Y < 1 and tries > 0 then
				task.delay(0.05, function()
					step(tries - 1)
				end)
				return
			end
			local y = button.AbsolutePosition.Y - sidebar.AbsolutePosition.Y
			local goal = UDim2.fromOffset(8, y)
			indicator.Visible = true
			if instant then
				indicator.Position = goal
			else
				tween(indicator, SMOOTH, { Position = goal })
			end
		end
		task.defer(function()
			step(6)
		end)
	end

	search:GetPropertyChangedSignal("Text"):Connect(function()
		local query = string.lower(search.Text)
		for _, tab in ipairs(tabs) do
			local name = string.lower(tab.label.Text)
			tab.button.Visible = query == "" or string.find(name, query, 1, true) ~= nil
		end
		task.defer(function()
			if selected and selected.button.Visible then
				placeIndicator(selected.button, false)
			end
		end)
	end)

	local function selectTab(tab)
		if selected == tab then
			return
		end
		local previous = selected
		selected = tab
		for _, other in ipairs(tabs) do
			local on = other == tab
			tween(other.label, QUICK, { TextColor3 = on and Theme.Text or Theme.SubText })
			other.label.Font = on and FONT_MED or FONT
		end
		placeIndicator(tab.button, previous == nil)
		closePopups(nil)

		if previous then
			local old = previous
			tween(old.wrap, SMOOTH, {
				Position = UDim2.fromOffset(-12, 12),
				GroupTransparency = 1,
			})
			task.delay(0.24, function()
				if selected ~= old and old.wrap.Parent then
					old.wrap.Visible = false
					old.wrap.Position = UDim2.fromOffset(16, 12)
				end
			end)
			tab.wrap.Visible = true
			tab.wrap.Position = UDim2.fromOffset(28, 12)
			tab.wrap.GroupTransparency = 1
			tween(tab.wrap, SMOOTH, {
				Position = UDim2.fromOffset(16, 12),
				GroupTransparency = 0,
			})
		else
			tab.wrap.Visible = true
			tab.wrap.Position = UDim2.fromOffset(16, 12)
			tab.wrap.GroupTransparency = 0
		end
	end

	function api:CreateTab(tabOptions)
		tabOptions = tabOptions or {}
		local button = Instance.new("TextButton")
		button.Name = tabOptions.name or "Tab"
		button.Size = UDim2.new(1, 0, 0, 36)
		button.BackgroundColor3 = Theme.Line
		button.BackgroundTransparency = 1
		button.BorderSizePixel = 0
		button.AutoButtonColor = false
		button.Text = ""
		button.ZIndex = 5
		button.Parent = sideList
		corner(button, 8)

		local tabLabel = label(button, tabOptions.name or "Tab", 14, FONT, Theme.SubText)
		tabLabel.Position = UDim2.fromOffset(12, 0)
		tabLabel.Size = UDim2.new(1, -20, 1, 0)
		tabLabel.ZIndex = 6
		shade(tabLabel, 0.55)

		button.MouseEnter:Connect(function()
			if selected and selected.button == button then
				return
			end
			tween(button, QUICK, { BackgroundTransparency = 0.9 })
		end)
		button.MouseLeave:Connect(function()
			tween(button, QUICK, { BackgroundTransparency = 1 })
		end)

		local wrap = Instance.new("CanvasGroup")
		wrap.Name = (tabOptions.name or "Page") .. "Wrap"
		wrap.Size = UDim2.new(1, -28, 1, -20)
		wrap.Position = UDim2.fromOffset(16, 12)
		wrap.BackgroundTransparency = 1
		wrap.GroupTransparency = 1
		wrap.Visible = false
		wrap.ZIndex = 5
		wrap.Parent = content

		local page = Instance.new("ScrollingFrame")
		page.Name = tabOptions.name or "Page"
		page.Size = UDim2.fromScale(1, 1)
		page.BackgroundTransparency = 1
		page.BorderSizePixel = 0
		page.ScrollBarThickness = 3
		page.ScrollBarImageColor3 = Theme.Line
		page.ScrollBarImageTransparency = 0.4
		page.CanvasSize = UDim2.new()
		page.AutomaticCanvasSize = Enum.AutomaticSize.Y
		page.Parent = wrap
		list(page, 8)
		pad(page, 2, 8, 2, 8)

		local heading = label(page, tabOptions.name or "Tab", 22, FONT_BOLD, Theme.Text)
		heading.Size = UDim2.new(1, 0, 0, 30)
		heading.LayoutOrder = 0
		heading.ZIndex = 6
		shade(heading, 0.45)

		local tab = {
			button = button,
			wrap = wrap,
			page = page,
			label = tabLabel,
		}
		table.insert(tabs, tab)
		button.MouseButton1Click:Connect(function()
			selectTab(tab)
		end)
		if not selected then
			selectTab(tab)
		end

		local order = 0
		local function nextOrder()
			order = order + 1
			return order
		end

		local function bindRowHover(row)
			row.MouseEnter:Connect(function()
				tween(row, QUICK, { BackgroundColor3 = Theme.RowHover })
			end)
			row.MouseLeave:Connect(function()
				tween(row, QUICK, { BackgroundColor3 = Theme.Row })
			end)
		end

		local tabApi = {}

		function tabApi:CreateSection(sectionOptions)
			sectionOptions = sectionOptions or {}
			local section = label(page, string.upper(sectionOptions.name or "Section"), 11, FONT_BOLD, Theme.Muted)
			section.Size = UDim2.new(1, 0, 0, 22)
			section.LayoutOrder = nextOrder()
			section.TextYAlignment = Enum.TextYAlignment.Bottom
			shade(section, 0.45)
			return section
		end

		function tabApi:CreateToggle(toggleOptions)
			toggleOptions = toggleOptions or {}
			local saved = toggleOptions.flag and flags[toggleOptions.flag]
			local value = if saved ~= nil then saved == true else toggleOptions.value == true

			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, 0, 0, toggleOptions.description and 58 or 46)
			row.BackgroundColor3 = Theme.Row
			row.BorderSizePixel = 0
			row.LayoutOrder = nextOrder()
			row.ZIndex = 5
			row.Parent = page
			corner(row, 10)
			stroke(row, Theme.Line, 1, 0.88)
			markPanel(row, 0.22)
			bindRowHover(row)

			local name = label(row, toggleOptions.name or "Toggle", 14, FONT_MED, Theme.Text)
			name.Position = UDim2.fromOffset(14, toggleOptions.description and 8 or 0)
			name.Size = UDim2.new(1, -78, 0, toggleOptions.description and 18 or 46)
			name.ZIndex = 6

			if toggleOptions.description then
				local desc = label(row, toggleOptions.description, 12, FONT, Theme.SubText)
				desc.Position = UDim2.fromOffset(14, 30)
				desc.Size = UDim2.new(1, -78, 0, 16)
				desc.TextTruncate = Enum.TextTruncate.AtEnd
				desc.ZIndex = 6
			end

			local switch = Instance.new("TextButton")
			switch.Size = UDim2.fromOffset(44, 24)
			switch.Position = UDim2.new(1, -58, 0.5, -12)
			switch.BackgroundColor3 = value and Theme.Accent or Theme.ToggleOff
			switch.Text = ""
			switch.AutoButtonColor = false
			switch.ZIndex = 6
			switch.Parent = row
			corner(switch, 12)

			local knob = Instance.new("Frame")
			knob.Size = UDim2.fromOffset(18, 18)
			knob.Position = value and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3)
			knob.BackgroundColor3 = value and Theme.AccentInk or Theme.Text
			knob.BorderSizePixel = 0
			knob.ZIndex = 7
			knob.Parent = switch
			corner(knob, 9)

			local toggle = { value = value }

			local function paint(animated)
				local info = animated and SMOOTH or QUICK
				local goalPos = toggle.value and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3)
				local goalColor = toggle.value and Theme.Accent or Theme.ToggleOff
				local knobColor = toggle.value and Theme.AccentInk or Theme.Text
				if animated then
					tween(switch, info, { BackgroundColor3 = goalColor })
					tween(knob, info, { Position = goalPos, BackgroundColor3 = knobColor, Size = UDim2.fromOffset(20, 18) })
					task.delay(0.12, function()
						if knob.Parent then
							tween(knob, QUICK, { Size = UDim2.fromOffset(18, 18) })
						end
					end)
				else
					switch.BackgroundColor3 = goalColor
					knob.Position = goalPos
					knob.BackgroundColor3 = knobColor
				end
			end

			function toggle:Set(newValue, skipCallback)
				toggle.value = newValue and true or false
				paint(true)
				if toggleOptions.flag then
					flags[toggleOptions.flag] = toggle.value
					saveFlags()
				end
				if skipCallback ~= true and toggleOptions.callback then
					toggleOptions.callback(toggle.value)
				end
			end

			switch.MouseButton1Click:Connect(function()
				toggle:Set(not toggle.value, false)
			end)
			return toggle
		end

		function tabApi:CreateButton(buttonOptions)
			buttonOptions = buttonOptions or {}
			local row = Instance.new("TextButton")
			row.Size = UDim2.new(1, 0, 0, buttonOptions.description and 58 or 46)
			row.BackgroundColor3 = Theme.Row
			row.BorderSizePixel = 0
			row.AutoButtonColor = false
			row.Text = ""
			row.LayoutOrder = nextOrder()
			row.ZIndex = 5
			row.Parent = page
			corner(row, 10)
			stroke(row, Theme.Line, 1, 0.88)
			markPanel(row, 0.22)
			bindRowHover(row)

			local name = label(row, buttonOptions.name or "Button", 14, FONT_MED, Theme.Text)
			name.Position = UDim2.fromOffset(14, buttonOptions.description and 8 or 0)
			name.Size = UDim2.new(1, -44, 0, buttonOptions.description and 18 or 46)
			name.ZIndex = 6

			if buttonOptions.description then
				local desc = label(row, buttonOptions.description, 12, FONT, Theme.SubText)
				desc.Position = UDim2.fromOffset(14, 30)
				desc.Size = UDim2.new(1, -44, 0, 16)
				desc.TextTruncate = Enum.TextTruncate.AtEnd
				desc.ZIndex = 6
			end

			local chevron = label(row, "›", 18, FONT_MED, Theme.SubText)
			chevron.Size = UDim2.fromOffset(16, 20)
			chevron.Position = UDim2.new(1, -28, 0.5, -10)
			chevron.TextXAlignment = Enum.TextXAlignment.Center
			chevron.ZIndex = 6

			row.MouseEnter:Connect(function()
				tween(chevron, QUICK, { Position = UDim2.new(1, -22, 0.5, -10), TextColor3 = Theme.Text })
			end)
			row.MouseLeave:Connect(function()
				tween(chevron, QUICK, { Position = UDim2.new(1, -28, 0.5, -10), TextColor3 = Theme.SubText })
			end)
			row.MouseButton1Click:Connect(function()
				tween(row, QUICK, { BackgroundColor3 = Theme.Accent })
				task.delay(0.08, function()
					if row.Parent then
						tween(row, QUICK, { BackgroundColor3 = Theme.RowHover })
					end
				end)
				if buttonOptions.callback then
					buttonOptions.callback()
				end
			end)
			return row
		end

		function tabApi:CreateText(textOptions)
			textOptions = textOptions or {}
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, 0, 0, 0)
			row.AutomaticSize = Enum.AutomaticSize.Y
			row.BackgroundColor3 = Theme.Row
			row.BorderSizePixel = 0
			row.LayoutOrder = nextOrder()
			row.ZIndex = 5
			row.Parent = page
			corner(row, 10)
			stroke(row, Theme.Line, 1, 0.88)
			markPanel(row, 0.22)
			pad(row, 14, 14, 10, 12)
			list(row, 4)

			local name = label(row, textOptions.name or "Status", 13, FONT_MED, Theme.Text)
			name.Size = UDim2.new(1, 0, 0, 16)
			name.ZIndex = 6

			local bodyText = label(row, textOptions.text or "", 12, FONT, Theme.SubText)
			bodyText.Size = UDim2.new(1, 0, 0, 0)
			bodyText.AutomaticSize = Enum.AutomaticSize.Y
			bodyText.TextWrapped = true
			bodyText.TextYAlignment = Enum.TextYAlignment.Top
			bodyText.ZIndex = 6

			local textApi = {}
			function textApi:Set(text)
				bodyText.Text = tostring(text or "")
			end
			return textApi
		end

		function tabApi:CreateDropdown(dropOptions)
			dropOptions = dropOptions or {}
			local saved = dropOptions.flag and flags[dropOptions.flag]
			local optionsList = dropOptions.options or {}
			local value = if saved ~= nil then saved else dropOptions.value

			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, 0, 0, dropOptions.description and 62 or 50)
			row.BackgroundColor3 = Theme.Row
			row.BorderSizePixel = 0
			row.LayoutOrder = nextOrder()
			row.ZIndex = 5
			row.Parent = page
			corner(row, 10)
			stroke(row, Theme.Line, 1, 0.88)
			markPanel(row, 0.22)
			bindRowHover(row)

			local name = label(row, dropOptions.name or "Dropdown", 14, FONT_MED, Theme.Text)
			name.Position = UDim2.fromOffset(14, dropOptions.description and 8 or 6)
			name.Size = UDim2.new(1, -188, 0, 18)
			name.ZIndex = 6

			if dropOptions.description then
				local desc = label(row, dropOptions.description, 12, FONT, Theme.SubText)
				desc.Position = UDim2.fromOffset(14, 30)
				desc.Size = UDim2.new(0.52, 0, 0, 16)
				desc.TextTruncate = Enum.TextTruncate.AtEnd
				desc.ZIndex = 6
			end

			local field = Instance.new("TextButton")
			field.Size = UDim2.fromOffset(156, 30)
			field.Position = UDim2.new(1, -170, 0.5, -15)
			field.BackgroundColor3 = Theme.Field
			field.BackgroundTransparency = 0
			field.Text = ""
			field.AutoButtonColor = false
			field.ZIndex = 6
			field.Parent = row
			corner(field, 8)
			stroke(field, Theme.Line, 1, 0.8)

			local fieldText = label(field, dropOptions.placeholder or "Select", 13, FONT, Theme.SubText)
			fieldText.Size = UDim2.new(1, -28, 1, 0)
			fieldText.Position = UDim2.fromOffset(10, 0)
			fieldText.TextTruncate = Enum.TextTruncate.AtEnd
			fieldText.ZIndex = 7

			local caret = label(field, "▾", 12, FONT, Theme.SubText)
			caret.Size = UDim2.fromOffset(16, 30)
			caret.Position = UDim2.new(1, -20, 0, 0)
			caret.TextXAlignment = Enum.TextXAlignment.Center
			caret.ZIndex = 7

			local popup = Instance.new("CanvasGroup")
			popup.Visible = false
			popup.Size = UDim2.fromOffset(220, 8)
			popup.BackgroundColor3 = Theme.Window
			popup.BackgroundTransparency = 0
			popup.BorderSizePixel = 0
			popup.GroupTransparency = 1
			popup.ZIndex = 50
			popup.Parent = screen
			corner(popup, 10)
			stroke(popup, Theme.Line, 1, 0.78)
			table.insert(popups, popup)

			local popupSearch = Instance.new("TextBox")
			popupSearch.Size = UDim2.new(1, -12, 0, 28)
			popupSearch.Position = UDim2.fromOffset(6, 6)
			popupSearch.BackgroundColor3 = Theme.Field
			popupSearch.Text = ""
			popupSearch.PlaceholderText = "Search"
			popupSearch.PlaceholderColor3 = Theme.Muted
			popupSearch.TextColor3 = Theme.Text
			popupSearch.Font = FONT
			popupSearch.TextSize = 13
			popupSearch.ClearTextOnFocus = false
			popupSearch.ZIndex = 51
			popupSearch.Parent = popup
			corner(popupSearch, 6)
			pad(popupSearch, 8, 8, 0, 0)

			local listFrame = Instance.new("ScrollingFrame")
			listFrame.Position = UDim2.fromOffset(6, 40)
			listFrame.Size = UDim2.new(1, -12, 1, -46)
			listFrame.BackgroundTransparency = 1
			listFrame.BorderSizePixel = 0
			listFrame.ScrollBarThickness = 3
			listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
			listFrame.CanvasSize = UDim2.new()
			listFrame.ZIndex = 51
			listFrame.Parent = popup
			list(listFrame, 2)

			local dropdown = {
				value = value,
				options = optionsList,
			}

			local function displayText()
				if dropdown.value == nil or dropdown.value == "" then
					return dropOptions.placeholder or "Select"
				end
				return tostring(dropdown.value)
			end

			local function paintField()
				fieldText.Text = displayText()
				fieldText.TextColor3 = (dropdown.value == nil or dropdown.value == "") and Theme.SubText or Theme.Text
			end

			local function rebuild()
				for _, child in ipairs(listFrame:GetChildren()) do
					if child:IsA("TextButton") then
						child:Destroy()
					end
				end
				local query = string.lower(popupSearch.Text)
				local shownCount = 0
				for _, option in ipairs(dropdown.options) do
					local text = tostring(option)
					if query == "" or string.find(string.lower(text), query, 1, true) then
						shownCount = shownCount + 1
						local picked = text == tostring(dropdown.value or "")
						local item = Instance.new("TextButton")
						item.Size = UDim2.new(1, 0, 0, 28)
						item.BackgroundColor3 = picked and Theme.Accent or Theme.Window
						item.BackgroundTransparency = picked and 0.82 or 0
						item.Text = text
						item.Font = FONT
						item.TextSize = 13
						item.TextColor3 = Theme.Text
						item.TextXAlignment = Enum.TextXAlignment.Left
						item.AutoButtonColor = false
						item.ZIndex = 52
						item.Parent = listFrame
						corner(item, 6)
						pad(item, 8, 8, 0, 0)
						item.MouseEnter:Connect(function()
							if not picked then
								tween(item, QUICK, { BackgroundColor3 = Theme.RowHover, BackgroundTransparency = 0 })
							end
						end)
						item.MouseLeave:Connect(function()
							if not picked then
								tween(item, QUICK, { BackgroundColor3 = Theme.Window, BackgroundTransparency = 0 })
							end
						end)
						item.MouseButton1Click:Connect(function()
							dropdown:Set(text, false)
							popup:SetAttribute("Open", false)
							tween(caret, QUICK, { Rotation = 0 })
							tween(popup, QUICK, { GroupTransparency = 1 })
							task.delay(0.16, function()
								if popup:GetAttribute("Open") ~= true then
									popup.Visible = false
								end
							end)
						end)
					end
				end
				popup:SetAttribute("TargetHeight", math.clamp(52 + shownCount * 30, 88, 248))
			end

			function dropdown:Refresh(newOptions)
				dropdown.options = newOptions or {}
				rebuild()
				paintField()
			end

			function dropdown:Set(newValue, skipCallback)
				if type(newValue) == "table" then
					newValue = newValue[1]
				end
				dropdown.value = newValue
				paintField()
				if dropOptions.flag then
					flags[dropOptions.flag] = dropdown.value
					saveFlags()
				end
				if skipCallback ~= true and dropOptions.callback then
					dropOptions.callback(dropdown.value)
				end
			end

			local function showPopup()
				rebuild()
				local height = popup:GetAttribute("TargetHeight") or 160
				local abs = field.AbsolutePosition
				local size = field.AbsoluteSize
				local camera = workspace.CurrentCamera
				local vp = camera and camera.ViewportSize or Vector2.new(1280, 720)
				local x = math.clamp(abs.X + size.X - 220, 8, math.max(8, vp.X - 228))
				local y = abs.Y + size.Y + 6
				if y + height > vp.Y - 8 then
					y = math.max(8, abs.Y - height - 6)
				end
				closePopups(popup)
				popup.Position = UDim2.fromOffset(x, y)
				popup.Size = UDim2.fromOffset(220, 12)
				popup.GroupTransparency = 1
				popup.Visible = true
				popup:SetAttribute("Open", true)
				tween(caret, QUICK, { Rotation = 180 })
				tween(popup, SMOOTH, {
					GroupTransparency = 0,
					Size = UDim2.fromOffset(220, height),
				})
			end

			field.MouseButton1Click:Connect(function()
				if popup.Visible and popup:GetAttribute("Open") == true then
					popup:SetAttribute("Open", false)
					tween(caret, QUICK, { Rotation = 0 })
					tween(popup, QUICK, { GroupTransparency = 1, Size = UDim2.fromOffset(220, 12) })
					task.delay(0.16, function()
						if popup:GetAttribute("Open") ~= true then
							popup.Visible = false
						end
					end)
				else
					showPopup()
				end
			end)
			popupSearch:GetPropertyChangedSignal("Text"):Connect(function()
				rebuild()
				if popup.Visible then
					local height = popup:GetAttribute("TargetHeight") or 160
					tween(popup, QUICK, { Size = UDim2.fromOffset(220, height) })
				end
			end)
			page:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
				if popup.Visible then
					popup:SetAttribute("Open", false)
					popup.Visible = false
					caret.Rotation = 0
				end
			end)
			UserInputService.InputBegan:Connect(function(input)
				if popup:GetAttribute("Open") ~= true then
					return
				end
				if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
					return
				end
				local p = input.Position
				local function inside(gui)
					local abs = gui.AbsolutePosition
					local size = gui.AbsoluteSize
					return p.X >= abs.X and p.X <= abs.X + size.X and p.Y >= abs.Y and p.Y <= abs.Y + size.Y
				end
				if inside(popup) or inside(field) then
					return
				end
				popup:SetAttribute("Open", false)
				tween(caret, QUICK, { Rotation = 0 })
				tween(popup, QUICK, { GroupTransparency = 1 })
				task.delay(0.16, function()
					if popup:GetAttribute("Open") ~= true then
						popup.Visible = false
					end
				end)
			end)

			paintField()
			return dropdown
		end

		function tabApi:CreateInput(inputOptions)
			inputOptions = inputOptions or {}
			local saved = inputOptions.flag and flags[inputOptions.flag]
			local value = if type(saved) == "string" then saved else tostring(inputOptions.value or "")

			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, 0, 0, inputOptions.description and 78 or 58)
			row.BackgroundColor3 = Theme.Row
			row.BorderSizePixel = 0
			row.LayoutOrder = nextOrder()
			row.ZIndex = 5
			row.Parent = page
			corner(row, 10)
			stroke(row, Theme.Line, 1, 0.88)
			markPanel(row, 0.22)

			local name = label(row, inputOptions.name or "Input", 14, FONT_MED, Theme.Text)
			name.Position = UDim2.fromOffset(14, 8)
			name.Size = UDim2.new(1, -28, 0, 16)
			name.ZIndex = 6

			local y = 30
			if inputOptions.description then
				local desc = label(row, inputOptions.description, 12, FONT, Theme.SubText)
				desc.Position = UDim2.fromOffset(14, 26)
				desc.Size = UDim2.new(1, -28, 0, 14)
				desc.TextTruncate = Enum.TextTruncate.AtEnd
				desc.ZIndex = 6
				y = 44
			end

			local box = Instance.new("TextBox")
			box.Size = UDim2.new(1, -28, 0, 28)
			box.Position = UDim2.fromOffset(14, y)
			box.BackgroundColor3 = Theme.Field
			box.BackgroundTransparency = 0
			box.Text = value
			box.PlaceholderText = inputOptions.placeholder or ""
			box.PlaceholderColor3 = Theme.Muted
			box.TextColor3 = Theme.Text
			box.Font = FONT
			box.TextSize = 13
			box.ClearTextOnFocus = false
			box.TextXAlignment = Enum.TextXAlignment.Left
			box.ZIndex = 6
			box.Parent = row
			corner(box, 8)
			local boxStroke = stroke(box, Theme.Line, 1, 0.8)
			pad(box, 8, 8, 0, 0)
			box.Focused:Connect(function()
				tween(boxStroke, QUICK, { Color = Theme.Accent, Transparency = 0.35 })
			end)
			box.FocusLost:Connect(function()
				tween(boxStroke, QUICK, { Color = Theme.Line, Transparency = 0.8 })
			end)

			local input = { value = value }
			local errorText = label(row, "", 11, FONT, Theme.Danger)
			errorText.Position = UDim2.fromOffset(14, y + 28)
			errorText.Size = UDim2.new(1, -28, 0, 12)
			errorText.ZIndex = 6

			local function commit()
				local text = box.Text
				if inputOptions.validate then
					local ok, err = inputOptions.validate(text)
					if ok == false then
						errorText.Text = tostring(err or "Invalid")
						box.Text = input.value
						tween(boxStroke, QUICK, { Color = Theme.Danger, Transparency = 0.2 })
						return
					end
				end
				errorText.Text = ""
				input.value = text
				if inputOptions.flag then
					flags[inputOptions.flag] = input.value
					saveFlags()
				end
				if inputOptions.callback then
					inputOptions.callback(input.value)
				end
			end

			box.FocusLost:Connect(function()
				commit()
			end)
			return input
		end

		return tabApi
	end

	function api:SetBackground(source, tintColor, panelTransparency)
		local image = resolveImage(source)
		backgroundImage.Image = image
		backgroundImage.Visible = image ~= ""
		if typeof(tintColor) == "Color3" then
			tint.BackgroundColor3 = tintColor
		end
		tint.BackgroundTransparency = image == "" and 1 or 0.5
		if type(panelTransparency) == "number" then
			for _, inst in ipairs(panels) do
				inst:SetAttribute("Glass", panelTransparency)
			end
		end
		applyGlass(image ~= "")
		return image ~= ""
	end

	if options.background or options.backgroundImage then
		api:SetBackground(options.background or options.backgroundImage, options.tint, options.panelTransparency)
	end

	local function setShown(on)
		shown = on and true or false
		if shown then
			screen.Enabled = true
			window.Position = homePos + UDim2.fromOffset(0, 16)
			window.GroupTransparency = 1
			tween(window, OPEN, { Position = homePos, GroupTransparency = 0 })
			tween(windowStroke, OPEN, { Transparency = 0.78 })
		else
			tween(window, QUICK, {
				Position = homePos + UDim2.fromOffset(0, 12),
				GroupTransparency = 1,
			})
			tween(windowStroke, QUICK, { Transparency = 1 })
			task.delay(0.2, function()
				if not shown then
					screen.Enabled = false
					window.Position = homePos
				end
			end)
		end
	end

	closeButton.MouseButton1Click:Connect(function()
		setShown(not shown)
	end)

	task.defer(function()
		tween(window, OPEN, { Position = homePos, GroupTransparency = 0 })
	end)

	local function relayoutNotices()
		local y = 16
		for _, card in ipairs(notices) do
			if card.Parent then
				local target = UDim2.new(1, -16, 0, y)
				if card:GetAttribute("Settled") then
					tween(card, SMOOTH, { Position = target })
				end
				y = y + math.max(card.AbsoluteSize.Y, 52) + 10
			end
		end
	end

	function api:Notify(notice)
		notice = notice or {}
		local card = Instance.new("CanvasGroup")
		card.Size = UDim2.fromOffset(300, 0)
		card.AutomaticSize = Enum.AutomaticSize.Y
		card.BackgroundColor3 = Color3.fromRGB(14, 16, 20)
		card.BackgroundTransparency = 0.06
		card.AnchorPoint = Vector2.new(1, 0)
		card.Position = UDim2.new(1, 28, 0, 16)
		card.GroupTransparency = 1
		card.ZIndex = 31
		card.Parent = notifyHolder
		corner(card, 10)
		stroke(card, Theme.Accent, 1, 0.45)

		local inner = Instance.new("Frame")
		inner.BackgroundTransparency = 1
		inner.Size = UDim2.new(1, 0, 0, 0)
		inner.AutomaticSize = Enum.AutomaticSize.Y
		inner.Parent = card
		pad(inner, 14, 14, 12, 12)
		list(inner, 4)

		local title = label(inner, notice.title or "Solar", 14, FONT_BOLD, Theme.Text)
		title.Size = UDim2.new(1, 0, 0, 16)
		local bodyText = label(inner, notice.content or "", 13, FONT, Theme.SubText)
		bodyText.Size = UDim2.new(1, 0, 0, 0)
		bodyText.AutomaticSize = Enum.AutomaticSize.Y
		bodyText.TextWrapped = true
		bodyText.TextYAlignment = Enum.TextYAlignment.Top

		local track = Instance.new("Frame")
		track.Size = UDim2.new(1, 0, 0, 2)
		track.BackgroundColor3 = Theme.Line
		track.BackgroundTransparency = 0.86
		track.BorderSizePixel = 0
		track.Parent = inner
		corner(track, 1)
		local fill = Instance.new("Frame")
		fill.Size = UDim2.fromScale(1, 1)
		fill.BackgroundColor3 = Theme.Accent
		fill.BorderSizePixel = 0
		fill.Parent = track
		corner(fill, 1)

		table.insert(notices, card)
		local duration = tonumber(notice.duration) or 3
		local timer = TweenInfo.new(duration, Enum.EasingStyle.Linear)

		task.defer(function()
			local y = 16
			for _, other in ipairs(notices) do
				if other == card then
					break
				end
				y = y + math.max(other.AbsoluteSize.Y, 52) + 10
			end
			card.Position = UDim2.new(1, 28, 0, y)
			tween(card, OPEN, { Position = UDim2.new(1, -16, 0, y), GroupTransparency = 0 })
			card:SetAttribute("Settled", true)
			tween(fill, timer, { Size = UDim2.new(0, 0, 1, 0) })
			task.delay(0.05, relayoutNotices)
		end)

		task.delay(duration, function()
			if not card.Parent then
				return
			end
			card:SetAttribute("Settled", false)
			tween(card, QUICK, {
				Position = UDim2.new(1, 32, 0, card.Position.Y.Offset),
				GroupTransparency = 1,
			})
			task.delay(0.2, function()
				local index = table.find(notices, card)
				if index then
					table.remove(notices, index)
				end
				if card.Parent then
					card:Destroy()
				end
				relayoutNotices()
			end)
		end)
		return card
	end

	return api
end

return SolarUI.new()
