-- Pure GameState builder. No Roblox globals, so Lune can require it directly.

local GameState = {}

function GameState.Build(data, phase, wave, secondsRemaining, health, maxHealth)
	local max = maxHealth or 100
	return {
		phase = phase,
		wave = wave or 0,
		secondsRemaining = secondsRemaining or 0,
		cash = (data and data.cash) or 0,
		hero = data and data.hero or nil,
		heroLevel = (data and data.heroLevel) or 1,
		powerRanks = (data and data.powerRanks) or {},
		unlockedSlots = (data and data.unlockedSlots) or 0,
		baseUpgrades = (data and data.baseUpgrades) or {},
		health = health or max,
		maxHealth = max,
	}
end

return GameState
