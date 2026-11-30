-- First-join hero selection. Built from built-in UI elements only.
-- stateController is the client StateController (011); all server writes are intents.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Heroes = require(Shared:WaitForChild("heroes"))
local Enums = require(Shared:WaitForChild("enums"))
local HeroCardData = require(script.Parent.HeroCardData)

local HERO_ORDER = { "AegisPrime", "Velocity", "Inferno", "Techstriker" }

local HeroSelectGui = {}

local function addLabel(parent, text, size, position, color, textSize)
	local label = Instance.new("TextLabel")
	label.Text = text
	label.Size = size
	label.Position = position
	label.BackgroundTransparency = 1
	label.TextColor3 = color
	label.TextWrapped = true
	label.TextSize = textSize
	label.Font = Enum.Font.Gotham
	label.Parent = parent
	return label
end

local function buildCard(container, heroId, hero, index, stateController, cards)
	local card = Instance.new("Frame")
	card.Name = heroId .. "Card"
	card.BackgroundColor3 = hero.Primary
	card.BorderSizePixel = 0
	card.LayoutOrder = index
	card.Parent = container

	local stroke = Instance.new("UIStroke")
	stroke.Color = hero.Accent
	stroke.Thickness = 3
	stroke.Parent = card

	addLabel(card, hero.Name, UDim2.new(1, -20, 0, 42), UDim2.fromOffset(10, 8), hero.Accent, 22)
	addLabel(card, hero.Archetype, UDim2.new(1, -20, 0, 28), UDim2.fromOffset(10, 52), Color3.new(1, 1, 1), 15)
	addLabel(card, hero.Symbol:upper(), UDim2.new(1, -20, 0, 28), UDim2.fromOffset(10, 82), hero.VFXColor, 18)

	local preview = table.concat(HeroCardData.PowerLines(hero.Powers), "\n")
	addLabel(card, preview, UDim2.new(1, -20, 0, 155), UDim2.fromOffset(10, 116), Color3.new(1, 1, 1), 13)

	local button = Instance.new("TextButton")
	button.Name = "Confirm"
	button.Text = "CONFIRM"
	button.Size = UDim2.new(1, -40, 0, 46)
	button.Position = UDim2.fromOffset(20, 274)
	button.BackgroundColor3 = hero.Accent
	button.TextColor3 = Color3.new(0, 0, 0)
	button.Font = Enum.Font.GothamBold
	button.TextSize = 18
	button.Parent = card

	button.MouseButton1Click:Connect(function()
		if not button.Active then
			return
		end
		stateController.GetRemote("SelectHero"):FireServer(heroId)
	end)

	cards[heroId] = { Button = button, Card = card }
end

function HeroSelectGui.Start(stateController)
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

	local screen = Instance.new("ScreenGui")
	screen.Name = "HeroSelectGui"
	screen.IgnoreGuiInset = true
	screen.ResetOnSpawn = false
	screen.Parent = playerGui

	local backdrop = Instance.new("Frame")
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Color3.new(0.04, 0.05, 0.08)
	backdrop.BackgroundTransparency = 0.15
	backdrop.Parent = screen

	addLabel(
		backdrop,
		"CHOOSE YOUR HERO",
		UDim2.new(1, 0, 0, 70),
		UDim2.fromOffset(0, 30),
		Color3.new(1, 0.85, 0.3),
		40
	)

	local cardContainer = Instance.new("Frame")
	cardContainer.Size = UDim2.fromScale(0.94, 0.68)
	cardContainer.Position = UDim2.fromScale(0.03, 0.16)
	cardContainer.BackgroundTransparency = 1
	cardContainer.Parent = backdrop

	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(240, 330)
	grid.CellPadding = UDim2.fromOffset(18, 18)
	grid.FillDirection = Enum.FillDirection.Horizontal
	grid.HorizontalAlignment = Enum.HorizontalAlignment.Center
	grid.Parent = cardContainer

	local status = addLabel(
		backdrop,
		"Pick a hero and confirm. Your choice is saved by the server.",
		UDim2.new(1, 0, 0, 40),
		UDim2.fromScale(0, 0.88),
		Color3.new(1, 1, 1),
		18
	)

	local cards = {}
	for index, heroId in HERO_ORDER do
		local hero = Heroes.Get(heroId)
		if hero then
			buildCard(cardContainer, heroId, hero, index, stateController, cards)
		end
	end

	local function applyState(state)
		local locked = HeroCardData.IsLocked(state)
		for id, card in pairs(cards) do
			card.Button.Active = not locked
			card.Button.Text = if locked and state.hero == id then "SELECTED" elseif locked then "LOCKED" else "CONFIRM"
		end
		status.Text = if locked
			then "Hero already chosen. Selection is locked."
			else "Pick a hero and confirm. Your choice is saved by the server."
	end

	applyState(stateController.Get())
	stateController.OnStateChanged(applyState)
	stateController.On("PhaseChanged", function(payload)
		if HeroCardData.PhaseOf(payload) == Enums.Phase.Prep then
			screen.Enabled = false
		end
	end)

	local initialState = stateController.Get()
	if initialState and initialState.phase ~= Enums.Phase.HeroSelect then
		screen.Enabled = false
	end

	return screen
end

return HeroSelectGui
