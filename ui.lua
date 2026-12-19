-- Solar UI. Fluent layout, solid panels, no acrylic blur.
-- API matches the Rayfield calls solar.lua already makes.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local Theme = {
	Window = Color3.fromRGB(16, 18, 22),
	Sidebar = Color3.fromRGB(10, 12, 16),
	TitleBar = Color3.fromRGB(12, 14, 18),
	Row = Color3.fromRGB(8, 10, 14),
	RowHover = Color3.fromRGB(18, 22, 28),
	Stroke = Color3.fromRGB(255, 255, 255),
	Text = Color3.fromRGB(248, 248, 250),
	SubText = Color3.fromRGB(196, 200, 208),
	Muted = Color3.fromRGB(154, 160, 170),
	Accent = Color3.fromRGB(96, 205, 255),
	AccentInk = Color3.fromRGB(16, 24, 32),
	ToggleOff = Color3.fromRGB(78, 78, 86),
	Field = Color3.fromRGB(26, 26, 30),
	Danger = Color3.fromRGB(255, 110, 110),
}

local FONT = Enum.Font.Gotham
local FONT_MED = Enum.Font.GothamMedium
local FONT_BOLD = Enum.Font.GothamBold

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
	s.Color = color or Color3.fromRGB(255, 255, 255)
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

	local screen = Instance.new("ScreenGui")
	screen.Name = "SolarUI"
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	screen.DisplayOrder = 200
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.Parent = guiParent()

	local window = Instance.new("Frame")
	window.Name = "Window"
	window.Size = UDim2.fromOffset(760, 500)
	window.Position = UDim2.new(0.5, -380, 0.5, -250)
	window.BackgroundColor3 = Theme.Window
	window.BorderSizePixel = 0
	window.Active = true
	window.ClipsDescendants = true
	window.Parent = screen
	corner(window, 14)
	stroke(window, Theme.Accent, 1, 0.72)

	local shadow = Instance.new("Frame")
	shadow.Name = "Shadow"
	shadow.Size = UDim2.fromOffset(784, 520)
	shadow.Position = UDim2.new(0.5, -388, 0.5, -246)
	shadow.BackgroundColor3 = Color3.new(0, 0, 0)
	shadow.BackgroundTransparency = 0.45
	shadow.BorderSizePixel = 0
	shadow.ZIndex = 0
	shadow.Parent = screen
	corner(shadow, 18)

	local backgroundImage = Instance.new("ImageLabel")
	backgroundImage.Name = "Background"
	backgroundImage.Size = UDim2.fromScale(1, 1)
	backgroundImage.BackgroundTransparency = 1
	backgroundImage.BorderSizePixel = 0
	backgroundImage.ScaleType = Enum.ScaleType.Crop
	backgroundImage.Image = ""
	backgroundImage.Visible = false
	backgroundImage.ZIndex = 0
	backgroundImage.Parent = window

	local tint = Instance.new("Frame")
	tint.Name = "Tint"
	tint.Size = UDim2.fromScale(1, 1)
	tint.BackgroundColor3 = Color3.fromRGB(12, 18, 24)
	tint.BackgroundTransparency = 1
	tint.BorderSizePixel = 0
	tint.ZIndex = 1
	tint.Parent = window

	local glassOn = false
	local panels = {}
	local function markPanel(inst, amount)
		inst:SetAttribute("SolarPanel", true)
		inst:SetAttribute("Glass", amount or 0.38)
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
				inst.BackgroundTransparency = glassOn and (inst:GetAttribute("Glass") or 0.38) or 0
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
	titleBar.Size = UDim2.new(1, 0, 0, 58)
	titleBar.BackgroundColor3 = Theme.TitleBar
	titleBar.BorderSizePixel = 0
	titleBar.Active = true
	titleBar.ZIndex = 4
	titleBar.Parent = window
	markPanel(titleBar, 0.42)

	local titleText = label(titleBar, options.name or "Solar", 18, FONT_BOLD, Theme.Text)
	titleText.Position = UDim2.fromOffset(20, 8)
	titleText.Size = UDim2.new(1, -130, 0, 22)
	titleText.ZIndex = 5

	if options.subtitle and options.subtitle ~= "" then
		local sub = label(titleBar, options.subtitle, 12, FONT, Theme.SubText)
		sub.Position = UDim2.fromOffset(20, 30)
		sub.Size = UDim2.new(1, -130, 0, 16)
		sub.ZIndex = 5
	else
		titleText.Position = UDim2.fromOffset(18, 0)
		titleText.Size = UDim2.new(1, -130, 1, 0)
	end

	local function chromeButton(text, order)
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(28, 28)
		b.Position = UDim2.new(1, -14 - order * 30, 0.5, -14)
		b.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		b.BackgroundTransparency = 1
		b.Font = FONT
		b.TextSize = 16
		b.TextColor3 = Theme.SubText
		b.Text = text
		b.AutoButtonColor = false
		b.ZIndex = 6
		b.Parent = titleBar
		corner(b, 6)
		b.MouseEnter:Connect(function()
			b.TextColor3 = Theme.Text
			b.BackgroundTransparency = 0.88
		end)
		b.MouseLeave:Connect(function()
			b.TextColor3 = Theme.SubText
			b.BackgroundTransparency = 1
		end)
		return b
	end

	local closeButton = chromeButton("×", 1)
	local minButton = chromeButton("–", 2)

	local body = Instance.new("Frame")
	body.Name = "Body"
	body.Position = UDim2.fromOffset(0, 58)
	body.Size = UDim2.new(1, 0, 1, -58)
	body.BackgroundTransparency = 1
	body.ZIndex = 3
	body.Parent = window

	local sidebar = Instance.new("Frame")
	sidebar.Name = "Sidebar"
	sidebar.Size = UDim2.new(0, 176, 1, 0)
	sidebar.BackgroundColor3 = Theme.Sidebar
	sidebar.BorderSizePixel = 0
	sidebar.ZIndex = 4
	sidebar.Parent = body
	markPanel(sidebar, 0.48)

	local divider = Instance.new("Frame")
	divider.Size = UDim2.new(0, 1, 1, 0)
	divider.Position = UDim2.new(1, -1, 0, 0)
	divider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	divider.BackgroundTransparency = 0.88
	divider.BorderSizePixel = 0
	divider.ZIndex = 5
	divider.Parent = sidebar

	local sideList = Instance.new("Frame")
	sideList.BackgroundTransparency = 1
	local search = Instance.new("TextBox")
	search.Name = "Search"
	search.Size = UDim2.new(1, -20, 0, 32)
	search.Position = UDim2.fromOffset(10, 12)
	search.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	search.BackgroundTransparency = 0.9
	search.Text = ""
	search.PlaceholderText = "Search"
	search.PlaceholderColor3 = Theme.Muted
	search.TextColor3 = Theme.Text
	search.Font = FONT
	search.TextSize = 13
	search.ClearTextOnFocus = false
	search.TextXAlignment = Enum.TextXAlignment.Left
	search.ZIndex = 5
	search.Parent = sidebar
	corner(search, 8)
	pad(search, 10, 10, 0, 0)

	sideList.Size = UDim2.new(1, -16, 1, -58)
	sideList.Position = UDim2.fromOffset(8, 52)
	sideList.Parent = sidebar
	list(sideList, 4)

	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Position = UDim2.fromOffset(176, 0)
	content.Size = UDim2.new(1, -176, 1, 0)
	content.BackgroundTransparency = 1
	content.Parent = body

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
		shadow.Position = UDim2.new(window.Position.X.Scale, window.Position.X.Offset - 8, window.Position.Y.Scale, window.Position.Y.Offset + 6)
	end)

	local minimized = false
	local fullSize = window.Size
	minButton.MouseButton1Click:Connect(function()
		minimized = not minimized
		body.Visible = not minimized
		window.Size = minimized and UDim2.fromOffset(window.AbsoluteSize.X, 58) or fullSize
		shadow.Visible = not minimized
	end)
	closeButton.MouseButton1Click:Connect(function()
		screen.Enabled = not screen.Enabled
	end)

	local notifyHolder = Instance.new("Frame")
	notifyHolder.Name = "Notices"
	notifyHolder.AnchorPoint = Vector2.new(1, 0)
	notifyHolder.Position = UDim2.new(1, -16, 0, 16)
	notifyHolder.Size = UDim2.fromOffset(300, 400)
	notifyHolder.BackgroundTransparency = 1
	notifyHolder.Parent = screen
	list(notifyHolder, 8)

	local api = {}
	local tabs = {}
	local selected

	search:GetPropertyChangedSignal("Text"):Connect(function()
		local query = string.lower(search.Text)
		for _, tab in ipairs(tabs) do
			local name = string.lower(tab.label.Text)
			tab.button.Visible = query == "" or string.find(name, query, 1, true) ~= nil
		end
	end)

	local function selectTab(tab)
		selected = tab
		for _, other in ipairs(tabs) do
			other.page.Visible = other == tab
			other.button.BackgroundColor3 = Theme.Accent
			other.button.BackgroundTransparency = other == tab and 0.86 or 1
			other.accent.BackgroundTransparency = other == tab and 0 or 1
			other.label.TextColor3 = other == tab and Theme.Text or Theme.SubText
			other.label.Font = other == tab and FONT_MED or FONT
		end
	end

	function api:CreateTab(tabOptions)
		tabOptions = tabOptions or {}
		local button = Instance.new("TextButton")
		button.Name = tabOptions.name or "Tab"
		button.Size = UDim2.new(1, 0, 0, 36)
		button.BackgroundColor3 = Theme.Sidebar
		button.BorderSizePixel = 0
		button.AutoButtonColor = false
		button.Text = ""
		button.ZIndex = 4
		button.Parent = sideList
		corner(button, 8)
		button.BackgroundTransparency = 1

		local accent = Instance.new("Frame")
		accent.Size = UDim2.new(0, 3, 1, -12)
		accent.Position = UDim2.fromOffset(0, 6)
		accent.BackgroundColor3 = Theme.Accent
		accent.BorderSizePixel = 0
		accent.BackgroundTransparency = 1
		accent.Parent = button
		corner(accent, 2)

		local tabLabel = label(button, tabOptions.name or "Tab", 14, FONT_MED, Theme.SubText)
		tabLabel.Position = UDim2.fromOffset(16, 0)
		tabLabel.Size = UDim2.new(1, -24, 1, 0)
		tabLabel.ZIndex = 5

		local page = Instance.new("ScrollingFrame")
		page.Name = tabOptions.name or "Page"
		page.Size = UDim2.new(1, -28, 1, -20)
		page.Position = UDim2.fromOffset(16, 12)
		page.BackgroundTransparency = 1
		page.BorderSizePixel = 0
		page.ScrollBarThickness = 4
		page.ScrollBarImageColor3 = Theme.Stroke
		page.CanvasSize = UDim2.new()
		page.AutomaticCanvasSize = Enum.AutomaticSize.Y
		page.Visible = false
		page.Parent = content
		local pageList = list(page, 10)
		pad(page, 2, 6, 2, 8)

		local heading = label(page, tabOptions.name or "Tab", 26, FONT_BOLD, Theme.Text)
		heading.Size = UDim2.new(1, 0, 0, 34)
		heading.LayoutOrder = 0
		heading.ZIndex = 5

		local tab = {
			button = button,
			page = page,
			accent = accent,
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
			order += 1
			return order
		end

		local tabApi = {}

		function tabApi:CreateSection(sectionOptions)
			sectionOptions = sectionOptions or {}
			local section = label(page, string.upper(sectionOptions.name or "Section"), 11, FONT_BOLD, Theme.Muted)
			section.Size = UDim2.new(1, 0, 0, 16)
			section.LayoutOrder = nextOrder()
			section.TextXAlignment = Enum.TextXAlignment.Left
			return section
		end

		function tabApi:CreateToggle(toggleOptions)
			toggleOptions = toggleOptions or {}
			local saved = toggleOptions.flag and flags[toggleOptions.flag]
			local value = if saved ~= nil then saved == true else toggleOptions.value == true

			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, 0, 0, toggleOptions.description and 54 or 42)
			row.BackgroundColor3 = Theme.Row
			row.BorderSizePixel = 0
			row.LayoutOrder = nextOrder()
			row.ZIndex = 4
			row.Parent = page
			corner(row, 8)
			stroke(row, Theme.Stroke, 1)
			markPanel(row, 0.34)

			local name = label(row, toggleOptions.name or "Toggle", 14, FONT_MED, Theme.Text)
			name.Position = UDim2.fromOffset(12, toggleOptions.description and 8 or 0)
			name.Size = UDim2.new(1, -72, 0, toggleOptions.description and 18 or 42)

			if toggleOptions.description then
				local desc = label(row, toggleOptions.description, 12, FONT, Theme.SubText)
				desc.Position = UDim2.fromOffset(12, 28)
				desc.Size = UDim2.new(1, -72, 0, 16)
				desc.TextTruncate = Enum.TextTruncate.AtEnd
			end

			local switch = Instance.new("TextButton")
			switch.Size = UDim2.fromOffset(40, 22)
			switch.Position = UDim2.new(1, -52, 0.5, -11)
			switch.BackgroundColor3 = value and Theme.Accent or Theme.ToggleOff
			switch.Text = ""
			switch.AutoButtonColor = false
			switch.Parent = row
			corner(switch, 11)

			local knob = Instance.new("Frame")
			knob.Size = UDim2.fromOffset(16, 16)
			knob.Position = value and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3)
			knob.BackgroundColor3 = value and Theme.AccentInk or Theme.Text
			knob.BorderSizePixel = 0
			knob.Parent = switch
			corner(knob, 8)

			local toggle = { value = value }

			local function paint()
				switch.BackgroundColor3 = toggle.value and Theme.Accent or Theme.ToggleOff
				knob.Position = toggle.value and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3)
				knob.BackgroundColor3 = toggle.value and Theme.AccentInk or Theme.Text
			end

			function toggle:Set(newValue, skipCallback)
				toggle.value = newValue and true or false
				paint()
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
			row.Size = UDim2.new(1, 0, 0, buttonOptions.description and 54 or 42)
			row.BackgroundColor3 = Theme.Row
			row.BorderSizePixel = 0
			row.AutoButtonColor = false
			row.Text = ""
			row.LayoutOrder = nextOrder()
			row.ZIndex = 4
			row.Parent = page
			corner(row, 8)
			stroke(row, Theme.Stroke, 1)
			markPanel(row, 0.34)

			local name = label(row, buttonOptions.name or "Button", 14, FONT_MED, Theme.Text)
			name.Position = UDim2.fromOffset(12, buttonOptions.description and 8 or 0)
			name.Size = UDim2.new(1, -36, 0, buttonOptions.description and 18 or 42)

			if buttonOptions.description then
				local desc = label(row, buttonOptions.description, 12, FONT, Theme.SubText)
				desc.Position = UDim2.fromOffset(12, 28)
				desc.Size = UDim2.new(1, -36, 0, 16)
				desc.TextTruncate = Enum.TextTruncate.AtEnd
			end

			local chevron = label(row, ">", 16, FONT_MED, Theme.SubText)
			chevron.Size = UDim2.fromOffset(16, 42)
			chevron.Position = UDim2.new(1, -24, 0.5, -21)
			chevron.TextXAlignment = Enum.TextXAlignment.Center

			row.MouseEnter:Connect(function()
				row.BackgroundColor3 = Theme.RowHover
			end)
			row.MouseLeave:Connect(function()
				row.BackgroundColor3 = Theme.Row
			end)
			row.MouseButton1Click:Connect(function()
				if buttonOptions.callback then
					buttonOptions.callback()
				end
			end)
			return row
		end

		function tabApi:CreateText(textOptions)
			textOptions = textOptions or {}
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, 0, 0, 58)
			row.BackgroundColor3 = Theme.Row
			row.BorderSizePixel = 0
			row.LayoutOrder = nextOrder()
			row.ZIndex = 4
			row.Parent = page
			corner(row, 8)
			stroke(row, Theme.Stroke, 1)
			markPanel(row, 0.34)

			local name = label(row, textOptions.name or "Status", 13, FONT_MED, Theme.Text)
			name.Position = UDim2.fromOffset(12, 8)
			name.Size = UDim2.new(1, -24, 0, 16)

			local body = label(row, textOptions.text or "", 12, FONT, Theme.SubText)
			body.Position = UDim2.fromOffset(12, 26)
			body.Size = UDim2.new(1, -24, 0, 24)
			body.TextWrapped = true
			body.TextYAlignment = Enum.TextYAlignment.Top

			local textApi = {}
			function textApi:Set(text)
				body.Text = tostring(text or "")
			end
			return textApi
		end

		function tabApi:CreateDropdown(dropOptions)
			dropOptions = dropOptions or {}
			local saved = dropOptions.flag and flags[dropOptions.flag]
			local optionsList = dropOptions.options or {}
			local value = if saved ~= nil then saved else dropOptions.value

			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, 0, 0, dropOptions.description and 58 or 46)
			row.BackgroundColor3 = Theme.Row
			row.BorderSizePixel = 0
			row.LayoutOrder = nextOrder()
			row.ZIndex = 4
			row.Parent = page
			corner(row, 8)
			stroke(row, Theme.Stroke, 1)
			markPanel(row, 0.34)

			local name = label(row, dropOptions.name or "Dropdown", 14, FONT_MED, Theme.Text)
			name.Position = UDim2.fromOffset(12, dropOptions.description and 8 or 6)
			name.Size = UDim2.new(1, -180, 0, 18)

			if dropOptions.description then
				local desc = label(row, dropOptions.description, 12, FONT, Theme.SubText)
				desc.Position = UDim2.fromOffset(12, 28)
				desc.Size = UDim2.new(0.55, 0, 0, 16)
				desc.TextTruncate = Enum.TextTruncate.AtEnd
			end

			local field = Instance.new("TextButton")
			field.Size = UDim2.fromOffset(150, 28)
			field.Position = UDim2.new(1, -162, 0.5, -14)
			field.BackgroundColor3 = Theme.Field
			field.Text = ""
			field.AutoButtonColor = false
			field.Parent = row
			corner(field, 6)
			stroke(field, Theme.Stroke, 1)

			local fieldText = label(field, dropOptions.placeholder or "Select", 13, FONT, Theme.SubText)
			fieldText.Size = UDim2.new(1, -24, 1, 0)
			fieldText.Position = UDim2.fromOffset(8, 0)
			fieldText.TextTruncate = Enum.TextTruncate.AtEnd

			local caret = label(field, "v", 12, FONT, Theme.SubText)
			caret.Size = UDim2.fromOffset(14, 28)
			caret.Position = UDim2.new(1, -16, 0, 0)
			caret.TextXAlignment = Enum.TextXAlignment.Center

			local popup = Instance.new("Frame")
			popup.Visible = false
			popup.Size = UDim2.fromOffset(220, 220)
			popup.BackgroundColor3 = Theme.Window
			popup.BorderSizePixel = 0
			popup.ZIndex = 20
			popup.Parent = screen
			corner(popup, 8)
			stroke(popup, Theme.Stroke, 1)

			local search = Instance.new("TextBox")
			search.Size = UDim2.new(1, -12, 0, 26)
			search.Position = UDim2.fromOffset(6, 6)
			search.BackgroundColor3 = Theme.Field
			search.Text = ""
			search.PlaceholderText = "Search"
			search.PlaceholderColor3 = Theme.Muted
			search.TextColor3 = Theme.Text
			search.Font = FONT
			search.TextSize = 13
			search.ClearTextOnFocus = false
			search.ZIndex = 21
			search.Parent = popup
			corner(search, 6)

			local listFrame = Instance.new("ScrollingFrame")
			listFrame.Position = UDim2.fromOffset(6, 38)
			listFrame.Size = UDim2.new(1, -12, 1, -44)
			listFrame.BackgroundTransparency = 1
			listFrame.BorderSizePixel = 0
			listFrame.ScrollBarThickness = 4
			listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
			listFrame.CanvasSize = UDim2.new()
			listFrame.ZIndex = 21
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
				local query = string.lower(search.Text)
				local shown = 0
				for _, option in ipairs(dropdown.options) do
					local text = tostring(option)
					if query == "" or string.find(string.lower(text), query, 1, true) then
						shown += 1
						local item = Instance.new("TextButton")
						item.Size = UDim2.new(1, 0, 0, 26)
						item.BackgroundColor3 = text == tostring(dropdown.value or "") and Theme.Row or Theme.Window
						item.Text = text
						item.Font = FONT
						item.TextSize = 13
						item.TextColor3 = Theme.Text
						item.TextXAlignment = Enum.TextXAlignment.Left
						item.AutoButtonColor = false
						item.ZIndex = 22
						item.Parent = listFrame
						pad(item, 8, 8, 0, 0)
						item.MouseButton1Click:Connect(function()
							dropdown:Set(text, false)
							popup.Visible = false
						end)
					end
				end
				popup.Size = UDim2.fromOffset(220, math.clamp(44 + shown * 28, 80, 240))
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

			field.MouseButton1Click:Connect(function()
				popup.Visible = not popup.Visible
				if popup.Visible then
					local abs = field.AbsolutePosition
					popup.Position = UDim2.fromOffset(abs.X + field.AbsoluteSize.X - 220, abs.Y + field.AbsoluteSize.Y + 4)
					rebuild()
				end
			end)
			search:GetPropertyChangedSignal("Text"):Connect(rebuild)
			page:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
				popup.Visible = false
			end)

			paintField()
			return dropdown
		end

		function tabApi:CreateInput(inputOptions)
			inputOptions = inputOptions or {}
			local saved = inputOptions.flag and flags[inputOptions.flag]
			local value = if type(saved) == "string" then saved else tostring(inputOptions.value or "")

			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, 0, 0, inputOptions.description and 72 or 52)
			row.BackgroundColor3 = Theme.Row
			row.BorderSizePixel = 0
			row.LayoutOrder = nextOrder()
			row.ZIndex = 4
			row.Parent = page
			corner(row, 8)
			stroke(row, Theme.Stroke, 1)
			markPanel(row, 0.34)

			local name = label(row, inputOptions.name or "Input", 14, FONT_MED, Theme.Text)
			name.Position = UDim2.fromOffset(12, 8)
			name.Size = UDim2.new(1, -24, 0, 16)

			local y = 28
			if inputOptions.description then
				local desc = label(row, inputOptions.description, 12, FONT, Theme.SubText)
				desc.Position = UDim2.fromOffset(12, 26)
				desc.Size = UDim2.new(1, -24, 0, 14)
				desc.TextTruncate = Enum.TextTruncate.AtEnd
				y = 44
			end

			local box = Instance.new("TextBox")
			box.Size = UDim2.new(1, -24, 0, 26)
			box.Position = UDim2.fromOffset(12, y)
			box.BackgroundColor3 = Theme.Field
			box.Text = value
			box.PlaceholderText = inputOptions.placeholder or ""
			box.PlaceholderColor3 = Theme.Muted
			box.TextColor3 = Theme.Text
			box.Font = FONT
			box.TextSize = 13
			box.ClearTextOnFocus = false
			box.TextXAlignment = Enum.TextXAlignment.Left
			box.Parent = row
			corner(box, 6)
			stroke(box, Theme.Stroke, 1)
			pad(box, 8, 8, 0, 0)

			local input = { value = value }
			local errorText = label(row, "", 11, FONT, Theme.Danger)
			errorText.Position = UDim2.fromOffset(12, y + 26)
			errorText.Size = UDim2.new(1, -24, 0, 12)

			local function commit()
				local text = box.Text
				if inputOptions.validate then
					local ok, err = inputOptions.validate(text)
					if ok == false then
						errorText.Text = tostring(err or "Invalid")
						box.Text = input.value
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
		tint.BackgroundTransparency = image == "" and 1 or 0.62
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

	function api:Notify(notice)
		notice = notice or {}
		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, 0, 0, 0)
		card.AutomaticSize = Enum.AutomaticSize.Y
		card.BackgroundColor3 = Theme.Window
		card.BorderSizePixel = 0
		card.Parent = notifyHolder
		corner(card, 8)
		stroke(card, Theme.Accent, 1)
		pad(card, 12, 12, 10, 10)
		list(card, 2)

		local title = label(card, notice.title or "Solar", 14, FONT_BOLD, Theme.Text)
		title.Size = UDim2.new(1, 0, 0, 16)
		local body = label(card, notice.content or "", 13, FONT, Theme.SubText)
		body.Size = UDim2.new(1, 0, 0, 0)
		body.AutomaticSize = Enum.AutomaticSize.Y
		body.TextWrapped = true

		local duration = tonumber(notice.duration) or 3
		task.delay(duration, function()
			if card.Parent then
				card:Destroy()
			end
		end)
		return card
	end

	return api
end

return SolarUI.new()
