-- Server entry point - PC1 owns this file.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Create the frozen remote contract before any service starts.
require(ReplicatedStorage.Remotes)

-- Services are registered here as [SERVER] tasks are implemented.
local services = script.Parent:WaitForChild("services")
local DataService = require(services:WaitForChild("DataService"))
local HeroService = require(services:WaitForChild("HeroService"))

DataService.Start()
HeroService.Start()
