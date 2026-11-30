-- Client entry point - PC2 owns this file.
-- Controllers are registered here as [CLIENT] tasks are implemented.
-- Controllers wait for remotes themselves; send intents only, never decide authoritative state locally.
local Players = game:GetService("Players")

local controllers = script.Parent:WaitForChild("controllers")
local StateController = require(controllers:WaitForChild("StateController"))
local util = controllers:WaitForChild("util")
local format = require(util:WaitForChild("format"))
local upgrade = require(util:WaitForChild("upgrade"))

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local HeroSelectGui = require(playerGui:WaitForChild("HeroSelectGui"))
local HudGui = require(playerGui:WaitForChild("HudGui"))
local UpgradeGui = require(playerGui:WaitForChild("UpgradeGui"))

StateController.Start()
HeroSelectGui.Start(StateController)
HudGui.Start(StateController, format)
UpgradeGui.Start(StateController, upgrade)
