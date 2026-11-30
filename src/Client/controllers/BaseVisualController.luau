-- Purely cosmetic reflection of server-owned baseUpgrades. No rank or cash authority here.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("config"))

local BaseVisualController = {}

function BaseVisualController.Start(stateController, baseVisual)
	local folder = Instance.new("Folder")
	folder.Name = "ClientBaseVisuals"
	folder.Parent = workspace

	local anchor = Config.Tycoon.SellerPosition
	local stripes = {}
	local beltSpeed = 6
	local lastSignature = nil

	local function part(name, size, position, color, material)
		local instance = Instance.new("Part")
		instance.Name = name
		instance.Size = size
		instance.Position = position
		instance.Color = color
		instance.Material = material or Enum.Material.SmoothPlastic
		instance.Anchored = true
		instance.Parent = folder
		return instance
	end

	local function rebuild(upgrades)
		for _, child in folder:GetChildren() do
			child:Destroy()
		end
		table.clear(stripes)

		local tier = baseVisual.TierParts(upgrades.baseTier)
		local center = anchor + Vector3.new(0, 0, -12)
		local size = tier.platformSize
		part(
			"Platform",
			Vector3.new(size, 1, size),
			center + Vector3.new(0, -0.5, 0),
			Color3.fromRGB(70, 75, 90),
			Enum.Material.Concrete
		)

		if tier.walls then
			part("WallN", Vector3.new(size, 4, 1), center + Vector3.new(0, 2, -size / 2), Color3.fromRGB(110, 120, 145))
			part("WallS", Vector3.new(size, 4, 1), center + Vector3.new(0, 2, size / 2), Color3.fromRGB(110, 120, 145))
			part("WallW", Vector3.new(1, 4, size), center + Vector3.new(-size / 2, 2, 0), Color3.fromRGB(110, 120, 145))
			part("WallE", Vector3.new(1, 4, size), center + Vector3.new(size / 2, 2, 0), Color3.fromRGB(110, 120, 145))
		end
		if tier.lights then
			part(
				"LightN",
				Vector3.new(2, 2, 2),
				center + Vector3.new(0, 5, -size / 2),
				Color3.fromRGB(255, 235, 160),
				Enum.Material.Neon
			)
			part(
				"LightS",
				Vector3.new(2, 2, 2),
				center + Vector3.new(0, 5, size / 2),
				Color3.fromRGB(255, 235, 160),
				Enum.Material.Neon
			)
		end
		if tier.roof then
			part("Roof", Vector3.new(size, 1, size), center + Vector3.new(0, 5, 0), Color3.fromRGB(60, 65, 80))
		end
		if tier.neon then
			part(
				"NeonTrim",
				Vector3.new(size + 1, 0.4, size + 1),
				center + Vector3.new(0, 5.6, 0),
				Color3.fromRGB(80, 220, 255),
				Enum.Material.Neon
			)
		end

		local droppers = baseVisual.DropperCount(upgrades.extraDropper)
		for index = 1, droppers do
			part(
				"Dropper" .. index,
				Vector3.new(2, 3, 2),
				center + Vector3.new(-size / 2 + 3 + index * 3, 2, -size / 2 + 3),
				Color3.fromRGB(180, 140, 60),
				Enum.Material.Metal
			)
		end

		part(
			"Conveyor",
			Vector3.new(4, 0.5, 28),
			center + Vector3.new(0, 0.5, 0),
			Color3.fromRGB(90, 90, 100),
			Enum.Material.Metal
		)
		for index = 1, 8 do
			stripes[index] = part(
				"BeltStripe" .. index,
				Vector3.new(3.6, 0.1, 1),
				center + Vector3.new(0, 0.8, -14 + index * 3.5),
				Color3.fromRGB(230, 180, 60)
			)
		end

		beltSpeed = baseVisual.BeltSpeed(upgrades.conveyorSpeed)
	end

	local function apply(state)
		if type(state) ~= "table" then
			return
		end
		local upgrades = state.baseUpgrades or {}
		local signature = baseVisual.Signature(upgrades)
		if signature ~= lastSignature then
			lastSignature = signature
			rebuild(upgrades)
		end
	end

	apply(stateController.Get())
	stateController.OnStateChanged(apply)

	RunService.Heartbeat:Connect(function(dt)
		for _, stripe in stripes do
			stripe.Position += Vector3.new(0, 0, beltSpeed * dt)
			if stripe.Position.Z > anchor.Z then
				stripe.Position = Vector3.new(stripe.Position.X, stripe.Position.Y, anchor.Z - 28)
			end
		end
	end)
end

return BaseVisualController
