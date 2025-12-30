local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer

print("by CL1CKS")

local ESPEnabled = true
local ShowEnemies = true
local ShowTeam = true
local ShowNames = true
local ShowDistance = true
local MaxDistance = 500

local ESPFolder = Instance.new("Folder")
ESPFolder.Name = "PlayerESP_CL1CKS"
ESPFolder.Parent = CoreGui

local ESPCache = {}

local function CreatePlayerESP(targetPlayer)
    if not targetPlayer.Character then return end
    local head = targetPlayer.Character:FindFirstChild("Head")
    if not head then return end
    
    local espId = "ESP_" .. targetPlayer.UserId
    
    if ESPCache[espId] then
        ESPCache[espId]:Destroy()
    end
    
    local Highlight = Instance.new("Highlight")
    Highlight.Name = espId
    Highlight.Adornee = targetPlayer.Character
    Highlight.FillTransparency = 0.5
    Highlight.OutlineTransparency = 0
    Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    
    if targetPlayer == player then
        Highlight.FillColor = Color3.fromRGB(0, 255, 0)
        Highlight.OutlineColor = Color3.fromRGB(0, 200, 0)
    else
        if targetPlayer.Team and player.Team and targetPlayer.Team == player.Team then
            Highlight.FillColor = Color3.fromRGB(0, 100, 255)
            Highlight.OutlineColor = Color3.fromRGB(0, 80, 200)
        else
            Highlight.FillColor = Color3.fromRGB(255, 50, 50)
            Highlight.OutlineColor = Color3.fromRGB(200, 30, 30)
        end
    end
    
    Highlight.Parent = ESPFolder
    
    if ShowNames then
        local Billboard = Instance.new("BillboardGui")
        Billboard.Name = "Billboard_" .. espId
        Billboard.Adornee = head
        Billboard.Size = UDim2.new(0, 200, 0, 50)
        Billboard.StudsOffset = Vector3.new(0, 3, 0)
        Billboard.AlwaysOnTop = true
        Billboard.MaxDistance = 1000
        
        local TextLabel = Instance.new("TextLabel")
        TextLabel.Size = UDim2.new(1, 0, 1, 0)
        TextLabel.BackgroundTransparency = 1
        TextLabel.TextColor3 = Highlight.FillColor
        TextLabel.TextSize = 14
        TextLabel.Font = Enum.Font.GothamBold
        TextLabel.TextStrokeTransparency = 0.5
        
        local distance = ""
        if ShowDistance and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local playerPos = player.Character.HumanoidRootPart.Position
            local targetPos = head.Position
            distance = " [" .. math.floor((playerPos - targetPos).Magnitude) .. " studs]"
        end
        
        TextLabel.Text = targetPlayer.Name .. distance
        TextLabel.Parent = Billboard
        Billboard.Parent = ESPFolder
    end
    
    ESPCache[espId] = Highlight
    
    targetPlayer.CharacterAdded:Connect(function()
        task.wait(1)
        CreatePlayerESP(targetPlayer)
    end)
end

local function UpdateESP()
    for _, child in pairs(ESPFolder:GetChildren()) do
        if child:IsA("Highlight") then
            child:Destroy()
        end
    end
    
    ESPCache = {}
    
    if not ESPEnabled then return end
    
    for _, targetPlayer in pairs(Players:GetPlayers()) do
        if not targetPlayer.Character then continue end
        
        local head = targetPlayer.Character:FindFirstChild("Head")
        if not head then continue end
        
        if ShowDistance and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local distance = (player.Character.HumanoidRootPart.Position - head.Position).Magnitude
            if distance > MaxDistance then continue end
        end
        
        if targetPlayer == player and not ShowTeam then continue end
        
        if targetPlayer.Team and player.Team then
            if targetPlayer.Team == player.Team and not ShowTeam then continue end
            if targetPlayer.Team ~= player.Team and not ShowEnemies then continue end
        end
        
        CreatePlayerESP(targetPlayer)
    end
end

Players.PlayerAdded:Connect(function(newPlayer)
    if ESPEnabled then
        CreatePlayerESP(newPlayer)
    end
end)

Players.PlayerRemoving:Connect(function(leftPlayer)
    local espId = "ESP_" .. leftPlayer.UserId
    if ESPCache[espId] then
        ESPCache[espId]:Destroy()
        ESPCache[espId] = nil
    end
end)

RunService.Heartbeat:Connect(function()
    if ESPEnabled then
        UpdateESP()
    else
        for _, child in pairs(ESPFolder:GetChildren()) do
            child:Destroy()
        end
        ESPCache = {}
    end
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    
    if input.KeyCode == Enum.KeyCode.F5 then
        ESPEnabled = not ESPEnabled
        print("Player ESP " .. (ESPEnabled and "ENABLED" or "DISABLED"))
    end
end)

for _, targetPlayer in pairs(Players:GetPlayers()) do
    CreatePlayerESP(targetPlayer)
end

