-- Pure display helpers for the HUD. No Roblox services: Lune can test these.
local Format = {}

function Format.MinutesSeconds(seconds)
	local total = math.max(0, math.floor(tonumber(seconds) or 0))
	return ("%d:%02d"):format(math.floor(total / 60), total % 60)
end

function Format.Cash(amount)
	local value = math.floor(tonumber(amount) or 0)
	local sign = value < 0 and "-" or ""
	local digits = tostring(math.abs(value)):reverse():gsub("(%d%d%d)", "%1,"):reverse()
	if digits:sub(1, 1) == "," then
		digits = digits:sub(2)
	end
	return sign .. digits
end

function Format.Health(current, max)
	return ("%d / %d"):format(math.max(0, math.floor(current or 0)), math.max(0, math.floor(max or 0)))
end

function Format.HealthFraction(current, max)
	if not max or max <= 0 then
		return 0
	end
	return math.clamp((current or 0) / max, 0, 1)
end

function Format.PhaseLabel(phase, wave, seconds)
	if phase == "Prep" then
		return "WAVE INCOMING IN " .. Format.MinutesSeconds(seconds)
	elseif phase == "Wave" then
		return ("WAVE %d - IN PROGRESS"):format(wave or 0)
	elseif phase == "Dead" then
		return "DEFEATED - RESPAWNING"
	end
	return "CHOOSE A HERO"
end

function Format.CooldownOverlay(remaining, duration)
	if not duration or duration <= 0 then
		return 0
	end
	return math.clamp((remaining or 0) / duration, 0, 1)
end

-- Slot indexes: 1 = Punch, 2 = Slot1, 3 = Slot2, 4 = Ultimate.
function Format.SlotEnabled(unlockedSlots, slotIndex)
	if slotIndex <= 1 then
		return true
	end
	return (tonumber(unlockedSlots) or 0) >= slotIndex - 1
end

return Format
