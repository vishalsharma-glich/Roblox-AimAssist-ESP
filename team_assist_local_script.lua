
--[[
    TEAM ASSIST - Roblox Studio
    For testing in your own Roblox experience.
    Place this LocalScript in StarterPlayer > StarterPlayerScripts.

    Features:
    - Draggable premium UI
    - Aim assist against opposing teams
    - Enemy ESP
    - ON/OFF toggles

    Note: This is client-side visual assistance only.
    It does not fire weapons or apply multiplayer damage.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local AIM_ENABLED = false
local ESP_ENABLED = false
local AIM_SMOOTHNESS = 0.18
local MAX_SCREEN_DISTANCE = 220

local highlights = {}

-- Create UI
local oldGui = PlayerGui:FindFirstChild("TeamAssistUI")
if oldGui then
    oldGui:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "TeamAssistUI"
gui.ResetOnSpawn = false
gui.Parent = PlayerGui

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(260, 170)
panel.Position = UDim2.new(0, 24, 0.42, 0)
panel.BackgroundColor3 = Color3.fromRGB(18, 24, 38)
panel.BorderSizePixel = 0
panel.Parent = gui

Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(65, 120, 210)
stroke.Thickness = 1.5
stroke.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 36)
title.Position = UDim2.fromOffset(12, 7)
title.BackgroundTransparency = 1
title.Text = "TEAM ASSIST"
title.TextColor3 = Color3.fromRGB(235, 242, 255)
title.TextSize = 18
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = panel

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -24, 0, 20)
subtitle.Position = UDim2.fromOffset(12, 39)
subtitle.BackgroundTransparency = 1
subtitle.Text = "LOCAL STUDIO TESTING"
subtitle.TextColor3 = Color3.fromRGB(135, 157, 190)
subtitle.TextSize = 10
subtitle.Font = Enum.Font.GothamMedium
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = panel

local function makeToggle(text, y, callback)
    local enabled = false

    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -24, 0, 38)
    button.Position = UDim2.fromOffset(12, y)
    button.BackgroundColor3 = Color3.fromRGB(35, 46, 66)
    button.TextColor3 = Color3.fromRGB(235, 242, 255)
    button.TextSize = 13
    button.Font = Enum.Font.GothamSemibold
    button.Parent = panel

    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)

    local function refresh()
        button.Text = text .. (enabled and "   [ON]" or "   [OFF]")
        button.BackgroundColor3 = enabled
            and Color3.fromRGB(35, 105, 175)
            or Color3.fromRGB(35, 46, 66)
    end

    button.Activated:Connect(function()
        enabled = not enabled
        refresh()
        callback(enabled)
    end)

    refresh()
end

makeToggle("AIM ASSIST", 68, function(value)
    AIM_ENABLED = value
end)

makeToggle("ENEMY ESP", 112, function(value)
    ESP_ENABLED = value
end)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -24, 0, 18)
status.Position = UDim2.fromOffset(12, 151)
status.BackgroundTransparency = 1
status.Text = "Target: none"
status.TextColor3 = Color3.fromRGB(150, 180, 220)
status.TextSize = 10
status.Font = Enum.Font.Gotham
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = panel

-- Draggable panel
local dragging = false
local dragStart
local startPosition

panel.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = panel.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

local function isEnemy(player)
    return player ~= LocalPlayer
        and LocalPlayer.Team ~= nil
        and player.Team ~= nil
        and player.Team ~= LocalPlayer.Team
end

local function getRoot(player)
    local character = player.Character
    if not character then return nil end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")

    if not humanoid or humanoid.Health <= 0 or not root then
        return nil
    end

    return root
end

local function updateESP()
    for player, highlight in pairs(highlights) do
        if not player.Parent or not isEnemy(player)
            or not player.Character or not ESP_ENABLED then
            highlight:Destroy()
            highlights[player] = nil
        end
    end

    if not ESP_ENABLED then return end

    for _, player in ipairs(Players:GetPlayers()) do
        if isEnemy(player) and player.Character then
            local highlight = highlights[player]

            if not highlight or highlight.Parent ~= player.Character then
                if highlight then highlight:Destroy() end

                highlight = Instance.new("Highlight")
                highlight.Name = "TeamAssistEnemyHighlight"
                highlight.Adornee = player.Character
                highlight.FillColor = Color3.fromRGB(35, 135, 255)
                highlight.OutlineColor = Color3.fromRGB(220, 240, 255)
                highlight.FillTransparency = 0.72
                highlight.OutlineTransparency = 0.05
                highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                highlight.Parent = player.Character

                highlights[player] = highlight
            end
        end
    end
end

local function findTarget()
    local camera = workspace.CurrentCamera
    if not camera then return nil end

    local center = camera.ViewportSize / 2
    local bestPlayer = nil
    local bestDistance = MAX_SCREEN_DISTANCE

    for _, player in ipairs(Players:GetPlayers()) do
        if isEnemy(player) then
            local root = getRoot(player)

            if root then
                local point, onScreen =
                    camera:WorldToViewportPoint(root.Position)

                if onScreen and point.Z > 0 then
                    local distance = (
                        Vector2.new(point.X, point.Y) - center
                    ).Magnitude

                    if distance < bestDistance then
                        bestDistance = distance
                        bestPlayer = player
                    end
                end
            end
        end
    end

    return bestPlayer
end

local espTimer = 0

RunService.RenderStepped:Connect(function(deltaTime)
    espTimer += deltaTime

    if espTimer >= 0.25 then
        espTimer = 0
        updateESP()
    end

    if not AIM_ENABLED then
        status.Text = "Target: none"
        return
    end

    local target = findTarget()
    if not target then
        status.Text = "Target: none"
        return
    end

    local root = getRoot(target)
    local camera = workspace.CurrentCamera

    if root and camera then
        local desired = CFrame.lookAt(
            camera.CFrame.Position,
            root.Position
        )

        camera.CFrame = camera.CFrame:Lerp(
            desired,
            AIM_SMOOTHNESS
        )

        status.Text = "Target: " .. target.DisplayName
    end
end)

Players.PlayerRemoving:Connect(function(player)
    local highlight = highlights[player]
    if highlight then
        highlight:Destroy()
        highlights[player] = nil
    end
end)

script.Destroying:Connect(function()
    for _, highlight in pairs(highlights) do
        highlight:Destroy()
    end
    gui:Destroy()
end)
