-- src/bootstrap.lua
-- Player/PlayerGui bootstrap, UI window/Tabs registry (no remote library loads).
local player = game.Players.LocalPlayer
local gui = player:WaitForChild("PlayerGui") -- Get the player's PlayerGui

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MyButtonGui"
screenGui.Parent = gui

local button = Instance.new("TextButton") -- Use TextButton instead of ImageButton
button.Name = "MyButton"
button.Font = Enum.Font.SourceSansBold
button.Size = UDim2.new(0, 100, 0, 50) -- Set size
button.Position = UDim2.new(0, 10, 0.5, -25) -- Set position to the left with an X offset of 10 pixel
button.BackgroundColor3 = Color3.fromRGB(255,255,255) -- Set button background color to red

button.Text = "Stop Tween" -- Set button text
button.Parent = screenGui

local function onClick()
    toTarget(game:GetService("Players").LocalPlayer.Character.HumanoidRootPart.CFrame)
end

button.MouseButton1Click:Connect(onClick)

----------------------------------------------------------------------------------------------------------------------------------------------
-- Fluent is bundled in core/ui_lib.lua.
----------------------------------------------------------------------------------------------------------------------------------------------
local Window = Fluent:CreateWindow({
    Title = "Byte Hub",
    SubTitle = "by damthien | https://discord.gg/PF36rvJXN4",
    TabWidth = 160,
    Size = UDim2.fromOffset(500, 320),
    Acrylic = true,
    Theme = "Black",
    MinimizeKey = Enum.KeyCode.End
})
local Tabs = {
    profile = Window:AddTab({ Title = "Information", Icon = "scan-face" }),
    Main = Window:AddTab({ Title = "Main Farm", Icon = "home" }),
    Sea = Window:AddTab({ Title = "Sea Event", Icon = "anchor" }),
    Setting = Window:AddTab({ Title = "Settings", Icon = "settings" }),
    Status = Window:AddTab({ Title = "Server Stats", Icon = "activity" }),
    Stats = Window:AddTab({ Title = "Stats", Icon = "plus-circle" }),
    Player = Window:AddTab({ Title = "Player pvp", Icon = "baby" }),
    Teleport = Window:AddTab({ Title = "Teleport", Icon = "palmtree" }),
    Fruit = Window:AddTab({ Title = "Fruit Blox ESP", Icon = "apple" }),
    Raid = Window:AddTab({ Title = "Dungeon", Icon = "swords" }),
    Race = Window:AddTab({ Title = "Race Trial V4", Icon = "chevrons-right" }),
    Shop = Window:AddTab({ Title = "Shop", Icon = "shopping-cart" }),
	Misc = Window:AddTab({ Title = "Miscellaneous", Icon = "list-plus" }),
    Hop = Window:AddTab({ Title = "Hop Server", Icon = "wifi" }),
}
local Options = Fluent.Options
