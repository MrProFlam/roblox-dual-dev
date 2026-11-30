-- Part-built enemy with simple chase/attack AI. No external assets.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Enums = require(Shared:WaitForChild("enums"))

local EnemyMath = require(script.Parent.Parent.util.EnemyMath)

local Enemy = {}
Enemy.__index = Enemy

local SHAPES = {
	[Enums.EnemyKind.Thug] = { size = Vector3.new(2, 3, 2), color = Color3.fromRGB(190, 60, 60), speedScale = 1.2 },
	[Enums.EnemyKind.Brute] = { size = Vector3.new(4, 5, 4), color = Color3.fromRGB(110, 45, 45), speedScale = 0.7 },
	[Enums.EnemyKind.Drone] = { size = Vector3.new(3, 3, 3), color = Color3.fromRGB(150, 155, 170), speedScale = 1.0 },
	[Enums.EnemyKind.Boss] = { size = Vector3.new(6, 8, 6), color = Color3.fromRGB(120, 60, 180), speedScale = 0.75 },
}

local nextId = 1

function Enemy.new(kind: string, spec, spawnPosition: Vector3)
	local shape = SHAPES[kind] or SHAPES[Enums.EnemyKind.Thug]
	local model = Instance.new("Part")
	model.Name = "Enemy_" .. nextId
	model.Size = shape.size
	model.Color = shape.color
	model.Material = Enum.Material.SmoothPlastic
	model.Position = spawnPosition
	model.Anchored = false
	model.Parent = workspace:FindFirstChild("Enemies") or workspace

	local id = nextId
	nextId += 1

	model:SetAttribute("EnemyId", id)
	model:SetAttribute("Kind", kind)
	model:SetAttribute("Health", spec.hp)
	model:SetAttribute("MaxHealth", spec.hp)

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "HealthBar"
	billboard.Size = UDim2.fromOffset(80, 12)
	billboard.StudsOffset = Vector3.new(0, shape.size.Y / 2 + 1, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = model

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 0.3
	label.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.Parent = billboard

	return setmetatable({
		id = id,
		kind = kind,
		model = model,
		label = label,
		spec = spec,
		attackTimer = 0,
		shape = shape,
	}, Enemy)
end

function Enemy:Update(dt: number, target: Vector3?)
	local model = self.model
	if not model or not model.Parent then
		return false
	end

	local health = model:GetAttribute("Health") or 0
	self.label.Text = ("%d / %d"):format(math.max(0, math.floor(health)), math.floor(self.spec.hp))
	if health <= 0 then
		return false
	end

	local targetPosition = target or Vector3.new(80, 0, 20)
	local offset = targetPosition - model.Position
	offset = Vector3.new(offset.X, 0, offset.Z)
	local distance = offset.Magnitude

	local attackRange = self.kind == Enums.EnemyKind.Drone and 18 or 4
	if distance > attackRange and distance > 0.001 then
		local direction = offset / distance
		local speed = self.spec.speed * self.shape.speedScale
		model.Position = model.Position + direction * speed * dt
	end

	model.Position = Vector3.new(
		EnemyMath.Clamp(model.Position.X, -100, 200),
		model.Position.Y,
		EnemyMath.Clamp(model.Position.Z, -100, 200)
	)

	self.attackTimer -= dt
	if EnemyMath.InAttackRange(distance, attackRange) and self.attackTimer <= 0 then
		self.attackTimer = 1.0
		-- Authoritative damage is applied by the callback PlayerVitals registers.
		if self.spec.onAttack then
			self.spec.onAttack(self.spec.owner, self.spec.damage, self.kind)
		end
	end

	return true
end

function Enemy:Destroy()
	if self.model and self.model.Parent then
		self.model:Destroy()
	end
end

return Enemy
