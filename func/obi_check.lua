-- The element that each element is weak to.
_OPPOSING_ELEMENT = {
	Fire = "Water",
	Ice = "Fire",
	Wind = "Ice",
	Earth = "Wind",
	Lightning = "Earth",
	Water = "Lightning",
	Light = "Dark",
	Dark = "Light",
}

-- Actions whose potency isn't affected by day or weather.
_NO_WEATHER_BONUS = T {
	"Dark Shot",
	"Light Shot",
	"Stun",
}

-- Day and weather bonus in percent that Hachirin-no-Obi guarantees.
function obi_bonus(spell)
	local weather = world.weather_intensity == 2 and 25 or 10
	local opposing = _OPPOSING_ELEMENT[spell.element]
	local bonus = 0
	if world.weather_element == spell.element then
		bonus = bonus + weather
	elseif opposing and world.weather_element == opposing then
		bonus = bonus - weather
	end
	if world.day_element == spell.element then
		bonus = bonus + 10
	elseif opposing and world.day_element == opposing then
		bonus = bonus - 10
	end
	return bonus
end

-- Orpheus's Sash bonus in percent: 15 within 1.93 yalms, falling to 1 at 13.
function orpheus_bonus(spell)
	local distance = math.max(1.93, math.min(13, spell.target.distance))
	return 15 - 14 * (distance - 1.93) / (13 - 1.93)
end

-- Equip Hachirin-no-Obi only if it will beat the waist in the given set.
function obi_check(spell, set)
	if _NO_WEATHER_BONUS:contains(spell.english) then
		return
	end
	local current = 0
	if set.waist == "Orpheus's Sash" then
		current = orpheus_bonus(spell)
	elseif set.waist == "Fotia Belt" then
		current = 10
	end
	if obi_bonus(spell) > current then
		equip(sets.obi)
	end
end
