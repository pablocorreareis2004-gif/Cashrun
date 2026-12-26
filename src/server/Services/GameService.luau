--!strict
-- Sprint 1 game loop: rob loot, avoid arrest, reach extraction, bank cash.
-- Server is authoritative for loot, cash, arrest and escape.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local PoliceService = require(script.Parent:WaitForChild("PoliceService"))

local GameService = {}

type PlayerState = {
	ArrestProgress: number,
	ExtractionProgress: number,
	JailUntil: number,
}

local states: { [Player]: PlayerState } = {}
local world: any = nil
local notifyRemote: RemoteEvent? = nil

local function notify(player: Player, message: string)
	if notifyRemote then
		notifyRemote:FireClient(player, message)
	end
end

local function characterRoot(player: Player): Part?
	local character = player.Character
	if not character then
		return nil
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("Part") then
		return root
	end
	return nil
end

local function setLoot(player: Player, amount: number)
	local clamped = math.clamp(amount, 0, Config.MaxLoot)
	player:SetAttribute("Loot", clamped)

	local wanted = 0
	if clamped >= 900 then
		wanted = 5
	elseif clamped >= 650 then
		wanted = 4
	elseif clamped >= 450 then
		wanted = 3
	elseif clamped >= 250 then
		wanted = 2
	elseif clamped > 0 then
		wanted = 1
	end
	player:SetAttribute("Wanted", wanted)

	-- Backpack grows with loot: readable risk, readable reward.
	local character = player.Character
	local torso = character and (character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso"))
	if torso and torso:IsA("Part") then
		local backpack = torso:FindFirstChild("LootBackpack")
		if clamped <= 0 then
			if backpack then
				backpack:Destroy()
			end
		else
			if not backpack then
				local pack = Instance.new("Part")
				pack.Name = "LootBackpack"
				pack.Color = Color3.fromRGB(37, 184, 100)
				pack.Material = Enum.Material.SmoothPlastic
				pack.CanCollide = false
				pack.Massless = true
				pack.Parent = torso

				local weld = Instance.new("WeldConstraint")
				weld.Part0 = torso
				weld.Part1 = pack
				weld.Parent = pack
				backpack = pack
			end
			if backpack and backpack:IsA("Part") then
				local scale = 0.75 + (clamped / Config.MaxLoot) * 0.8
				backpack.Size = Vector3.new(2.1 * scale, 2.5 * scale, 1.1 * scale)
				backpack.CFrame = torso.CFrame * CFrame.new(0, 0, 1.15)
			end
		end
	end
end

local function teleport(player: Player, position: Vector3)
	local root = characterRoot(player)
	if root then
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = CFrame.new(position)
	end
end

local function setupPlayer(player: Player)
	-- PlayerAdded and the GetPlayers() sweep in Start can both fire for the
	-- same player; without this guard leaderstats and CharacterAdded duplicate.
	if states[player] then
		return
	end
	states[player] = {
		ArrestProgress = 0,
		ExtractionProgress = 0,
		JailUntil = 0,
	}

	player:SetAttribute("Loot", 0)
	player:SetAttribute("Cash", 0)
	player:SetAttribute("Wanted", 0)
	player:SetAttribute("Jailed", false)
	player:SetAttribute("ArrestProgress", 0)
	player:SetAttribute("ExtractionProgress", 0)
	player:SetAttribute("Escapes", 0)
	player:SetAttribute("Arrests", 0)

	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	for _, name in ipairs({ "Cash", "Escapes", "Arrests" }) do
		local value = Instance.new("IntValue")
		value.Name = name
		value.Value = 0
		value.Parent = leaderstats
	end

	player.CharacterAdded:Connect(function(character)
		local humanoid = character:WaitForChild("Humanoid", 10)
		if humanoid and humanoid:IsA("Humanoid") then
			humanoid.WalkSpeed = Config.BaseWalkSpeed
			humanoid.JumpPower = 50
		end
		task.wait(0.2)
		if player:GetAttribute("Jailed") == true then
			teleport(player, world.JailSpawn)
		else
			teleport(player, world.HideoutSpawn)
		end
		setLoot(player, player:GetAttribute("Loot") or 0)
	end)

	notify(player, "Roube um prédio e fuja para a zona verde ESCAPE.")
end

local function syncLeaderstats(player: Player)
	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then
		return
	end
	for _, name in ipairs({ "Cash", "Escapes", "Arrests" }) do
		local value = leaderstats:FindFirstChild(name)
		local attribute = player:GetAttribute(name)
		if value and value:IsA("IntValue") and typeof(attribute) == "number" then
			value.Value = attribute
		end
	end
end

local function arrest(player: Player, state: PlayerState)
	local loot = player:GetAttribute("Loot") or 0
	player:SetAttribute("Arrests", (player:GetAttribute("Arrests") or 0) + 1)
	player:SetAttribute("Jailed", true)
	state.ArrestProgress = 0
	state.ExtractionProgress = 0
	state.JailUntil = os.clock() + Config.JailSeconds
	setLoot(player, 0)
	teleport(player, world.JailSpawn)
	notify(player, string.format("Preso! Você perdeu $%d de loot.", loot))
	syncLeaderstats(player)
end

local function escape(player: Player, state: PlayerState)
	local loot = player:GetAttribute("Loot") or 0
	player:SetAttribute("Cash", (player:GetAttribute("Cash") or 0) + loot)
	player:SetAttribute("Escapes", (player:GetAttribute("Escapes") or 0) + 1)
	state.ExtractionProgress = 0
	state.ArrestProgress = 0
	setLoot(player, 0)
	teleport(player, world.HideoutSpawn)
	notify(player, string.format("Você escapou com $%d!", loot))
	syncLeaderstats(player)
end

local function connectLoot()
	for _, crate in ipairs(world.LootFolder:GetChildren()) do
		if crate:IsA("Part") then
			local prompt = crate:FindFirstChild("LootPrompt")
			if prompt and prompt:IsA("ProximityPrompt") then
				prompt.Triggered:Connect(function(player)
					if crate:GetAttribute("Available") ~= true then
						return
					end
					if player:GetAttribute("Jailed") == true then
						return
					end

					local current = player:GetAttribute("Loot") or 0
					if current >= Config.MaxLoot then
						notify(player, "Mochila cheia. Fuja para ESCAPE!")
						return
					end

					local value = crate:GetAttribute("Value")
					if typeof(value) ~= "number" then
						return
					end

					local gained = math.min(value, Config.MaxLoot - current)
					crate:SetAttribute("Available", false)
					crate.Transparency = 0.75
					prompt.Enabled = false
					local lid = crate:FindFirstChild("Lid")
					if lid and lid:IsA("Part") then
						lid.Transparency = 0.75
					end

					setLoot(player, current + gained)
					notify(player, string.format("+$%d · Mochila $%d", gained, current + gained))

					task.delay(Config.LootRespawnSeconds, function()
						if crate.Parent then
							crate:SetAttribute("Available", true)
							crate.Transparency = 0
							prompt.Enabled = true
							if lid and lid:IsA("Part") then
								lid.Transparency = 0
							end
						end
					end)
				end)
			end
		end
	end
end

local function updateLoop()
	local last = os.clock()
	while true do
		local now = os.clock()
		local dt = math.min(now - last, 0.1)
		last = now

		for _, player in ipairs(Players:GetPlayers()) do
			local state = states[player]
			local root = characterRoot(player)
			if state and root then
				-- Jail confinement: bars are decorative on one side only, so the
				-- server keeps a jailed player on the pad until release.
				if player:GetAttribute("Jailed") == true and now < state.JailUntil then
					if (root.Position - world.JailSpawn).Magnitude > 20 then
						teleport(player, world.JailSpawn)
					end
				end

				-- Jail release.
				if player:GetAttribute("Jailed") == true and now >= state.JailUntil then
					player:SetAttribute("Jailed", false)
					teleport(player, world.HideoutSpawn)
					notify(player, "Você saiu da prisão. Roube de novo.")
				end

				local loot = player:GetAttribute("Loot") or 0
				local jailed = player:GetAttribute("Jailed") == true

				-- Arrest pressure from the nearest bot.
				local policeClose = false
				if loot > 0 and not jailed then
					for _, bot in ipairs(PoliceService.GetBots()) do
						local botRoot = bot:FindFirstChild("HumanoidRootPart")
						if botRoot and botRoot:IsA("Part") then
							if (botRoot.Position - root.Position).Magnitude <= Config.ArrestDistance then
								policeClose = true
								break
							end
						end
					end
				end

				if policeClose then
					state.ArrestProgress += dt / Config.ArrestSeconds
					if state.ArrestProgress >= 1 then
						arrest(player, state)
					end
				else
					state.ArrestProgress = math.max(0, state.ArrestProgress - dt * 0.75)
				end
				player:SetAttribute("ArrestProgress", state.ArrestProgress)

				-- Extraction channel.
				local extraction: Part = world.Extraction
				local inZone = (root.Position - extraction.Position).Magnitude <= 19
				if loot > 0 and not jailed and inZone then
					state.ExtractionProgress += dt / Config.ExtractionSeconds
					if state.ExtractionProgress >= 1 then
						escape(player, state)
					end
				else
					state.ExtractionProgress = math.max(0, state.ExtractionProgress - dt * 0.8)
				end
				player:SetAttribute("ExtractionProgress", state.ExtractionProgress)

				-- Soft speed validation. Client controls feel; server rejects absurd speed.
				local character = player.Character
				local humanoid = character and character:FindFirstChildOfClass("Humanoid")
				if humanoid and humanoid.WalkSpeed > Config.SprintWalkSpeed + 1 then
					humanoid.WalkSpeed = Config.SprintWalkSpeed
				end
			end
		end

		task.wait(0.1)
	end
end

function GameService.Start(worldRefs: any, remotes: Folder)
	world = worldRefs
	local notifyInstance = remotes:WaitForChild("Notify")
	if notifyInstance:IsA("RemoteEvent") then
		notifyRemote = notifyInstance
	end

	Players.PlayerAdded:Connect(setupPlayer)
	Players.PlayerRemoving:Connect(function(player)
		states[player] = nil
	end)
	for _, player in ipairs(Players:GetPlayers()) do
		task.spawn(setupPlayer, player)
	end

	connectLoot()
	task.spawn(updateLoop)
end

return GameService
