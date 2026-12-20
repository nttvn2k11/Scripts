local a=...
assert(type(a)=="table","package importer not found")
assert(type(a.Import)=="function","Import not found")

local f=(getgenv or getrenv or getfenv)()

local b=f.game or game
local c=b:GetService("Players")
local d=b:GetService("ReplicatedStorage")
local e=b:GetService("Workspace")
local h=b:GetService("RunService")
local i=b:GetService("TeleportService")
local j=b:GetService("HttpService")
local k=b:GetService("VirtualInputManager")

local l=c.LocalPlayer
local m=l:WaitForChild("Data")
local n=m:WaitForChild("Level")
local o=m:WaitForChild("Beli")
local p=m:WaitForChild("Fragments")
local q=m:WaitForChild("Points")

local r=e:WaitForChild("Characters")
local s=e:WaitForChild("Enemies")
local t=e:WaitForChild("Map")

local u=h.RenderStepped
local v=h.Heartbeat
local w=h.Stepped

local x=0
local y=function(z)
	if(tick()-x)>0 then
		x=tick()+5
	end
end

local A={}
A.__index=A

function A:IsAlive(z)
	if not z then z=l.Character end
	if not z then return false end
	local aa=z:FindFirstChild("Humanoid")
	local ab=z:FindFirstChild("HumanoidRootPart")
	return aa and ab and aa.Health>0
end

function A:GetRoot(z)
	if not z then z=l.Character end
	if not z then return nil end
	return z:FindFirstChild("HumanoidRootPart")
end

function A:GetDistance(z,aa)
	if not z then z=l.Character end
	if not z then return math.huge end
	local ab=self:GetRoot(z)
	if not ab then return math.huge end
	if typeof(aa)=="Instance" then
		local ac=aa:FindFirstChild("HumanoidRootPart") or aa:FindFirstChild("RootPart")
		if ac then return (ab.Position-ac.Position).Magnitude end
		return (ab.Position-aa.Position).Magnitude
	end
	return (ab.Position-z).Magnitude
end

function A:EquipTool(z)
	if not self:IsAlive() then return false end
	local aa=l.Backpack:FindFirstChild(z)
	if aa then
		l.Character.Humanoid:EquipTool(aa)
		return true
	end
	return false
end

function A:InvokeRemote(z,...)
	local ac=d:FindFirstChild("Remotes")
	if not ac then return nil end
	local ad=ac:FindFirstChild(z)
	if not ad then return nil end
	return pcall(function() return ad:InvokeServer(...) end)
end

function A:FireRemote(z,...)
	local ac=d:FindFirstChild("Remotes")
	if not ac then return nil end
	local ad=ac:FindFirstChild(z)
	if not ad then return nil end
	return pcall(function() return ad:FireServer(...) end)
end

local B={}
B.Stats={Auto=false,Priority={"Melee","Defense","Sword","Gun","Fruit"}}
B.Quest={Auto=false}
B.Farm={Auto=false,BringDistance=50}
B.Fruit={AutoEat=false}
B.Teleport={}
B.Shop={AutoSword=false,AutoGun=false,AutoFighting=false,SwordName="Katana",GunName="Musket"}

function B:StatsManager()
	if not self.Stats.Auto then return end
	local aa=q.Value or 0
	if aa<=0 then return end
	for _,ab in ipairs(self.Stats.Priority) do
		if aa<=0 then break end
		pcall(function()
			d:FindFirstChild("Remotes"):InvokeServer("AddPoint",ab,1)
		end)
		aa=aa-1
	end
end

function B:QuestManager()
	if not self.Quest.Auto then return end
	local aa=n.Value or 0
end

function B:FarmManager()
	if not self.Farm.Auto then return end
	local aa=self:GetClosestEnemy()
	if aa then
		local ab=self:GetRoot(aa)
		if ab then
			local ac=self:GetRoot()
			if ac then
				ac.CFrame=ab.CFrame*CFrame.new(0,0,3)
			end
		end
		if(tick()-(self.LastAttack or 0))>=0.3 then
			self.LastAttack=tick()
			local ad=l.Character and l.Character:FindFirstChildOfClass("Tool")
			if ad then pcall(function() ad:Activate() end) end
		end
	else
		y()
	end
end

function B:GetClosestEnemy()
	local aa=math.huge
	local ab=nil
	for _,ac in ipairs(s:GetChildren()) do
		if ac:FindFirstChild("Humanoid") and ac:FindFirstChild("HumanoidRootPart") then
			local ad=self:GetDistance(l.Character,ac)
			if ad<aa then
				aa,ab=ad,ac
			end
		end
	end
	return ab
end

function B:FruitManager()
	if not self.Fruit.AutoEat then return end
	local aa=t:FindFirstChild("Fruit")
	if aa then
		local ab=self:GetRoot()
		if ab then
			ab.CFrame=aa:GetPivot()
			task.wait(0.5)
			pcall(function()
				d:FindFirstChild("Remotes"):InvokeServer("EatFruit",aa)
			end)
		end
	end
end

function B:ShopManager()
	if self.Shop.AutoSword then
		pcall(function() d:FindFirstChild("Remotes"):InvokeServer("BuyItem",self.Shop.SwordName) end)
	end
	if self.Shop.AutoGun then
		pcall(function() d:FindFirstChild("Remotes"):InvokeServer("BuyItem",self.Shop.GunName) end)
	end
	if self.Shop.AutoFighting then
		pcall(function() d:FindFirstChild("Remotes"):InvokeServer("BuyBlackLeg") end)
	end
end

function B:TeleportTo(z)
	local aa=self:GetRoot()
	if not aa then return false end
	local ab=self.Teleport[z]
	if not ab then return false end
	aa.CFrame=ab
	return true
end

B.Teleport["Starter Island"]=CFrame.new(0,0,0)
B.Teleport["Jungle"]=CFrame.new(-1200,0,0)
B.Teleport["Desert"]=CFrame.new(900,0,4300)
B.Teleport["Frozen Village"]=CFrame.new(1200,0,-1500)

local C={}
C.__index=C

function C.new()
	local z=setmetatable({},C)
	z.LastAttack=0
	return z
end

function C:Start()
	task.spawn(function()
		while task.wait(0.016) do
			B:StatsManager()
			B:QuestManager()
			B:FarmManager()
			B:FruitManager()
			B:ShopManager()
		end
	end)
end

local D=C.new()
D:Start()

-- ============================================
-- MENU (BLACK THEME) (Meme Sea)
-- ============================================
do
	local Menu = (a:Import"Menu")
	local UI = Menu:New("Redz Hub - Meme Sea")

	local TabMain = UI:AddTab("Main")
	local TabFarm = UI:AddTab("Farm")
	local TabStats = UI:AddTab("Stats")
	local TabFruit = UI:AddTab("Fruit")
	local TabShop = UI:AddTab("Shop")
	local TabTeleport = UI:AddTab("Teleport")
	local TabSettings = UI:AddTab("Settings")

	UI:AddToggle(TabMain, "Auto Farm", B.Farm.Auto or false, function(val) B.Farm.Auto = val end)
	UI:AddToggle(TabMain, "Auto Stats", B.Stats.Auto or false, function(val) B.Stats.Auto = val end)
	UI:AddToggle(TabMain, "Auto Eat Fruit", B.Fruit.AutoEat or false, function(val) B.Fruit.AutoEat = val end)

	UI:AddSlider(TabFarm, "Bring Distance", 10, 1000, B.Farm.BringDistance or 50, function(val) B.Farm.BringDistance = val end)

	UI:AddToggle(TabStats, "Auto Stats", B.Stats.Auto or false, function(val) B.Stats.Auto = val end)

	UI:AddToggle(TabFruit, "Auto Eat Fruit", B.Fruit.AutoEat or false, function(val) B.Fruit.AutoEat = val end)

	UI:AddToggle(TabShop, "Auto Buy Sword", B.Shop.AutoSword or false, function(val) B.Shop.AutoSword = val end)
	UI:AddToggle(TabShop, "Auto Buy Gun", B.Shop.AutoGun or false, function(val) B.Shop.AutoGun = val end)
	UI:AddToggle(TabShop, "Auto Buy Fighting", B.Shop.AutoFighting or false, function(val) B.Shop.AutoFighting = val end)

	for _, name in ipairs({"Starter Island", "Jungle", "Desert", "Frozen Village"}) do
		UI:AddButton(TabTeleport, "Go to " .. name, function()
			B:TeleportTo(name)
		end)
	end

	UI:AddSlider(TabSettings, "WalkSpeed", 16, 300, 16, function(val)
		local hum = l.Character and l.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = val end
	end)
	UI:AddButton(TabSettings, "Rejoin", function()
		i:Teleport(game.PlaceId, l)
	end)
	UI:AddButton(TabSettings, "Close Menu", function()
		UI.ScreenGui:Destroy()
	end)
end

-- ============================================
-- ANTI-AFK & AUTO-REJOIN (Meme Sea)
-- ============================================
do
	task.spawn(function()
		while task.wait(60) do
			pcall(function()
				local vc = game:GetService("VirtualUser")
				vc:CaptureController()
				vc:ClickButton2(Vector2.new())
			end)
		end
	end)

	local Players = game:GetService("Players")
	Players.LocalPlayer.OnTeleport:Connect(function(State)
		if State == Enum.TeleportState.Failed then
			task.wait(3)
			i:Teleport(game.PlaceId, l)
		end
	end)
end

return B
