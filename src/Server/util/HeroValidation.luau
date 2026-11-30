-- Pure validation helpers shared by the hero-selection handler and its tests.

local HeroValidation = {}

function HeroValidation.CanSelect(data)
	return type(data) == "table" and data.hero == nil
end

function HeroValidation.IsAllowed(heroId, allowed)
	return type(heroId) == "string" and type(allowed) == "table" and allowed[heroId] == true
end

return HeroValidation
