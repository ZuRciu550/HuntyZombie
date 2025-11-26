local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local player = Players.LocalPlayer
local mouse = player:GetMouse()
if player:FindFirstChild("HuntyZombie_Loaded") then return end
local loadedFlag = Instance.new("BoolValue")
loadedFlag.Name = "HuntyZombie_Loaded"
loadedFlag.Parent = player
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
local Window = Rayfield:CreateWindow({
    Name = "Hunty Zombie / Velocity Hub",
    LoadingTitle = "Please wait",
    LoadingSubtitle = "By: Zurciu and DragonKing",
    ShowText = "Hunty Zombie / Velocity Hub",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "HuntyZombie",
        FileName = "Config"
    },
    KeySystem = false
})
Rayfield:Notify({
    Title = "Hunty Zombie",
    Content = "Script loaded! Previous settings restored.",
    Duration = 5
})
local MainTab    = Window:CreateTab("Main", 4483362458)
local EndlessTab = Window:CreateTab("Endless", 4483362458)
local RaidTab    = Window:CreateTab("Raid", 4483362458)  
MainTab:CreateButton({
    Name = "Go to Lobby",
    Callback = function()
        Rayfield:Notify({ Title = "Teleport", Content = "Teleporting to Lobby...", Duration = 4 })
        TeleportService:Teleport(103754275310547, player)
    end
})
MainTab:CreateToggle({
    Name = "Anti AFK",
    CurrentValue = false,
    Flag = "AntiAfkToggle",
    Callback = function(state)
        if state then
            player.Idled:Connect(function()
                VirtualUser:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
                task.wait(1)
                VirtualUser:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
            end)
        end
    end
})
local isFarming = false
local farmThread, farmConnection
local function isZombieDead(model)
    local bar = model:FindFirstChild("Head")
        and model.Head:FindFirstChild("EntityHealth")
        and model.Head.EntityHealth:FindFirstChild("HealthBar")
        and model.Head.EntityHealth.HealthBar:FindFirstChild("Bar")
    if bar and bar:IsA("Frame") then
        return bar.Size == UDim2.new(0,0,1,0)
    end
    return true
end
local function getAliveZombies()
    local alive = {}
    local folder = workspace:FindFirstChild("Entities") and workspace.Entities:FindFirstChild("Zombie")
    if folder then
        for _, model in folder:GetChildren() do
            if model:IsA("Model") and not isZombieDead(model) then
                table.insert(alive, model)
            end
        end
    end
    return alive
end
local function rapidFreeze(pos)
    local char = player.Character or player.CharacterAdded:Wait()
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local start = tick()
    farmConnection = RunService.Heartbeat:Connect(function()
        if tick() - start > 0.1 then farmConnection:Disconnect() return end
        hrp.CFrame = CFrame.new(pos)
        VirtualUser:Button1Down(Vector2.new(mouse.X, mouse.Y), workspace.CurrentCamera.CFrame)
    end)
    task.delay(0.1, function()
        if farmConnection then farmConnection:Disconnect() end
        VirtualUser:Button1Up(Vector2.new(mouse.X, mouse.Y), workspace.CurrentCamera.CFrame)
    end)
end
local function startFarm()
    if farmThread then return end
    farmThread = task.spawn(function()
        while Rayfield.Flags["AutoFarmToggle"].CurrentValue do
            local zombies = getAliveZombies()
            if #zombies = 0 then task.wait(0.5)
            else
                for _, zombie in ipairs(zombies) do
                    if not Rayfield.Flags["AutoFarmToggle"].CurrentValue then break end
                    while not isZombieDead(zombie) and Rayfield.Flags["AutoFarmToggle"].CurrentValue do
                        local root = zombie:FindFirstChild("HumanoidRootPart") 
                            or zombie:FindFirstChild("Torso") 
                            or zombie.PrimaryPart 
                            or zombie:FindFirstChildWhichIsA("BasePart")
                        if root then
                            rapidFreeze(Vector3.new(root.Position.X, root.Position.Y + 8.5, root.Position.Z))
                        end
                        task.wait(0.11)
                    end
                    task.wait(0.05)
                end
            end
            task.wait(0.1)
        end
    end)
end
EndlessTab:CreateToggle({
    Name = "Auto Farm (Island)",
    CurrentValue = false,
    Flag = "AutoFarmToggle",
    Callback = function(state)
        if state then
            Rayfield:Notify({ Title = "Auto Farm", Content = "Started!", Duration = 4 })
            startFarm()
        else
            Rayfield:Notify({ Title = "Auto Farm", Content = "Stopped!", Duration = 4 })
            if farmThread then task.cancel(farmThread) farmThread = nil end
            if farmConnection then farmConnection:Disconnect() end
            VirtualUser:Button1Up(Vector2.new(mouse.X, mouse.Y), workspace.CurrentCamera.CFrame)
        end
    end
})
EndlessTab:CreateToggle({
    Name = "Auto Perk (Spam E)",
    CurrentValue = false,
    Flag = "AutoPerkToggle",
    Callback = function(state)
        if state then
            local conn
            conn = RunService.Heartbeat:Connect(function()
                if not Rayfield.Flags["AutoPerkToggle"].CurrentValue then conn:Disconnect() return end
                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                task.wait(0.05)
                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
                task.wait(0.95)
            end)
        end
    end
})
local raidFarmThread, raidConn
local originalPos
RaidTab:CreateToggle({
    Name = "Farm Raid",
    CurrentValue = false,
    Flag = "RaidFarmToggle",
    Callback = function(state)
        if state then
            Rayfield:Notify({ Title = "Raid Farm", Content = "Started!", Duration = 4 })
            raidFarmThread = task.spawn(function()
                while Rayfield.Flags["RaidFarmToggle"].CurrentValue do
                    local doorsFolder = workspace:FindFirstChild("School") and workspace.School:FindFirstChild("Doors")
                    if doorsFolder then
                        for _, doorModel in ipairs(doorsFolder:GetChildren()) do
                            if not Rayfield.Flags["RaidFarmToggle"].CurrentValue then break end
                            if doorModel:IsA("Model") then
                                local part = doorModel.PrimaryPart or doorModel:FindFirstChildWhichIsA("BasePart")
                                if part then
                                    for i = 1, 30 do -- çok hızlı
                                        player.Character.HumanoidRootPart.CFrame = part.CFrame + Vector3.new(0, 5, 0)
                                        task.wait()
                                    end
                                end
                            end
                        end
                    end
                    local zombies = getAliveZombies()
                    for _, zombie in ipairs(zombies) do
                        if not Rayfield.Flags["RaidFarmToggle"].CurrentValue then break end
                        while not isZombieDead(zombie) and Rayfield.Flags["RaidFarmToggle"].CurrentValue do
                            local root = zombie:FindFirstChild("HumanoidRootPart") or zombie.PrimaryPart
                            if root then
                                rapidFreeze(root.Position + Vector3.new(0, 9, 0))
                            end
                            task.wait(0.11)
                        end
                    end
                    task.wait(0.3)
                end
            end)
        else
            Rayfield:Notify({ Title = "Raid Farm", Content = "Stopped!", Duration = 4 })
            if raidFarmThread then task.cancel(raidFarmThread) raidFarmThread = nil end
            if raidConn then raidConn:Disconnect() end
        end
    end
})
RaidTab:CreateButton({
    Name = "Open All Doors",
    Callback = function()
        Rayfield:Notify({ Title = "Open All Doors", Content = "Opening doors...", Duration = 4 })
        local char = player.Character or player.CharacterAdded:Wait()
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then originalPos = hrp.CFrame end
        local doorsFolder = workspace:FindFirstChild("School") and workspace.School:FindFirstChild("Doors")
        if doorsFolder then
            for _, doorModel in ipairs(doorsFolder:GetChildren()) do
                if doorModel:IsA("Model") then
                    local pivot = doorModel.WorldPivot
                    for i = 1, 35 do
                        hrp.CFrame = pivot + Vector3.new(0, 5, 0)
                        task.wait(0.05) -- yavaş
                    end
                end
            end
        end
        if originalPos and hrp then
            hrp.CFrame = originalPos
        end
        Rayfield:Notify({ Title = "Open All Doors", Content = "Finished & returned!", Duration = 4 })
    end
})
RaidTab:CreateToggle({
    Name = "Auto Perk (Spam E)",
    CurrentValue = false,
    Flag = "AutoPerkToggle",
    Callback = function(state)
        if state then
            local conn
            conn = RunService.Heartbeat:Connect(function()
                if not Rayfield.Flags["AutoPerkToggle"].CurrentValue then conn:Disconnect() return end
                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                task.wait(0.05)
                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
                task.wait(0.95)
            end)
        end
    end
})
