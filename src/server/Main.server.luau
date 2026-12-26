--!strict
-- Cash Run: Police Chase — Sprint 1 bootstrap.
-- Keep this file tiny. Systems live in Services/.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local services = ServerScriptService:WaitForChild("Server"):WaitForChild("Services")
local WorldService = require(services:WaitForChild("WorldService"))
local PoliceService = require(services:WaitForChild("PoliceService"))
local GameService = require(services:WaitForChild("GameService"))

-- Sunset city light (art direction approved by Pablo): warm, cinematic, readable on mobile.
Lighting.ClockTime = 17.85
Lighting.Brightness = 2.4
Lighting.Ambient = Color3.fromRGB(128, 92, 86)
Lighting.OutdoorAmbient = Color3.fromRGB(168, 118, 96)
Lighting.FogEnd = 520
Lighting.FogColor = Color3.fromRGB(232, 164, 122)

local remotes = ReplicatedStorage:FindFirstChild("Remotes")
if not remotes then
	remotes = Instance.new("Folder")
	remotes.Name = "Remotes"
	remotes.Parent = ReplicatedStorage
end

if not remotes:FindFirstChild("Notify") then
	local notify = Instance.new("RemoteEvent")
	notify.Name = "Notify"
	notify.Parent = remotes
end

local world = WorldService.Build()
PoliceService.Start(world.PoliceSpawns, world.PatrolPoints)
GameService.Start(world, remotes)

print(string.format("[%s] %s loaded — Sprint 1 greybox ready.", Config.GameName, Config.Version))
