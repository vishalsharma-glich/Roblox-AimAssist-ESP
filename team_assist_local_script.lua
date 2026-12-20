-- TEAM ADMIN PANEL
-- LocalScript inside StarterPlayerScripts

local Players = game:GetService("Players")
local player = Players.LocalPlayer

local ADMIN_IDS = {
    10824348437
}

if not table.find(ADMIN_IDS, player.UserId) then
    return
end

local gui = Instance.new("ScreenGui")
gui.Name = "TeamAdminPanel"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(320, 380)
main.Position = UDim2.new(0.5, -160, 0.5, -190)
main.BackgroundColor3 = Color3.fromRGB(20, 22, 32)
main.Parent = gui

Instance.new("UICorner", main).CornerRadius =
    UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 45)
title.BackgroundColor3 = Color3.fromRGB(40, 45, 65)
title.Text = "TEAM ADMIN PANEL"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.Parent = main

Instance.new("UICorner", title).CornerRadius =
    UDim.new(0, 12)

-- Draggable panel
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

game:GetService("UserInputService").InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

game:GetService("UserInputService").InputChanged:Connect(function(input)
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

local refresh = Instance.new("TextButton")
refresh.Size = UDim2.new(1, -20, 0, 35)
refresh.Position = UDim2.fromOffset(10, 55)
refresh.Text = "REFRESH PLAYER LIST"
refresh.BackgroundColor3 = Color3.fromRGB(65, 90, 160)
refresh.TextColor3 = Color3.new(1, 1, 1)
refresh.Font = Enum.Font.GothamBold
refresh.Parent = main

local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -20, 0, 180)
list.Position = UDim2.fromOffset(10, 100)
list.BackgroundColor3 = Color3.fromRGB(30, 33, 45)
list.BorderSizePixel = 0
list.ScrollBarThickness = 5
list.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 5)
layout.Parent = list

local function updatePlayers()
    for _, child in ipairs(list:GetChildren()) do
        if child:IsA("TextLabel") then
            child:Destroy()
        end
    end

    for _, target in ipairs(Players:GetPlayers()) do
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -10, 0, 30)
        label.BackgroundColor3 = Color3.fromRGB(48, 52, 68)
        label.TextColor3 = Color3.new(1, 1, 1)
        label.Text = target.Name
        label.Font = Enum.Font.Gotham
        label.TextSize = 14
        label.Parent = list
    end

    list.CanvasSize = UDim2.fromOffset(
        0, layout.AbsoluteContentSize.Y + 10
    )
end

refresh.MouseButton1Click:Connect(updatePlayers)

local hide = Instance.new("TextButton")
hide.Size = UDim2.new(1, -20, 0, 35)
hide.Position = UDim2.fromOffset(10, 330)
hide.Text = "CLOSE PANEL"
hide.BackgroundColor3 = Color3.fromRGB(170, 55, 65)
hide.TextColor3 = Color3.new(1, 1, 1)
hide.Font = Enum.Font.GothamBold
hide.Parent = main

hide.MouseButton1Click:Connect(function()
    gui.Enabled = false
end)

updatePlayers()

print("TEAM ADMIN PANEL loaded!")
