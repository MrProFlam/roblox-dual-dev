local Vfx = require("../../src/Client/util/vfx.luau")

local function testHeroEffects()
	assert(Vfx.EffectForHero("AegisPrime") == "aura")
	assert(Vfx.EffectForHero("Velocity") == "speedTrail")
	assert(Vfx.EffectForHero("Inferno") == "fire")
	assert(Vfx.EffectForHero("Techstriker") == "glints")
	assert(Vfx.EffectForHero(nil) == "burst")
end

local function testEmitterSettings()
	assert(Vfx.EmitterSettings("fire").count == 12)
	assert(Vfx.EmitterSettings("unknown").speed == 5)
end

local function testHitHelpers()
	assert(Vfx.IsBigHit(30) == true)
	assert(Vfx.IsBigHit(12) == false)
	assert(Vfx.DamageText(12, false) == "-12")
	assert(Vfx.DamageText(24, true) == "CRIT 24")
	assert(Vfx.HealthFraction(25, 100) == 0.25)
	assert(Vfx.HealthFraction(10, 0) == 0)
end

return {
	testHeroEffects = testHeroEffects,
	testEmitterSettings = testEmitterSettings,
	testHitHelpers = testHitHelpers,
}
