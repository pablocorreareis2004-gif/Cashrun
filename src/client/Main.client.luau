--!strict
-- Sprint 1 client: third-person feel, sprint/stamina, mobile HUD, objective feedback.
-- The server owns loot/cash/arrest/escape. The client owns feel and presentation.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local notifyRemote = remotes:WaitForChild("Notify")

local stamina = 100
local sprintHeld = false
local sprintButtonHeld = false

-- Third-person camera defaults. Roblox native camera does the heavy lifting.
player.CameraMode = Enum.CameraMode.Classic
player.CameraMinZoomDistance = 8
player.CameraMaxZoomDistance = 42

local gui = Instance.new("ScreenGui")
gui.Name = "CashRunHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.DisplayOrder = 10
gui.Parent = playerGui

local function corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

local function pill(name: string, position: UDim2, anchor: Vector2): (Frame, TextLabel, TextLabel)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.AnchorPoint = anchor
	frame.Position = position
	frame.Size = UDim2.fromOffset(168, 62)
	frame.BackgroundColor3 = Color3.fromRGB(8, 12, 26)
	frame.BackgroundTransparency = 0.18
	frame.BorderSizePixel = 0
	frame.Parent = gui
	corner(frame, 16)

	local caption = Instance.new("TextLabel")
	caption.Name = "Caption"
	caption.Position = UDim2.fromOffset(12, 6)
	caption.Size = UDim2.new(1, -24, 0, 16)
	caption.BackgroundTransparency = 1
	caption.Font = Enum.Font.GothamBlack
	caption.TextSize = 11
	caption.TextColor3 = Color3.fromRGB(159, 178, 255)
	caption.TextXAlignment = Enum.TextXAlignment.Left
	caption.Parent = frame

	local value = Instance.new("TextLabel")
	value.Name = "Value"
	value.Position = UDim2.fromOffset(12, 22)
	value.Size = UDim2.new(1, -24, 0, 34)
	value.BackgroundTransparency = 1
	value.Font = Enum.Font.GothamBlack
	value.TextSize = 27
	value.TextColor3 = Color3.fromRGB(255, 255, 255)
	value.TextXAlignment = Enum.TextXAlignment.Left
	value.Parent = frame

	return frame, caption, value
end

local _, lootCaption, lootValue = pill("LootPill", UDim2.fromOffset(14, 14), Vector2.new(0, 0))
lootCaption.Text = "LOOT"
lootValue.Text = "$0"

local cashFrame, cashCaption, cashValue = pill("CashPill", UDim2.new(1, -14, 0, 14), Vector2.new(1, 0))
cashCaption.Text = "CASH ESCAPADO"
cashCaption.TextXAlignment = Enum.TextXAlignment.Right
cashValue.Text = "$0"
cashValue.TextXAlignment = Enum.TextXAlignment.Right
cashFrame.Size = UDim2.fromOffset(188, 62)

local objective = Instance.new("TextLabel")
objective.Name = "Objective"
objective.AnchorPoint = Vector2.new(0.5, 0)
objective.Position = UDim2.new(0.5, 0, 0, 88)
objective.Size = UDim2.new(0.92, 0, 0, 42)
objective.BackgroundColor3 = Color3.fromRGB(8, 12, 26)
objective.BackgroundTransparency = 0.22
objective.BorderSizePixel = 0
objective.Font = Enum.Font.GothamBlack
objective.TextSize = 18
objective.TextColor3 = Color3.fromRGB(255, 255, 255)
objective.Text = "Roube um prédio e fuja para ESCAPE"
objective.Parent = gui
corner(objective, 999)

local toast = Instance.new("TextLabel")
toast.Name = "Toast"
toast.AnchorPoint = Vector2.new(0.5, 0)
toast.Position = UDim2.new(0.5, 0, 0, 140)
toast.Size = UDim2.new(0.9, 0, 0, 38)
toast.BackgroundTransparency = 1
toast.Font = Enum.Font.GothamBlack
toast.TextSize = 20
toast.TextColor3 = Color3.fromRGB(255, 226, 122)
toast.TextStrokeTransparency = 0.25
toast.Text = ""
toast.Parent = gui

local staminaBack = Instance.new("Frame")
staminaBack.Name = "StaminaBack"
staminaBack.AnchorPoint = Vector2.new(0, 1)
staminaBack.Position = UDim2.new(0, 16, 1, -24)
staminaBack.Size = UDim2.fromOffset(230, 16)
staminaBack.BackgroundColor3 = Color3.fromRGB(8, 12, 26)
staminaBack.BackgroundTransparency = 0.25
staminaBack.BorderSizePixel = 0
staminaBack.Parent = gui
corner(staminaBack, 999)

local staminaFill = Instance.new("Frame")
staminaFill.Name = "StaminaFill"
staminaFill.Size = UDim2.fromScale(1, 1)
staminaFill.BackgroundColor3 = Color3.fromRGB(38, 198, 255)
staminaFill.BorderSizePixel = 0
staminaFill.Parent = staminaBack
corner(staminaFill, 999)

local progressBack = Instance.new("Frame")
progressBack.Name = "ProgressBack"
progressBack.AnchorPoint = Vector2.new(0.5, 1)
progressBack.Position = UDim2.new(0.5, 0, 1, -58)
progressBack.Size = UDim2.fromOffset(300, 18)
progressBack.BackgroundColor3 = Color3.fromRGB(8, 12, 26)
progressBack.BackgroundTransparency = 0.25
progressBack.BorderSizePixel = 0
progressBack.Visible = false
progressBack.Parent = gui
corner(progressBack, 999)

local progressFill = Instance.new("Frame")
progressFill.Name = "ProgressFill"
progressFill.Size = UDim2.fromScale(0, 1)
progressFill.BackgroundColor3 = Color3.fromRGB(53, 245, 154)
progressFill.BorderSizePixel = 0
progressFill.Parent = progressBack
corner(progressFill, 999)

local progressLabel = Instance.new("TextLabel")
progressLabel.Name = "ProgressLabel"
progressLabel.AnchorPoint = Vector2.new(0.5, 1)
progressLabel.Position = UDim2.new(0.5, 0, 1, -82)
progressLabel.Size = UDim2.fromOffset(340, 28)
progressLabel.BackgroundTransparency = 1
progressLabel.Font = Enum.Font.GothamBlack
progressLabel.TextSize = 16
progressLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
progressLabel.TextStrokeTransparency = 0.25
progressLabel.Text = ""
progressLabel.Parent = gui

local sprintButton = Instance.new("TextButton")
sprintButton.Name = "SprintButton"
sprintButton.AnchorPoint = Vector2.new(1, 1)
sprintButton.Position = UDim2.new(1, -22, 1, -24)
sprintButton.Size = UDim2.fromOffset(104, 104)
sprintButton.BackgroundColor3 = Color3.fromRGB(255, 210, 63)
sprintButton.BorderSizePixel = 0
sprintButton.Font = Enum.Font.GothamBlack
sprintButton.TextSize = 17
sprintButton.TextColor3 = Color3.fromRGB(33, 22, 0)
sprintButton.Text = "SPRINT"
sprintButton.AutoButtonColor = true
sprintButton.Parent = gui
corner(sprintButton, 999)

sprintButton.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		sprintButtonHeld = true
	end
end)
sprintButton.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		sprintButtonHeld = false
	end
end)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
		sprintHeld = true
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
		sprintHeld = false
	end
end)

-- A finger sliding off the button (or the window losing focus) must not
-- leave sprint stuck on.
sprintButton.MouseLeave:Connect(function()
	sprintButtonHeld = false
end)
UserInputService.WindowFocusReleased:Connect(function()
	sprintHeld = false
	sprintButtonHeld = false
end)

local toastToken = 0
local function showToast(message: string)
	toastToken += 1
	local token = toastToken
	toast.Text = message
	toast.TextTransparency = 0
	task.delay(2.8, function()
		if toastToken == token then
			TweenService:Create(toast, TweenInfo.new(0.35), { TextTransparency = 1 }):Play()
		end
	end)
end

if notifyRemote:IsA("RemoteEvent") then
	notifyRemote.OnClientEvent:Connect(function(message: unknown)
		if typeof(message) == "string" then
			showToast(message)
		end
	end)
end

local function refreshHud()
	local loot = player:GetAttribute("Loot") or 0
	local cash = player:GetAttribute("Cash") or 0
	local wanted = player:GetAttribute("Wanted") or 0
	local jailed = player:GetAttribute("Jailed") == true
	local arrest = player:GetAttribute("ArrestProgress") or 0
	local extraction = player:GetAttribute("ExtractionProgress") or 0

	lootValue.Text = "$" .. tostring(loot) .. (wanted > 0 and ("  " .. string.rep("★", wanted)) or "")
	cashValue.Text = "$" .. tostring(cash)

	if jailed then
		objective.Text = "Você está preso. Aguarde a soltura..."
	elseif loot <= 0 then
		objective.Text = "Entre em um prédio e roube as caixas de loot"
	else
		objective.Text = string.format("Fuja para ESCAPE com $%d", loot)
	end

	local progress = math.max(arrest, extraction)
	progressBack.Visible = progress > 0.01
	progressFill.Size = UDim2.fromScale(math.clamp(progress, 0, 1), 1)
	if arrest > extraction then
		progressFill.BackgroundColor3 = Color3.fromRGB(255, 69, 58)
		progressLabel.Text = "SENDO PRESO — CORRA!"
	elseif extraction > 0.01 then
		progressFill.BackgroundColor3 = Color3.fromRGB(53, 245, 154)
		progressLabel.Text = "ESCAPANDO — FIQUE NA ZONA!"
	else
		progressLabel.Text = ""
	end
end

for _, attribute in ipairs({ "Loot", "Cash", "Wanted", "Jailed", "ArrestProgress", "ExtractionProgress" }) do
	player:GetAttributeChangedSignal(attribute):Connect(refreshHud)
end
refreshHud()

RunService.RenderStepped:Connect(function(dt)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root or not root:IsA("Part") then
		return
	end

	local moving = humanoid.MoveDirection.Magnitude > 0.1
	local wantSprint = (sprintHeld or sprintButtonHeld) and moving and player:GetAttribute("Jailed") ~= true
	local sprinting = wantSprint and stamina > 1

	if sprinting then
		stamina = math.max(0, stamina - 32 * dt)
	else
		stamina = math.min(100, stamina + 24 * dt)
	end
	staminaFill.Size = UDim2.fromScale(stamina / 100, 1)
	sprintButton.BackgroundColor3 = if sprinting then Color3.fromRGB(53, 245, 154) else Color3.fromRGB(255, 210, 63)

	local loot = player:GetAttribute("Loot") or 0
	local lootPenalty = (loot / 100) * Config.LootSlowdownPer100
	local baseSpeed = math.max(Config.MinimumLootSpeed, Config.BaseWalkSpeed - lootPenalty)
	local sprintSpeed = math.max(Config.MinimumLootSpeed + 4, Config.SprintWalkSpeed - lootPenalty)
	humanoid.WalkSpeed = if sprinting then sprintSpeed else baseSpeed

	-- Subtle FOV kick sells speed without making mobile players sick.
	local camera = Workspace.CurrentCamera
	if camera then
		local targetFov = if sprinting then 76 else 70
		camera.FieldOfView += (targetFov - camera.FieldOfView) * math.min(1, dt * 7)
	end
end)
