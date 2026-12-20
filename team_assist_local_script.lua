
-- TEAM ASSIST PRO
-- Roblox Executor Script.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- SETTINGS
local AIM_FOV = 260
local SMOOTHNESS = 8
local ESP_UPDATE_RATE = 0.15

local aimAssistEnabled = false
local aimLockEnabled = false
local espEnabled = false
local lockedTarget = nil

local espObjects = {}
local lastESPUpdate = 0

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "TeamAssistPro"
gui.ResetOnSpawn = false
gui.Parent = PlayerGui

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(270, 300)
main.Position = UDim2.new(0.5, -135, 0.5, -150)
main.BackgroundColor3 = Color3.fromRGB(20, 23, 32)
main.BorderSizePixel = 0
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(65, 115, 220)
stroke.Thickness = 1.5
stroke.Parent = main

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 43)
top.BackgroundColor3 = Color3.fromRGB(30, 38, 57)
top.BorderSizePixel = 0
top.Parent = main

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 12)
topCorner.Parent = top

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -55, 1, 0)
title.Position = UDim2.fromOffset(13, 0)
title.BackgroundTransparency = 1
title.Text = "TEAM ASSIST PRO"
title.TextColor3 = Color3.fromRGB(110, 170, 255)
title.TextSize = 17
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = top

local collapse = Instance.new("TextButton")
collapse.Size = UDim2.fromOffset(35, 30)
collapse.Position = UDim2.new(1, -42, 0, 6)
collapse.BackgroundColor3 = Color3.fromRGB(48, 60, 85)
collapse.Text = "-"
collapse.TextColor3 = Color3.new(1, 1, 1)
collapse.TextSize = 20
collapse.Font = Enum.Font.GothamBold
collapse.Parent = top

local collapseCorner = Instance.new("UICorner")
collapseCorner.CornerRadius = UDim.new(0, 7)
collapseCorner.Parent = collapse

-- DRAGGING
local dragging = false
local dragStart
local startPosition

top.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPosition = main.Position
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and (
		input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch
	) then
		local delta = input.Position - dragStart
		main.Position = UDim2.new(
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

-- CONTENT
local content = Instance.new("Frame")
content.Position = UDim2.fromOffset(12, 53)
content.Size = UDim2.new(1, -24, 1, -63)
content.BackgroundTransparency = 1
content.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 9)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = content

local function makeButton(label, order, callback)
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1, 0, 0, 38)
	button.BackgroundColor3 = Color3.fromRGB(39, 47, 65)
	button.BorderSizePixel = 0
	button.Text = label
	button.TextColor3 = Color3.fromRGB(235, 240, 255)
	button.TextSize = 13
	button.Font = Enum.Font.GothamSemibold
	button.LayoutOrder = order
	button.Parent = content

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 8)
	c.Parent = button

	button.Activated:Connect(callback)
	return button
end

local function updateButton(button, name, enabled)
	button.Text = name .. ": " .. (enabled and "ON" or "OFF")
	button.BackgroundColor3 = enabled
		and Color3.fromRGB(35, 115, 85)
		or Color3.fromRGB(39, 47, 65)
end

local aimButton
local lockButton
local espButton
local smoothButton

aimButton = makeButton("AIM ASSIST: OFF", 1, function()
	aimAssistEnabled = not aimAssistEnabled
	updateButton(aimButton, "AIM ASSIST", aimAssistEnabled)
end)

lockButton = makeButton("AIM LOCK: OFF", 2, function()
	aimLockEnabled = not aimLockEnabled
	lockedTarget = nil
	updateButton(lockButton, "AIM LOCK", aimLockEnabled)
end)

espButton = makeButton("ENEMY ESP: OFF", 3, function()
	espEnabled = not espEnabled
	updateButton(espButton, "ENEMY ESP", espEnabled)
end)

smoothButton = makeButton("SMOOTHNESS: 8  (- / +)", 4, function()
	SMOOTHNESS = SMOOTHNESS + 1
	if SMOOTHNESS > 20 then
		SMOOTHNESS = 2
	end
	smoothButton.Text = "SMOOTHNESS: " .. SMOOTHNESS .. "  (tap +)"
end)

local decrease = makeButton("SMOOTHNESS -", 5, function()
	SMOOTHNESS = math.clamp(SMOOTHNESS - 1, 1, 20)
	smoothButton.Text = "SMOOTHNESS: " .. SMOOTHNESS .. "  (tap +)"
end)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, 0, 0, 24)
status.BackgroundTransparency = 1
status.Text = "READY | ENEMY FILTER ON"
status.TextColor3 = Color3.fromRGB(130, 175, 220)
status.TextSize = 11
status.Font = Enum.Font.Gotham
status.LayoutOrder = 6
status.Parent = content

collapse.Activated:Connect(function()
	content.Visible = not content.Visible
	main.Size = content.Visible
		and UDim2.fromOffset(270, 300)
		or UDim2.fromOffset(270, 43)
	collapse.Text = content.Visible and "-" or "+"
end)

-- PLAYER FILTER
local function isEnemy(player)
	if player == LocalPlayer then
		return false
	end

	if LocalPlayer.Team == nil then
		return false
	end

	return player.Team ~= LocalPlayer.Team
end

local function getCharacterParts(player)
	local character = player.Character
	if not character then return nil end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")

	if not humanoid or not root or humanoid.Health <= 0 then
		return nil
	end

	return character, humanoid, root
end

-- TARGET SELECTION
local function getBestTarget()
	local camera = workspace.CurrentCamera
	if not camera then return nil end

	local bestPlayer = nil
	local bestDistance = AIM_FOV
	local screenCenter = camera.ViewportSize / 2

	for _, player in ipairs(Players:GetPlayers()) do
		if isEnemy(player) then
			local character, humanoid, root = getCharacterParts(player)

			if character and humanoid and root then
				local aimPart = character:FindFirstChild("Head") or root
				local screenPosition, visible =
					camera:WorldToViewportPoint(aimPart.Position)

				if visible and screenPosition.Z > 0 then
					local distance = (
						Vector2.new(screenPosition.X, screenPosition.Y)
						- screenCenter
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

-- AIM UPDATE
RunService.RenderStepped:Connect(function()
	if not aimAssistEnabled and not aimLockEnabled then
		return
	end

	local camera = workspace.CurrentCamera
	if not camera then return end

	local target

	if aimLockEnabled and lockedTarget and isEnemy(lockedTarget) then
		local character, humanoid, root = getCharacterParts(lockedTarget)
		if character and humanoid and root then
			target = lockedTarget
		else
			lockedTarget = nil
		end
	end

	if not target then
		target = getBestTarget()

		if aimLockEnabled then
			lockedTarget = target
		end
	end

	if target then
		local character = target.Character
		local aimPart = character and (
			character:FindFirstChild("Head")
			or character:FindFirstChild("HumanoidRootPart")
		)

		if aimPart then
			local desired = CFrame.lookAt(
				camera.CFrame.Position,
				aimPart.Position
			)

			local alpha = 1 / SMOOTHNESS
			camera.CFrame = camera.CFrame:Lerp(desired, alpha)
			status.Text = "TARGET: " .. target.Name
		end
	else
		status.Text = "NO ENEMY IN RANGE"
	end
end)

-- ESP CLEANUP
local function removeESP(player)
	local objects = espObjects[player]
	if objects then
		for _, object in ipairs(objects) do
			object:Destroy()
		end
		espObjects[player] = nil
	end
end

-- ESP CREATION
local function createESP(player)
	removeESP(player)

	if not espEnabled or not isEnemy(player) then
		return
	end

	local character, humanoid, root = getCharacterParts(player)
	if not character then return end

	local highlight = Instance.new("Highlight")
	highlight.Name = "TeamAssistHighlight"
	highlight.Adornee = character
	highlight.FillColor = Color3.fromRGB(255, 65, 75)
	highlight.OutlineColor = Color3.fromRGB(255, 220, 220)
	highlight.FillTransparency = 0.65
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.Parent = character

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "TeamAssistInfo"
	billboard.Adornee = root
	billboard.Size = UDim2.fromOffset(160, 42)
	billboard.StudsOffset = Vector3.new(0, 3, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = PlayerGui

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextStrokeTransparency = 0.25
	label.TextSize = 12
	label.Font = Enum.Font.GothamBold
	label.Parent = billboard

	espObjects[player] = {highlight, billboard, label}
end

-- ESP REFRESH
RunService.Heartbeat:Connect(function()
	if not espEnabled then
		for player in pairs(espObjects) do
			removeESP(player)
		end
		return
	end

	if os.clock() - lastESPUpdate < ESP_UPDATE_RATE then
		return
	end
	lastESPUpdate = os.clock()

	for _, player in ipairs(Players:GetPlayers()) do
		if isEnemy(player) then
			local character, humanoid, root = getCharacterParts(player)
			local objects = espObjects[player]

			if not character then
				removeESP(player)
			else
				if not objects
					or objects[1].Adornee ~= character
					or objects[2].Adornee ~= root then
					createESP(player)
					objects = espObjects[player]
				end

				if objects then
					local distance = math.floor(
						(root.Position - (
							LocalPlayer.Character
							and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
							and LocalPlayer.Character.HumanoidRootPart.Position
							or root.Position
						)).Magnitude
					)

					objects[3].Text = string.format(
						"%s | HP: %d | %dm",
						player.Name,
						math.floor(humanoid.Health),
						distance
					)
				end
			else
				removeESP(player)
			end
		end
	end
end)

-- PLAYER EVENTS
Players.PlayerRemoving:Connect(function(player)
	removeESP(player)
	if lockedTarget == player then
		lockedTarget = nil
	end
end)

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function()
		task.wait(1)
		if espEnabled then
			createESP(player)
		end
	end)
end)

for _, player in ipairs(Players:GetPlayers()) do
	if player ~= LocalPlayer then
		player.CharacterAdded:Connect(function()
			task.wait(1)
			if espEnabled then
				createESP(player)
			end
		end)
	end
end

print("TEAM ASSIST PRO loaded!")
