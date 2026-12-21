function get_sets()
	sets = {}
	sets.precast = {}
	sets.midcast = {}
	sets.aftercast = {}

	include("common/job_change.lua")
	
	include("func/ammo_check.lua") -- ammo_check()
	include("func/obi_check.lua") -- obi_check()
	include("func/warp_autorefresh.lua") -- warp_autorefresh()

	include("all/autorefresh.lua") -- sets.autorefresh
	include("all/obi.lua") -- sets.obi
	include("all/orpheus.lua") -- sets.orpheus
	
	include("all/precast-utsusemi.lua") -- sets.precast.utsusemi

	include("cor/chronobullet.lua") -- sets.chronobullet
	include("cor/fastcast.lua") -- sets.fastcast
	include("cor/idle.lua") -- sets.idle
	include("cor/storetp.lua") -- sets.storetp
	include("cor/tp.lua") -- sets.tp
	include("cor/weapon.lua") -- sets.weapon
	include("cor/weapon-dagger.lua") -- sets.weapon.dagger
	include("cor/weapon-omen.lua") -- sets.weapon.omen
	include("cor/weapon-sword.lua") -- sets.weapon.sword
	include("cor/ws.lua") -- sets.ws
	include("cor/ws-dark.lua") -- sets.ws.dark
	include("cor/ws-magical.lua") -- sets.ws.magical
	include("cor/ws-magical-ranged.lua") -- sets.ws.magical.ranged
	include("cor/ws-multihit.lua") -- sets.ws.multihit
	include("cor/ws-ranged.lua") -- sets.ws.ranged

	include("cor/precast-phantomroll.lua") -- sets.precast.phantomroll
	include("cor/precast-quickdraw.lua") -- sets.precast.quickdraw
	include("cor/precast-ra.lua") -- sets.precast.ra
	include("cor/precast-randomdeal.lua") -- sets.precast.randomdeal
	include("cor/precast-snakeeye.lua") -- sets.precast.snakeeye
	include("cor/precast-waltzes.lua") -- sets.precast.waltzes
	include("cor/precast-wildcard.lua") -- sets.precast.wildcard

	include("cor/midcast-magicaccuracy.lua") -- sets.midcast.magicaccuracy
	include("cor/midcast-phalanx.lua") -- sets.midcast.phalanx
	include("cor/midcast-ra.lua") -- sets.midcast.ra

	_DARK_WS = T {
		"Leaden Salute",
		"Sanguine Blade",
	}

	_MAGICAL_MELEE_WS = T {
		"Aeolian Edge",
		"Red Lotus Blade",
		"Sanguine Blade",
		"Seraph Blade",
	}

	_MAGICAL_RANGED_WS = T {
		"Hot Shot",
		"Leaden Salute",
		"Wildfire",
	}

	_MULTI_HIT_WS = T {
		"Evisceration",
		"Requiescat",
	}

	_PHYSICAL_RANGED_WS = T {
		"Detonator",
		"Last Stand",
		"Numbing Shot",
		"Sniper Shot",
		"Slug Shot",
		"Split Shot",
	}

	_RANGED_SKILLS = T {
		"Marksmanship",
	}

	_AMMO_CONSUMING_ABILITIES = T {}

	_QUICK_DRAW_STORE_TP = false
	if _QUICK_DRAW_STORE_TP then
		include("cor/precast-quickdraw-storetp.lua") -- sets.precast.quickdraw
	end

	_RA_STORE_TP = false
	if _RA_STORE_TP then
		sets.midcast.ra = sets.storetp
	end

	_ZNM = true
	if _ZNM then
		include("cor/idle-znm.lua") -- sets.idle
	end

	send_command(macrobook_cmd..porter_cmd..lockstyle_cmd)
end

function sub_job_change(new, old)
	send_command("wait 10; \
	input /lockstyleset 37; \
	gs equip sets.idle")
end

function precast(spell, position)
	-- WS Engaged Check
	if spell.type == "WeaponSkill" and player.status ~= "Engaged" then
		cancel_spell()
		return
	end

	-- WS Distance Check
	_RANGE_MULTIPLIER = 1.642276421172564
	if spell.type == "WeaponSkill" and
		spell.target.distance >
		(spell.range * _RANGE_MULTIPLIER + spell.target.model_size)
	then
		add_to_chat(8, spell.name .. " aborted due to target out of range.")
		cancel_spell()
		return
	end

	if spell.type == "WeaponSkill" then
		if _RANGED_SKILLS:contains(spell.skill) then
			equip(sets.chronobullet)
			if ammo_check(spell) then return end
			if _MAGICAL_RANGED_WS:contains(spell.english) then
				equip(sets.ws.magical.ranged)
				obi_check(spell, sets.ws.magical.ranged)
			elseif _PHYSICAL_RANGED_WS:contains(spell.english) then
				equip(sets.ws.ranged)
			end
		elseif _MAGICAL_MELEE_WS:contains(spell.english) then
			equip(sets.ws, sets.ws.magical)
			obi_check(spell, sets.ws.magical)
		else
			equip(sets.ws)
			if _MULTI_HIT_WS:contains(spell.english) then
				equip(sets.ws.multihit)
			end
		end
		if _DARK_WS:contains(spell.english) then
			equip(sets.ws.dark)
		end
	elseif spell.type == "CorsairRoll" then
		equip(sets.precast.phantomroll)
	elseif spell.type == "CorsairShot" then
		equip(sets.precast.quickdraw)
		obi_check(spell, sets.precast.quickdraw)
	elseif spell.type == "JobAbility" then
		if _AMMO_CONSUMING_ABILITIES:contains(spell.english) then
			if ammo_check(spell) then return end
		end
		if spell.english:contains("Double-Up") then
			equip(sets.precast.phantomroll)
		elseif spell.english:contains("Random Deal") then
			equip(sets.precast.randomdeal)
		elseif spell.english:contains("Snake Eye") then
			equip(sets.precast.snakeeye)
		elseif spell.english:contains("Wild Card") then
			equip(sets.precast.wildcard)
		end
	elseif spell.type == "Waltz" then
		equip(sets.precast.waltzes)
	elseif spell.type == "Ninjutsu" then
		equip(sets.fastcast)
		if spell.english:contains("Utsusemi") then
			equip(sets.precast.utsusemi)
		end
	elseif spell.action_type == "Ranged Attack" then
		equip(sets.chronobullet)
		if ammo_check(spell) then return end
		equip(sets.precast.ra)
	else
		equip(sets.fastcast)
	end
end

function midcast(spell)
	if spell.english:contains("Phalanx") then
		equip(sets.midcast.phalanx)
	elseif spell.skill == "Enfeebling Magic" then
		equip(sets.midcast.magicaccuracy)
	elseif spell.skill == "Dark Magic" then
		equip(sets.midcast.magicaccuracy)
	elseif spell.action_type == "Ranged Attack" then
		equip(sets.midcast.ra)
	end
end

function remove_special_ammo()
	if _SPECIAL_AMMO:contains(player.equipment.ammo) then
		equip(sets.chronobullet)
	end
end

function aftercast(spell)
	remove_special_ammo()
	if player.status == "Idle" then
		equip(sets.idle)
		warp_autorefresh(spell)
	elseif player.status == "Engaged" then
		equip(sets.tp)
	end
end

function status_change(new, old)
	remove_special_ammo()
	if new == "Engaged" then
		equip(sets.tp)
	elseif new == "Idle" then
		equip(sets.idle)
	end
end
