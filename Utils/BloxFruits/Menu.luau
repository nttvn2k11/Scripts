local Menu = {}
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local function Create(class, props)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		inst[k] = v
	end
	return inst
end

local function Tween(inst, props, time)
	TweenService:Create(inst, TweenInfo.new(time or 0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), props):Play()
end

local DARK = {
	Bg = Color3.fromRGB(18, 18, 18),
	Panel = Color3.fromRGB(25, 25, 25),
	Entry = Color3.fromRGB(33, 33, 33),
	EntryHover = Color3.fromRGB(42, 42, 42),
	Border = Color3.fromRGB(50, 50, 50),
	Text = Color3.fromRGB(235, 235, 235),
	TextDim = Color3.fromRGB(160, 160, 160),
	SwitchOn = Color3.fromRGB(60, 60, 60),
	SwitchOff = Color3.fromRGB(45, 45, 45),
}

function Menu:New(title, cfg)
	cfg = cfg or {}
	local self = setmetatable({}, {__index = Menu})
	self.Enabled = true
	self.Tabs = {}
	self.CurrentTab = nil
	self.Keybind = cfg.Keybind or Enum.KeyCode.RightShift

	local gethui = gethui or function() return LocalPlayer:WaitForChild("PlayerGui") end

	local screenGui = Create("ScreenGui", {
		Name = "RedzMenu",
		ResetOnSpawn = false,
		Parent = gethui(),
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 999,
		IgnoreGuiInset = true,
	})

	local main = Create("Frame", {
		Name = "Main",
		Size = UDim2.new(0, 520, 0, 360),
		Position = UDim2.new(0.5, -260, 0.5, -180),
		BackgroundColor3 = DARK.Bg,
		BorderSizePixel = 0,
		Parent = screenGui,
		Active = true,
		Visible = true,
		ZIndex = 5,
	})
	Create("UICorner", {CornerRadius = UDim.new(0, 8), Parent = main})
	Create("UIStroke", {Color = DARK.Border, Thickness = 1, Parent = main})

	local header = Create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = DARK.Panel,
		BorderSizePixel = 0,
		Parent = main,
		ZIndex = 6,
	})
	Create("UICorner", {CornerRadius = UDim.new(0, 8), Parent = header})

	local titleLabel = Create("TextLabel", {
		Name = "Title",
		Size = UDim2.new(1, -90, 1, 0),
		Position = UDim2.new(0, 12, 0, 0),
		BackgroundTransparency = 1,
		Text = title or "Redz Hub",
		TextColor3 = DARK.Text,
		TextSize = 16,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = header,
		ZIndex = 7,
	})

	local closeBtn = Create("TextButton", {
		Name = "Close",
		Size = UDim2.new(0, 30, 0, 30),
		Position = UDim2.new(1, -40, 0, 3),
		BackgroundColor3 = Color3.fromRGB(40, 40, 40),
		Text = "X",
		TextColor3 = DARK.Text,
		TextSize = 15,
		Font = Enum.Font.GothamBold,
		Parent = header,
		ZIndex = 7,
	})
	Create("UICorner", {CornerRadius = UDim.new(0, 6), Parent = closeBtn})

	local sidebar = Create("Frame", {
		Name = "Sidebar",
		Size = UDim2.new(0, 130, 1, -36),
		Position = UDim2.new(0, 0, 0, 36),
		BackgroundColor3 = DARK.Panel,
		BorderSizePixel = 0,
		Parent = main,
		ZIndex = 6,
	})
	Create("UICorner", {CornerRadius = UDim.new(0, 8), Parent = sidebar})

	local tabList = Create("ScrollingFrame", {
		Name = "TabList",
		Size = UDim2.new(1, -10, 1, -10),
		Position = UDim2.new(0, 5, 0, 5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		Parent = sidebar,
		ZIndex = 6,
	})
	Create("UIListLayout", {
		Padding = UDim.new(0, 5),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = tabList,
	})

	local content = Create("Frame", {
		Name = "Content",
		Size = UDim2.new(1, -130, 1, -36),
		Position = UDim2.new(0, 130, 0, 36),
		BackgroundTransparency = 1,
		Parent = main,
		ZIndex = 5,
	})

	local contentList = Create("UIListLayout", {
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = content,
	})

	closeBtn.MouseButton1Click:Connect(function()
		screenGui:Destroy()
		self.Enabled = false
	end)

	UserInputService.InputBegan:Connect(function(input, gpe)
		if gpe then return end
		if input.KeyCode == self.Keybind then
			main.Visible = not main.Visible
		end
	end)

	self.ScreenGui = screenGui
	self.Main = main
	self.TabList = tabList
	self.Content = content
	return self
end

function Menu:AddTab(name)
	local tab = {Buttons = {}, Parent = self}

	local btn = Create("TextButton", {
		Name = name .. "Tab",
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = DARK.Entry,
		Text = name,
		TextColor3 = DARK.TextDim,
		TextSize = 13,
		Font = Enum.Font.Gotham,
		Parent = self.TabList,
		ZIndex = 7,
	})
	Create("UICorner", {CornerRadius = UDim.new(0, 6), Parent = btn})

	local contentFrame = Create("ScrollingFrame", {
		Name = name .. "Content",
		Size = UDim2.new(1, -10, 1, -10),
		Position = UDim2.new(0, 5, 0, 5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		Visible = false,
		Parent = self.Content,
		ZIndex = 6,
	})
	Create("UIListLayout", {
		Padding = UDim.new(0, 5),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = contentFrame,
	})

	btn.MouseButton1Click:Connect(function()
		if self.CurrentTab then
			self.CurrentTab.ContentFrame.Visible = false
			Tween(self.CurrentTab.Button, {BackgroundColor3 = DARK.Entry}, 0.15)
			Tween(self.CurrentTab.Button, {TextColor3 = DARK.TextDim}, 0.15)
		end
		self.CurrentTab = tab
		contentFrame.Visible = true
		Tween(btn, {BackgroundColor3 = DARK.EntryHover}, 0.15)
		Tween(btn, {TextColor3 = DARK.Text}, 0.15)
	end)

	tab.Button = btn
	tab.ContentFrame = contentFrame

	if not self.CurrentTab then
		btn.BackgroundColor3 = DARK.EntryHover
		btn.TextColor3 = DARK.Text
		contentFrame.Visible = true
		self.CurrentTab = tab
	end

	table.insert(self.Tabs, tab)
	return tab
end

function Menu:AddToggle(tab, name, default, callback)
	local toggle = {Value = default or false, Callback = callback}

	local holder = Create("Frame", {
		Name = name .. "Holder",
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		Parent = tab.ContentFrame,
	})

	local label = Create("TextLabel", {
		Name = name,
		Size = UDim2.new(1, -50, 1, 0),
		Position = UDim2.new(0, 8, 0, 0),
		BackgroundTransparency = 1,
		Text = name,
		TextColor3 = DARK.Text,
		TextSize = 13,
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = holder,
	})

	local sw = Create("TextButton", {
		Name = "Switch",
		Size = UDim2.new(0, 40, 0, 18),
		Position = UDim2.new(1, -48, 0.5, -9),
		BackgroundColor3 = toggle.Value and DARK.SwitchOn or DARK.SwitchOff,
		Text = "",
		Parent = holder,
	})
	Create("UICorner", {CornerRadius = UDim.new(1, 0), Parent = sw})

	local circle = Create("Frame", {
		Name = "Circle",
		Size = UDim2.new(0, 14, 0, 14),
		Position = toggle.Value and UDim2.new(1, -22, 0.5, -7) or UDim2.new(0, 2, 0.5, -7),
		BackgroundColor3 = DARK.Text,
		Parent = sw,
	})
	Create("UICorner", {CornerRadius = UDim.new(1, 0), Parent = circle})

	sw.MouseButton1Click:Connect(function()
		toggle.Value = not toggle.Value
		Tween(sw, {BackgroundColor3 = toggle.Value and DARK.SwitchOn or DARK.SwitchOff}, 0.15)
		Tween(circle, {Position = toggle.Value and UDim2.new(1, -22, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)}, 0.15)
		if callback then callback(toggle.Value) end
	end)

	toggle.Button = sw
	table.insert(tab.Buttons, toggle)
	return toggle
end

function Menu:AddButton(tab, name, callback)
	local btn = Create("TextButton", {
		Name = name .. "Btn",
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundColor3 = DARK.Entry,
		Text = name,
		TextColor3 = DARK.Text,
		TextSize = 13,
		Font = Enum.Font.Gotham,
		Parent = tab.ContentFrame,
		ZIndex = 7,
	})
	Create("UICorner", {CornerRadius = UDim.new(0, 6), Parent = btn})

	btn.MouseButton1Click:Connect(function()
		if callback then callback() end
	end)

	table.insert(tab.Buttons, btn)
	return btn
end

function Menu:AddSlider(tab, name, min, max, default, callback)
	local slider = {Min = min or 0, Max = max or 100, Value = default or min, Callback = callback}

	local holder = Create("Frame", {
		Name = name .. "Holder",
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundTransparency = 1,
		Parent = tab.ContentFrame,
	})

	local label = Create("TextLabel", {
		Name = name .. "Label",
		Size = UDim2.new(1, -10, 0, 18),
		Position = UDim2.new(0, 8, 0, 4),
		BackgroundTransparency = 1,
		Text = name .. ": " .. tostring(slider.Value),
		TextColor3 = DARK.Text,
		TextSize = 12,
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = holder,
	})

	local bar = Create("Frame", {
		Name = "Bar",
		Size = UDim2.new(1, -16, 0, 4),
		Position = UDim2.new(0, 8, 0, 24),
		BackgroundColor3 = DARK.Entry,
		BorderSizePixel = 0,
		Parent = holder,
	})
	Create("UICorner", {CornerRadius = UDim.new(0, 2), Parent = bar})

	local fill = Create("Frame", {
		Name = "Fill",
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = DARK.TextDim,
		BorderSizePixel = 0,
		Parent = bar,
	})
	Create("UICorner", {CornerRadius = UDim.new(0, 2), Parent = fill})

	local dragging = false
	bar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local rel = input.Position - bar.AbsolutePosition
			local pct = math.clamp(rel.X / bar.AbsoluteSize.X, 0, 1)
			local val = math.floor(min + (max - min) * pct)
			slider.Value = val
			fill.Size = UDim2.new(pct, 0, 1, 0)
			label.Text = name .. ": " .. tostring(val)
			if callback then callback(val) end
		end
	end)

	table.insert(tab.Buttons, slider)
	return slider
end

return Menu
