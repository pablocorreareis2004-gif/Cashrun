-- Cash Run: Police Chase — client HUD, sprint input and objective markers.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local state = ReplicatedStorage:WaitForChild("GameState")
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local sprintRemote = remotes:WaitForChild("SprintRequest")

local gui = Instance.new("ScreenGui")
gui.Name = "CashRunHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = playerGui

local function makeFrame(name, size, position, color, transparency)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.Size = size
	frame.Position = position
	frame.BackgroundColor3 = color
	frame.BackgroundTransparency = transparency or 0.12
	frame.BorderSizePixel = 0
	frame.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 14)
	corner.Parent = frame
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 255, 255)
	stroke.Transparency = 0.78
	stroke.Thickness = 1
	stroke.Parent = frame
	return frame
end

local function makeLabel(parent, name, size, position, text, textSize, color)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Size = size
	label.Position = position
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = color or Color3.new(1, 1, 1)
	label.Font = Enum.Font.GothamBold
	label.TextSize = textSize
	label.TextWrapped = true
	label.Parent = parent
	return label
end

local topBar = makeFrame(
	"TopBar",
	UDim2.new(0.92, 0, 0, 86),
	UDim2.new(0.04, 0, 0, 12),
	Color3.fromRGB(10, 14, 28),
	0.08
)
topBar.AnchorPoint = Vector2.new(0, 0)

local titleLabel = makeLabel(topBar, "Title", UDim2.new(0.34, -8, 0, 34), UDim2.new(0, 14, 0, 6), "💰 CASH RUN", 24, Color3.fromRGB(255, 214, 64))
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
local roleLabel = makeLabel(topBar, "Role", UDim2.new(0.34, -8, 0, 30), UDim2.new(0, 14, 0, 42), "LOBBY", 18, Color3.new(1, 1, 1))
roleLabel.TextXAlignment = Enum.TextXAlignment.Left

local timerLabel = makeLabel(topBar, "Timer", UDim2.new(0.24, 0, 0, 42), UDim2.new(0.38, 0, 0, 4), "0:00", 34, Color3.new(1, 1, 1))
local phaseLabel = makeLabel(topBar, "Phase", UDim2.new(0.24, 0, 0, 26), UDim2.new(0.38, 0, 0, 48), "WAITING", 15, Color3.fromRGB(170, 200, 255))

local cashLabel = makeLabel(topBar, "Cash", UDim2.new(0.34, -14, 0, 34), UDim2.new(0.66, 0, 0, 6), "Cash $0", 22, Color3.fromRGB(110, 255, 160))
cashLabel.TextXAlignment = Enum.TextXAlignment.Right
local lootLabel = makeLabel(topBar, "Loot", UDim2.new(0.34, -14, 0, 30), UDim2.new(0.66, 0, 0, 42), "Loot $0", 18, Color3.fromRGB(255, 215, 90))
lootLabel.TextXAlignment = Enum.TextXAlignment.Right

local objectiveBar = makeFrame(
	"ObjectiveBar",
	UDim2.new(0.92, 0, 0, 48),
	UDim2.new(0.04, 0, 0, 106),
	Color3.fromRGB(18, 24, 44),
	0.18
)
local objectiveLabel = makeLabel(objectiveBar, "Objective", UDim2.new(1, -24, 1, 0), UDim2.new(0, 12, 0, 0), "Get ready", 17, Color3.new(1, 1, 1))

local messageLabel = makeLabel(
	gui,
	"Message",
	UDim2.new(0.92, 0, 0, 42),
	UDim2.new(0.04, 0, 0, 162),
	"",
	19,
	Color3.fromRGB(255, 235, 160)
)
messageLabel.TextStrokeTransparency = 0.35

local bottomBar = makeFrame(
	"BottomBar",
	UDim2.new(0.62, 0, 0, 76),
	UDim2.new(0.04, 0, 1, -92),
	Color3.fromRGB(10, 14, 28),
	0.16
)

local staminaTitle = makeLabel(bottomBar, "StaminaTitle", UDim2.new(0, 92, 0, 24), UDim2.new(0, 12, 0, 6), "STAMINA", 13, Color3.fromRGB(180, 210, 255))
staminaTitle.TextXAlignment = Enum.TextXAlignment.Left
local staminaBack = makeFrame("StaminaBack", UDim2.new(1, -24, 0, 14), UDim2.new(0, 12, 0, 32), Color3.fromRGB(35, 42, 62), 0)
staminaBack.Parent = bottomBar
local staminaFill = Instance.new("Frame")
staminaFill.Name = "Fill"
staminaFill.Size = UDim2.fromScale(1, 1)
staminaFill.BackgroundColor3 = Color3.fromRGB(70, 220, 255)
staminaFill.BorderSizePixel = 0
staminaFill.Parent = staminaBack
local staminaCorner = Instance.new("UICorner")
staminaCorner.CornerRadius = UDim.new(0, 7)
staminaCorner.Parent = staminaFill

local progressLabel = makeLabel(bottomBar, "Progress", UDim2.new(1, -24, 0, 22), UDim2.new(0, 12, 0, 50), "", 15, Color3.fromRGB(255, 220, 120))
progressLabel.TextXAlignment = Enum.TextXAlignment.Left

local sprintButton = Instance.new("TextButton")
sprintButton.Name = "SprintButton"
sprintButton.Size = UDim2.fromOffset(104, 104)
sprintButton.Position = UDim2.new(1, -124, 1, -140)
sprintButton.BackgroundColor3 = Color3.fromRGB(255, 190, 35)
sprintButton.BackgroundTransparency = 0.08
sprintButton.Text = "⚡\nSPRINT"
sprintButton.TextColor3 = Color3.fromRGB(25, 20, 5)
sprintButton.Font = Enum.Font.GothamBlack
sprintButton.TextSize = 19
sprintButton.AutoButtonColor = true
sprintButton.Parent = gui
local sprintCorner = Instance.new("UICorner")
sprintCorner.CornerRadius = UDim.new(0.5, 0)
sprintCorner.Parent = sprintButton

local helpLabel = makeLabel(
	gui,
	"Help",
	UDim2.new(0.62, 0, 0, 28),
	UDim2.new(0.04, 0, 1, -122),
	"Shift = sprint  •  Hold E near loot  •  Escape at the green zone",
	14,
	Color3.fromRGB(220, 230, 255)
)
helpLabel.TextXAlignment = Enum.TextXAlignment.Left
helpLabel.TextStrokeTransparency = 0.4

local function formatTime(seconds)
	seconds = math.max(0, math.floor(seconds))
	return string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
end

local function refresh()
	local role = player:GetAttribute("Role") or "Lobby"
	local loot = player:GetAttribute("Loot") or 0
	local wanted = player:GetAttribute("Wanted") or 0
	local stamina = player:GetAttribute("Stamina") or 100
	local leaderstats = player:FindFirstChild("leaderstats")
	local cash = leaderstats and leaderstats:FindFirstChild("Cash") and leaderstats.Cash.Value or 0

	phaseLabel.Text = string.upper(state.Phase.Value)
	timerLabel.Text = formatTime(state.TimeLeft.Value)
	objectiveLabel.Text = state.Objective.Value
	messageLabel.Text = state.Message.Value
	cashLabel.Text = "Cash $" .. cash
	lootLabel.Text = "Loot $" .. loot .. (wanted > 0 and ("  " .. string.rep("★", wanted)) or "")
	staminaFill.Size = UDim2.fromScale(math.clamp(stamina / 100, 0, 1), 1)
	staminaFill.BackgroundColor3 = stamina > 25 and Color3.fromRGB(70, 220, 255) or Color3.fromRGB(255, 90, 90)

	if role == "Police" then
		roleLabel.Text = "🚔 POLICE — arrest robbers"
		roleLabel.TextColor3 = Color3.fromRGB(130, 190, 255)
	elseif role == "Robber" then
		roleLabel.Text = "🥷 ROBBER — grab and escape"
		roleLabel.TextColor3 = Color3.fromRGB(255, 130, 130)
	else
		roleLabel.Text = "LOBBY"
		roleLabel.TextColor3 = Color3.new(1, 1, 1)
	end

	local arrest = player:GetAttribute("ArrestProgress") or 0
	local extraction = player:GetAttribute("ExtractionProgress") or 0
	local jailedUntil = player:GetAttribute("JailedUntil") or 0
	if jailedUntil > os.clock() then
		progressLabel.Text = "🔒 Jailed — release in " .. math.ceil(jailedUntil - os.clock()) .. "s"
		progressLabel.TextColor3 = Color3.fromRGB(255, 120, 120)
	elseif arrest > 0 then
		progressLabel.Text = "🚔 Police are arresting you — RUN! " .. math.floor(arrest * 100) .. "%"
		progressLabel.TextColor3 = Color3.fromRGB(255, 120, 120)
	elseif extraction > 0 then
		progressLabel.Text = "🏁 Escaping... stay in the zone! " .. math.floor(extraction * 100) .. "%"
		progressLabel.TextColor3 = Color3.fromRGB(120, 255, 170)
	else
		progressLabel.Text = "Escape point: " .. state.ActiveExtraction.Value
		progressLabel.TextColor3 = Color3.fromRGB(255, 220, 120)
	end
end

for _, valueName in ipairs({"Phase", "TimeLeft", "Message", "Objective", "ActiveExtraction"}) do
	state[valueName]:GetPropertyChangedSignal("Value"):Connect(refresh)
end
for _, attribute in ipairs({"Role", "Loot", "Wanted", "Stamina", "ArrestProgress", "ExtractionProgress", "JailedUntil"}) do
	player:GetAttributeChangedSignal(attribute):Connect(refresh)
end

task.spawn(function()
	while true do
		refresh()
		task.wait(0.25)
	end
end)

local sprintHeld = false
local function setSprint(value)
	if sprintHeld == value then
		return
	end
	sprintHeld = value
	sprintRemote:FireServer(value)
	sprintButton.BackgroundColor3 = value and Color3.fromRGB(255, 230, 90) or Color3.fromRGB(255, 190, 35)
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
		setSprint(true)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
		setSprint(false)
	end
end)

sprintButton.MouseButton1Down:Connect(function()
	setSprint(true)
end)
sprintButton.MouseButton1Up:Connect(function()
	setSprint(false)
end)
sprintButton.MouseLeave:Connect(function()
	setSprint(false)
end)

refresh()
