-- TEAM ASSIST PRO
-- Standalone Roblox Studio LocalScript
-- Uses Teams, Humanoid and HumanoidRootPart

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local AIM_RANGE = 250
local SMOOTHNESS = 8

local aimEnabled = false
local lockEnabled = false
local espEnabled = false
local currentTarget = nil
local minimized = false

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "TeamAssistPro"
gui.ResetOnSpawn = false
gui.Parent = PlayerGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(265, 270)
main.Position = UDim2.new(0.5, -132, 0.5, -135)
main.BackgroundColor3 = Color3.fromRGB(20, 24, 35)
main.BorderSizePixel = 0
main.Parent = gui

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local outline = Instance.new("UIStroke", main)
outline.Color = Color3.fromRGB(65, 135, 255)
outline.Thickness = 1.5

local header = Instance.new("TextButton")
header.Size = UDim2.new(1, 0, 0, 42)
header.BackgroundColor3 = Color3.fromRGB(31, 42, 65)
header.Text = "TEAM ASSIST PRO     −"
header.TextColor3 = Color3.fromRGB(130, 185, 255)
header.TextSize = 15
header.Font = Enum.Font.GothamBold
header.Parent = main

Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

local body = Instance.new("Frame")
body.Position = UDim2.fromOffset(12, 52)
body.Size = UDim2.new(1, -24, 1, -62)
body.BackgroundTransparency = 1
body.Parent = main

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 9)
list.Parent = body

-- DRAGGING
local dragging = false
local dragStart
local startPosition

header.InputBegan:Connect(function(input)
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

header.Activated:Connect(function()
	minimized = not minimized
	body.Visible = not minimized
	main.Size = minimized
		and UDim2.fromOffset(265, 42)
		or UDim2.fromOffset(265, 270)
	header.Text = minimized
		and "TEAM ASSIST PRO     +"
		or "TEAM ASSIST PRO     −"
end)

-- BUTTON CREATION
local function createButton(text, callback)
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1, 0, 0, 38)
	button.BackgroundColor3 = Color3.fromRGB(42, 53, 75)
	button.TextColor3 = Color3.new(1, 1, 1)
	button.Text = text .. ": OFF"
	button.TextSize = 13
	button.Font = Enum.Font.GothamSemibold
	button.Parent = body

	Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)

	button.Activated:Connect(function()
		local enabled = callback()
		button.Text = text .. ": " .. (enabled and "ON" or "OFF")
		button.BackgroundColor3 = enabled
			and Color3.fromRGB(35, 115, 85)
			or Color3.fromRGB(42, 53, 75)
	end)

	return button
end

createButton("AIM ASSIST", function()
	aimEnabled = not aimEnabled
	return aimEnabled
end)

createButton("AIM LOCK", function()
	lockEnabled = not lockEnabled
	currentTarget = nil
	return lockEnabled
end)

createButton("ENEMY ESP", function()
	espEnabled = not espEnabled
	return espEnabled
end)

-- TEAM FILTER
local function isEnemy(player)
	return player ~= LocalPlayer
		and LocalPlayer.Team ~= nil
		and player.Team ~= LocalPlayer.Team
end

local function getParts(player)
	local character = player.Character
	if not character then return end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")

	if humanoid and root and humanoid.Health > 0 then
		return character, humanoid, root
	end
end

-- TARGET SELECTION
local function getTarget()
	local camera = workspace.CurrentCamera
	if not camera then return end

	local center = camera.ViewportSize / 2
	local bestDistance = AIM_RANGE
	local bestPlayer

	for _, player in ipairs(Players:GetPlayers()) do
		if isEnemy(player) then
			local character, humanoid, root = getParts(player)

			if character then
				local head = character:FindFirstChild("Head") or root
				local position, visible =
					camera:WorldToViewportPoint(head.Position)

				if visible and position.Z > 0 then
					local distance = (
						Vector2.new(position.X, position.Y) - center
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

-- AIM TRACKING
RunService:BindToRenderStep(
	"TeamAssistAim",
	Enum.RenderPriority.Camera.Value + 1,
	function()
		if not aimEnabled and not lockEnabled then return end

		local camera = workspace.CurrentCamera
		if not camera then return end

		local target

		if lockEnabled and currentTarget and isEnemy(currentTarget) then
			local character = getParts(currentTarget)
			if character then
				target = currentTarget
			else
				currentTarget = nil
			end
		end

		if not target then
			target = getTarget()
			if lockEnabled then
				currentTarget = target
			end
		end

		if target then
			local character = target.Character
			local head = character and (
				character:FindFirstChild("Head")
				or character:FindFirstChild("HumanoidRootPart")
			)

			if head then
				local desired = CFrame.lookAt(
					camera.CFrame.Position,
					head.Position
				)

				camera.CFrame = camera.CFrame:Lerp(
					desired,
					1 / math.max(SMOOTHNESS, 1)
				)
			end
		end
	end
)

-- ESP
local espObjects = {}

local function removeESP(player)
	local objects = espObjects[player]
	if objects then
		for _, object in ipairs(objects) do
			object:Destroy()
		end
		espObjects[player] = nil
	end
end

local function createESP(player)
	removeESP(player)

	if not espEnabled or not isEnemy(player) then return end

	local character, humanoid, root = getParts(player)
	if not character then return end

	local highlight = Instance.new("Highlight")
	highlight.Adornee = character
	highlight.FillColor = Color3.fromRGB(255, 65, 75)
	highlight.OutlineColor = Color3.new(1, 1, 1)
	highlight.FillTransparency = 0.65
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.Parent = character

	local billboard = Instance.new("BillboardGui")
	billboard.Adornee = root
	billboard.Size = UDim2.fromOffset(190, 40)
	billboard.StudsOffset = Vector3.new(0, 3, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = PlayerGui

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.2
	label.Font = Enum.Font.GothamBold
	label.TextSize = 12
	label.Parent = billboard

	espObjects[player] = {
		highlight,
		billboard,
		label
	}
end

local elapsed = 0

RunService.Heartbeat:Connect(function(dt)
	if not espEnabled then
		for player in pairs(espObjects) do
			removeESP(player)
		end
		return
	end

	elapsed += dt
	if elapsed < 0.15 then return end
	elapsed = 0

	for _, player in ipairs(Players:GetPlayers()) do
		if isEnemy(player) then
			local character, humanoid, root = getParts(player)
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
					local myCharacter = LocalPlayer.Character
					local myRoot = myCharacter
						and myCharacter:FindFirstChild("HumanoidRootPart")

					local distance = myRoot
						and (myRoot.Position - root.Position).Magnitude
						or 0

					objects[3].Text = string.format(
						"%s | HP: %d | %dm",
						player.Name,
						math.floor(humanoid.Health),
						math.floor(distance)
					)
				end
			end
		else
			removeESP(player)
		end
	end
end)

-- PLAYER CLEANUP
Players.PlayerRemoving:Connect(function(player)
	removeESP(player)

	if currentTarget == player then
		currentTarget = nil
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

print("TEAM ASSIST PRO loaded successfully!")
