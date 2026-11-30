-- Server-authoritative hero selection. The client sends a hero id intent only;
-- this module validates it, persists it, and broadcasts the resulting state.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Heroes = require(Shared:WaitForChild("heroes"))
local Enums = require(Shared:WaitForChild("enums"))
local Config = require(Shared:WaitForChild("config"))

local DataService = require(script.Parent.DataService)
local GameState = require(script.Parent.Parent.util.GameState)
local HeroValidation = require(script.Parent.Parent.util.HeroValidation)

local HeroService = {}
local started = false

local function allowedHeroes()
	local set = {}
	for id, hero in pairs(Heroes) do
		if type(id) == "string" and type(hero) == "table" and type(hero.Name) == "string" then
			set[id] = true
		end
	end
	return set
end

local function applyCosmetics(player, hero)
	local character = player.Character
	if not character then
		return
	end

	local bodyColors = character:FindFirstChildOfClass("BodyColors")
	if not bodyColors then
		bodyColors = Instance.new("BodyColors")
		bodyColors.Parent = character
	end

	bodyColors.HeadColor3 = hero.Primary
	bodyColors.TorsoColor3 = hero.Primary
	bodyColors.LeftArmColor3 = hero.Accent
	bodyColors.RightArmColor3 = hero.Accent
	bodyColors.LeftLegColor3 = hero.Primary
	bodyColors.RightLegColor3 = hero.Primary
end

function HeroService.HandleSelect(player, heroId)
	local data = DataService.GetCached(player)
	if not HeroValidation.CanSelect(data) then
		return false
	end
	if not HeroValidation.IsAllowed(heroId, allowedHeroes()) then
		return false
	end

	local hero = Heroes.Get(heroId)
	data.hero = heroId
	DataService.SetCached(player, data)
	DataService.Save(player, data)
	applyCosmetics(player, hero)

	local container = ReplicatedStorage:WaitForChild("Remotes")
	local state = GameState.Build(data, Enums.Phase.Prep, 0, Config.PrepSeconds, Config.MaxHealth, Config.MaxHealth)
	container:WaitForChild("StateUpdated"):FireClient(player, state)
	container:WaitForChild("PhaseChanged"):FireClient(player, {
		phase = Enums.Phase.Prep,
		secondsRemaining = Config.PrepSeconds,
	})
	container:WaitForChild("Announcement"):FireClient(player, {
		kind = Enums.AnnouncementKind.Info,
		text = ("Welcome, %s!"):format(hero.Name),
		duration = 5,
	})

	return true
end

function HeroService.Start()
	if started then
		return
	end
	started = true

	local container = ReplicatedStorage:WaitForChild("Remotes")
	container:WaitForChild("SelectHero").OnServerEvent:Connect(function(player, heroId)
		HeroService.HandleSelect(player, heroId)
	end)

	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function()
			local data = DataService.GetCached(player)
			local hero = Heroes.Get(data.hero)
			if hero then
				applyCosmetics(player, hero)
			end
		end)
	end)
end

return HeroService
