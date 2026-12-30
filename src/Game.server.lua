local Players = game:GetService("Players")
local Score = require(script.Parent.Score)

local collected = {}

local function join(player)
	collected[player] = {}
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	stats.Parent = player
	local stars = Instance.new("IntValue")
	stars.Name = "Stars"
	stars.Parent = stats
end

Players.PlayerAdded:Connect(join)
Players.PlayerRemoving:Connect(function(player)
	collected[player] = nil
end)
for _, player in Players:GetPlayers() do
	join(player)
end

local floor = Instance.new("Part")
floor.Anchored = true
floor.Size = Vector3.new(50, 1, 50)
floor.Position = Vector3.new(0, -0.5, 0)
floor.Parent = workspace

local spawnPoint = Instance.new("SpawnLocation")
spawnPoint.Anchored = true
spawnPoint.Position = Vector3.new(0, 0.5, 0)
spawnPoint.Parent = workspace

for index = 1, 3 do
	local token = Instance.new("Part")
	token.Name = "Star" .. index
	token.Shape = Enum.PartType.Ball
	token.Color = Color3.fromRGB(255, 204, 36)
	token.Material = Enum.Material.Neon
	token.Size = Vector3.new(3, 3, 3)
	token.Position = Vector3.new((index - 2) * 8, 2, -10)
	token.Anchored = true
	token.CanCollide = false
	token.Parent = workspace
	token.Touched:Connect(function(hit)
		local player = Players:GetPlayerFromCharacter(hit.Parent)
		if player and collected[player] and Score.collect(collected[player], index) then
			player.leaderstats.Stars.Value += 1
		end
	end)
end
