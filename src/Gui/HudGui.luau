-- Persistent HUD. Renders GameState only; cooldown overlays are fed by the local input controller.
local Players = game:GetService("Players")

local HudGui = {}

local SLOT_NAMES = { "Punch", "Slot1", "Slot2", "Ultimate" }
local SLOT_LABELS = { "PUNCH", "SLOT 1", "SLOT 2", "ULTIMATE" }

local function addLabel(parent, text, size, position, textSize)
	local label = Instance.new("TextLabel")
	label.Text = text
	label.Size = size
	label.Position = position
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Font = Enum.Font.GothamMedium
	label.TextSize = textSize
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = parent
	return label
end

function HudGui.Start(stateController, format)
	local Format = format
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

	local screen = Instance.new("ScreenGui")
	screen.Name = "HudGui"
	screen.IgnoreGuiInset = true
	screen.ResetOnSpawn = false
	screen.Parent = playerGui

	local stats = Instance.new("Frame")
	stats.Size = UDim2.fromOffset(320, 150)
	stats.Position = UDim2.fromOffset(20, 20)
	stats.BackgroundColor3 = Color3.new(0.05, 0.06, 0.1)
	stats.BackgroundTransparency = 0.35
	stats.Parent = screen

	local healthTrack = Instance.new("Frame")
	healthTrack.Size = UDim2.new(1, -20, 0, 18)
	healthTrack.Position = UDim2.fromOffset(10, 10)
	healthTrack.BackgroundColor3 = Color3.new(0.25, 0.05, 0.05)
	healthTrack.Parent = stats

	local healthFill = Instance.new("Frame")
	healthFill.Size = UDim2.fromScale(1, 1)
	healthFill.BackgroundColor3 = Color3.fromRGB(80, 210, 110)
	healthFill.Parent = healthTrack

	local healthText = addLabel(stats, "HP 0 / 0", UDim2.new(1, -20, 0, 22), UDim2.fromOffset(10, 32), 16)
	local cashText = addLabel(stats, "CASH 0", UDim2.new(1, -20, 0, 22), UDim2.fromOffset(10, 60), 16)
	local waveText = addLabel(stats, "WAVE 0", UDim2.new(1, -20, 0, 22), UDim2.fromOffset(10, 88), 16)
	local levelText = addLabel(stats, "LEVEL 1", UDim2.new(1, -20, 0, 22), UDim2.fromOffset(160, 88), 16)

	local phaseBox = Instance.new("Frame")
	phaseBox.Size = UDim2.fromOffset(560, 52)
	phaseBox.Position = UDim2.new(0.5, -280, 0, 20)
	phaseBox.BackgroundColor3 = Color3.new(0.05, 0.06, 0.1)
	phaseBox.BackgroundTransparency = 0.35
	phaseBox.Parent = screen

	local phaseText = Instance.new("TextLabel")
	phaseText.Text = "CHOOSE A HERO"
	phaseText.Size = UDim2.fromScale(1, 1)
	phaseText.BackgroundTransparency = 1
	phaseText.TextColor3 = Color3.new(1, 0.85, 0.3)
	phaseText.Font = Enum.Font.GothamBold
	phaseText.TextSize = 24
	phaseText.Parent = phaseBox

	local skillBar = Instance.new("Frame")
	skillBar.Size = UDim2.fromOffset(460, 90)
	skillBar.Position = UDim2.new(0.5, -230, 1, -110)
	skillBar.BackgroundTransparency = 1
	skillBar.Parent = screen

	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.Padding = UDim2.fromOffset(10, 0)
	list.Parent = skillBar

	local slots = {}
	local overlays = {}

	for index, slotName in SLOT_NAMES do
		local slot = Instance.new("Frame")
		slot.Size = UDim2.fromOffset(100, 90)
		slot.BackgroundColor3 = Color3.fromRGB(40, 70, 120)
		slot.Parent = skillBar

		addLabel(slot, tostring(index), UDim2.fromScale(1, 0.3), UDim2.fromScale(0, 0.05), 14)
		local nameLabel = addLabel(slot, SLOT_LABELS[index], UDim2.fromScale(1, 0.4), UDim2.fromScale(0, 0.5), 13)

		local overlay = Instance.new("Frame")
		overlay.Size = UDim2.fromScale(1, 0)
		overlay.Position = UDim2.fromScale(0, 1)
		overlay.BackgroundColor3 = Color3.new(0, 0, 0)
		overlay.BackgroundTransparency = 0.55
		overlay.Parent = slot

		slots[slotName] = { Frame = slot, Label = nameLabel }
		overlays[slotName] = overlay
	end

	local function applyState(state)
		if type(state) ~= "table" then
			return
		end
		healthFill.Size = UDim2.fromScale(Format.HealthFraction(state.health, state.maxHealth), 1)
		healthText.Text = "HP " .. Format.Health(state.health, state.maxHealth)
		cashText.Text = "CASH " .. Format.Cash(state.cash)
		waveText.Text = "WAVE " .. tostring(state.wave or 0)
		levelText.Text = "LEVEL " .. tostring(state.heroLevel or 1)
		phaseText.Text = Format.PhaseLabel(state.phase, state.wave, state.secondsRemaining)

		for index, slotName in SLOT_NAMES do
			local slot = slots[slotName]
			local enabled = Format.SlotEnabled(state.unlockedSlots or 0, index)
			slot.Frame.BackgroundColor3 = if enabled then Color3.fromRGB(40, 70, 120) else Color3.fromRGB(55, 55, 60)
			slot.Label.Text = if enabled then SLOT_LABELS[index] else SLOT_LABELS[index] .. " (LOCKED)"
		end
	end

	applyState(stateController.Get())
	stateController.OnStateChanged(applyState)

	function HudGui.SetCooldown(slotName, fraction)
		local overlay = overlays[slotName]
		if not overlay then
			return
		end
		local amount = math.clamp(fraction or 0, 0, 1)
		overlay.Size = UDim2.fromScale(1, amount)
		overlay.Position = UDim2.fromScale(0, 1 - amount)
	end

	return screen
end

return HudGui
