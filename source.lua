-- LocalScript: StarterPlayerScripts
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local player = Players.LocalPlayer

-- Ayarlar
local hoverHeight = 13 -- havada asılı kalma yüksekliği
local pulsesPerTarget = 20 -- her target için ışınlanma sayısı
local pulseInterval = 0.05 -- her döngüde bekleme
local waitAfterCycle = 1 -- tüm zombiler bitince bekleme
local flySpeed = 5 -- karakterin yukarı çıkma hızı (stud/s)

-- GUI
local gui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
gui.Name = "AutoAttackGui"

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 350, 0, 220)
frame.Position = UDim2.new(0.5, -175, 0.5, -110)
frame.BackgroundColor3 = Color3.fromRGB(120, 20, 200)
frame.BackgroundTransparency = 0.3
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, -20, 0, 30)
title.Position = UDim2.new(0, 10, 0, 10)
title.BackgroundTransparency = 1
title.Text = "Auto Attack v2"
title.Font = Enum.Font.GothamBold
title.TextSize = 20
title.TextColor3 = Color3.new(1, 1, 1)

-- Start/Stop Button
local btn = Instance.new("TextButton", frame)
btn.Size = UDim2.new(1, -20, 0, 50)
btn.Position = UDim2.new(0, 10, 0, 50)
btn.Text = "Start Auto Attack"
btn.Font = Enum.Font.GothamBold
btn.TextSize = 18
btn.BackgroundColor3 = Color3.fromRGB(120, 20, 200)
btn.BackgroundTransparency = 0.3
btn.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 12)

-- Back to Lobby Button
local backBtn = Instance.new("TextButton", frame)
backBtn.Size = UDim2.new(1, -20, 0, 40)
backBtn.Position = UDim2.new(0, 10, 0, 110)
backBtn.Text = "Back to Lobby"
backBtn.Font = Enum.Font.GothamBold
backBtn.TextSize = 18
backBtn.BackgroundColor3 = Color3.fromRGB(120, 20, 200)
backBtn.BackgroundTransparency = 0.3
backBtn.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", backBtn).CornerRadius = UDim.new(0, 12)

-- Gizle Butonu (-)
local hideBtn = Instance.new("TextButton", frame)
hideBtn.Size = UDim2.new(0, 30, 0, 30)
hideBtn.Position = UDim2.new(1, -40, 0, 10)
hideBtn.Text = "-"
hideBtn.Font = Enum.Font.GothamBold
hideBtn.TextSize = 20
hideBtn.BackgroundColor3 = Color3.fromRGB(90, 0, 150)
hideBtn.BackgroundTransparency = 0.3
hideBtn.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", hideBtn).CornerRadius = UDim.new(0, 12)

-- Kapatma Butonu (X)
local closeBtn = Instance.new("TextButton", frame)
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -80, 0, 10)
closeBtn.Text = "X"
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 20
closeBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
closeBtn.BackgroundTransparency = 0.3
closeBtn.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 12)

-- State
local running = false
local createdParts = {}
local followConns = {}
local flying = false

-- Helpers
local function getHRP()
	local c = player.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end

local function findNearbyBasePart(obj)
	if not obj then return nil end
	if obj:IsA("BasePart") then return obj end
	for _, d in ipairs(obj:GetDescendants()) do
		if d:IsA("BasePart") then return d end
	end
	return nil
end

local function makeHoverPart(model)
	if createdParts[model] and createdParts[model].Parent then return createdParts[model] end
	local base = model:FindFirstChild("HumanoidRootPart") or findNearbyBasePart(model)
	if not base then return nil end
	local p = Instance.new("Part")
	p.Name = "HoverPart"
	p.Size = Vector3.new(1,1,1)
	p.Transparency = 1
	p.CanCollide = false
	p.Anchored = true
	p.CFrame = base.CFrame + Vector3.new(0, hoverHeight, 0)
	p.Parent = workspace
	createdParts[model] = p
	return p
end

local function cleanupPart(model)
	local p = createdParts[model]
	if p and p.Parent then p:Destroy() end
	createdParts[model] = nil
end

local function triggerPromptsForModel(model, hoverCFrame)
	local hrp = getHRP()
	if not hrp then return end
	for _, obj in ipairs(model:GetDescendants()) do
		if obj:IsA("ProximityPrompt") then
			local refPart = obj.Parent:IsA("BasePart") and obj.Parent or findNearbyBasePart(obj.Parent)
			if refPart then
				pcall(function()
					hrp.CFrame = refPart.CFrame + Vector3.new(0, hoverHeight, 0)
					if obj.InputHoldBegin then
						obj:InputHoldBegin()
						task.wait(0.02)
						obj:InputHoldEnd()
					elseif obj.Trigger then
						obj:Trigger()
					end
				end)
			end
			if hrp and hoverCFrame then pcall(function() hrp.CFrame = hoverCFrame end) end
			task.wait(0.01)
		end
	end
end

local function activateToolOnce()
	local char = player.Character
	if not char then return end
	local tool = char:FindFirstChildOfClass("Tool")
	if tool then pcall(function() tool:Activate() end) end
end

-- Uçuş döngüsü
local function startFlying()
	if flying then return end
	flying = true
	task.spawn(function()
		while flying do
			local hrp = getHRP()
			if hrp then
				hrp.CFrame = hrp.CFrame + Vector3.new(0, flySpeed * pulseInterval, 0)
			end
			task.wait(pulseInterval)
		end
	end)
end

local function stopFlying()
	flying = false
end

-- Auto Attack Loop
local function autoLoop()
	startFlying()
	while running do
		local entitiesFolder = workspace:FindFirstChild("Entities")
		local zombiesFolder = entitiesFolder and entitiesFolder:FindFirstChild("Zombie")
		if not zombiesFolder then task.wait(1) else
			for _, zombie in ipairs(zombiesFolder:GetChildren()) do
				if not running then break end
				if zombie:IsA("Model") then
					for _, target in ipairs(zombie:GetChildren()) do
						if not running then break end
						if not (target:IsA("Model") or target:IsA("BasePart")) then continue end
						local hover = makeHoverPart(target)
						if not hover then continue end
						for i=1,pulsesPerTarget do
							if not running then break end
							local hrp = getHRP()
							local hoverC = hover and hover.Parent and hover.CFrame or nil
							if hrp and hoverC then
								pcall(function() hrp.CFrame = hoverC end)
								pcall(function() triggerPromptsForModel(target, hoverC) end)
								pcall(activateToolOnce)
							end
							task.wait(pulseInterval)
						end
						cleanupPart(target)
					end
				end
			end
		end
		task.wait(waitAfterCycle)
	end
	stopFlying()
end

-- Buttons
btn.Activated:Connect(function()
	if running then
		running = false
		stopFlying()
		btn.Text = "Start Auto Attack"
	else
		running = true
		startFlying()
		btn.Text = "Stop Auto Attack"
		task.spawn(autoLoop)
	end
end)

backBtn.Activated:Connect(function()
	TeleportService:Teleport(103754275310547, player)
end)

hideBtn.Activated:Connect(function()
	frame.Visible = false
end)

closeBtn.Activated:Connect(function()
	running = false
	flying = false
	gui:Destroy()
end)

-- K tuşu ile aç/kapat
UIS.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.K then
		frame.Visible = not frame.Visible
	end
end)

print("Script hazır kral. Auto Attack havada uçuyor, X kapatır, - gizler, K açar/kapatır.")
