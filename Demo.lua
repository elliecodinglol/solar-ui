local UI = loadstring(game:HttpGet("https://raw.githubusercontent.com/elliecodinglol/solar-ui/main/SolarUI.lua?v=3"))()

local window = UI:CreateWindow({
	name = "Pet Care",
	subtitle = "Pet care",
	background = "https://raw.githubusercontent.com/elliecodinglol/solar-ui/main/bg.png?v=3",
	tint = Color3.fromRGB(8, 10, 14),
})

local home = window:CreateTab({ name = "Home" })
home:CreateSection({ name = "Master" })
home:CreateToggle({
	name = "Ultimate Pet Auto Farm",
	description = "Runs the pet care loop until you turn it off.",
	value = true,
	callback = function(on)
		window:Notify({ title = "Pet Care", content = on and "Auto farm started." or "Auto farm stopped.", duration = 3 })
	end,
})
home:CreateSection({ name = "Status" })
local status = home:CreateText({
	name = "Live status",
	text = "Loop: Running  |  Task: none  |  Ailments: none  |  Pet: equipped",
})

local pets = window:CreateTab({ name = "Pet" })
pets:CreateSection({ name = "Who to care for" })
pets:CreateToggle({
	name = "Care for selected pet",
	description = "Off cares for whatever you already have equipped.",
	value = false,
})
pets:CreateDropdown({
	name = "Inventory",
	description = "Every pet currently in your inventory.",
	options = { "Cat (6) #7e8e8", "Dog (4) #a1001", "No pets in inventory" },
	placeholder = "Pick a pet",
	callback = function(selected)
		status:Set("Selected: " .. tostring(selected))
	end,
})

window:Notify({ title = "Solar UI", content = "Fluent layout, solid panels.", duration = 4 })
