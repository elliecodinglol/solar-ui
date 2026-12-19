local UI = loadstring(game:HttpGet("https://raw.githubusercontent.com/elliecodinglol/solar-ui/main/SolarUI.lua"))()

local window = UI:CreateWindow({
	name = "Solar UI",
	subtitle = "Component demo",
	background = "https://raw.githubusercontent.com/elliecodinglol/solar-ui/main/bg.png",
	tint = Color3.fromRGB(28, 46, 64),
})

local home = window:CreateTab({ name = "Home" })
home:CreateSection({ name = "Overview" })
home:CreateText({
	name = "About",
	text = "A small window library. Sidebar, rows, and a background image.",
})
home:CreateButton({
	name = "Show a notice",
	description = "Fires a toast in the corner.",
	callback = function()
		window:Notify({ title = "Solar UI", content = "Notice sent.", duration = 3 })
	end,
})

local controls = window:CreateTab({ name = "Controls" })
controls:CreateSection({ name = "Inputs" })
controls:CreateToggle({
	name = "Enable feature",
	description = "A standard on and off switch.",
	value = true,
	callback = function(on)
		window:Notify({ title = "Toggle", content = on and "On" or "Off", duration = 2 })
	end,
})
controls:CreateDropdown({
	name = "Choice",
	description = "Pick one option from the list.",
	options = { "Alpha", "Beta", "Gamma", "Delta" },
	value = "Beta",
	placeholder = "Select",
})
controls:CreateInput({
	name = "Label",
	description = "Text field. Press enter or click away to apply.",
	placeholder = "Type here",
	value = "",
})

local settings = window:CreateTab({ name = "Settings" })
settings:CreateSection({ name = "Window" })
settings:CreateToggle({
	name = "Compact rows",
	description = "Placeholder setting for the demo.",
	value = false,
})
settings:CreateButton({
	name = "Reset demo",
	description = "Does not change anything yet.",
	callback = function()
		window:Notify({ title = "Settings", content = "Nothing to reset.", duration = 2 })
	end,
})

window:Notify({ title = "Solar UI", content = "Demo loaded.", duration = 3 })
