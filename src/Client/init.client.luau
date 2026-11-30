-- Client entry point - PC2 owns this file.
-- Controllers are registered here as [CLIENT] tasks are implemented.
-- Controllers wait for remotes themselves; send intents only, never decide authoritative state locally.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local config = require(Shared:WaitForChild("config"))
local heroes = require(Shared:WaitForChild("heroes"))

local controllers = script.Parent:WaitForChild("controllers")
local StateController = require(controllers:WaitForChild("StateController"))
local InputController = require(controllers:WaitForChild("InputController"))
local AnimationController = require(controllers:WaitForChild("AnimationController"))
local VFXController = require(controllers:WaitForChild("VFXController"))
local BaseVisualController = require(controllers:WaitForChild("BaseVisualController"))

local util = controllers:WaitForChild("util")
local format = require(util:WaitForChild("format"))
local upgrade = require(util:WaitForChild("upgrade"))
local cooldown = require(util:WaitForChild("cooldown"))
local animation = require(util:WaitForChild("animation"))
local vfx = require(util:WaitForChild("vfx"))
local baseVisual = require(util:WaitForChild("baseVisual"))

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local HeroSelectGui = require(playerGui:WaitForChild("HeroSelectGui"))
local HudGui = require(playerGui:WaitForChild("HudGui"))
local UpgradeGui = require(playerGui:WaitForChild("UpgradeGui"))

StateController.Start()
local heroScreen = HeroSelectGui.Start(StateController)
local hud = HudGui.Start(StateController, format)
UpgradeGui.Start(StateController, upgrade)

InputController.Start({
	stateController = StateController,
	hud = hud,
	heroScreen = heroScreen,
	upgradeGui = UpgradeGui,
	config = config,
	heroes = heroes,
	cooldown = cooldown,
	slotEnabled = format.SlotEnabled,
})

AnimationController.Start(StateController, animation)
VFXController.Start(StateController, vfx)
BaseVisualController.Start(StateController, baseVisual)
