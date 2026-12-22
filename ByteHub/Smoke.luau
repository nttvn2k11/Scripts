do
    local Players = game:GetService("Players")
    local TweenService = game:GetService("TweenService")
    local UserInputService = game:GetService("UserInputService")
    local LocalPlayer = Players.LocalPlayer
    local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

    local Dark = {
        bg = Color3.fromRGB(18, 20, 26),
        surface = Color3.fromRGB(29, 32, 41),
        surface2 = Color3.fromRGB(40, 45, 58),
        text = Color3.fromRGB(236, 239, 246),
        muted = Color3.fromRGB(150, 158, 174),
        accent = Color3.fromRGB(86, 156, 255),
        good = Color3.fromRGB(72, 205, 158),
        line = Color3.fromRGB(54, 60, 74),
        switchOn = Color3.fromRGB(72, 205, 158),
        switchOff = Color3.fromRGB(68, 74, 90),
        knob = Color3.fromRGB(240, 242, 248),
    }

    local Light = {
        bg = Color3.fromRGB(244, 246, 250),
        surface = Color3.fromRGB(255, 255, 255),
        surface2 = Color3.fromRGB(238, 241, 247),
        text = Color3.fromRGB(24, 27, 35),
        muted = Color3.fromRGB(105, 114, 130),
        accent = Color3.fromRGB(45, 120, 235),
        good = Color3.fromRGB(35, 165, 120),
        line = Color3.fromRGB(215, 220, 230),
        switchOn = Color3.fromRGB(45, 180, 135),
        switchOff = Color3.fromRGB(205, 210, 220),
        knob = Color3.fromRGB(255, 255, 255),
    }

    local Theme = Dark

    local function clamp(value, lower, upper)
        return math.min(math.max(value, lower), upper)
    end

    local function roundTo(value, rounding)
        local places = math.max(0, math.floor(rounding or 1))
        local factor = 10 ^ places
        return math.floor(value * factor + 0.5) / factor
    end

    local function formatNumber(value, rounding)
        local places = math.max(0, math.floor(rounding or 1))
        local text = string.format("%." .. places .. "f", value)
        if places > 0 then
            text = text:gsub("0+$", ""):gsub("%.$", "")
        end
        if text == "-0" then
            text = "0"
        end
        return text
    end

    local function corner(inst, radius)
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, radius or 6)
        c.Parent = inst
        return c
    end

    local function stroke(inst, color, thickness)
        local s = Instance.new("UIStroke")
        s.Color = color or Theme.line
        s.Thickness = thickness or 1
        s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        s.Parent = inst
        return s
    end

    local function tween(inst, goals, time, style, direction)
        local info = TweenInfo.new(time or 0.15, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out)
        local tweenInstance = TweenService:Create(inst, info, goals)
        tweenInstance:Play()
        return tweenInstance
    end

    local function makeOption(getValue, setValue, initialCallback)
        local callbacks = {}
        local initialized = false
        local function fire(value)
            for _, callback in ipairs(callbacks) do
                callback(value)
            end
        end
        if initialCallback then
            table.insert(callbacks, initialCallback)
        end
        local option = {}
        function option:SetValue(value)
            setValue(value)
            fire(getValue())
        end
        function option:OnChanged(callback)
            table.insert(callbacks, callback)
            if not initialized then
                initialized = true
                fire(getValue())
            end
        end
        option.Get = getValue
        option._setValue = setValue
        option._fire = fire
        return option
    end

    local Options = {}
    Fluent = {}
    Fluent.Options = Options

    local NotifyGui = Instance.new("ScreenGui")
    NotifyGui.Name = "ByteHubNotifications"
    NotifyGui.ResetOnSpawn = false
    NotifyGui.IgnoreGuiInset = true
    NotifyGui.DisplayOrder = 50
    NotifyGui.Parent = PlayerGui

    local NotifyHolder = Instance.new("Frame")
    NotifyHolder.Name = "Holder"
    NotifyHolder.AnchorPoint = Vector2.new(1, 0)
    NotifyHolder.Position = UDim2.new(1, -20, 0, 20)
    NotifyHolder.Size = UDim2.new(0, 340, 0, 0)
    NotifyHolder.AutomaticSize = Enum.AutomaticSize.Y
    NotifyHolder.BackgroundTransparency = 1
    NotifyHolder.Parent = NotifyGui

    local notifyLayout = Instance.new("UIListLayout")
    notifyLayout.Padding = UDim.new(0, 6)
    notifyLayout.SortOrder = Enum.SortOrder.LayoutOrder
    notifyLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    notifyLayout.VerticalAlignment = Enum.VerticalAlignment.Top
    notifyLayout.Parent = NotifyHolder

    function Fluent:Notify(options)
        options = options or {}
        local duration = options.Duration or options.Durtion or 3
        local toast = Instance.new("Frame")
        toast.Name = "Toast"
        toast.Size = UDim2.new(1, 0, 0, 78)
        toast.BackgroundColor3 = Theme.surface
        toast.BackgroundTransparency = 0.05
        toast.BorderSizePixel = 0
        toast.Parent = NotifyHolder
        corner(toast, 8)

        local bar = Instance.new("Frame")
        bar.Position = UDim2.fromOffset(8, 8)
        bar.Size = UDim2.new(0, 4, 1, -16)
        bar.BackgroundColor3 = Theme.accent
        bar.BorderSizePixel = 0
        bar.Parent = toast
        corner(bar, 2)

        local title = Instance.new("TextLabel")
        title.Position = UDim2.fromOffset(18, 8)
        title.Size = UDim2.new(1, -30, 0, 20)
        title.BackgroundTransparency = 1
        title.Active = false
        title.Font = Enum.Font.GothamBold
        title.TextSize = 13
        title.TextColor3 = Theme.text
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Text = tostring(options.Title or "Notification")
        title.Parent = toast

        local content = Instance.new("TextLabel")
        content.Position = UDim2.fromOffset(18, 28)
        content.Size = UDim2.new(1, -30, 0, 26)
        content.BackgroundTransparency = 1
        content.Active = false
        content.Font = Enum.Font.Gotham
        content.TextSize = 12
        content.TextColor3 = Theme.muted
        content.TextXAlignment = Enum.TextXAlignment.Left
        content.TextYAlignment = Enum.TextYAlignment.Top
        content.TextWrapped = true
        content.Text = tostring(options.Content or "")
        content.Parent = toast

        local sub = Instance.new("TextLabel")
        sub.Position = UDim2.fromOffset(18, 54)
        sub.Size = UDim2.new(1, -30, 0, 16)
        sub.BackgroundTransparency = 1
        sub.Active = false
        sub.Font = Enum.Font.Gotham
        sub.TextSize = 11
        sub.TextColor3 = Theme.muted
        sub.TextXAlignment = Enum.TextXAlignment.Left
        sub.Text = tostring(options.SubContent or "")
        sub.Parent = toast

        if duration and duration > 0 then
            task.delay(duration, function()
                local out = TweenService:Create(toast, TweenInfo.new(0.2), { BackgroundTransparency = 1 })
                out:Play()
                TweenService:Create(title, TweenInfo.new(0.2), { TextTransparency = 1 }):Play()
                TweenService:Create(content, TweenInfo.new(0.2), { TextTransparency = 1 }):Play()
                TweenService:Create(sub, TweenInfo.new(0.2), { TextTransparency = 1 }):Play()
                task.delay(0.25, function()
                    toast:Destroy()
                end)
            end)
        end
    end

    local windowRoot = nil
    local activeDropdown = nil

    local function closeDropdown()
        if activeDropdown then
            if activeDropdown.backdrop then
                activeDropdown.backdrop:Destroy()
            end
            if activeDropdown.popup then
                activeDropdown.popup:Destroy()
            end
            activeDropdown = nil
        end
    end

    local function openDropdown(button, getValue, values, multi, onSelect)
        closeDropdown()
        if not windowRoot then
            return
        end
        local abs = button.AbsolutePosition
        local btnSize = button.AbsoluteSize
        local width = 300
        local itemHeight = 30
        local height = math.min(280, math.max(44, #values * itemHeight + 10))
        local screen = windowRoot.AbsoluteSize
        local x = clamp(abs.X + 8, 8, math.max(8, screen.X - width - 8))
        local y = clamp(abs.Y + btnSize.Y + 4, 8, math.max(8, screen.Y - height - 8))

        local backdrop = Instance.new("Frame")
        backdrop.Name = "Backdrop"
        backdrop.Size = UDim2.fromScale(1, 1)
        backdrop.BackgroundColor3 = Color3.new(0, 0, 0)
        backdrop.BackgroundTransparency = 1
        backdrop.BorderSizePixel = 0
        backdrop.Active = true
        backdrop.ZIndex = 50
        backdrop.Parent = windowRoot

        local popup = Instance.new("Frame")
        popup.Name = "Popup"
        popup.Position = UDim2.fromOffset(x, y)
        popup.Size = UDim2.fromOffset(width, height)
        popup.BackgroundColor3 = Theme.surface
        popup.BorderSizePixel = 0
        popup.ZIndex = 51
        popup.Parent = windowRoot
        corner(popup, 8)
        stroke(popup, Theme.line, 1)

        local list = Instance.new("ScrollingFrame")
        list.Position = UDim2.fromOffset(6, 6)
        list.Size = UDim2.new(1, -12, 1, -12)
        list.BackgroundTransparency = 1
        list.BorderSizePixel = 0
        list.ScrollBarThickness = 4
        list.AutomaticCanvasSize = Enum.AutomaticSize.Y
        list.CanvasSize = UDim2.new(0, 0, 0, 0)
        list.ScrollingDirection = Enum.ScrollingDirection.Y
        list.ZIndex = 52
        list.Parent = popup

        local layout = Instance.new("UIListLayout")
        layout.Padding = UDim.new(0, 4)
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Parent = list

        local current = getValue()
        local function pick(value)
            if multi then
                local index = nil
                for i, item in ipairs(current) do
                    if item == value then
                        index = i
                        break
                    end
                end
                if index then
                    table.remove(current, index)
                else
                    table.insert(current, value)
                end
                onSelect(current)
            else
                onSelect(value)
            end
            closeDropdown()
        end

        for index, value in ipairs(values) do
            local item = Instance.new("TextButton")
            item.Size = UDim2.new(1, 0, 0, itemHeight)
            item.BackgroundColor3 = Theme.surface2
            item.BackgroundTransparency = 0.4
            item.AutoButtonColor = false
            item.BorderSizePixel = 0
            item.Text = "   " .. tostring(value)
            item.TextSize = 12
            item.TextColor3 = Theme.text
            item.TextXAlignment = Enum.TextXAlignment.Left
            item.LayoutOrder = index
            item.Parent = list
            corner(item, 4)
            item.MouseButton1Click:Connect(function()
                pick(value)
            end)
        end

        activeDropdown = { backdrop = backdrop, popup = popup, button = button }
        backdrop.MouseButton1Click:Connect(function()
            closeDropdown()
        end)
    end

    function Fluent:CreateWindow(config)
        config = config or {}
        if config.Theme == "Light" then
            Theme = Light
        end
        windowRoot = Instance.new("ScreenGui")
        windowRoot.Name = "ByteHubUI"
        windowRoot.ResetOnSpawn = false
        windowRoot.IgnoreGuiInset = true
        windowRoot.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        windowRoot.DisplayOrder = 10
        windowRoot.Parent = PlayerGui

        local baseSize = config.Size or UDim2.fromOffset(620, 420)
        local tabWidth = config.TabWidth or 160
        local win = Instance.new("Frame")
        win.Name = "Window"
        win.AnchorPoint = Vector2.new(0.5, 0.5)
        win.Position = UDim2.fromScale(0.5, 0.5)
        win.Size = baseSize
        win.BackgroundColor3 = Theme.bg
        win.BackgroundTransparency = 0.05
        win.BorderSizePixel = 0
        win.Parent = windowRoot
        corner(win, 10)
        stroke(win, Theme.line, 1)

        local header = Instance.new("Frame")
        header.Name = "Header"
        header.Size = UDim2.new(1, 0, 0, 46)
        header.BackgroundColor3 = Theme.surface
        header.BorderSizePixel = 0
        header.Parent = win
        corner(header, 10)

        local title = Instance.new("TextLabel")
        title.Position = UDim2.fromOffset(14, 7)
        title.Size = UDim2.new(1, -130, 0, 22)
        title.BackgroundTransparency = 1
        title.Active = false
        title.Font = Enum.Font.GothamBold
        title.TextSize = 15
        title.TextColor3 = Theme.text
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Text = config.Title or "Byte Hub"
        title.Parent = header

        local subtitle = Instance.new("TextLabel")
        subtitle.Position = UDim2.fromOffset(14, 28)
        subtitle.Size = UDim2.new(1, -130, 0, 16)
        subtitle.BackgroundTransparency = 1
        subtitle.Active = false
        subtitle.Font = Enum.Font.Gotham
        subtitle.TextSize = 11
        subtitle.TextColor3 = Theme.muted
        subtitle.TextXAlignment = Enum.TextXAlignment.Left
        subtitle.Text = config.SubTitle or ""
        subtitle.Parent = header

        local minButton = Instance.new("TextButton")
        minButton.Position = UDim2.new(1, -58, 0, 9)
        minButton.Size = UDim2.fromOffset(28, 28)
        minButton.BackgroundColor3 = Theme.surface2
        minButton.AutoButtonColor = false
        minButton.BorderSizePixel = 0
        minButton.Text = "_"
        minButton.TextSize = 16
        minButton.TextColor3 = Theme.muted
        minButton.Parent = header
        corner(minButton, 6)

        local closeButton = Instance.new("TextButton")
        closeButton.Position = UDim2.new(1, -28, 0, 9)
        closeButton.Size = UDim2.fromOffset(28, 28)
        closeButton.BackgroundColor3 = Theme.surface2
        closeButton.AutoButtonColor = false
        closeButton.BorderSizePixel = 0
        closeButton.Text = "X"
        closeButton.TextSize = 14
        closeButton.TextColor3 = Theme.muted
        closeButton.Parent = header
        corner(closeButton, 6)

        local sidebar = Instance.new("Frame")
        sidebar.Position = UDim2.fromOffset(0, 46)
        sidebar.Size = UDim2.new(0, tabWidth, 1, -46)
        sidebar.BackgroundColor3 = Theme.surface
        sidebar.BorderSizePixel = 0
        sidebar.Parent = win

        local sidebarList = Instance.new("ScrollingFrame")
        sidebarList.Size = UDim2.new(1, 0, 1, 0)
        sidebarList.BackgroundTransparency = 1
        sidebarList.BorderSizePixel = 0
        sidebarList.ScrollBarThickness = 0
        sidebarList.CanvasSize = UDim2.new(0, 0, 0, 0)
        sidebarList.AutomaticCanvasSize = Enum.AutomaticSize.Y
        sidebarList.ScrollingDirection = Enum.ScrollingDirection.Y
        sidebarList.Parent = sidebar

        local sidebarLayout = Instance.new("UIListLayout")
        sidebarLayout.Padding = UDim.new(0, 4)
        sidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
        sidebarLayout.Parent = sidebarList

        local body = Instance.new("Frame")
        body.Position = UDim2.fromOffset(tabWidth, 46)
        body.Size = UDim2.new(1, -tabWidth, 1, -46)
        body.BackgroundTransparency = 1
        body.Parent = win

        local tabs = {}
        local activeTab = nil

        local function selectTab(tab)
            for _, other in ipairs(tabs) do
                other.content.Visible = (other == tab)
                other.button.BackgroundTransparency = (other == tab) and 0.85 or 1
                other.button.BackgroundColor3 = Theme.surface2
            end
            activeTab = tab
        end

        local window = {}

        function window:AddTab(options)
            options = options or {}
            local tabTitle = options.Title or "Tab"
            local content = Instance.new("ScrollingFrame")
            content.Name = "Content"
            content.Size = UDim2.new(1, 0, 1, 0)
            content.BackgroundTransparency = 1
            content.BorderSizePixel = 0
            content.ScrollBarThickness = 4
            content.CanvasSize = UDim2.new(0, 0, 0, 0)
            content.AutomaticCanvasSize = Enum.AutomaticSize.Y
            content.ScrollingDirection = Enum.ScrollingDirection.Y
            content.Visible = false
            content.Parent = body

            local layout = Instance.new("UIListLayout")
            layout.Padding = UDim.new(0, 6)
            layout.SortOrder = Enum.SortOrder.LayoutOrder
            layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
            layout.VerticalAlignment = Enum.VerticalAlignment.Top
            layout.Parent = content

            local padding = Instance.new("UIPadding")
            padding.PaddingTop = UDim.new(0, 10)
            padding.PaddingBottom = UDim.new(0, 10)
            padding.PaddingLeft = UDim.new(0, 10)
            padding.PaddingRight = UDim.new(0, 10)
            padding.Parent = content

            local order = 0
            local function addRow(row)
                order = order + 1
                row.LayoutOrder = order
                row.Parent = content
                return row
            end

            local tabButton = Instance.new("TextButton")
            tabButton.Size = UDim2.new(1, 0, 0, 38)
            tabButton.BackgroundColor3 = Theme.surface2
            tabButton.BackgroundTransparency = 1
            tabButton.AutoButtonColor = false
            tabButton.BorderSizePixel = 0
            tabButton.Text = ""
            tabButton.Parent = sidebarList

            local icon = Instance.new("TextLabel")
            icon.Position = UDim2.fromOffset(12, 0)
            icon.Size = UDim2.fromOffset(24, 38)
            icon.BackgroundTransparency = 1
            icon.Active = false
            icon.Font = Enum.Font.GothamBold
            icon.TextSize = 14
            icon.TextColor3 = Theme.muted
            icon.TextXAlignment = Enum.TextXAlignment.Center
            icon.Text = string.upper(string.sub(tabTitle, 1, 1))
            icon.Parent = tabButton

            local tabLabel = Instance.new("TextLabel")
            tabLabel.Position = UDim2.fromOffset(40, 0)
            tabLabel.Size = UDim2.new(1, -50, 1, 0)
            tabLabel.BackgroundTransparency = 1
            tabLabel.Active = false
            tabLabel.Font = Enum.Font.Gotham
            tabLabel.TextSize = 13
            tabLabel.TextColor3 = Theme.text
            tabLabel.TextXAlignment = Enum.TextXAlignment.Left
            tabLabel.Text = tabTitle
            tabLabel.Parent = tabButton

            local tab = {}
            tab.content = content
            tab.button = tabButton

            function tab:AddSection(sectionTitle)
                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, 0, 0, 30)
                row.BackgroundTransparency = 1
                local titleLabel = Instance.new("TextLabel")
                titleLabel.Position = UDim2.fromOffset(12, 0)
                titleLabel.Size = UDim2.new(1, -24, 1, 0)
                titleLabel.BackgroundTransparency = 1
                titleLabel.Active = false
                titleLabel.Font = Enum.Font.GothamBold
                titleLabel.TextSize = 12
                titleLabel.TextColor3 = Theme.accent
                titleLabel.TextXAlignment = Enum.TextXAlignment.Left
                titleLabel.Text = string.upper(tostring(sectionTitle))
                titleLabel.Parent = row
                local line = Instance.new("Frame")
                line.Position = UDim2.new(0, 0, 1, -1)
                line.Size = UDim2.new(1, 0, 0, 1)
                line.BackgroundColor3 = Theme.line
                line.BorderSizePixel = 0
                line.Parent = row
                addRow(row)
                return tab
            end

            function tab:AddToggle(name, options)
                options = options or {}
                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, 0, 0, 60)
                row.BackgroundTransparency = 1

                local titleLabel = Instance.new("TextLabel")
                titleLabel.Position = UDim2.fromOffset(12, 7)
                titleLabel.Size = UDim2.new(1, -200, 0, 20)
                titleLabel.BackgroundTransparency = 1
                titleLabel.Active = false
                titleLabel.Font = Enum.Font.Gotham
                titleLabel.TextSize = 14
                titleLabel.TextColor3 = Theme.text
                titleLabel.TextXAlignment = Enum.TextXAlignment.Left
                titleLabel.Text = options.Title or name
                titleLabel.Parent = row

                local descLabel = Instance.new("TextLabel")
                descLabel.Position = UDim2.fromOffset(12, 28)
                descLabel.Size = UDim2.new(1, -200, 0, 18)
                descLabel.BackgroundTransparency = 1
                descLabel.Active = false
                descLabel.Font = Enum.Font.Gotham
                descLabel.TextSize = 12
                descLabel.TextColor3 = Theme.muted
                descLabel.TextXAlignment = Enum.TextXAlignment.Left
                descLabel.TextWrapped = true
                descLabel.TextTruncate = Enum.TextTruncate.AtEnd
                descLabel.Text = options.Description or ""
                descLabel.Parent = row

                local switch = Instance.new("TextButton")
                switch.Position = UDim2.new(1, -72, 0.5, 0)
                switch.Size = UDim2.fromOffset(52, 26)
                switch.BackgroundColor3 = Theme.switchOff
                switch.AutoButtonColor = false
                switch.BorderSizePixel = 0
                switch.Text = ""
                switch.Parent = row
                corner(switch, 13)

                local knob = Instance.new("Frame")
                knob.Position = UDim2.fromOffset(3, 0)
                knob.AnchorPoint = Vector2.new(0, 0.5)
                knob.Size = UDim2.fromOffset(20, 20)
                knob.BackgroundColor3 = Theme.knob
                knob.BorderSizePixel = 0
                knob.Parent = switch
                corner(knob, 10)

                local value = options.Default and true or false
                local function render()
                    switch.BackgroundColor3 = value and Theme.switchOn or Theme.switchOff
                    knob.Position = UDim2.fromOffset(value and 29, 0)
                end
                render()

                local option = makeOption(
                    function() return value end,
                    function(newValue)
                        value = newValue and true or false
                        render()
                    end
                )
                option._switch = switch
                switch.MouseButton1Click:Connect(function()
                    local newValue = not value
                    option._setValue(newValue)
                    option._fire(newValue)
                end)
                Options[name] = option
                addRow(row)
                return option
            end

            function tab:AddDropdown(name, options)
                options = options or {}
                local values = options.Values or {}
                local multi = options.Multi == true
                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, 0, 0, 60)
                row.BackgroundTransparency = 1

                local titleLabel = Instance.new("TextLabel")
                titleLabel.Position = UDim2.fromOffset(12, 7)
                titleLabel.Size = UDim2.new(1, -240, 0, 20)
                titleLabel.BackgroundTransparency = 1
                titleLabel.Active = false
                titleLabel.Font = Enum.Font.Gotham
                titleLabel.TextSize = 14
                titleLabel.TextColor3 = Theme.text
                titleLabel.TextXAlignment = Enum.TextXAlignment.Left
                titleLabel.Text = options.Title or name
                titleLabel.Parent = row

                local descLabel = Instance.new("TextLabel")
                descLabel.Position = UDim2.fromOffset(12, 28)
                descLabel.Size = UDim2.new(1, -240, 0, 18)
                descLabel.BackgroundTransparency = 1
                descLabel.Active = false
                descLabel.Font = Enum.Font.Gotham
                descLabel.TextSize = 12
                descLabel.TextColor3 = Theme.muted
                descLabel.TextXAlignment = Enum.TextXAlignment.Left
                descLabel.TextWrapped = true
                descLabel.TextTruncate = Enum.TextTruncate.AtEnd
                descLabel.Text = options.Description or ""
                descLabel.Parent = row

                local button = Instance.new("TextButton")
                button.Position = UDim2.new(1, -210, 0.5, 0)
                button.Size = UDim2.fromOffset(200, 32)
                button.BackgroundColor3 = Theme.surface2
                button.AutoButtonColor = false
                button.BorderSizePixel = 0
                button.TextSize = 12
                button.TextColor3 = Theme.text
                button.TextXAlignment = Enum.TextXAlignment.Left
                button.Text = ""
                button.Parent = row
                corner(button, 6)

                local function resolveDefault(default)
                    if type(default) == "number" then
                        return values[default]
                    end
                    return default
                end

                local current
                if multi then
                    current = {}
                    local default = options.Default
                    if type(default) == "table" then
                        for _, value in ipairs(default) do
                            table.insert(current, value)
                        end
                    elseif type(default) == "number" and values[default] then
                        table.insert(current, values[default])
                    elseif default ~= nil then
                        table.insert(current, default)
                    end
                else
                    current = resolveDefault(options.Default)
                    if current == nil then
                        current = values[1] or ""
                    end
                end

                local function refreshText()
                    if multi then
                        if #current == 0 then
                            button.Text = "None"
                        elseif #current == 1 then
                            button.Text = tostring(current[1])
                        else
                            button.Text = #current .. " selected"
                        end
                    else
                        button.Text = tostring(current)
                    end
                end
                refreshText()

                local option = makeOption(
                    function() return current end,
                    function(value)
                        if multi then
                            if type(value) == "table" then
                                current = {}
                                for _, item in ipairs(value) do
                                    table.insert(current, item)
                                end
                            else
                                current = { value }
                            end
                        else
                            current = value
                        end
                        refreshText()
                    end,
                    options.Callback
                )
                option._button = button
                button.MouseButton1Click:Connect(function()
                    if activeDropdown and activeDropdown.button == button then
                        closeDropdown()
                    else
                        openDropdown(button, function() return current end, values, multi, function(value)
                            option._setValue(value)
                            option._fire(value)
                        end)
                    end
                end)
                Options[name] = option
                addRow(row)
                return option
            end

            function tab:AddSlider(name, options)
                options = options or {}
                local min = tonumber(options.Min) or 0
                local max = tonumber(options.Max) or 100
                if max <= min then
                    max = min + 1
                end
                local rounding = options.Rounding or 1
                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, 0, 0, 78)
                row.BackgroundTransparency = 1

                local titleLabel = Instance.new("TextLabel")
                titleLabel.Position = UDim2.fromOffset(12, 6)
                titleLabel.Size = UDim2.new(1, -24, 0, 20)
                titleLabel.BackgroundTransparency = 1
                titleLabel.Active = false
                titleLabel.Font = Enum.Font.Gotham
                titleLabel.TextSize = 14
                titleLabel.TextColor3 = Theme.text
                titleLabel.TextXAlignment = Enum.TextXAlignment.Left
                titleLabel.Text = options.Title or name
                titleLabel.Parent = row

                local descLabel = Instance.new("TextLabel")
                descLabel.Position = UDim2.fromOffset(12, 26)
                descLabel.Size = UDim2.new(1, -24, 0, 16)
                descLabel.BackgroundTransparency = 1
                descLabel.Active = false
                descLabel.Font = Enum.Font.Gotham
                descLabel.TextSize = 11
                descLabel.TextColor3 = Theme.muted
                descLabel.TextXAlignment = Enum.TextXAlignment.Left
                descLabel.TextTruncate = Enum.TextTruncate.AtEnd
                descLabel.Text = options.Description or ""
                descLabel.Parent = row

                local track = Instance.new("Frame")
                track.Position = UDim2.fromOffset(12, 46)
                track.Size = UDim2.new(1, -140, 0, 10)
                track.BackgroundColor3 = Theme.surface2
                track.BorderSizePixel = 0
                track.Active = true
                track.Parent = row
                corner(track, 5)

                local fill = Instance.new("Frame")
                fill.Size = UDim2.new(0, 0, 1, 0)
                fill.BackgroundColor3 = Theme.accent
                fill.BorderSizePixel = 0
                fill.Parent = track
                corner(fill, 5)

                local knob = Instance.new("Frame")
                knob.AnchorPoint = Vector2.new(0.5, 0.5)
                knob.Size = UDim2.fromOffset(16, 16)
                knob.BackgroundColor3 = Theme.knob
                knob.BorderSizePixel = 0
                knob.Parent = track
                corner(knob, 8)

                local valueLabel = Instance.new("TextLabel")
                valueLabel.Position = UDim2.new(1, -120, 46, 0)
                valueLabel.Size = UDim2.new(0, 110, 0, 20)
                valueLabel.BackgroundTransparency = 1
                valueLabel.Active = false
                valueLabel.Font = Enum.Font.GothamBold
                valueLabel.TextSize = 12
                valueLabel.TextColor3 = Theme.text
                valueLabel.TextXAlignment = Enum.TextXAlignment.Right
                valueLabel.Text = ""
                valueLabel.Parent = row

                local value = clamp(tonumber(options.Default) or min, min, max)
                value = roundTo(value, rounding)

                local function render()
                    local ratio = (value - min) / (max - min)
                    fill.Size = UDim2.new(ratio, 0, 1, 0)
                    knob.Position = UDim2.new(ratio, 0, 0.5, 0)
                    valueLabel.Text = formatNumber(value, rounding)
                end
                render()

                local option = makeOption(
                    function() return value end,
                    function(newValue)
                        value = clamp(tonumber(newValue) or min, min, max)
                        value = roundTo(value, rounding)
                        render()
                    end,
                    options.Callback
                )

                local function setFromRatio(ratio)
                    local newValue = min + (max - min) * clamp(ratio, 0, 1)
                    newValue = roundTo(newValue, rounding)
                    if newValue ~= value then
                        option._setValue(newValue)
                        option._fire(newValue)
                    end
                end

                option._track = track
                local dragging = false
                track.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = true
                        setFromRatio((input.Position - track.AbsolutePosition).X / math.max(1, track.AbsoluteSize.X))
                    end
                end)
                UserInputService.InputChanged:Connect(function(input)
                    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                        setFromRatio((input.Position - track.AbsolutePosition).X / math.max(1, track.AbsoluteSize.X))
                    end
                end)
                UserInputService.InputEnded:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = false
                    end
                end)
                Options[name] = option
                addRow(row)
                return option
            end

            function tab:AddInput(name, options)
                options = options or {}
                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, 0, 0, 60)
                row.BackgroundTransparency = 1

                local titleLabel = Instance.new("TextLabel")
                titleLabel.Position = UDim2.fromOffset(12, 7)
                titleLabel.Size = UDim2.new(1, -260, 0, 20)
                titleLabel.BackgroundTransparency = 1
                titleLabel.Active = false
                titleLabel.Font = Enum.Font.Gotham
                titleLabel.TextSize = 14
                titleLabel.TextColor3 = Theme.text
                titleLabel.TextXAlignment = Enum.TextXAlignment.Left
                titleLabel.Text = options.Title or name
                titleLabel.Parent = row

                local descLabel = Instance.new("TextLabel")
                descLabel.Position = UDim2.fromOffset(12, 28)
                descLabel.Size = UDim2.new(1, -260, 0, 18)
                descLabel.BackgroundTransparency = 1
                descLabel.Active = false
                descLabel.Font = Enum.Font.Gotham
                descLabel.TextSize = 12
                descLabel.TextColor3 = Theme.muted
                descLabel.TextXAlignment = Enum.TextXAlignment.Left
                descLabel.TextTruncate = Enum.TextTruncate.AtEnd
                descLabel.Text = options.Description or ""
                descLabel.Parent = row

                local box = Instance.new("TextBox")
                box.Position = UDim2.new(1, -240, 0.5, 0)
                box.AnchorPoint = Vector2.new(0, 0.5)
                box.Size = UDim2.fromOffset(230, 32)
                box.BackgroundColor3 = Theme.surface2
                box.BorderSizePixel = 0
                box.ClearTextOnFocus = false
                box.Text = tostring(options.Default or "")
                box.PlaceholderText = options.Placeholder or ""
                box.TextSize = 12
                box.TextColor3 = Theme.text
                box.TextXAlignment = Enum.TextXAlignment.Left
                box.Parent = row
                corner(box, 6)

                local suppress = false
                local option = makeOption(
                    function() return box.Text end,
                    function(value)
                        suppress = true
                        box.Text = tostring(value)
                        suppress = false
                    end,
                    options.Callback
                )

                local function onChange()
                    if suppress then
                        return
                    end
                    local value = box.Text
                    if options.Numeric then
                        local cleaned = string.gsub(value, "%D", "")
                        if cleaned ~= value then
                            suppress = true
                            box.Text = cleaned
                            suppress = false
                            value = cleaned
                        end
                    end
                    if not options.Finished then
                        option._fire(value)
                    end
                end

                box.Changed:Connect(function(property)
                    if property == "Text" then
                        onChange()
                    end
                end)
                box.FocusLost:Connect(function()
                    if options.Finished then
                        option._fire(box.Text)
                    end
                end)
                option._box = box
                Options[name] = option
                addRow(row)
                return option
            end

            function tab:AddButton(options)
                options = options or {}
                local row = Instance.new("TextButton")
                row.Size = UDim2.new(1, 0, 0, 58)
                row.BackgroundColor3 = Theme.surface
                row.BackgroundTransparency = 0.55
                row.AutoButtonColor = false
                row.BorderSizePixel = 0
                row.Text = ""

                local titleLabel = Instance.new("TextLabel")
                titleLabel.Position = UDim2.fromOffset(14, 7)
                titleLabel.Size = UDim2.new(1, -70, 0, 22)
                titleLabel.BackgroundTransparency = 1
                titleLabel.Active = false
                titleLabel.Font = Enum.Font.Gotham
                titleLabel.TextSize = 14
                titleLabel.TextColor3 = Theme.text
                titleLabel.TextXAlignment = Enum.TextXAlignment.Left
                titleLabel.Text = options.Title or ""
                titleLabel.Parent = row

                local descLabel = Instance.new("TextLabel")
                descLabel.Position = UDim2.fromOffset(14, 29)
                descLabel.Size = UDim2.new(1, -70, 0, 18)
                descLabel.BackgroundTransparency = 1
                descLabel.Active = false
                descLabel.Font = Enum.Font.Gotham
                descLabel.TextSize = 12
                descLabel.TextColor3 = Theme.muted
                descLabel.TextXAlignment = Enum.TextXAlignment.Left
                descLabel.TextWrapped = true
                descLabel.TextTruncate = Enum.TextTruncate.AtEnd
                descLabel.Text = options.Description or ""
                descLabel.Parent = row

                local arrow = Instance.new("TextLabel")
                arrow.Position = UDim2.new(1, -46, 0, 0)
                arrow.Size = UDim2.fromOffset(34, 58)
                arrow.BackgroundTransparency = 1
                arrow.Active = false
                arrow.Font = Enum.Font.GothamBold
                arrow.TextSize = 20
                arrow.TextColor3 = Theme.muted
                arrow.TextXAlignment = Enum.TextXAlignment.Center
                arrow.Text = ">"
                arrow.Parent = row

                row.MouseEnter:Connect(function()
                    tween(row, { BackgroundTransparency = 0.25 }, 0.12)
                end)
                row.MouseLeave:Connect(function()
                    tween(row, { BackgroundTransparency = 0.55 }, 0.12)
                end)
                row.MouseButton1Click:Connect(function()
                    if options.Callback then
                        options.Callback()
                    end
                end)
                addRow(row)
                return row
            end

            function tab:AddParagraph(options)
                options = options or {}
                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, 0, 0, 72)
                row.BackgroundTransparency = 1

                local titleLabel = Instance.new("TextLabel")
                titleLabel.Position = UDim2.fromOffset(12, 6)
                titleLabel.Size = UDim2.new(1, -24, 0, 20)
                titleLabel.BackgroundTransparency = 1
                titleLabel.Active = false
                titleLabel.Font = Enum.Font.GothamBold
                titleLabel.TextSize = 13
                titleLabel.TextColor3 = Theme.text
                titleLabel.TextXAlignment = Enum.TextXAlignment.Left
                titleLabel.Text = options.Title or ""
                titleLabel.Parent = row

                local content = Instance.new("TextLabel")
                content.Position = UDim2.fromOffset(12, 28)
                content.Size = UDim2.new(1, -24, 0, 40)
                content.BackgroundTransparency = 1
                content.Active = false
                content.Font = Enum.Font.Gotham
                content.TextSize = 12
                content.TextColor3 = Theme.muted
                content.TextXAlignment = Enum.TextXAlignment.Left
                content.TextYAlignment = Enum.TextYAlignment.Top
                content.TextWrapped = true
                content.Text = options.Content or ""
                content.Parent = row

                addRow(row)
                return row
            end

            tabs[#tabs + 1] = tab
            if not activeTab then
                selectTab(tab)
            end
            return tab
        end

        function window:Close()
            windowRoot:Destroy()
        end

        local minimized = false
        function window:Minimize()
            minimized = not minimized
            if minimized then
                sidebar.Visible = false
                body.Visible = false
                win.Size = UDim2.new(baseSize.X.Scale, baseSize.X.Offset, 0, 46)
            else
                sidebar.Visible = true
                body.Visible = true
                win.Size = baseSize
            end
        end

        minButton.MouseButton1Click:Connect(function()
            window:Minimize()
        end)
        closeButton.MouseButton1Click:Connect(function()
            window:Close()
        end)
        if config.MinimizeKey then
            UserInputService.InputBegan:Connect(function(input, processed)
                if not processed and input.KeyCode == config.MinimizeKey then
                    window:Minimize()
                end
            end)
        end

        window.BaseSize = baseSize
        return window
    end
end
local win = Fluent:CreateWindow({
    Title = "ByteHub Smoke",
    SubTitle = "UI library smoke test",
    TabWidth = 180,
    Size = UDim2.fromOffset(520, 360),
    Theme = "Black",
})

local tab = win:AddTab({ Title = "Test", Icon = "home" })
local toggle = tab:AddToggle("SmokeToggle", {
    Title = "Smoke Toggle",
    Description = "Bấm để test",
    Default = false,
})
toggle:OnChanged(function(value)
    print("[ByteHub Smoke] toggle:", value)
end)

tab:AddButton({
    Title = "Close",
    Description = "Đóng UI",
    Callback = function()
        win:Close()
    end,
})

Fluent:Notify({
    Title = "ByteHub Smoke",
    Content = "UI library loaded",
    Duration = 5,
})

print("[ByteHub Smoke] ready")
