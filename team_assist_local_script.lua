-- TEAM ASSIST PRO
-- Roblox Executor Script.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local settings = {
    AimAssist = false,
    Aimbot = false,
    ESP = false,
    HealthESP = false,
    DistanceESP = false,
    AimSmoothness = 0.15,
    MaxDistance = 500
}

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "TeamAssistPro"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(270, 390)
main.Position = UDim2.new(0, 30, 0.3, 0)
main.BackgroundColor3 = Color3.fromRGB(20, 22, 32)
main.BorderSizePixel = 0
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(90, 110, 190)
stroke.Thickness = 1.5
stroke.Parent = main

-- Title
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 48)
title.BackgroundTransparency = 1
title.Text = "TEAM ASSIST PRO"
title.TextColor3 = Color3.fromRGB(120, 160, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 19
title.Parent = main

-- Dragging
local dragging = false
local dragStart
local startPosition

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

-- Toggle creator
local function createToggle(name, setting, y)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -24, 0, 38)
    button.Position = UDim2.fromOffset(12, y)
    button.BackgroundColor3 = Color3.fromRGB(42, 45, 62)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamSemibold
    button.TextSize = 14
    button.Parent = main

    Instance.new("UICorner", button).CornerRadius =
        UDim.new(0, 8)

    local function update()
        button.Text = name .. "   " ..
            (settings[setting] and "ON" or "OFF")

        button.BackgroundColor3 = settings[setting]
            and Color3.fromRGB(35, 125, 90)
            or Color3.fromRGB(42, 45, 62)
    end

    button.MouseButton1Click:Connect(function()
        settings[setting] = not settings[setting]
        update()
    end)

    update()
end

createToggle("AIM ASSIST", "AimAssist", 55)
createToggle("AIMBOT", "Aimbot", 99)
createToggle("PLAYER ESP", "ESP", 143)
createToggle("HEALTH ESP", "HealthESP", 187)
createToggle("DISTANCE ESP", "DistanceESP", 231)

-- Smoothness slider
local sliderLabel = Instance.new("TextLabel")
sliderLabel.Size = UDim2.new(1, -24, 0, 25)
sliderLabel.Position = UDim2.fromOffset(12, 280)
sliderLabel.BackgroundTransparency = 1
sliderLabel.Text = "AIM SMOOTHNESS"
sliderLabel.TextColor3 = Color3.new(1, 1, 1)
sliderLabel.Font = Enum.Font.GothamBold
sliderLabel.TextSize = 12
sliderLabel.Parent = main

local slider = Instance.new("TextButton")
slider.Size = UDim2.new(1, -24, 0, 30)
slider.Position = UDim2.fromOffset(12, 305)
slider.BackgroundColor3 = Color3.fromRGB(55, 65, 95)
slider.TextColor3 = Color3.new(1, 1, 1)
slider.Text = "Smoothness: 15%"
slider.Parent = main

slider.MouseButton1Click:Connect(function()
    settings.AimSmoothness =
        settings.AimSmoothness + 0.05

    if settings.AimSmoothness > 0.5 then
        settings.AimSmoothness = 0.05
    end

    slider.Text = "Smoothness: " ..
        math.floor(settings.AimSmoothness * 100) .. "%"
end)

-- Player ESP
local espObjects = {}

local function removeESP(target)
    local objects = espObjects[target]
    if objects then
        for _, object in pairs(objects) do
            object:Destroy()
        end
        espObjects[target] = nil
    end
end

local function updateESP(target)
    if target == player then return end

    local character = target.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")

    if not character or not humanoid or not root then
        removeESP(target)
        return
    end

    if not settings.ESP or target.Team == player.Team then
        removeESP(target)
        return
    end

    if not espObjects[target] then
        local highlight = Instance.new("Highlight")
        highlight.FillColor = Color3.fromRGB(255, 55, 65)
        highlight.OutlineColor = Color3.new(1, 1, 1)
        highlight.Parent = character

        local billboard = Instance.new("BillboardGui")
        billboard.Size = UDim2.fromOffset(150, 45)
        billboard.StudsOffset = Vector3.new(0, 3, 0)
        billboard.AlwaysOnTop = true
        billboard.Parent = root

        local label = Instance.new("TextLabel")
        label.Size = UDim2.fromScale(1, 1)
        label.BackgroundTransparency = 1
        label.TextColor3 = Color3.new(1, 1, 1)
        label.TextStrokeTransparency = 0
        label.Font = Enum.Font.GothamBold
        label.TextSize = 13
        label.Parent = billboard

        espObjects[target] = {
            highlight,
            billboard,
            label
        }
    end

    local objects = espObjects[target]
    local distance = (root.Position - camera.CFrame.Position).Magnitude

    objects[3].Text = target.Name

    if settings.DistanceESP then
        objects[3].Text = objects[3].Text ..
            "\n" .. math.floor(distance) .. " studs"
    end

    if settings.HealthESP then
        objects[3].Text = objects[3].Text ..
            "\nHP: " .. math.floor(humanoid.Health)
    end
end

-- Find nearest valid enemy
local function getNearestEnemy()
    local nearest
    local shortest = settings.MaxDistance

    local myRoot = player.Character and
        player.Character:FindFirstChild("HumanoidRootPart")

    if not myRoot then return nil end

    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= player and target.Team ~= player.Team then
            local character = target.Character
            local root = character and
                character:FindFirstChild("HumanoidRootPart")
            local humanoid = character and
                character:FindFirstChildOfClass("Humanoid")

            if root and humanoid and humanoid.Health > 0 then
                local distance =
                    (root.Position - myRoot.Position).Magnitude

                if distance < shortest then
                    shortest = distance
                    nearest = target
                end
            end
        end
    end

    return nearest
end

-- Main update
RunService.RenderStepped:Connect(function()
    for _, target in ipairs(Players:GetPlayers()) do
        updateESP(target)
    end

    if settings.AimAssist or settings.Aimbot then
        local target = getNearestEnemy()

        -- Target selection only.
        -- Add your game's validated weapon/camera
        -- integration here.
    end
end)

Players.PlayerRemoving:Connect(removeESP)

print("TEAM ASSIST PRO loaded!")
