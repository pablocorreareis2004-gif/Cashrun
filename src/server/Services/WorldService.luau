--!strict
-- Builds the Sprint 1 greybox district.
-- Greybox rule: gameplay first, final art later. Every block must earn its place.

local Workspace = game:GetService("Workspace")

local WorldService = {}

export type WorldRefs = {
	Root: Folder,
	LootFolder: Folder,
	Extraction: Part,
	HideoutSpawn: Vector3,
	JailSpawn: Vector3,
	PoliceSpawns: { Vector3 },
	PatrolPoints: { Vector3 },
}

local COLORS = {
	Ground = Color3.fromRGB(74, 116, 82),
	Road = Color3.fromRGB(38, 42, 54),
	Sidewalk = Color3.fromRGB(126, 134, 150),
	Marking = Color3.fromRGB(255, 210, 63),
	Bank = Color3.fromRGB(70, 84, 138),
	Jewelry = Color3.fromRGB(45, 98, 132),
	Electronics = Color3.fromRGB(91, 67, 132),
	Warehouse = Color3.fromRGB(125, 81, 56),
	Accent = Color3.fromRGB(255, 210, 63),
	Extraction = Color3.fromRGB(53, 245, 154),
	Jail = Color3.fromRGB(61, 139, 255),
	Hideout = Color3.fromRGB(255, 77, 77),
	White = Color3.fromRGB(244, 247, 255),
}

local function part(
	parent: Instance,
	name: string,
	size: Vector3,
	position: Vector3,
	color: Color3,
	material: Enum.Material?
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Position = position
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function sign(parent: Instance, text: string, position: Vector3, color: Color3)
	local board = part(parent, text .. "Sign", Vector3.new(34, 7, 1), position, Color3.fromRGB(16, 23, 44))
	-- Double-sided: Front is -Z, so a single face is blank from the approach
	-- side of half the buildings. Greybox signs must read from both sides.
	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 24
		gui.Parent = board

		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Text = text
		label.TextColor3 = color
		label.Font = Enum.Font.GothamBlack
		label.TextScaled = true
		label.Parent = gui
	end
	return board
end

local function building(
	parent: Instance,
	name: string,
	center: Vector3,
	width: number,
	depth: number,
	color: Color3,
	accent: Color3,
	doorOnSouth: boolean
)
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent

	local height = 18
	local thickness = 2
	local doorWidth = 14
	local x = center.X
	local z = center.Z

	part(folder, "Floor", Vector3.new(width, 1, depth), Vector3.new(x, 0.5, z), COLORS.Sidewalk, Enum.Material.Concrete)
	part(folder, "WestWall", Vector3.new(thickness, height, depth), Vector3.new(x - width / 2, height / 2, z), color)
	part(folder, "EastWall", Vector3.new(thickness, height, depth), Vector3.new(x + width / 2, height / 2, z), color)

	local sideWidth = (width - doorWidth) / 2
	local doorZ = if doorOnSouth then z + depth / 2 else z - depth / 2
	local backZ = if doorOnSouth then z - depth / 2 else z + depth / 2

	part(folder, "BackWall", Vector3.new(width, height, thickness), Vector3.new(x, height / 2, backZ), color)
	part(
		folder,
		"DoorWallLeft",
		Vector3.new(sideWidth, height, thickness),
		Vector3.new(x - doorWidth / 2 - sideWidth / 2, height / 2, doorZ),
		color
	)
	part(
		folder,
		"DoorWallRight",
		Vector3.new(sideWidth, height, thickness),
		Vector3.new(x + doorWidth / 2 + sideWidth / 2, height / 2, doorZ),
		color
	)
	part(
		folder,
		"DoorHeader",
		Vector3.new(doorWidth, 6, thickness),
		Vector3.new(x, height - 3, doorZ),
		color
	)

	-- Roof trim only. Sprint 1 stays open-top so routes and loot are readable in tests.
	part(folder, "RoofTrimBack", Vector3.new(width + 2, 2, 3), Vector3.new(x, height + 1, backZ), accent)
	part(folder, "RoofTrimDoor", Vector3.new(width + 2, 2, 3), Vector3.new(x, height + 1, doorZ), accent)
	part(folder, "RoofTrimWest", Vector3.new(3, 2, depth + 2), Vector3.new(x - width / 2, height + 1, z), accent)
	part(folder, "RoofTrimEast", Vector3.new(3, 2, depth + 2), Vector3.new(x + width / 2, height + 1, z), accent)

	-- Interior counters create cover and force a route instead of a straight line.
	part(folder, "CounterLeft", Vector3.new(22, 4, 5), Vector3.new(x - width / 4, 2, z), COLORS.Sidewalk, Enum.Material.Concrete)
	part(folder, "CounterRight", Vector3.new(22, 4, 5), Vector3.new(x + width / 4, 2, z), COLORS.Sidewalk, Enum.Material.Concrete)

	local signZ = if doorOnSouth then doorZ + 1.2 else doorZ - 1.2
	local board = sign(folder, string.upper(name), Vector3.new(x, height + 5, signZ), accent)
	if not doorOnSouth then
		board.CFrame = CFrame.new(board.Position) * CFrame.Angles(0, math.pi, 0)
	end

	return folder
end

local function lootCrate(parent: Instance, position: Vector3, value: number, color: Color3)
	local crate = part(parent, "LootCrate", Vector3.new(5, 4, 5), position + Vector3.new(0, 2, 0), Color3.fromRGB(38, 50, 79))
	crate:SetAttribute("Value", value)
	crate:SetAttribute("Available", true)

	local lid = part(crate, "Lid", Vector3.new(5.6, 0.8, 5.6), position + Vector3.new(0, 4.4, 0), color, Enum.Material.Neon)
	lid.CanCollide = false

	local light = Instance.new("PointLight")
	light.Color = color
	light.Brightness = 1.4
	light.Range = 16
	light.Parent = crate

	local gui = Instance.new("BillboardGui")
	gui.Name = "ValueGui"
	gui.Size = UDim2.fromOffset(90, 34)
	gui.StudsOffset = Vector3.new(0, 4.5, 0)
	gui.AlwaysOnTop = false
	gui.Parent = crate

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = "$" .. tostring(value)
	label.TextColor3 = color
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextStrokeTransparency = 0.25
	label.Parent = gui

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "LootPrompt"
	prompt.ActionText = "Roubar"
	prompt.ObjectText = "$" .. tostring(value)
	prompt.HoldDuration = if value >= 250 then 1.05 else 0.65
	prompt.MaxActivationDistance = 11
	prompt.RequiresLineOfSight = false
	prompt.Parent = crate

	return crate
end

function WorldService.Build(): WorldRefs
	local old = Workspace:FindFirstChild("CashRunWorld")
	if old then
		old:Destroy()
	end

	local root = Instance.new("Folder")
	root.Name = "CashRunWorld"
	root.Parent = Workspace

	-- Ground and road cross.
	part(root, "Ground", Vector3.new(340, 2, 260), Vector3.new(0, -1, 0), COLORS.Ground, Enum.Material.Grass)
	part(root, "NorthSouthRoad", Vector3.new(34, 0.4, 260), Vector3.new(0, 0.2, 0), COLORS.Road, Enum.Material.Asphalt)
	part(root, "EastWestRoad", Vector3.new(340, 0.4, 34), Vector3.new(0, 0.21, 0), COLORS.Road, Enum.Material.Asphalt)

	for z = -112, 112, 18 do
		if math.abs(z) > 24 then
			local marking = part(root, "RoadMarking", Vector3.new(1.2, 0.15, 8), Vector3.new(0, 0.48, z), COLORS.Marking, Enum.Material.Neon)
			marking.CanCollide = false
		end
	end
	for x = -152, 152, 18 do
		if math.abs(x) > 24 then
			local marking = part(root, "RoadMarking", Vector3.new(8, 0.15, 1.2), Vector3.new(x, 0.49, 0), COLORS.Marking, Enum.Material.Neon)
			marking.CanCollide = false
		end
	end

	building(root, "Bank", Vector3.new(-88, 0, -72), 92, 62, COLORS.Bank, COLORS.Accent, true)
	building(root, "Jewelry", Vector3.new(88, 0, -72), 92, 62, COLORS.Jewelry, Color3.fromRGB(53, 230, 255), true)
	building(root, "Electronics", Vector3.new(-88, 0, 72), 92, 62, COLORS.Electronics, Color3.fromRGB(197, 140, 255), false)
	building(root, "Warehouse", Vector3.new(88, 0, 72), 92, 62, COLORS.Warehouse, Color3.fromRGB(255, 159, 67), false)

	-- Cover blocks around the central crossing.
	for _, pos in ipairs({
		Vector3.new(-28, 3, -28),
		Vector3.new(28, 3, -28),
		Vector3.new(-28, 3, 28),
		Vector3.new(28, 3, 28),
	}) do
		part(root, "CoverBlock", Vector3.new(16, 6, 5), pos, COLORS.Sidewalk, Enum.Material.Concrete)
	end

	-- Hideout and jail pads.
	local hideout = part(root, "HideoutPad", Vector3.new(34, 1, 30), Vector3.new(-142, 0.5, 104), COLORS.Hideout, Enum.Material.Neon)
	hideout.Transparency = 0.35
	hideout.CanCollide = false
	sign(root, "HIDEOUT", Vector3.new(-142, 12, 88), COLORS.Hideout)

	local jail = part(root, "JailPad", Vector3.new(34, 1, 30), Vector3.new(142, 0.5, 104), COLORS.Jail, Enum.Material.Neon)
	jail.Transparency = 0.35
	jail.CanCollide = false
	sign(root, "JAIL", Vector3.new(142, 12, 88), COLORS.Jail)
	for x = 128, 156, 4 do
		local bar = part(root, "JailBar", Vector3.new(0.6, 16, 0.6), Vector3.new(x, 8, 119), COLORS.White, Enum.Material.Metal)
		bar.CanCollide = true
	end

	-- Extraction zone: readable from far away, with a vertical beacon.
	local extraction = part(root, "ExtractionZone", Vector3.new(30, 1, 30), Vector3.new(0, 0.6, -112), COLORS.Extraction, Enum.Material.Neon)
	extraction.Transparency = 0.3
	extraction.CanCollide = false
	extraction:SetAttribute("IsExtraction", true)

	local beacon = part(root, "ExtractionBeacon", Vector3.new(10, 70, 10), Vector3.new(0, 35, -112), COLORS.Extraction, Enum.Material.Neon)
	beacon.Transparency = 0.82
	beacon.CanCollide = false

	local extractionGui = Instance.new("BillboardGui")
	extractionGui.Size = UDim2.fromOffset(180, 44)
	extractionGui.StudsOffset = Vector3.new(0, 10, 0)
	extractionGui.AlwaysOnTop = true
	extractionGui.Parent = extraction
	local extractionLabel = Instance.new("TextLabel")
	extractionLabel.Size = UDim2.fromScale(1, 1)
	extractionLabel.BackgroundTransparency = 1
	extractionLabel.Text = "ESCAPE"
	extractionLabel.TextColor3 = COLORS.Extraction
	extractionLabel.Font = Enum.Font.GothamBlack
	extractionLabel.TextScaled = true
	extractionLabel.TextStrokeTransparency = 0.2
	extractionLabel.Parent = extractionGui

	-- Player spawn.
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "HideoutSpawn"
	spawn.Size = Vector3.new(12, 1, 12)
	spawn.Position = Vector3.new(-142, 1, 104)
	spawn.Color = COLORS.Hideout
	spawn.Material = Enum.Material.Neon
	spawn.Anchored = true
	spawn.CanCollide = false
	spawn.Neutral = true
	spawn.Parent = root

	-- Loot placement: high value deep inside, lower value near doors.
	local lootFolder = Instance.new("Folder")
	lootFolder.Name = "Loot"
	lootFolder.Parent = root

	local lootData = {
		{ Vector3.new(-116, 0, -88), 260, COLORS.Accent },
		{ Vector3.new(-88, 0, -94), 320, COLORS.Accent },
		{ Vector3.new(-60, 0, -88), 260, COLORS.Accent },
		{ Vector3.new(-88, 0, -56), 180, COLORS.Extraction },
		{ Vector3.new(60, 0, -88), 240, Color3.fromRGB(53, 230, 255) },
		{ Vector3.new(88, 0, -94), 300, Color3.fromRGB(53, 230, 255) },
		{ Vector3.new(116, 0, -88), 240, Color3.fromRGB(53, 230, 255) },
		{ Vector3.new(88, 0, -56), 170, COLORS.Extraction },
		{ Vector3.new(-116, 0, 56), 190, Color3.fromRGB(197, 140, 255) },
		{ Vector3.new(-88, 0, 50), 230, Color3.fromRGB(197, 140, 255) },
		{ Vector3.new(-60, 0, 56), 190, Color3.fromRGB(197, 140, 255) },
		{ Vector3.new(-88, 0, 88), 150, COLORS.Extraction },
		{ Vector3.new(60, 0, 56), 210, Color3.fromRGB(255, 159, 67) },
		{ Vector3.new(88, 0, 50), 280, Color3.fromRGB(255, 159, 67) },
		{ Vector3.new(116, 0, 56), 210, Color3.fromRGB(255, 159, 67) },
		{ Vector3.new(88, 0, 88), 160, COLORS.Extraction },
		{ Vector3.new(0, 0, -58), 90, Color3.fromRGB(255, 92, 92) },
		{ Vector3.new(0, 0, 58), 90, Color3.fromRGB(255, 92, 92) },
		{ Vector3.new(-58, 0, 0), 90, Color3.fromRGB(255, 92, 92) },
		{ Vector3.new(58, 0, 0), 90, Color3.fromRGB(255, 92, 92) },
	}

	for _, entry in ipairs(lootData) do
		lootCrate(lootFolder, entry[1], entry[2], entry[3])
	end

	return {
		Root = root,
		LootFolder = lootFolder,
		Extraction = extraction,
		HideoutSpawn = Vector3.new(-142, 5, 104),
		JailSpawn = Vector3.new(142, 5, 104),
		PoliceSpawns = {
			Vector3.new(126, 5, 0), -- east road; was inside Jewelry
			Vector3.new(0, 5, 0),
			Vector3.new(-126, 5, 0),
		},
		PatrolPoints = {
			Vector3.new(0, 3, -92),
			Vector3.new(118, 3, 0),
			Vector3.new(0, 3, 92),
			Vector3.new(-118, 3, 0),
			Vector3.new(0, 3, 0),
		},
	}
end

return WorldService
