-- Cash Run: Police Chase
-- Server-authoritative MVP: map generation, rounds, roles, loot, extraction,
-- arrests, police bots for solo testing, leaderstats and DataStore saving.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Teams = game:GetService("Teams")
local Lighting = game:GetService("Lighting")
local DataStoreService = game:GetService("DataStoreService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local rng = Random.new()
local phase = "Waiting"
local activeExtractionIndex = 1
local extractedThisRound = 0
local arrestedLootThisRound = 0
local lootCrates = {}
local extractionZones = {}
local policeBots = {}
local arrestProgress = {}
local extractionProgress = {}
local playerData = {}

local stateFolder = Instance.new("Folder")
stateFolder.Name = "GameState"
stateFolder.Parent = ReplicatedStorage

local function makeStateValue(className, name, value)
	local object = Instance.new(className)
	object.Name = name
	object.Value = value
	object.Parent = stateFolder
	return object
end

local phaseValue = makeStateValue("StringValue", "Phase", phase)
local timeValue = makeStateValue("IntValue", "TimeLeft", 0)
local messageValue = makeStateValue("StringValue", "Message", "Waiting for players...")
local objectiveValue = makeStateValue("StringValue", "Objective", "Get ready")
local extractionValue = makeStateValue("StringValue", "ActiveExtraction", "North Tunnel")

local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
remotes.Parent = ReplicatedStorage

local sprintRemote = Instance.new("RemoteEvent")
sprintRemote.Name = "SprintRequest"
sprintRemote.Parent = remotes

local function setPhase(newPhase, seconds, message, objective)
	phase = newPhase
	phaseValue.Value = newPhase
	timeValue.Value = seconds or 0
	if message then
		messageValue.Value = message
	end
	if objective then
		objectiveValue.Value = objective
	end
end

local function getTeam(name, color)
	local team = Teams:FindFirstChild(name)
	if not team then
		team = Instance.new("Team")
		team.Name = name
		team.TeamColor = BrickColor.new(color)
		team.AutoAssignable = false
		team.Parent = Teams
	end
	return team
end

local robberTeam = getTeam("Robbers", "Really red")
local policeTeam = getTeam("Police", "Bright blue")
local lobbyTeam = getTeam("Lobby", "Medium stone grey")

Lighting.ClockTime = 19.4
Lighting.Brightness = 2
Lighting.Ambient = Color3.fromRGB(56, 61, 87)
Lighting.OutdoorAmbient = Color3.fromRGB(82, 92, 133)
Lighting.FogEnd = 430

local map = Instance.new("Folder")
map.Name = "CashRunMap"
map.Parent = workspace

local function makePart(name, size, cframe, color, material, parent)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.Anchored = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent or map
	return part
end

local function addSign(parentPart, text, textColor, backgroundColor)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 18
	gui.Parent = parentPart

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = backgroundColor or Color3.fromRGB(12, 14, 24)
	label.BackgroundTransparency = 0.08
	label.Text = text
	label.TextColor3 = textColor or Color3.fromRGB(255, 255, 255)
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.Parent = gui
	return gui
end

local function addBillboard(part, text, color)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Label"
	gui.Size = UDim2.fromOffset(150, 42)
	gui.StudsOffset = Vector3.new(0, 3.2, 0)
	gui.AlwaysOnTop = true
	gui.Parent = part

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = color or Color3.new(1, 1, 1)
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextStrokeTransparency = 0.25
	label.Parent = gui
	return label
end

local spawnPoints = {
	Robbers = {
		Vector3.new(-104, 4, 104),
		Vector3.new(-96, 4, 108),
		Vector3.new(-108, 4, 96),
		Vector3.new(-98, 4, 98),
	},
	Police = {
		Vector3.new(104, 4, -104),
		Vector3.new(96, 4, -108),
		Vector3.new(108, 4, -96),
		Vector3.new(98, 4, -98),
	},
	Lobby = {
		Vector3.new(0, 4, 104),
		Vector3.new(8, 4, 104),
		Vector3.new(-8, 4, 104),
	},
	Jail = Vector3.new(104, 4, -88),
}

local function buildCity()
	-- Ground and roads
	makePart("Ground", Vector3.new(270, 2, 270), CFrame.new(0, -1, 0), Color3.fromRGB(34, 39, 52), Enum.Material.Concrete)
	makePart("RoadVertical", Vector3.new(26, 0.25, 270), CFrame.new(0, 0.08, 0), Color3.fromRGB(18, 20, 28), Enum.Material.Asphalt)
	makePart("RoadHorizontal", Vector3.new(270, 0.25, 26), CFrame.new(0, 0.09, 0), Color3.fromRGB(18, 20, 28), Enum.Material.Asphalt)

	for i = -120, 120, 16 do
		if math.abs(i) > 18 then
			makePart("RoadLine", Vector3.new(0.7, 0.08, 7), CFrame.new(0, 0.28, i), Color3.fromRGB(255, 214, 64), Enum.Material.Neon)
			makePart("RoadLine", Vector3.new(7, 0.08, 0.7), CFrame.new(i, 0.29, 0), Color3.fromRGB(255, 214, 64), Enum.Material.Neon)
		end
	end

	-- Perimeter
	local wallColor = Color3.fromRGB(24, 28, 42)
	makePart("WallNorth", Vector3.new(270, 20, 3), CFrame.new(0, 10, -135), wallColor, Enum.Material.Concrete)
	makePart("WallSouth", Vector3.new(270, 20, 3), CFrame.new(0, 10, 135), wallColor, Enum.Material.Concrete)
	makePart("WallWest", Vector3.new(3, 20, 270), CFrame.new(-135, 10, 0), wallColor, Enum.Material.Concrete)
	makePart("WallEast", Vector3.new(3, 20, 270), CFrame.new(135, 10, 0), wallColor, Enum.Material.Concrete)

	-- Street lights
	for _, x in ipairs({-16, 16}) do
		for z = -112, 112, 32 do
			local pole = makePart("StreetLight", Vector3.new(0.7, 13, 0.7), CFrame.new(x, 6.5, z), Color3.fromRGB(45, 50, 66), Enum.Material.Metal)
			local bulb = makePart("LightBulb", Vector3.new(2.2, 0.6, 2.2), CFrame.new(x, 13.2, z), Color3.fromRGB(255, 224, 130), Enum.Material.Neon)
			local light = Instance.new("PointLight")
			light.Color = Color3.fromRGB(255, 214, 130)
			light.Brightness = 1.1
			light.Range = 28
			light.Parent = bulb
			pole.CanCollide = false
		end
	end
end

local function buildBuilding(name, center, size, wallColor, accentColor, doorFacing)
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = map

	local width, depth = size.X, size.Z
	local height = 15
	local thickness = 2
	local cx, cz = center.X, center.Z

	makePart(name .. "Floor", Vector3.new(width, 0.5, depth), CFrame.new(cx, 0.25, cz), Color3.fromRGB(52, 58, 74), Enum.Material.Concrete, folder)
	makePart(name .. "Roof", Vector3.new(width + 3, 1.4, depth + 3), CFrame.new(cx, height + 0.7, cz), Color3.fromRGB(20, 24, 38), Enum.Material.Concrete, folder)

	-- Side walls
	makePart(name .. "WallWest", Vector3.new(thickness, height, depth), CFrame.new(cx - width / 2, height / 2, cz), wallColor, Enum.Material.Brick, folder)
	makePart(name .. "WallEast", Vector3.new(thickness, height, depth), CFrame.new(cx + width / 2, height / 2, cz), wallColor, Enum.Material.Brick, folder)

	local frontZ, backZ
	if doorFacing == "South" then
		frontZ = cz + depth / 2
		backZ = cz - depth / 2
	else
		frontZ = cz - depth / 2
		backZ = cz + depth / 2
	end

	makePart(name .. "WallBack", Vector3.new(width, height, thickness), CFrame.new(cx, height / 2, backZ), wallColor, Enum.Material.Brick, folder)

	-- Front wall with a wide doorway.
	local doorWidth = 12
	local segmentWidth = (width - doorWidth) / 2
	makePart(name .. "FrontLeft", Vector3.new(segmentWidth, height, thickness), CFrame.new(cx - doorWidth / 2 - segmentWidth / 2, height / 2, frontZ), wallColor, Enum.Material.Brick, folder)
	makePart(name .. "FrontRight", Vector3.new(segmentWidth, height, thickness), CFrame.new(cx + doorWidth / 2 + segmentWidth / 2, height / 2, frontZ), wallColor, Enum.Material.Brick, folder)
	makePart(name .. "FrontTop", Vector3.new(doorWidth, 5, thickness), CFrame.new(cx, height - 2.5, frontZ), wallColor, Enum.Material.Brick, folder)

	-- Neon trim and sign
	local signZ = frontZ + (doorFacing == "South" and 1.25 or -1.25)
	local sign = makePart(name .. "Sign", Vector3.new(math.min(width - 6, 42), 5, 0.5), CFrame.new(cx, 12.2, signZ), Color3.fromRGB(10, 12, 22), Enum.Material.SmoothPlastic, folder)
	if doorFacing == "South" then
		-- SurfaceGui renders on the part's Front (-Z) face, so turn it toward the street.
		sign.CFrame = CFrame.new(cx, 12.2, signZ) * CFrame.Angles(0, math.pi, 0)
	end
	addSign(sign, string.upper(name), accentColor, Color3.fromRGB(10, 12, 22))

	for offset = -width / 2 + 7, width / 2 - 7, 12 do
		if math.abs(offset) > 9 then
			local window = makePart(name .. "Window", Vector3.new(6, 4.5, 0.25), CFrame.new(cx + offset, 7.5, frontZ + (doorFacing == "South" and 1.08 or -1.08)), accentColor, Enum.Material.Neon, folder)
			window.CanCollide = false
			window.Transparency = 0.18
		end
	end

	-- Interior cover / counters
	for i = -1, 1 do
		makePart(name .. "Counter", Vector3.new(12, 3.2, 3), CFrame.new(cx + i * 15, 1.6, cz + (doorFacing == "South" and -7 or 7)), Color3.fromRGB(70, 78, 98), Enum.Material.Wood, folder)
		makePart(name .. "Shelf", Vector3.new(10, 7, 2), CFrame.new(cx + i * 16, 3.5, cz + (doorFacing == "South" and 10 or -10)), Color3.fromRGB(42, 48, 66), Enum.Material.Metal, folder)
	end

	return folder
end

local function buildCar(position, rotationY, color, label)
	local folder = Instance.new("Folder")
	folder.Name = label or "ParkedCar"
	folder.Parent = map
	local base = CFrame.new(position) * CFrame.Angles(0, rotationY, 0)
	makePart("CarBody", Vector3.new(7, 2, 13), base * CFrame.new(0, 2, 0), color, Enum.Material.Metal, folder)
	makePart("CarCabin", Vector3.new(6, 2.2, 6), base * CFrame.new(0, 4, -0.5), Color3.fromRGB(18, 24, 38), Enum.Material.Glass, folder)
	for _, offset in ipairs({Vector3.new(-3.4, 1, -4.2), Vector3.new(3.4, 1, -4.2), Vector3.new(-3.4, 1, 4.2), Vector3.new(3.4, 1, 4.2)}) do
		local wheel = makePart("Wheel", Vector3.new(1, 2.2, 2.2), base * CFrame.new(offset), Color3.fromRGB(8, 8, 10), Enum.Material.Rubber, folder)
		wheel.Shape = Enum.PartType.Cylinder
	end
end

local function buildBase(name, position, color, text)
	local pad = makePart(name, Vector3.new(24, 0.6, 24), CFrame.new(position.X, 0.3, position.Z), color, Enum.Material.Neon)
	pad.Transparency = 0.55
	pad.CanCollide = false
	local sign = makePart(name .. "Sign", Vector3.new(24, 5, 0.6), CFrame.new(position.X, 8, position.Z - 12), Color3.fromRGB(10, 12, 22), Enum.Material.SmoothPlastic)
	if position.Z < 0 then
		sign.CFrame = CFrame.new(position.X, 8, position.Z - 12) * CFrame.Angles(0, math.pi, 0)
	end
	addSign(sign, text, color, Color3.fromRGB(10, 12, 22))
	makePart(name .. "PostL", Vector3.new(1, 8, 1), CFrame.new(position.X - 11, 4, position.Z - 12), Color3.fromRGB(35, 40, 56), Enum.Material.Metal)
	makePart(name .. "PostR", Vector3.new(1, 8, 1), CFrame.new(position.X + 11, 4, position.Z - 12), Color3.fromRGB(35, 40, 56), Enum.Material.Metal)
	return pad
end

local function buildExtraction(name, position)
	local zone = makePart(name, Vector3.new(1, 20, 20), CFrame.new(position.X, 0.55, position.Z), Color3.fromRGB(40, 255, 150), Enum.Material.Neon)
	zone.Shape = Enum.PartType.Cylinder
	zone.CFrame = CFrame.new(position.X, 0.55, position.Z) * CFrame.Angles(0, 0, math.rad(90))
	zone.Transparency = 0.45
	zone.CanCollide = false
	zone:SetAttribute("ExtractionName", name)
	addBillboard(zone, "🏁 " .. name, Color3.fromRGB(120, 255, 190))
	table.insert(extractionZones, zone)
	return zone
end

local lootDefinitions = {
	-- Bank
	{position = Vector3.new(-76, 2, -76), value = 260, tier = "Vault"},
	{position = Vector3.new(-62, 2, -80), value = 320, tier = "Vault"},
	{position = Vector3.new(-48, 2, -76), value = 260, tier = "Vault"},
	{position = Vector3.new(-62, 2, -58), value = 180, tier = "Cash"},
	-- Jewelry
	{position = Vector3.new(48, 2, -76), value = 240, tier = "Gems"},
	{position = Vector3.new(62, 2, -80), value = 300, tier = "Gems"},
	{position = Vector3.new(76, 2, -76), value = 240, tier = "Gems"},
	{position = Vector3.new(62, 2, -58), value = 170, tier = "Cash"},
	-- Electronics
	{position = Vector3.new(-76, 2, 76), value = 190, tier = "Tech"},
	{position = Vector3.new(-62, 2, 80), value = 230, tier = "Tech"},
	{position = Vector3.new(-48, 2, 76), value = 190, tier = "Tech"},
	{position = Vector3.new(-62, 2, 58), value = 150, tier = "Cash"},
	-- Warehouse
	{position = Vector3.new(48, 2, 76), value = 210, tier = "Cargo"},
	{position = Vector3.new(62, 2, 80), value = 280, tier = "Cargo"},
	{position = Vector3.new(76, 2, 76), value = 210, tier = "Cargo"},
	{position = Vector3.new(62, 2, 58), value = 160, tier = "Cash"},
	-- Street containers: smaller, faster, riskier.
	{position = Vector3.new(-18, 2, -42), value = 90, tier = "Street"},
	{position = Vector3.new(18, 2, 42), value = 90, tier = "Street"},
	{position = Vector3.new(-42, 2, 18), value = 90, tier = "Street"},
	{position = Vector3.new(42, 2, -18), value = 90, tier = "Street"},
}

local tierColors = {
	Vault = Color3.fromRGB(255, 196, 0),
	Gems = Color3.fromRGB(0, 229, 255),
	Tech = Color3.fromRGB(156, 92, 255),
	Cargo = Color3.fromRGB(255, 122, 24),
	Cash = Color3.fromRGB(72, 255, 132),
	Street = Color3.fromRGB(255, 82, 82),
}

local function setCrateAvailable(crate, available)
	crate.available = available
	for _, part in ipairs(crate.parts) do
		part.Transparency = available and 0 or 0.82
		part.CanCollide = available
	end
	crate.prompt.Enabled = available
	if crate.label then
		crate.label.Text = available and ("💰 $" .. crate.value) or "Respawning..."
	end
end

local function buildLoot()
	for index, definition in ipairs(lootDefinitions) do
		local folder = Instance.new("Folder")
		folder.Name = "LootCrate" .. index
		folder.Parent = map

		local color = tierColors[definition.tier] or Color3.new(1, 1, 1)
		local body = makePart("Crate", Vector3.new(4.4, 3.2, 4.4), CFrame.new(definition.position), Color3.fromRGB(38, 43, 60), Enum.Material.Metal, folder)
		local lid = makePart("CrateLid", Vector3.new(4.8, 0.7, 4.8), CFrame.new(definition.position + Vector3.new(0, 1.9, 0)), color, Enum.Material.Neon, folder)
		local label = addBillboard(body, "💰 $" .. definition.value, color)

		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Grab loot"
		prompt.ObjectText = definition.tier .. " $" .. definition.value
		prompt.HoldDuration = definition.value >= 250 and 2.2 or 1.2
		prompt.MaxActivationDistance = 10
		prompt.RequiresLineOfSight = false
		prompt.Parent = body

		local crate = {
			index = index,
			value = definition.value,
			tier = definition.tier,
			parts = {body, lid},
			prompt = prompt,
			label = label,
			available = true,
		}
		table.insert(lootCrates, crate)

		prompt.Triggered:Connect(function(player)
			if phase ~= "Round" or not crate.available then
				return
			end
			if player:GetAttribute("Role") ~= "Robber" then
				messageValue.Value = player.DisplayName .. " is police — protect the loot!"
				return
			end
			if (player:GetAttribute("JailedUntil") or 0) > os.clock() then
				return
			end

			local currentLoot = player:GetAttribute("Loot") or 0
			local amount = math.min(crate.value, Config.MaxLoot - currentLoot)
			if amount <= 0 then
				messageValue.Value = player.DisplayName .. "'s backpack is full. Escape!"
				return
			end

			player:SetAttribute("Loot", currentLoot + amount)
			setCrateAvailable(crate, false)
			messageValue.Value = "🚨 " .. player.DisplayName .. " grabbed $" .. amount .. " from " .. crate.tier .. "!"
			task.delay(45, function()
				if crate.parts[1].Parent then
					setCrateAvailable(crate, true)
				end
			end)
		end)
	end
end

local function buildWorld()
	buildCity()
	buildBuilding("Bank", Vector3.new(-62, 0, -62), Vector3.new(56, 0, 46), Color3.fromRGB(58, 64, 92), Color3.fromRGB(255, 214, 64), "South")
	buildBuilding("Jewelry", Vector3.new(62, 0, -62), Vector3.new(56, 0, 46), Color3.fromRGB(42, 72, 92), Color3.fromRGB(0, 229, 255), "South")
	buildBuilding("Electronics", Vector3.new(-62, 0, 62), Vector3.new(56, 0, 46), Color3.fromRGB(66, 48, 96), Color3.fromRGB(190, 120, 255), "North")
	buildBuilding("Warehouse", Vector3.new(62, 0, 62), Vector3.new(56, 0, 46), Color3.fromRGB(92, 62, 42), Color3.fromRGB(255, 140, 40), "North")

	buildBase("Hideout", Vector3.new(-104, 0, 104), Color3.fromRGB(255, 70, 70), "ROBBER HIDEOUT")
	buildBase("PoliceStation", Vector3.new(104, 0, -104), Color3.fromRGB(70, 150, 255), "POLICE STATION")

	-- Jail cell beside the police station.
	local jailCenter = spawnPoints.Jail
	makePart("JailFloor", Vector3.new(18, 0.5, 14), CFrame.new(jailCenter.X, 0.25, jailCenter.Z), Color3.fromRGB(45, 52, 72), Enum.Material.Concrete)
	for x = -8, 8, 2 do
		makePart("JailBar", Vector3.new(0.35, 10, 0.35), CFrame.new(jailCenter.X + x, 5, jailCenter.Z - 7), Color3.fromRGB(170, 185, 210), Enum.Material.Metal)
		makePart("JailBar", Vector3.new(0.35, 10, 0.35), CFrame.new(jailCenter.X + x, 5, jailCenter.Z + 7), Color3.fromRGB(170, 185, 210), Enum.Material.Metal)
	end
	makePart("JailWallWest", Vector3.new(1, 10, 14), CFrame.new(jailCenter.X - 9, 5, jailCenter.Z), Color3.fromRGB(35, 42, 62), Enum.Material.Concrete)
	makePart("JailWallEast", Vector3.new(1, 10, 14), CFrame.new(jailCenter.X + 9, 5, jailCenter.Z), Color3.fromRGB(35, 42, 62), Enum.Material.Concrete)
	local jailSign = makePart("JailSign", Vector3.new(18, 4, 0.5), CFrame.new(jailCenter.X, 11, jailCenter.Z - 7.4), Color3.fromRGB(10, 12, 22), Enum.Material.SmoothPlastic)
	addSign(jailSign, "JAIL", Color3.fromRGB(120, 190, 255), Color3.fromRGB(10, 12, 22))

	buildExtraction("North Tunnel", Vector3.new(0, 0, -112))
	buildExtraction("East Dock", Vector3.new(112, 0, 0))
	buildExtraction("South Garage", Vector3.new(0, 0, 112))

	buildCar(Vector3.new(-9, 0, -72), 0, Color3.fromRGB(220, 40, 60), "RedCar")
	buildCar(Vector3.new(9, 0, 72), math.pi, Color3.fromRGB(40, 110, 255), "BlueCar")
	buildCar(Vector3.new(-72, 0, 9), math.rad(90), Color3.fromRGB(255, 190, 30), "Taxi")
	buildCar(Vector3.new(72, 0, -9), math.rad(-90), Color3.fromRGB(40, 220, 140), "GreenCar")

	-- Cover blocks and ramps around the center.
	for _, position in ipairs({Vector3.new(-24, 2, -24), Vector3.new(24, 2, -24), Vector3.new(-24, 2, 24), Vector3.new(24, 2, 24)}) do
		makePart("CoverBlock", Vector3.new(10, 4, 4), CFrame.new(position), Color3.fromRGB(72, 80, 104), Enum.Material.Concrete)
	end

	buildLoot()
end

buildWorld()

local dataStore = nil
pcall(function()
	dataStore = DataStoreService:GetDataStore(Config.DataStoreName)
end)

local function getRoot(player)
	local character = player.Character
	return character and character:FindFirstChild("HumanoidRootPart")
end

local function getHumanoid(player)
	local character = player.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end

local function teleportPlayer(player, position)
	local root = getRoot(player)
	if root then
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		root.CFrame = CFrame.new(position + Vector3.new(rng:NextNumber(-2, 2), 1, rng:NextNumber(-2, 2)))
	end
end

local function spawnForRole(player)
	local role = player:GetAttribute("Role") or "Lobby"
	local points = spawnPoints[role] or spawnPoints.Lobby
	return points[rng:NextInteger(1, #points)]
end

local function updateWanted(player)
	local loot = player:GetAttribute("Loot") or 0
	local wanted = 0
	if loot >= 900 then
		wanted = 5
	elseif loot >= 650 then
		wanted = 4
	elseif loot >= 450 then
		wanted = 3
	elseif loot >= 250 then
		wanted = 2
	elseif loot > 0 then
		wanted = 1
	end
	player:SetAttribute("Wanted", wanted)
	return wanted
end

local function setupCharacterVisuals(player, character)
	local head = character:WaitForChild("Head", 5)
	local root = character:WaitForChild("HumanoidRootPart", 5)
	if not head or not root then
		return
	end

	local oldGui = head:FindFirstChild("CashRunOverhead")
	if oldGui then
		oldGui:Destroy()
	end
	local gui = Instance.new("BillboardGui")
	gui.Name = "CashRunOverhead"
	gui.Size = UDim2.fromOffset(170, 48)
	gui.StudsOffset = Vector3.new(0, 3.1, 0)
	gui.AlwaysOnTop = true
	gui.Parent = head
	local label = Instance.new("TextLabel")
	label.Name = "Text"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextStrokeTransparency = 0.2
	label.Parent = gui

	local oldBag = character:FindFirstChild("LootBag")
	if oldBag then
		oldBag:Destroy()
	end
	local bag = Instance.new("Part")
	bag.Name = "LootBag"
	bag.Size = Vector3.new(1.6, 2, 0.8)
	bag.Color = Color3.fromRGB(35, 180, 85)
	bag.Material = Enum.Material.Neon
	bag.CanCollide = false
	bag.Massless = true
	bag.Transparency = 1
	bag.CFrame = root.CFrame * CFrame.new(0, 0.15, 0.95)
	bag.Parent = character
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = root
	weld.Part1 = bag
	weld.Parent = bag
end

local function savePlayer(player)
	if not dataStore then
		return
	end
	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then
		return
	end
	local data = {
		Cash = leaderstats.Cash.Value,
		Reputation = leaderstats.Reputation.Value,
		Escapes = leaderstats.Escapes.Value,
		Arrests = leaderstats.Arrests.Value,
	}
	local ok, err = pcall(function()
		dataStore:SetAsync("player_" .. player.UserId, data)
	end)
	if not ok then
		warn("[Cash Run] Could not save " .. player.Name .. ": " .. tostring(err))
	end
end

local function setupPlayer(player)
	player.Team = lobbyTeam
	player:SetAttribute("Role", "Lobby")
	player:SetAttribute("Loot", 0)
	player:SetAttribute("Wanted", 0)
	player:SetAttribute("Sprinting", false)
	player:SetAttribute("Stamina", 100)
	player:SetAttribute("JailedUntil", 0)
	player:SetAttribute("ArrestProgress", 0)
	player:SetAttribute("ExtractionProgress", 0)
	player:SetAttribute("RoundCash", 0)
	player:SetAttribute("RoundArrests", 0)

	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player
	for _, statName in ipairs({"Cash", "Reputation", "Escapes", "Arrests"}) do
		local stat = Instance.new("IntValue")
		stat.Name = statName
		stat.Value = 0
		stat.Parent = leaderstats
	end

	if dataStore then
		local ok, data = pcall(function()
			return dataStore:GetAsync("player_" .. player.UserId)
		end)
		if ok and type(data) == "table" then
			leaderstats.Cash.Value = tonumber(data.Cash) or 0
			leaderstats.Reputation.Value = tonumber(data.Reputation) or 0
			leaderstats.Escapes.Value = tonumber(data.Escapes) or 0
			leaderstats.Arrests.Value = tonumber(data.Arrests) or 0
		end
	end
	playerData[player] = true

	player.CharacterAdded:Connect(function(character)
		setupCharacterVisuals(player, character)
		local humanoid = character:WaitForChild("Humanoid", 5)
		if humanoid then
			humanoid.Died:Connect(function()
				local loot = player:GetAttribute("Loot") or 0
				if phase == "Round" and loot > 0 then
					local lost = math.floor(loot / 2)
					player:SetAttribute("Loot", loot - lost)
					messageValue.Value = "💥 " .. player.DisplayName .. " dropped $" .. lost .. "!"
				end
				arrestProgress[player] = 0
				extractionProgress[player] = 0
			end)
		end
		task.delay(0.25, function()
			if player.Parent then
				if (player:GetAttribute("JailedUntil") or 0) > os.clock() then
					teleportPlayer(player, spawnPoints.Jail)
				else
					teleportPlayer(player, spawnForRole(player))
				end
			end
		end)
	end)

	-- If the player joins during a round, put them straight into the action.
	if phase == "Round" then
		local policeCount, robberCount = 0, 0
		for _, other in ipairs(Players:GetPlayers()) do
			if other ~= player then
				if other:GetAttribute("Role") == "Police" then
					policeCount += 1
				elseif other:GetAttribute("Role") == "Robber" then
					robberCount += 1
				end
			end
		end
		local role = (policeCount == 0 and robberCount >= 2) and "Police" or "Robber"
		player:SetAttribute("Role", role)
		player.Team = role == "Police" and policeTeam or robberTeam
	end
end

Players.PlayerAdded:Connect(setupPlayer)
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(setupPlayer, player)
end

Players.PlayerRemoving:Connect(function(player)
	savePlayer(player)
	playerData[player] = nil
	arrestProgress[player] = nil
	extractionProgress[player] = nil
end)

game:BindToClose(function()
	for _, player in ipairs(Players:GetPlayers()) do
		savePlayer(player)
	end
end)

sprintRemote.OnServerEvent:Connect(function(player, wantsSprint)
	if type(wantsSprint) == "boolean" then
		player:SetAttribute("Sprinting", wantsSprint)
	end
end)

local function shuffledPlayers()
	local list = Players:GetPlayers()
	for i = #list, 2, -1 do
		local j = rng:NextInteger(1, i)
		list[i], list[j] = list[j], list[i]
	end
	return list
end

local function assignRoles()
	local players = shuffledPlayers()
	local policeCount = 0
	if #players > 1 then
		policeCount = math.clamp(math.floor(#players * Config.PoliceRatio + 0.5), 1, #players - 1)
	end

	for index, player in ipairs(players) do
		local role = index <= policeCount and "Police" or "Robber"
		player:SetAttribute("Role", role)
		player.Team = role == "Police" and policeTeam or robberTeam
		player:SetAttribute("Loot", 0)
		player:SetAttribute("Wanted", 0)
		player:SetAttribute("JailedUntil", 0)
		player:SetAttribute("ArrestProgress", 0)
		player:SetAttribute("ExtractionProgress", 0)
		player:SetAttribute("RoundCash", 0)
		player:SetAttribute("RoundArrests", 0)
		player:SetAttribute("Stamina", 100)
		arrestProgress[player] = 0
		extractionProgress[player] = 0
		teleportPlayer(player, spawnForRole(player))
	end
	return players, policeCount
end

local function clearBots()
	for _, bot in ipairs(policeBots) do
		if bot.model then
			bot.model:Destroy()
		end
	end
	table.clear(policeBots)
end

local function createPoliceBot(index, position)
	local model = Instance.new("Model")
	model.Name = "PoliceBot" .. index

	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = Vector3.new(2, 2, 1)
	root.Position = position
	root.Color = Color3.fromRGB(35, 90, 220)
	root.Material = Enum.Material.SmoothPlastic
	root.CanCollide = true
	root.Parent = model

	local head = Instance.new("Part")
	head.Name = "Head"
	head.Size = Vector3.new(1.3, 1.3, 1.3)
	head.Position = position + Vector3.new(0, 1.8, 0)
	head.Color = Color3.fromRGB(245, 205, 150)
	head.CanCollide = false
	head.Parent = model

	local cap = Instance.new("Part")
	cap.Name = "PoliceCap"
	cap.Size = Vector3.new(1.55, 0.45, 1.55)
	cap.Position = position + Vector3.new(0, 2.65, 0)
	cap.Color = Color3.fromRGB(15, 35, 110)
	cap.Material = Enum.Material.Neon
	cap.CanCollide = false
	cap.Parent = model

	for _, part in ipairs({head, cap}) do
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = root
		weld.Part1 = part
		weld.Parent = part
	end

	local humanoid = Instance.new("Humanoid")
	humanoid.WalkSpeed = Config.BotWalkSpeed
	humanoid.HipHeight = 2.1
	humanoid.MaxHealth = 100
	humanoid.Health = 100
	humanoid.Parent = model

	model.PrimaryPart = root
	model.Parent = workspace
	addBillboard(head, "🚔 POLICE BOT", Color3.fromRGB(130, 190, 255))

	local bot = {
		model = model,
		root = root,
		humanoid = humanoid,
		patrolIndex = index,
		lastPosition = position,
		lastMovedAt = os.clock(),
	}
	table.insert(policeBots, bot)
	return bot
end

local function spawnBots(playerCount)
	clearBots()
	local botCount = playerCount <= 1 and Config.SoloPoliceBots or Config.MultiplayerPoliceBots
	local starts = {
		Vector3.new(18, 4, -92),
		Vector3.new(-18, 4, 92),
		Vector3.new(92, 4, 18),
		Vector3.new(-92, 4, -18),
	}
	for i = 1, botCount do
		createPoliceBot(i, starts[((i - 1) % #starts) + 1])
	end
end

local function setActiveExtraction(index)
	activeExtractionIndex = ((index - 1) % #extractionZones) + 1
	for i, zone in ipairs(extractionZones) do
		local active = i == activeExtractionIndex
		zone.Color = active and Color3.fromRGB(40, 255, 150) or Color3.fromRGB(90, 100, 120)
		zone.Transparency = active and 0.32 or 0.72
		zone:SetAttribute("Active", active)
	end
	local activeZone = extractionZones[activeExtractionIndex]
	extractionValue.Value = activeZone:GetAttribute("ExtractionName")
	return activeZone
end

local function resetLootCrates()
	for _, crate in ipairs(lootCrates) do
		setCrateAvailable(crate, true)
	end
end

local function arrestRobber(robber, officer)
	local loot = robber:GetAttribute("Loot") or 0
	arrestedLootThisRound += loot
	robber:SetAttribute("Loot", 0)
	robber:SetAttribute("Wanted", 0)
	robber:SetAttribute("JailedUntil", os.clock() + Config.JailSeconds)
	robber:SetAttribute("ArrestProgress", 0)
	arrestProgress[robber] = 0
	extractionProgress[robber] = 0
	teleportPlayer(robber, spawnPoints.Jail)

	if officer and officer:IsA("Player") then
		local bounty = math.floor(loot * Config.ArrestBountyRate) + 35
		officer.leaderstats.Cash.Value += bounty
		officer.leaderstats.Reputation.Value += Config.ArrestReputation
		officer.leaderstats.Arrests.Value += 1
		officer:SetAttribute("RoundArrests", (officer:GetAttribute("RoundArrests") or 0) + 1)
		messageValue.Value = "🚔 " .. officer.DisplayName .. " arrested " .. robber.DisplayName .. " and earned $" .. bounty .. "!"
	else
		messageValue.Value = "🚔 A police bot arrested " .. robber.DisplayName .. "!"
	end
end

local function extractRobber(player)
	local loot = player:GetAttribute("Loot") or 0
	if loot <= 0 then
		return
	end
	extractedThisRound += loot
	player.leaderstats.Cash.Value += loot
	player.leaderstats.Reputation.Value += Config.EscapeReputation + math.floor(loot / 150)
	player.leaderstats.Escapes.Value += 1
	player:SetAttribute("RoundCash", (player:GetAttribute("RoundCash") or 0) + loot)
	player:SetAttribute("Loot", 0)
	player:SetAttribute("Wanted", 0)
	player:SetAttribute("ExtractionProgress", 0)
	extractionProgress[player] = 0
	messageValue.Value = "🏁 " .. player.DisplayName .. " escaped with $" .. loot .. "!"
	teleportPlayer(player, spawnForRole(player))
	savePlayer(player)
end

local patrolPoints = {
	Vector3.new(0, 3, -92),
	Vector3.new(0, 3, 92),
	Vector3.new(-92, 3, 0),
	Vector3.new(92, 3, 0),
	Vector3.new(-42, 3, -42),
	Vector3.new(42, 3, 42),
	Vector3.new(-42, 3, 42),
	Vector3.new(42, 3, -42),
}

-- Movement, stamina, overhead labels and loot bags.
task.spawn(function()
	while true do
		task.wait(0.1)
		for _, player in ipairs(Players:GetPlayers()) do
			local humanoid = getHumanoid(player)
			local character = player.Character
			if humanoid and character then
				local role = player:GetAttribute("Role") or "Lobby"
				local loot = player:GetAttribute("Loot") or 0
				local stamina = player:GetAttribute("Stamina") or 100
				local wantsSprint = player:GetAttribute("Sprinting") and humanoid.MoveDirection.Magnitude > 0.1
				local sprinting = wantsSprint and stamina > 1 and (player:GetAttribute("JailedUntil") or 0) <= os.clock()

				if sprinting then
					stamina = math.max(0, stamina - 2.4)
				else
					stamina = math.min(100, stamina + 1.5)
				end
				player:SetAttribute("Stamina", stamina)
				player:SetAttribute("IsSprinting", sprinting)

				local speed
				if role == "Police" then
					speed = sprinting and Config.PoliceSprintWalkSpeed or Config.PoliceWalkSpeed
				else
					speed = sprinting and Config.SprintWalkSpeed or Config.BaseWalkSpeed
					speed -= (loot / 100) * Config.LootSlowdownPer100
					speed = math.max(Config.MinimumLootSpeed, speed)
				end
				if (player:GetAttribute("JailedUntil") or 0) > os.clock() then
					speed = 0
				end
				humanoid.WalkSpeed = speed

				updateWanted(player)
				local head = character:FindFirstChild("Head")
				local overhead = head and head:FindFirstChild("CashRunOverhead")
				local label = overhead and overhead:FindFirstChild("Text")
				if label then
					if role == "Police" then
						label.Text = "🚔 POLICE"
						label.TextColor3 = Color3.fromRGB(130, 190, 255)
					elseif role == "Robber" then
						local stars = string.rep("★", player:GetAttribute("Wanted") or 0)
						label.Text = "💰 $" .. loot .. (stars ~= "" and ("  " .. stars) or "")
						label.TextColor3 = Color3.fromRGB(255, 215, 90)
					else
						label.Text = "LOBBY"
						label.TextColor3 = Color3.new(1, 1, 1)
					end
				end

				local bag = character:FindFirstChild("LootBag")
				if bag then
					local scale = math.clamp(loot / Config.MaxLoot, 0, 1)
					bag.Transparency = loot > 0 and 0.05 or 1
					bag.Size = Vector3.new(1.3 + scale, 1.5 + scale * 1.4, 0.7 + scale * 0.5)
				end
			end
		end
	end
end)

-- Arrests, extraction channels and jail release.
task.spawn(function()
	while true do
		task.wait(0.2)
		local now = os.clock()
		local activeZone = extractionZones[activeExtractionIndex]

		for _, player in ipairs(Players:GetPlayers()) do
			local root = getRoot(player)
			if root then
				local jailedUntil = player:GetAttribute("JailedUntil") or 0
				if jailedUntil > 0 and jailedUntil <= now then
					player:SetAttribute("JailedUntil", 0)
					teleportPlayer(player, spawnForRole(player))
					messageValue.Value = "🔓 " .. player.DisplayName .. " is out of jail!"
				end

				if phase == "Round" and player:GetAttribute("Role") == "Robber" and jailedUntil <= now then
					-- Extraction
					local loot = player:GetAttribute("Loot") or 0
					local distanceToZone = (root.Position - activeZone.Position).Magnitude
					if loot > 0 and distanceToZone <= 12 then
						extractionProgress[player] = (extractionProgress[player] or 0) + 0.2
						player:SetAttribute("ExtractionProgress", math.clamp(extractionProgress[player] / Config.ExtractionSeconds, 0, 1))
						if extractionProgress[player] >= Config.ExtractionSeconds then
							extractRobber(player)
						end
					else
						extractionProgress[player] = 0
						player:SetAttribute("ExtractionProgress", 0)
					end

					-- Arrest pressure from human police and bots.
					local arrestingOfficer = nil
					local botArresting = false
					if loot > 0 then
						for _, other in ipairs(Players:GetPlayers()) do
							if other ~= player and other:GetAttribute("Role") == "Police" then
								local otherRoot = getRoot(other)
								if otherRoot and (otherRoot.Position - root.Position).Magnitude <= Config.ArrestDistance then
									arrestingOfficer = other
									break
								end
							end
						end
						if not arrestingOfficer then
							for _, bot in ipairs(policeBots) do
								if bot.root and (bot.root.Position - root.Position).Magnitude <= Config.ArrestDistance then
									botArresting = true
									break
								end
							end
						end
					end

					if arrestingOfficer or botArresting then
						arrestProgress[player] = (arrestProgress[player] or 0) + 0.2
						player:SetAttribute("ArrestProgress", math.clamp(arrestProgress[player] / Config.ArrestSeconds, 0, 1))
						if arrestProgress[player] >= Config.ArrestSeconds then
							arrestRobber(player, arrestingOfficer)
						end
					else
						arrestProgress[player] = math.max(0, (arrestProgress[player] or 0) - 0.3)
						player:SetAttribute("ArrestProgress", math.clamp(arrestProgress[player] / Config.ArrestSeconds, 0, 1))
					end
				end
			end
		end
	end
end)

-- Police bot brains: chase the richest visible robber, otherwise patrol.
task.spawn(function()
	while true do
		task.wait(0.35)
		if phase ~= "Round" then
			continue
		end
		for _, bot in ipairs(policeBots) do
			if bot.model.Parent and bot.humanoid.Health > 0 then
				local targetPlayer, targetRoot, bestLoot = nil, nil, -1
				for _, player in ipairs(Players:GetPlayers()) do
					if player:GetAttribute("Role") == "Robber" and (player:GetAttribute("JailedUntil") or 0) <= os.clock() then
						local loot = player:GetAttribute("Loot") or 0
						local root = getRoot(player)
						if root and loot > bestLoot then
							targetPlayer, targetRoot, bestLoot = player, root, loot
						end
					end
				end

				local destination
				if targetRoot and bestLoot > 0 then
					destination = targetRoot.Position
					bot.humanoid.WalkSpeed = Config.BotWalkSpeed + 1.5
				else
					bot.humanoid.WalkSpeed = Config.BotWalkSpeed
					destination = patrolPoints[((bot.patrolIndex - 1) % #patrolPoints) + 1]
					if (bot.root.Position - destination).Magnitude < 8 then
						bot.patrolIndex += 1
						destination = patrolPoints[((bot.patrolIndex - 1) % #patrolPoints) + 1]
					end
				end

				bot.humanoid:MoveTo(destination)

				-- Simple stuck recovery so bots do not spend a round hugging a wall.
				if (bot.root.Position - bot.lastPosition).Magnitude > 3 then
					bot.lastPosition = bot.root.Position
					bot.lastMovedAt = os.clock()
				elseif os.clock() - bot.lastMovedAt > 4 then
					local offset = Vector3.new(rng:NextNumber(-14, 14), 3, rng:NextNumber(-14, 14))
					bot.root.CFrame = CFrame.new(destination + offset)
					bot.lastPosition = bot.root.Position
					bot.lastMovedAt = os.clock()
				end
			end
		end
	end
end)

local function countdown(seconds, phaseName, message, objective)
	for remaining = seconds, 0, -1 do
		setPhase(phaseName, remaining, message, objective)
		if remaining > 0 then
			task.wait(1)
		end
	end
end

-- Main round loop.
task.spawn(function()
	setActiveExtraction(1)
	while true do
		if #Players:GetPlayers() < Config.MinimumPlayersToStart then
			setPhase("Waiting", 0, "Waiting for players...", "Invite a friend or test solo against police bots")
			task.wait(1)
			continue
		end

		extractedThisRound = 0
		arrestedLootThisRound = 0
		resetLootCrates()
		setActiveExtraction(rng:NextInteger(1, #extractionZones))
		local players, policeCount = assignRoles()
		local roleMessage = policeCount == 0
			and "Solo test: you are the robber. Police bots are coming!"
			or ("Roles assigned: " .. policeCount .. " police, " .. (#players - policeCount) .. " robbers")
		countdown(Config.IntermissionSeconds, "Intermission", roleMessage, "Robbers: grab loot. Police: protect the city.")

		if #Players:GetPlayers() == 0 then
			continue
		end

		spawnBots(#Players:GetPlayers())
		local roundRemaining = Config.RoundSeconds
		while roundRemaining > 0 and #Players:GetPlayers() > 0 do
			local activeName = extractionValue.Value
			setPhase(
				"Round",
				roundRemaining,
				nil,
				"💰 Grab loot → escape at " .. activeName .. "  |  🚔 Police: stay close to arrest"
			)
			task.wait(1)
			roundRemaining -= 1
			if roundRemaining == 270 or roundRemaining == 180 or roundRemaining == 90 then
				local zone = setActiveExtraction(activeExtractionIndex + 1)
				messageValue.Value = "🏁 Escape point moved to " .. zone:GetAttribute("ExtractionName") .. "!"
			end
		end

		clearBots()
		local result
		if extractedThisRound > arrestedLootThisRound then
			result = "🏆 Robbers win! Escaped with $" .. extractedThisRound .. "."
		elseif arrestedLootThisRound > extractedThisRound then
			result = "🚔 Police win! Recovered $" .. arrestedLootThisRound .. " in loot."
		else
			result = "🤝 Draw! Both sides controlled $" .. extractedThisRound .. "."
		end

		for _, player in ipairs(Players:GetPlayers()) do
			player:SetAttribute("Loot", 0)
			player:SetAttribute("Wanted", 0)
			player:SetAttribute("JailedUntil", 0)
			savePlayer(player)
		end
		countdown(Config.ResultsSeconds, "Results", result, "Next round starting soon...")
	end
end)

print("[Cash Run] Server started — " .. Config.GameName .. " " .. Config.Version)
