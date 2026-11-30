-- Client entry point - PC2 owns this file.
-- Controllers are registered here as [CLIENT] tasks are implemented.
-- Controllers wait for remotes themselves; send intents only, never decide authoritative state locally.
local Players = game:GetService("Players")

local controllers = script.Parent:WaitForChild("controllers")
local StateController = require(controllers:WaitForChild("StateController"))
local HeroSelectGui = require(Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("HeroSelectGui"))

StateController.Start()
HeroSelectGui.Start(StateController)
