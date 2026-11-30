-- R15 Action animations layered over Roblox's default movement animations.
--
-- HOW TO ADD AN ANIMATION ASSET:
-- 1. In Roblox Studio, open the Animation Editor (Plugins tab).
-- 2. Load an R15 rig and author keyframes from the pose notes in
--    src/Shared/animations.luau (windup / strike / impact / recover).
-- 3. Publish the animation to Roblox and copy its asset ID (e.g. 123456789).
-- 4. The integrator pastes that ID into AnimSpec.Id in src/Shared/animations.luau.
-- Id == 0 means no asset uploaded: skip loading and use the procedural fallback,
-- so a missing asset never errors or blocks play.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Animations = require(Shared:WaitForChild("animations"))
local Heroes = require(Shared:WaitForChild("heroes"))

local AnimationController = {}

function AnimationController.Start(stateController, animationUtil)
	local loaded = {}
	local activeTrack = nil

	local function getRootPart()
		local character = Players.LocalPlayer.Character
		return character and character:FindFirstChild("HumanoidRootPart") or nil
	end

	local function getAnimator()
		local character = Players.LocalPlayer.Character
		if not character then
			return nil
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		return humanoid and humanoid:FindFirstChild("Animator") or nil
	end

	local function playFallback(spec)
		local root = getRootPart()
		if not root then
			return
		end
		local duration = animationUtil.FallbackDuration(spec)

		if spec and spec.Fallback == "tween" then
			pcall(function()
				local info = TweenInfo.new(
					math.max(0.08, duration * 0.3),
					Enum.EasingStyle.Quad,
					Enum.EasingDirection.Out,
					0,
					true
				)
				local tween = TweenService:Create(root, info, { CFrame = root.CFrame * CFrame.Angles(0.12, 0, 0) })
				tween:Play()
				task.delay(info.Time * 2 + 0.1, function()
					tween:Destroy()
				end)
			end)
		end

		pcall(function()
			local emitter = Instance.new("ParticleEmitter")
			emitter.Color = ColorSequence.new(Color3.fromRGB(255, 200, 90))
			emitter.Size = NumberSequence.new(0.4)
			emitter.Lifetime = NumberSequence.new(0.3)
			emitter.Speed = 5
			emitter.Enabled = false
			emitter.Parent = root
			emitter:Emit(spec and spec.Fallback == "particle" and 14 or 6)
			task.delay(duration + 0.4, function()
				emitter:Destroy()
			end)
		end)
	end

	local function play(name)
		local spec = Animations.Get(name)
		if not spec then
			return
		end
		if animationUtil.ShouldUseFallback(spec) then
			playFallback(spec)
			return
		end

		local animator = getAnimator()
		if not animator then
			return
		end

		local animation = loaded[name]
		if not animation then
			animation = Instance.new("Animation")
			animation.AnimationId = "rbxassetid://" .. tostring(spec.Id)
			animation.Parent = animator
			loaded[name] = animation
		end

		local ok, track = pcall(function()
			return animator:LoadAnimation(animation)
		end)
		if not ok or not track then
			playFallback(spec)
			return
		end

		track.Priority = Enum.AnimationPriority.Action
		track.Looped = spec.Loop == true
		if activeTrack and activeTrack ~= track and activeTrack.IsPlaying then
			activeTrack:Stop(spec.BlendOut or 0.1)
		end
		activeTrack = track
		pcall(function()
			track:Play(spec.BlendIn or 0.1)
		end)
	end

	stateController.On("AbilityActivated", function(payload)
		local state = stateController.Get()
		local heroId = (type(payload) == "table" and payload.hero) or (type(state) == "table" and state.hero) or nil
		local heroDef = heroId and Heroes.Get(heroId) or nil
		local slot = type(payload) == "table" and payload.slot or nil
		local name = type(payload) == "table" and payload.animation or nil
		if not name then
			name = animationUtil.AbilityAnimationName(heroDef, slot)
		end
		if name then
			play(name)
		end
	end)

	stateController.On("HitFeedback", function(payload)
		local kind = type(payload) == "table" and payload.kind or nil
		local name = animationUtil.HitAnimationName(kind)
		if name then
			play(name)
		end
	end)
end

return AnimationController
