--!strict
-- Police bots for Sprint 1: patrol, chase the richest robber, arrest by proximity.
-- Human police players arrive in a later sprint; bots keep solo mode alive now.

local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local PoliceService = {}
local bots: { Model } = {}
local patrolPoints: { Vector3 } = {}
local running = false

local function bodyPart(
	model: Model,
	root: Part,
	name: string,
	size: Vector3,
	offset: CFrame,
	color: Color3
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.CanCollide = false
	p.Massless = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CFrame = root.CFrame * offset
	p.Parent = model

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = root
	weld.Part1 = p
	weld.Parent = p

	return p
end

local function createBot(spawn: Vector3, index: number): Model
	local model = Instance.new("Model")
	model.Name = "PoliceBot" .. tostring(index)
	model:SetAttribute("IsPoliceBot", true)
	model:SetAttribute("PatrolIndex", index)

	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = Vector3.new(2, 2, 1)
	root.Transparency = 1
	root.CanCollide = false
	root.CFrame = CFrame.new(spawn)
	root.Parent = model
	model.PrimaryPart = root

	local skin = Color3.fromRGB(247, 201, 72)
	local uniform = Color3.fromRGB(36, 86, 214)
	local pants = Color3.fromRGB(23, 44, 99)
	local capColor = Color3.fromRGB(18, 58, 138)

	bodyPart(model, root, "Torso", Vector3.new(2.2, 2.2, 1.2), CFrame.new(0, 0.4, 0), uniform)
	local head = bodyPart(model, root, "Head", Vector3.new(1.7, 1.7, 1.7), CFrame.new(0, 2.45, 0), skin)
	bodyPart(model, root, "LeftArm", Vector3.new(0.8, 2.1, 0.8), CFrame.new(-1.55, 0.35, 0), skin)
	bodyPart(model, root, "RightArm", Vector3.new(0.8, 2.1, 0.8), CFrame.new(1.55, 0.35, 0), skin)
	bodyPart(model, root, "LeftLeg", Vector3.new(0.9, 2, 0.9), CFrame.new(-0.55, -1.7, 0), pants)
	bodyPart(model, root, "RightLeg", Vector3.new(0.9, 2, 0.9), CFrame.new(0.55, -1.7, 0), pants)
	bodyPart(model, root, "Cap", Vector3.new(1.9, 0.55, 1.9), CFrame.new(0, 3.45, 0), capColor)
	bodyPart(model, root, "CapBrim", Vector3.new(1.7, 0.25, 0.9), CFrame.new(0, 3.25, -1.25), capColor)

	local face = Instance.new("SurfaceGui")
	face.Face = Enum.NormalId.Front
	face.Parent = head
	local faceLabel = Instance.new("TextLabel")
	faceLabel.Size = UDim2.fromScale(1, 1)
	faceLabel.BackgroundTransparency = 1
	faceLabel.Text = "•‿•"
	faceLabel.TextColor3 = Color3.fromRGB(32, 24, 13)
	faceLabel.Font = Enum.Font.GothamBlack
	faceLabel.TextScaled = true
	faceLabel.Parent = face

	local tag = Instance.new("BillboardGui")
	tag.Size = UDim2.fromOffset(110, 30)
	tag.StudsOffset = Vector3.new(0, 4.8, 0)
	tag.AlwaysOnTop = false
	tag.Parent = root
	local tagLabel = Instance.new("TextLabel")
	tagLabel.Size = UDim2.fromScale(1, 1)
	tagLabel.BackgroundTransparency = 1
	tagLabel.Text = "POLICE"
	tagLabel.TextColor3 = Color3.fromRGB(185, 220, 255)
	tagLabel.Font = Enum.Font.GothamBlack
	tagLabel.TextScaled = true
	tagLabel.TextStrokeTransparency = 0.25
	tagLabel.Parent = tag

	local humanoid = Instance.new("Humanoid")
	humanoid.WalkSpeed = Config.PoliceWalkSpeed
	humanoid.JumpPower = 50
	humanoid.HipHeight = 2.7
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.Parent = model

	model.Parent = Workspace
	return model
end

local function rootOf(model: Model): Part?
	local root = model:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("Part") then
		return root
	end
	return nil
end

local function richestRobber(): (Player?, Vector3?)
	local bestPlayer: Player? = nil
	local bestPosition: Vector3? = nil
	local bestLoot = 0

	for _, player in ipairs(Players:GetPlayers()) do
		local loot = player:GetAttribute("Loot")
		local jailed = player:GetAttribute("Jailed")
		if typeof(loot) == "number" and loot > bestLoot and jailed ~= true then
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("Part") then
				bestLoot = loot
				bestPlayer = player
				bestPosition = root.Position
			end
		end
	end

	return bestPlayer, bestPosition
end

local function moveBot(bot: Model, target: Vector3)
	local root = rootOf(bot)
	local humanoid = bot:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid then
		return
	end

	local path = PathfindingService:CreatePath({
		AgentRadius = 2,
		AgentHeight = 5,
		AgentCanJump = true,
		WaypointSpacing = 6,
	})

	local ok = pcall(function()
		path:ComputeAsync(root.Position, target)
	end)

	if ok and path.Status == Enum.PathStatus.Success then
		local waypoints = path:GetWaypoints()
		-- Follow only the next few waypoints; we re-path often because robbers move.
		for i = 2, math.min(#waypoints, 5) do
			local waypoint = waypoints[i]
			if waypoint.Action == Enum.PathWaypointAction.Jump then
				humanoid.Jump = true
			end
			-- MoveToFinished:Wait() takes no timeout; without a deadline a stuck
			-- bot blocks here until MoveTo gives up on its own (~8s), chasing a
			-- stale robber position. Poll with a 1.1s deadline and re-path.
			local finished = false
			local reached = false
			local connection = humanoid.MoveToFinished:Connect(function(result)
				finished = true
				reached = result
			end)
			humanoid:MoveTo(waypoint.Position)
			local deadline = os.clock() + 1.1
			while not finished and os.clock() < deadline do
				task.wait(0.05)
			end
			connection:Disconnect()
			if not reached then
				break
			end
		end
	else
		humanoid:MoveTo(target)
	end
end

local function botLoop(bot: Model)
	while running and bot.Parent do
		local root = rootOf(bot)
		if not root then
			break
		end

		local _, robberPosition = richestRobber()
		if robberPosition then
			moveBot(bot, robberPosition)
		else
			local index = bot:GetAttribute("PatrolIndex")
			if typeof(index) ~= "number" then
				index = 1
			end
			local target = patrolPoints[((index - 1) % #patrolPoints) + 1]
			if (root.Position - target).Magnitude < 10 then
				bot:SetAttribute("PatrolIndex", index + 1)
			else
				moveBot(bot, target)
			end
		end

		task.wait(0.25)
	end
end

function PoliceService.Start(spawns: { Vector3 }, patrol: { Vector3 })
	if running then
		return
	end
	running = true
	patrolPoints = patrol

	for i = 1, Config.PoliceBotCount do
		local spawn = spawns[((i - 1) % #spawns) + 1]
		local bot = createBot(spawn, i)
		table.insert(bots, bot)
		task.spawn(botLoop, bot)
	end
end

function PoliceService.GetBots(): { Model }
	return bots
end

return PoliceService
