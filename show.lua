local UI = loadstring(game:HttpGet("https://raw.githubusercontent.com/elliecodinglol/solar-ui/main/lib.lua"))()

local window = UI:CreateWindow({
	name = "Solar UI",
	subtitle = "Component demo",
	background = "https://raw.githubusercontent.com/elliecodinglol/solar-ui/main/bg.png",
	tint = Color3.fromRGB(8, 12, 18),
})

local home = window:CreateTab({ name = "Home" })
home:CreateSection({ name = "Overview" })
home:CreateText({
	name = "About",
	text = "One window. The picture and the controls share the same edge. Tabs, toggles, and notices animate.",
})
home:CreateButton({
	name = "Show a notice",
	description = "Slides a toast in from the right.",
	callback = function()
		window:Notify({ title = "Solar UI", content = "Notice sent.", duration = 3 })
	end,
})
home:CreateButton({
	name = "Stack notices",
	description = "Three toasts, so the slide and the timer bar are obvious.",
	callback = function()
		window:Notify({ title = "Solar UI", content = "First notice.", duration = 4 })
		task.delay(0.12, function()
			window:Notify({ title = "Solar UI", content = "Second notice.", duration = 4 })
		end)
		task.delay(0.24, function()
			window:Notify({ title = "Solar UI", content = "Third notice.", duration = 4 })
		end)
	end,
})

local controls = window:CreateTab({ name = "Controls" })
controls:CreateSection({ name = "Inputs" })
controls:CreateToggle({
	name = "Enable feature",
	description = "The knob slides when this changes.",
	value = true,
	callback = function(on)
		window:Notify({ title = "Toggle", content = on and "On" or "Off", duration = 2 })
	end,
})
controls:CreateDropdown({
	name = "Choice",
	description = "Opens with a short expand.",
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
