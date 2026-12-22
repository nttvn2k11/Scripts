print("[ByteHub] gui test start")
local Players = game:GetService("Players")
local gui = Players.LocalPlayer:WaitForChild("PlayerGui")
local f = Instance.new("Frame")
f.Size = UDim2.fromOffset(200, 100)
f.Position = UDim2.fromScale(0.5, 0.5)
f.AnchorPoint = Vector2.new(0.5, 0.5)
f.BackgroundColor3 = Color3.new(1, 0, 0)
f.Parent = gui
local t = Instance.new("TextLabel")
t.Size = UDim2.fromScale(1, 1)
t.Text = "TEST UI"
t.TextScaled = true
t.TextColor3 = Color3.new(0, 0, 0)
t.Parent = f
print("[ByteHub] gui test end")
task.wait(15)
