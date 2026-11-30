-- Cosmetic-only feedback from server events. No gameplay values are computed here.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Heroes = require(Shared:WaitForChild("heroes"))

local VFXController = {}

function VFXController.Start(stateController, vfxUtil)
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local bars = {}

	local function damageNumber(position, amount, critical)
		pcall(function()
			local anchor = Instance.new("Part")
			anchor.Size = Vector3.new(0.05, 0.05, 0.05)
			anchor.Position = position
			anchor.Anchored = true
			anchor.Transparency = 1
			anchor.Parent = workspace

			local billboard = Instance.new("BillboardGui")
			billboard.Adornee = anchor
			billboard.Size = UDim2.fromOffset(140, 50)
			billboard.Parent = anchor

			local label = Instance.new("TextLabel")
			label.Size = UDim2.fromScale(1, 1)
			label.BackgroundTransparency = 1
			label.Text = vfxUtil.DamageText(amount, critical)
			label.TextColor3 = critical and Color3.fromRGB(255, 180, 60) or Color3.fromRGB(255, 80, 80)
			label.TextScaled = true
			label.Font = Enum.Font.GothamBold
			label.Parent = billboard

			local tween =
				TweenService:Create(anchor, TweenInfo.new(0.8), { Position = position + Vector3.new(0, 3, 0) })
			tween:Play()
			task.delay(0.85, function()
				anchor:Destroy()
				tween:Destroy()
			end)
		end)
	end

	local function hitFlash()
		pcall(function()
			local flashGui = Instance.new("ScreenGui")
			flashGui.Parent = playerGui
			local frame = Instance.new("Frame")
			frame.Size = UDim2.fromScale(1, 1)
			frame.BackgroundColor3 = Color3.new(1, 1, 1)
			frame.BackgroundTransparency = 0.75
			frame.Parent = flashGui
			local tween = TweenService:Create(frame, TweenInfo.new(0.18), { BackgroundTransparency = 1 })
			tween:Play()
			task.delay(0.25, function()
				flashGui:Destroy()
			end)
		end)
	end

	local function screenShake()
		pcall(function()
			local camera = workspace.CurrentCamera
			if not camera then
				return
			end
			local original = camera.CFrame
			for _ = 1, 6 do
				camera.CFrame = original + Vector3.new((math.random() - 0.5) * 0.6, (math.random() - 0.5) * 0.4, 0)
				task.wait(0.03)
			end
			camera.CFrame = original
		end)
	end

	local function abilityBurst(payload)
		local state = stateController.Get()
		local heroId = (type(payload) == "table" and payload.hero) or (type(state) == "table" and state.hero) or nil
		local hero = heroId and Heroes.Get(heroId) or nil
		local settings = vfxUtil.EmitterSettings(vfxUtil.EffectForHero(heroId))
		local character = Players.LocalPlayer.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not root then
			return
		end
		pcall(function()
			local emitter = Instance.new("ParticleEmitter")
			emitter.Color = ColorSequence.new(hero and hero.VFXColor or Color3.new(1, 1, 1))
			emitter.Size = NumberSequence.new(settings.size)
			emitter.Speed = settings.speed
			emitter.Lifetime = NumberSequence.new(0.6)
			emitter.Enabled = false
			emitter.Parent = root
			emitter:Emit(settings.count)
			task.delay(1.2, function()
				emitter:Destroy()
			end)
		end)
	end

	local function updateEnemyBar(snapshot)
		local id = tonumber(snapshot.id)
		if not id or typeof(snapshot.position) ~= "Vector3" then
			return
		end
		local bar = bars[id]
		if not bar then
			local part = Instance.new("Part")
			part.Size = Vector3.new(0.2, 0.2, 0.2)
			part.Transparency = 1
			part.Anchored = true
			part.Parent = workspace

			local gui = Instance.new("BillboardGui")
			gui.Adornee = part
			gui.Size = UDim2.fromOffset(120, 18)
			gui.Parent = part

			local backdrop = Instance.new("Frame")
			backdrop.Size = UDim2.fromScale(1, 1)
			backdrop.BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
			backdrop.Parent = gui

			local fill = Instance.new("Frame")
			fill.BackgroundColor3 = Color3.fromRGB(220, 70, 70)
			fill.Parent = backdrop

			bar = { Part = part, Fill = fill }
			bars[id] = bar
		end
		bar.Part.Position = snapshot.position
		bar.Fill.Size = UDim2.fromScale(vfxUtil.HealthFraction(snapshot.health, snapshot.maxHealth), 1)
	end

	stateController.On("HitFeedback", function(payload)
		if type(payload) ~= "table" then
			return
		end
		if typeof(payload.position) == "Vector3" then
			damageNumber(payload.position, payload.amount, payload.critical)
		end
		hitFlash()
		if vfxUtil.IsBigHit(payload.amount) then
			screenShake()
		end
	end)

	stateController.On("AbilityActivated", function(payload)
		abilityBurst(payload)
	end)

	stateController.On("EnemySnapshot", function(payload)
		if type(payload) ~= "table" then
			return
		end
		if payload[1] then
			local seen = {}
			for _, snapshot in payload do
				updateEnemyBar(snapshot)
				seen[tonumber(snapshot.id)] = true
			end
			for id, bar in pairs(bars) do
				if not seen[id] then
					bar.Part:Destroy()
					bars[id] = nil
				end
			end
		else
			updateEnemyBar(payload)
		end
	end)
end

return VFXController
