local Animation = require("../../src/Client/util/animation.luau")

local hero = {
	Powers = {
		Slot1 = { Name = "Fireball" },
		Slot2 = { Name = "Flame Barrier" },
		Ultimate = { Name = "Inferno Storm" },
	},
}

local function testAbilityNames()
	assert(Animation.AbilityAnimationName(hero, "Punch") == "Punch")
	assert(Animation.AbilityAnimationName(hero, "Slot1") == "FireballCast")
	assert(Animation.AbilityAnimationName(hero, "Slot2") == "FlameBarrier")
	assert(Animation.AbilityAnimationName(hero, "Ultimate") == "InfernoStorm")
	assert(Animation.AbilityAnimationName(nil, "Punch") == nil)
	assert(Animation.AbilityAnimationName(hero, "Nope") == nil)
end

local function testHitNames()
	assert(Animation.HitAnimationName("punch") == "Punch")
	assert(Animation.HitAnimationName("Melee") == "Punch")
	assert(Animation.HitAnimationName("fireball") == nil)
end

local function testFallbackDecision()
	assert(Animation.ShouldUseFallback(nil) == true)
	assert(Animation.ShouldUseFallback({ Id = 0 }) == true)
	assert(Animation.ShouldUseFallback({ Id = 123 }) == false)
end

local function testFallbackDuration()
	local spec = { Id = 0, Keyframes = { { t = 0 }, { t = 0.18 }, { t = 0.5 } } }
	assert(Animation.FallbackDuration(spec) == 0.5)
	assert(Animation.FallbackDuration(nil) == 0)
end

return {
	testAbilityNames = testAbilityNames,
	testHitNames = testHitNames,
	testFallbackDecision = testFallbackDecision,
	testFallbackDuration = testFallbackDuration,
}
