-- TEAM ASSIST
-- For your own Roblox Studio game
-- Place inside StarterPlayer > StarterPlayerScripts

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer

local settings = {
    AimAssist = false,
    EnemyESP = false,
    AutoShoot = false
}

local gui = Instance.new("ScreenGui")
gui.Name = "TeamAssist"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(230, 200)
frame.Position = UDim2.new(0, 30, 0.4, 0)
frame.BackgroundColor3 = Color3.fromRGB(22, 22, 32)
frame.Parent = gui

Instance.new("UICorner", frame).CornerRadius =
    UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 42)
title.BackgroundTransparency = 1
title.Text = "TEAM ASSIST"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 20
title.Font = Enum.Font.GothamBold
title.Parent = frame

-- Draggable panel
local dragging = false
local dragStart
local startPosition

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = frame.Position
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

        frame.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

-- Toggle buttons
local function createToggle(name, setting, y)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -20, 0, 38)
    button.Position = UDim2.fromOffset(10, y)
    button.BackgroundColor3 = Color3.fromRGB(55, 55, 70)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.TextSize = 14
    button.Font = Enum.Font.GothamBold
    button.Parent = frame

    Instance.new("UICorner", button).CornerRadius =
        UDim.new(0, 8)

    local function update()
        button.Text = name .. " : " ..
            (settings[setting] and "ON" or "OFF")

        button.BackgroundColor3 = settings[setting]
            and Color3.fromRGB(30, 150, 90)
            or Color3.fromRGB(55, 55, 70)
    end

    button.MouseButton1Click:Connect(function()
        settings[setting] = not settings[setting]
        update()
    end)

    update()
end

createToggle("AIM ASSIST", "AimAssist", 50)
createToggle("ENEMY ESP", "EnemyESP", 94)
createToggle("AUTO SHOOT", "AutoShoot", 138)

-- Find nearest enemy
local function getNearestEnemy()
    local nearest = nil
    local shortestDistance = math.huge

    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= player and target.Team ~= player.Team then
            local character = target.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")

            if root and humanoid and humanoid.Health > 0 then
                local myRoot = player.Character
                    and player.Character:FindFirstChild("HumanoidRootPart")

                if myRoot then
                    local distance = (root.Position - myRoot.Position).Magnitude

                    if distance < shortestDistance then
                        shortestDistance = distance
                        nearest = target
                    end
                end
            end
        end
    end

    return nearest
end

-- Enemy ESP
local highlights = {}

RunService.RenderStepped:Connect(function()
    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= player then
            local character = target.Character

            if settings.EnemyESP
            and target.Team ~= player.Team
            and character then

                if not highlights[target] then
                    local highlight = Instance.new("Highlight")
                    highlight.FillColor = Color3.fromRGB(255, 50, 50)
                    highlight.OutlineColor = Color3.new(1, 1, 1)
                    highlight.Parent = character
                    highlights[target] = highlight
                end
            else
                if highlights[target] then
                    highlights[target]:Destroy()
                    highlights[target] = nil
                end
            end
        end
    end

    if settings.AimAssist or settings.AutoShoot then
        local target = getNearestEnemy()

        -- Target selection is ready.
        -- Add your own server-validated weapon firing
        -- implementation here.
    end
end)

Players.PlayerRemoving:Connect(function(target)
    if highlights[target] then
        highlights[target]:Destroy()
        highlights[target] = nil
    end
end)

print("TEAM ASSIST loaded successfully!")
