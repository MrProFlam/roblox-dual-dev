-- Translates keyboard input into intent-only remotes and local cooldown overlays.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local InputController = {}

local KEY_SLOT = {
	[Enum.KeyCode.One] = "Punch",
	[Enum.KeyCode.Two] = "Slot1",
	[Enum.KeyCode.Three] = "Slot2",
	[Enum.KeyCode.Four] = "Ultimate",
}
local SLOT_INDEX = { Punch = 1, Slot1 = 2, Slot2 = 3, Ultimate = 4 }

function InputController.Start(deps)
	local stateController = deps.stateController
	local heroScreen = deps.heroScreen
	local upgradeGui = deps.upgradeGui
	local hud = deps.hud
	local config = deps.config
	local heroes = deps.heroes
	local cooldown = deps.cooldown

	local readyAt = { Punch = 0, Slot1 = 0, Slot2 = 0, Ultimate = 0 }

	local function isBlocked(state)
		if heroScreen and heroScreen.Enabled then
			return true
		end
		if upgradeGui and upgradeGui.IsOpen() then
			return true
		end
		return type(state) == "table" and state.phase == "Dead"
	end

	local function durationFor(slot, state)
		local hero = type(state) == "table" and state.hero and heroes.Get(state.hero) or nil
		return cooldown.Duration(slot, config, hero)
	end

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.KeyCode == Enum.KeyCode.U then
			if upgradeGui then
				upgradeGui.Toggle()
			end
			return
		end

		local slot = KEY_SLOT[input.KeyCode]
		if not slot then
			return
		end

		local state = stateController.Get()
		if isBlocked(state) then
			return
		end
		if not deps.slotEnabled((type(state) == "table" and state.unlockedSlots) or 0, SLOT_INDEX[slot]) then
			return
		end

		local now = time()
		if not cooldown.CanUse(readyAt[slot], now) then
			return
		end

		local mouse = Players.LocalPlayer:GetMouse()
		local target = mouse.Target
		local camera = workspace.CurrentCamera
		local aim = if target
			then target.Position
			elseif camera then camera.CFrame.Position + camera.CFrame.LookVector * 100
			else Vector3.new()
		local intent = { slot = slot, target = target and target.Position or nil, aim = aim }
		stateController.GetRemote("UseAbility"):FireServer(intent)
		readyAt[slot] = now + durationFor(slot, state)
	end)

	RunService.Heartbeat:Connect(function()
		local state = stateController.Get()
		local now = time()
		for slot in pairs(readyAt) do
			hud.SetCooldown(slot, cooldown.Fraction(readyAt[slot], now, durationFor(slot, state)))
		end
	end)
end

return InputController
