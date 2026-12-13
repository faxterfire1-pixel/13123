local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

local isEnabled = false
local noAnimEnabled = false
local stickTarget = true
local antiHitEnabled = true
local attackSpeed = 0.008
local attackRange = 35
local followDistance = 5.0
local runGeneration = 0

local comboModes = {
	{ name = "3xM1 + M2", pattern = {0, 0, 0, 1} },
	{ name = "M1 / M2", pattern = {0, 1} },
	{ name = "SOLO M1", pattern = {0} },
}
local comboModeIndex = 1
local comboStep = 1

if playerGui:FindFirstChild("DBOG_KillAura") then
	playerGui.DBOG_KillAura:Destroy()
end

-- Interfaz (GUI)
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DBOG_KillAura"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 99999
screenGui.IgnoreGuiInset = true
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 248, 0, 342)
mainFrame.Position = UDim2.new(0.03, 0, 0.25, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 8)
uiCorner.Parent = mainFrame

local uiStroke = Instance.new("UIStroke")
uiStroke.Color = Color3.fromRGB(255, 190, 40)
uiStroke.Thickness = 1.5
uiStroke.Parent = mainFrame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0.75, 0, 0, 28)
title.Position = UDim2.new(0.04, 0, 0.01, 0)
title.BackgroundTransparency = 1
title.Text = "KILL AURA PRO (DBOG)"
title.TextColor3 = Color3.fromRGB(255, 200, 50)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = mainFrame

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 26, 0, 24)
minBtn.Position = UDim2.new(0.86, 0, 0.015, 0)
minBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 68)
minBtn.Text = "-"
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 16
minBtn.Active = true
minBtn.Parent = mainFrame

local contentHolder = Instance.new("Frame")
contentHolder.Size = UDim2.new(1, 0, 1, -30)
contentHolder.Position = UDim2.new(0, 0, 0, 30)
contentHolder.BackgroundTransparency = 1
contentHolder.Parent = mainFrame

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0.9, 0, 0, 30)
toggleBtn.Position = UDim2.new(0.05, 0, 0.02, 0)
toggleBtn.BackgroundColor3 = Color3.fromRGB(185, 45, 45)
toggleBtn.Text = "APAGADO"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 14
toggleBtn.Active = true
toggleBtn.Parent = contentHolder

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 6)
btnCorner.Parent = toggleBtn

local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(0.55, 0, 0, 22)
speedLabel.Position = UDim2.new(0.05, 0, 0.14, 0)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "Velocidad (s):"
speedLabel.TextColor3 = Color3.fromRGB(225, 225, 230)
speedLabel.Font = Enum.Font.Gotham
speedLabel.TextSize = 13
speedLabel.TextXAlignment = Enum.TextXAlignment.Left
speedLabel.Parent = contentHolder

local speedBox = Instance.new("TextBox")
speedBox.Size = UDim2.new(0.32, 0, 0, 22)
speedBox.Position = UDim2.new(0.63, 0, 0.14, 0)
speedBox.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
speedBox.Text = tostring(attackSpeed)
speedBox.TextColor3 = Color3.fromRGB(255, 255, 255)
speedBox.Font = Enum.Font.GothamBold
speedBox.TextSize = 13
speedBox.ClearTextOnFocus = false
speedBox.Parent = contentHolder

local rangeLabel = Instance.new("TextLabel")
rangeLabel.Size = UDim2.new(0.55, 0, 0, 22)
rangeLabel.Position = UDim2.new(0.05, 0, 0.23, 0)
rangeLabel.BackgroundTransparency = 1
rangeLabel.Text = "Rango (Studs):"
rangeLabel.TextColor3 = Color3.fromRGB(225, 225, 230)
rangeLabel.Font = Enum.Font.Gotham
rangeLabel.TextSize = 13
rangeLabel.TextXAlignment = Enum.TextXAlignment.Left
rangeLabel.Parent = contentHolder

local rangeBox = Instance.new("TextBox")
rangeBox.Size = UDim2.new(0.32, 0, 0, 22)
rangeBox.Position = UDim2.new(0.63, 0, 0.23, 0)
rangeBox.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
rangeBox.Text = tostring(attackRange)
rangeBox.TextColor3 = Color3.fromRGB(255, 255, 255)
rangeBox.Font = Enum.Font.GothamBold
rangeBox.TextSize = 13
rangeBox.ClearTextOnFocus = false
rangeBox.Parent = contentHolder

local awayLabel = Instance.new("TextLabel")
awayLabel.Size = UDim2.new(0.55, 0, 0, 22)
awayLabel.Position = UDim2.new(0.05, 0, 0.32, 0)
awayLabel.BackgroundTransparency = 1
awayLabel.Text = "Alejarse (Studs):"
awayLabel.TextColor3 = Color3.fromRGB(225, 225, 230)
awayLabel.Font = Enum.Font.Gotham
awayLabel.TextSize = 13
awayLabel.TextXAlignment = Enum.TextXAlignment.Left
awayLabel.Parent = contentHolder

local awayBox = Instance.new("TextBox")
awayBox.Size = UDim2.new(0.32, 0, 0, 22)
awayBox.Position = UDim2.new(0.63, 0, 0.32, 0)
awayBox.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
awayBox.Text = tostring(followDistance)
awayBox.TextColor3 = Color3.fromRGB(255, 255, 255)
awayBox.Font = Enum.Font.GothamBold
awayBox.TextSize = 13
awayBox.ClearTextOnFocus = false
awayBox.Parent = contentHolder

local comboBtn = Instance.new("TextButton")
comboBtn.Size = UDim2.new(0.9, 0, 0, 24)
comboBtn.Position = UDim2.new(0.05, 0, 0.42, 0)
comboBtn.BackgroundColor3 = Color3.fromRGB(205, 130, 35)
comboBtn.Text = "COMBO: " .. comboModes[comboModeIndex].name
comboBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
comboBtn.Font = Enum.Font.GothamBold
comboBtn.TextSize = 12
comboBtn.Active = true
comboBtn.Parent = contentHolder

local animBtn = Instance.new("TextButton")
animBtn.Size = UDim2.new(0.9, 0, 0, 24)
animBtn.Position = UDim2.new(0.05, 0, 0.52, 0)
animBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 80)
animBtn.Text = "SIN ANIMACIÓN: OFF"
animBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
animBtn.Font = Enum.Font.GothamBold
animBtn.TextSize = 12
animBtn.Active = true
animBtn.Parent = contentHolder

local stickBtn = Instance.new("TextButton")
stickBtn.Size = UDim2.new(0.9, 0, 0, 24)
stickBtn.Position = UDim2.new(0.05, 0, 0.62, 0)
stickBtn.BackgroundColor3 = Color3.fromRGB(130, 75, 190)
stickBtn.Text = "SEGUIR / NO ESCAPE: ON"
stickBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
stickBtn.Font = Enum.Font.GothamBold
stickBtn.TextSize = 12
stickBtn.Active = true
stickBtn.Parent = contentHolder

local antiHitBtn = Instance.new("TextButton")
antiHitBtn.Size = UDim2.new(0.9, 0, 0, 24)
antiHitBtn.Position = UDim2.new(0.05, 0, 0.72, 0)
antiHitBtn.BackgroundColor3 = Color3.fromRGB(40, 145, 155)
antiHitBtn.Text = "EVASIÓN / ANTI-GOLPE: ON"
antiHitBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
antiHitBtn.Font = Enum.Font.GothamBold
antiHitBtn.TextSize = 12
antiHitBtn.Active = true
antiHitBtn.Parent = contentHolder

local currentTargetRoot = nil
local strafePhase = 0
local minimized = false

local function releaseMouseButtons()
	local cam = workspace.CurrentCamera or camera
	local x, y = cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5
	pcall(function()
		VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1)
		VirtualInputManager:SendMouseButtonEvent(x, y, 1, false, game, 1)
	end)
end

local function refreshToggleVisuals()
	if isEnabled then
		toggleBtn.Text = "ENCENDIDO"
		toggleBtn.BackgroundColor3 = Color3.fromRGB(45, 175, 75)
	else
		toggleBtn.Text = "APAGADO"
		toggleBtn.BackgroundColor3 = Color3.fromRGB(185, 45, 45)
	end
end

local function setEnabledState(newState)
	if isEnabled == newState then return end
	isEnabled = newState
	runGeneration += 1
	currentTargetRoot = nil
	comboStep = 1
	refreshToggleVisuals()
	if not isEnabled then
		releaseMouseButtons()
	end
end

-- Corte inmediato al presionar (MouseButton1Down) para no esperar a que termine el combo
local lastTogglePress = 0
local function handleTogglePress()
	local now = os.clock()
	if now - lastTogglePress < 0.08 then return end
	lastTogglePress = now
	setEnabledState(not isEnabled)
end

toggleBtn.MouseButton1Down:Connect(handleTogglePress)
toggleBtn.Activated:Connect(function()
	if os.clock() - lastTogglePress >= 0.08 then
		handleTogglePress()
	end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if input.KeyCode == Enum.KeyCode.F6 then
		setEnabledState(not isEnabled)
	end
end)

minBtn.MouseButton1Down:Connect(function()
	minimized = not minimized
	contentHolder.Visible = not minimized
	minBtn.Text = minimized and "+" or "-"
	mainFrame.Size = minimized and UDim2.new(0, 248, 0, 34) or UDim2.new(0, 248, 0, 342)
end)

comboBtn.MouseButton1Down:Connect(function()
	comboModeIndex = (comboModeIndex % #comboModes) + 1
	comboStep = 1
	comboBtn.Text = "COMBO: " .. comboModes[comboModeIndex].name
end)

animBtn.MouseButton1Down:Connect(function()
	noAnimEnabled = not noAnimEnabled
	animBtn.Text = noAnimEnabled and "SIN ANIMACIÓN: ON" or "SIN ANIMACIÓN: OFF"
	animBtn.BackgroundColor3 = noAnimEnabled and Color3.fromRGB(50, 120, 180) or Color3.fromRGB(70, 70, 80)
end)

stickBtn.MouseButton1Down:Connect(function()
	stickTarget = not stickTarget
	stickBtn.Text = stickTarget and "SEGUIR / NO ESCAPE: ON" or "SEGUIR / NO ESCAPE: OFF"
	stickBtn.BackgroundColor3 = stickTarget and Color3.fromRGB(130, 75, 190) or Color3.fromRGB(70, 70, 80)
end)

antiHitBtn.MouseButton1Down:Connect(function()
	antiHitEnabled = not antiHitEnabled
	antiHitBtn.Text = antiHitEnabled and "EVASIÓN / ANTI-GOLPE: ON" or "EVASIÓN / ANTI-GOLPE: OFF"
	antiHitBtn.BackgroundColor3 = antiHitEnabled and Color3.fromRGB(40, 145, 155) or Color3.fromRGB(70, 70, 80)
end)

speedBox.FocusLost:Connect(function()
	local val = tonumber(speedBox.Text)
	if val and val >= 0.0005 and val <= 2 then
		attackSpeed = val
	end
	speedBox.Text = tostring(attackSpeed)
end)

rangeBox.FocusLost:Connect(function()
	local val = tonumber(rangeBox.Text)
	if val and val >= 1 and val <= 150 then
		attackRange = val
	end
	rangeBox.Text = tostring(attackRange)
end)

awayBox.FocusLost:Connect(function()
	local val = tonumber(awayBox.Text)
	if val and val >= 0 and val <= 60 then
		followDistance = val
	end
	awayBox.Text = tostring(followDistance)
end)

player.CharacterAdded:Connect(function()
	setEnabledState(false)
end)

local cachedTargets = {}
local lastScan = 0

local function refreshTargets(myRoot)
	local list = {}
	local scanRadius = attackRange + 6
	for _, hum in ipairs(workspace:GetDescendants()) do
		if hum:IsA("Humanoid") and hum.Health > 0 then
			local model = hum.Parent
			if model and model ~= player.Character then
				local targetRoot = model:FindFirstChild("HumanoidRootPart")
				if targetRoot then
					local dist = (myRoot.Position - targetRoot.Position).Magnitude
					if dist <= scanRadius then
						table.insert(list, { root = targetRoot, hum = hum })
					end
				end
			end
		end
	end
	cachedTargets = list
end

local function getClosestEnemy(myRoot)
	local now = os.clock()
	if now - lastScan >= 0.12 then
		lastScan = now
		refreshTargets(myRoot)
	end

	if currentTargetRoot and currentTargetRoot.Parent then
		local hum = currentTargetRoot.Parent:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 then
			local dist = (myRoot.Position - currentTargetRoot.Position).Magnitude
			if dist <= attackRange + 4 then
				return currentTargetRoot
			end
		end
	end

	local closest = nil
	local minDist = attackRange
	for _, entry in ipairs(cachedTargets) do
		local root = entry.root
		local hum = entry.hum
		if root and root.Parent and hum and hum.Health > 0 then
			local dist = (myRoot.Position - root.Position).Magnitude
			if dist <= minDist then
				minDist = dist
				closest = root
			end
		end
	end
	return closest
end

local function speedUpPlayingAnims()
	if not isEnabled or not noAnimEnabled then return end
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local animator = hum and hum:FindFirstChildOfClass("Animator")
	if animator then
		for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
			pcall(function()
				track:AdjustSpeed(15)
			end)
		end
	end
end

local function applyAntiStunRecovery(char, hum, myRoot)
	if not isEnabled or not antiHitEnabled then return end

	if hum then
		pcall(function()
			hum.PlatformStand = false
			hum.Sit = false
			local st = hum:GetState()
			if st == Enum.HumanoidStateType.Ragdoll
				or st == Enum.HumanoidStateType.FallingDown
				or st == Enum.HumanoidStateType.Physics
				or st == Enum.HumanoidStateType.StrafingNoPhysics then
				hum:ChangeState(Enum.HumanoidStateType.Running)
			end
			if hum.WalkSpeed < 16 then
				hum.WalkSpeed = 16
			end
		end)
	end

	for _, obj in ipairs(myRoot:GetChildren()) do
		if obj:IsA("BodyVelocity")
			or obj:IsA("BodyPosition")
			or obj:IsA("BodyGyro")
			or obj:IsA("LinearVelocity")
			or obj:IsA("VectorForce")
			or obj:IsA("AlignPosition") then
			pcall(function()
				obj:Destroy()
			end)
		end
	end
end

local function stickToEnemyBack(char, hum, myRoot, targetRoot, dt)
	if not isEnabled or not stickTarget or not myRoot or not targetRoot then return end
	applyAntiStunRecovery(char, hum, myRoot)

	local backDir = -targetRoot.CFrame.LookVector
	local flatBack = Vector3.new(backDir.X, 0, backDir.Z)
	if flatBack.Magnitude < 0.01 then
		flatBack = Vector3.new(0, 0, -1)
	else
		flatBack = flatBack.Unit
	end

	local sideOffset = Vector3.zero
	if antiHitEnabled then
		strafePhase += (dt or 0.016) * 7
		local rightDir = Vector3.new(-flatBack.Z, 0, flatBack.X)
		sideOffset = rightDir * (math.sin(strafePhase) * 1.4)
	end

	local yHeight = antiHitEnabled and 1.4 or 0
	local backPos = targetRoot.Position + (flatBack * followDistance) + sideOffset + Vector3.new(0, yHeight, 0)

	myRoot.AssemblyLinearVelocity = Vector3.zero
	myRoot.AssemblyAngularVelocity = Vector3.zero
	myRoot.CFrame = CFrame.lookAt(backPos, targetRoot.Position)
end

local function getAimCoords(targetRoot)
	local cam = workspace.CurrentCamera or camera
	local x, y = cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5

	if targetRoot then
		local screenPos, onScreen = cam:WorldToViewportPoint(targetRoot.Position)
		if onScreen then
			x = math.clamp(screenPos.X, 1, cam.ViewportSize.X - 1)
			y = math.clamp(screenPos.Y, 1, cam.ViewportSize.Y - 1)
		end
	end

	return x, y
end

local function fireStep(targetRoot)
	if not isEnabled then return end
	local genAtStart = runGeneration
	local mode = comboModes[comboModeIndex]
	local pattern = mode.pattern
	local buttonIndex = pattern[comboStep] or 0
	comboStep = (comboStep % #pattern) + 1

	local x, y = getAimCoords(targetRoot)
	VirtualInputManager:SendMouseButtonEvent(x, y, buttonIndex, true, game, 1)
	if buttonIndex == 1 then
		task.delay(0.015, function()
			if isEnabled and runGeneration == genAtStart then
				VirtualInputManager:SendMouseButtonEvent(x, y, buttonIndex, false, game, 1)
			else
				VirtualInputManager:SendMouseButtonEvent(x, y, buttonIndex, false, game, 1)
			end
		end)
	else
		VirtualInputManager:SendMouseButtonEvent(x, y, buttonIndex, false, game, 1)
	end
end

RunService.Heartbeat:Connect(function(dt)
	if not isEnabled then
		currentTargetRoot = nil
		return
	end

	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local myRoot = char and char:FindFirstChild("HumanoidRootPart")
	if not myRoot then
		currentTargetRoot = nil
		return
	end

	applyAntiStunRecovery(char, hum, myRoot)

	local targetRoot = getClosestEnemy(myRoot)
	currentTargetRoot = targetRoot

	if targetRoot then
		stickToEnemyBack(char, hum, myRoot, targetRoot, dt)
	end

	speedUpPlayingAnims()
end)

task.spawn(function()
	local lastAction = 0
	while true do
		if isEnabled and currentTargetRoot then
			local now = os.clock()
			if now - lastAction >= attackSpeed then
				lastAction = now
				local char = player.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				local myRoot = char and char:FindFirstChild("HumanoidRootPart")
				if isEnabled and myRoot then
					stickToEnemyBack(char, hum, myRoot, currentTargetRoot, 0.016)
					fireStep(currentTargetRoot)
				end
			end
		end
		RunService.Heartbeat:Wait()
	end
end)
