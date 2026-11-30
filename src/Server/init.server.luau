-- Server entry point - PC1 owns this file.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Create the frozen remote contract before any service starts.
require(ReplicatedStorage.Remotes)

-- Services are registered here as [SERVER] tasks are implemented.
-- Rojo maps src/Server into the Script itself, so sibling folders live under
-- the script. Fall back to Parent for a plain folder mapping.
local services = script:FindFirstChild("services") or script.Parent:FindFirstChild("services")
if not services then
	error("Server bootstrap: could not find the services folder")
end
local DataService = require(services:WaitForChild("DataService"))
local HeroService = require(services:WaitForChild("HeroService"))
local WaveService = require(services:WaitForChild("WaveService"))
local TycoonService = require(services:WaitForChild("TycoonService"))
local UpgradeService = require(services:WaitForChild("UpgradeService"))
local CombatService = require(services:WaitForChild("CombatService"))
local AbilityService = require(services:WaitForChild("AbilityService"))
local EnemyService = require(services:WaitForChild("EnemyService"))
local PlayerVitals = require(services:WaitForChild("PlayerVitals"))
local WorldService = require(services:WaitForChild("WorldService"))

-- Build the world before spawning anything that stands on it.
WorldService.Start()

DataService.Start()
HeroService.Start()
WaveService.Start()
TycoonService.Start()
UpgradeService.Start()
CombatService.Start()
AbilityService.Start()
EnemyService.Start()
PlayerVitals.Start()
