-- Upgrade menu (U). Sends only { category, key } intents; costs and ranks stay server-owned.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("config"))
local Heroes = require(Shared:WaitForChild("heroes"))
local Enums = require(Shared:WaitForChild("enums"))

local UpgradeGui = {}

function UpgradeGui.Start(stateController, upgrade)
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

	local screen = Instance.new("ScreenGui")
	screen.Name = "UpgradeGui"
	screen.IgnoreGuiInset = true
	screen.ResetOnSpawn = false
	screen.Enabled = false
	screen.Parent = playerGui

	local panel = Instance.new("Frame")
	panel.Size = UDim2.fromOffset(620, 480)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.BackgroundColor3 = Color3.new(0.05, 0.06, 0.1)
	panel.BackgroundTransparency = 0.2
	panel.Parent = screen

	local tabs = Instance.new("Frame")
	tabs.Size = UDim2.new(1, -20, 0, 46)
	tabs.Position = UDim2.fromOffset(10, 8)
	tabs.BackgroundTransparency = 1
	tabs.Parent = panel

	local tabList = Instance.new("UIListLayout")
	tabList.FillDirection = Enum.FillDirection.Horizontal
	tabList.Padding = UDim2.fromOffset(10, 0)
	tabList.Parent = tabs

	local function makeTab(text)
		local button = Instance.new("TextButton")
		button.Size = UDim2.fromOffset(140, 40)
		button.Text = text
		button.BackgroundColor3 = Color3.fromRGB(40, 70, 120)
		button.TextColor3 = Color3.new(1, 1, 1)
		button.Font = Enum.Font.GothamMedium
		button.TextSize = 18
		button.Parent = tabs
		return button
	end

	local baseTab = makeTab("BASE")
	local powersTab = makeTab("POWERS")

	local content = Instance.new("Frame")
	content.Size = UDim2.new(1, -20, 1, -70)
	content.Position = UDim2.fromOffset(10, 60)
	content.BackgroundTransparency = 1
	content.Parent = panel

	local rowList = Instance.new("UIListLayout")
	rowList.FillDirection = Enum.FillDirection.Vertical
	rowList.Padding = UDim2.fromOffset(6, 0)
	rowList.Parent = content

	local currentTab = "Base"

	local function addRow(row, category)
		local rowFrame = Instance.new("Frame")
		rowFrame.Size = UDim2.fromOffset(590, 56)
		rowFrame.BackgroundColor3 = Color3.fromRGB(28, 32, 44)
		rowFrame.Parent = content

		local label = Instance.new("TextLabel")
		label.Text = upgrade.RowText(row)
		label.Size = UDim2.new(1, -110, 1, 0)
		label.Position = UDim2.fromOffset(10, 0)
		label.BackgroundTransparency = 1
		label.TextColor3 = row.locked and Color3.fromRGB(140, 140, 150) or Color3.new(1, 1, 1)
		label.Font = Enum.Font.GothamMedium
		label.TextSize = 15
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Parent = rowFrame

		local buy = Instance.new("TextButton")
		buy.Text = "BUY"
		buy.Size = UDim2.fromOffset(90, 40)
		buy.Position = UDim2.fromOffset(490, 8)
		buy.BackgroundColor3 = row.affordable and Color3.fromRGB(60, 170, 90) or Color3.fromRGB(80, 80, 85)
		buy.TextColor3 = Color3.new(1, 1, 1)
		buy.Font = Enum.Font.GothamMedium
		buy.TextSize = 16
		buy.Parent = rowFrame

		buy.MouseButton1Click:Connect(function()
			if row.locked or row.cost == nil or not row.affordable then
				return
			end
			stateController.GetRemote("RequestUpgrade"):FireServer({ category = category, key = row.key })
		end)
	end

	local function rebuild()
		for _, child in content:GetChildren() do
			if child:IsA("Frame") then
				child:Destroy()
			end
		end
		local state = stateController.Get()
		if currentTab == "Base" then
			for _, row in upgrade.BaseRows(state, Config) do
				addRow(row, "Base")
			end
		else
			local hero = type(state) == "table" and state.hero and Heroes.Get(state.hero) or nil
			local powerDefs = hero and hero.Powers or {}
			for _, row in upgrade.PowerRows(state, Config, powerDefs) do
				addRow(row, "Powers")
			end
		end
	end

	local function setTab(tab)
		currentTab = tab
		baseTab.BackgroundColor3 = if tab == "Base" then Color3.fromRGB(60, 110, 180) else Color3.fromRGB(40, 70, 120)
		powersTab.BackgroundColor3 = if tab == "Powers"
			then Color3.fromRGB(60, 110, 180)
			else Color3.fromRGB(40, 70, 120)
		rebuild()
	end

	baseTab.MouseButton1Click:Connect(function()
		setTab("Base")
	end)
	powersTab.MouseButton1Click:Connect(function()
		setTab("Powers")
	end)

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or input.KeyCode ~= Enum.KeyCode.U then
			return
		end
		screen.Enabled = not screen.Enabled
		if screen.Enabled then
			rebuild()
		end
	end)

	stateController.OnStateChanged(function()
		if screen.Enabled then
			rebuild()
		end
	end)

	stateController.On("PhaseChanged", function(payload)
		local phase = if type(payload) == "table" then payload.phase else payload
		if phase == Enums.Phase.Wave then
			screen.Enabled = false
		end
	end)

	setTab("Base")
	return screen
end

return UpgradeGui
