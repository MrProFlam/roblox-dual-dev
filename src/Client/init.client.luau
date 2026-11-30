-- Client entry point - PC2 owns this file.
-- Controllers are registered here as [CLIENT] tasks are implemented.
-- Controllers wait for remotes themselves; send intents only, never decide authoritative state locally.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local config = require(Shared:WaitForChild("config"))
local heroes = require(Shared:WaitForChild("heroes"))

-- Rojo maps src/Client into the LocalScript itself; sibling folders are
-- children of the script. Fall back to Parent for a plain folder mapping.
local function sibling(name)
	return script:FindFirstChild(name) or script.Parent:FindFirstChild(name)
end

local controllers = sibling("controllers")
if not controllers then
	error("Client bootstrap: could not find the controllers folder")
end
local StateController = require(controllers:WaitForChild("StateController"))
local InputController = require(controllers:WaitForChild("InputController"))
local AnimationController = require(controllers:WaitForChild("AnimationController"))
local VFXController = require(controllers:WaitForChild("VFXController"))
local BaseVisualController = require(controllers:WaitForChild("BaseVisualController"))

local util = sibling("util") or controllers:FindFirstChild("util")
if not util then
	error("Client bootstrap: could not find the util folder")
end
local format = require(util:WaitForChild("format"))
local upgrade = require(util:WaitForChild("upgrade"))
local cooldown = require(util:WaitForChild("cooldown"))
local animation = require(util:WaitForChild("animation"))
local vfx = require(util:WaitForChild("vfx"))
local baseVisual = require(util:WaitForChild("baseVisual"))

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local guiRoot = playerGui:FindFirstChild("Gui") or playerGui
local function guiModule(name)
	local module = guiRoot:FindFirstChild(name)
	if not module then
		error("Client bootstrap: missing GUI module " .. name)
	end
	return require(module)
end
local HeroSelectGui = guiModule("HeroSelectGui")
local HudGui = guiModule("HudGui")
local UpgradeGui = guiModule("UpgradeGui")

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
