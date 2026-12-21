-- Sneak Check
-- Returns true if the action was cancelled.
function sneak_check(spell)
    if spell.english ~= "Sneak" and spell.english ~= "Spectral Jig" then
        return false
    end
    if spell.target.type == "SELF" and buffactive['Sneak'] then
        -- Spells and abilities have separate recast tables with overlapping IDs.
        local recasts
        if spell.english == "Spectral Jig" then
            recasts = windower.ffxi.get_ability_recasts()
        else
            recasts = windower.ffxi.get_spell_recasts()
        end
        if (recasts[spell.recast_id] or 0) > 0 then
            add_to_chat(8, spell.name .. " aborted because it's still on cooldown.")
            cancel_spell()
            return true
        end
        send_command("cancel Sneak")
        cast_delay(0.6)
    end
    return false
end
