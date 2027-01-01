/datum/demon_ability
	var/name = "Ability"
	var/desc = "Shit Code."
	var/cost = 2201984
	var/unlocked = FALSE
	var/spell_path
	var/required_sin = null
	var/persistent = FALSE
	var/datum/action/cooldown/spell/granted_spell

/datum/demon_ability/proc/sin_sync(sin)
	return

/datum/demon_ability/proc/is_valid_for_sin(sin)
	if(!required_sin)
		return TRUE
	if(islist(required_sin))
		return (sin in required_sin)
	return (sin == required_sin)

/datum/demon_ability/proc/on_purchase(mob/living/demon_mob)
	if(!spell_path)
		return FALSE
	granted_spell = new spell_path(demon_mob.mind || demon_mob)
	granted_spell.Grant(demon_mob)
	return TRUE

/datum/demon_ability/proc/revoke(mob/living/demon_mob)
	if(granted_spell)
		QDEL_NULL(granted_spell)
	unlocked = FALSE

// Generic abilities
/datum/demon_ability/shapeshift
	name = "Demon Form"
	desc = "Allows you to assume your true infernal shape."
	cost = 50
	spell_path = /datum/action/cooldown/spell/shapeshift/demon
	var/static/list/sin_overrides = list(
		SIN_GLUTTONY = list(
			"name" = "Gluttonous Form",
			"desc" = "A special true form tailored for gluttony demons.",
			"path" = /datum/action/cooldown/spell/shapeshift/demon/gluttony,
		),
		SIN_SLOTH = list(
			"name" = "Sloth Form",
			"desc" = "A lazier form of basic form meant for sleeping.",
			"path" = /datum/action/cooldown/spell/shapeshift/demon/sloth,
		),
		SIN_WRATH = list(
			"name" = "Wrathful Form",
			"desc" = "A highly destructive true form meant for combat.",
			"path" = /datum/action/cooldown/spell/shapeshift/demon/wrath,
		),
	)

/datum/demon_ability/shapeshift/sin_sync(sin)
	var/list/override = sin_overrides[sin]
	if(override)
		name = override["name"]
		desc = override["desc"]
		spell_path = override["path"]
	else
		name = initial(name)
		desc = initial(desc)
		spell_path = initial(spell_path)

/datum/demon_ability/ethereal_jaunt
	name = "Infernal Phase"
	desc = "Temporarily cross into the nether realm to pass through solid walls."
	cost = 200
	spell_path = /datum/action/cooldown/spell/jaunt/ethereal_jaunt/sin
	var/static/list/sin_overrides = list(
		SIN_SLOTH = /datum/action/cooldown/spell/jaunt/ethereal_jaunt/sin/sloth,
		SIN_WRATH = /datum/action/cooldown/spell/jaunt/ethereal_jaunt/sin/wrath,
	)

/datum/demon_ability/ethereal_jaunt/sin_sync(sin)
	spell_path = sin_overrides[sin] || initial(spell_path)

/datum/demon_ability/infernal_sight
	name = "Infernal Sight"
	desc = "Passive: Grants superior night vision. Distant darkness is bathed in the color of your sin, while your immediate surroundings remain clear."
	cost = 50
	var/sin_color = COLOR_MEDIUM_DARK_RED
	var/list/sin_cutoffs = list(25, 5, 5)

	var/static/list/sin_sight_configs = list(
		SIN_WRATH = list(
			"name" = "Crimson Sight",
			"color" = COLOR_MEDIUM_DARK_RED,
			"cutoffs" = list(25, 5, 5),
		),
		SIN_ENVY = list(
			"name" = "Emerald Sight",
			"color" = COLOR_EMERALD,
			"cutoffs" = list(5, 25, 8),
		),
		SIN_PRIDE = list(
			"name" = "Gilded Sight",
			"color" = COLOR_GOLD,
			"cutoffs" = list(25, 21, 5),
		),
		SIN_GREED = list(
			"name" = "Amber Sight",
			"color" = COLOR_DARK_ORANGE,
			"cutoffs" = list(25, 16, 4),
		),
		SIN_GLUTTONY = list(
			"name" = "Bilious Sight",
			"color" = COLOR_GREEN,
			"cutoffs" = list(18, 24, 4),
		),
		SIN_SLOTH = list(
			"name" = "Abyssal Sight",
			"color" = COLOR_TEAL,
			"cutoffs" = list(8, 12, 26),
		),
	)

/datum/demon_ability/infernal_sight/sin_sync(sin)
	var/list/override = sin_sight_configs[sin]
	if(override)
		name = override["name"]
		sin_color = override["color"]
		sin_cutoffs = override["cutoffs"]
	else
		name = initial(name)
		sin_color = initial(sin_color)
		sin_cutoffs = initial(sin_cutoffs)

	if(unlocked)
		for(var/datum/antagonist/sinfuldemon/sinful_demon in GLOB.antagonists)
			if(src in sinful_demon.available_shop_abilities)
				var/mob/living/owner = sinful_demon.owner?.current
				var/datum/component/infernal_sight/comp = owner?.GetComponent(/datum/component/infernal_sight)
				comp?.update_sight_color(sin_color, sin_cutoffs)
				break

/datum/demon_ability/infernal_sight/on_purchase(mob/living/demon_mob)
	if(!isliving(demon_mob))
		return FALSE
	demon_mob.AddComponent(/datum/component/infernal_sight, sin_color, sin_cutoffs)
	to_chat(demon_mob, span_purple("Your eyes ignite with infernal clarity. Darkness can no longer hide your prey."))
	return TRUE

/datum/demon_ability/infernal_sight/revoke(mob/living/demon_mob)
	if(!QDELETED(demon_mob))
		qdel(demon_mob.GetComponent(/datum/component/infernal_sight))
	unlocked = FALSE

// Misc sin abilities
/datum/demon_ability/torment
	name = "Torment"
	desc = "Torment your enemies, or just crew."
	cost = 160
	spell_path = /datum/action/cooldown/spell/touch/torment
	required_sin = list(SIN_WRATH, SIN_ENVY)

// Gluttony sin abilities
/datum/demon_ability/rot
	name = "Rot"
	desc = "Toggle a toxic, suffocating cloud of filth around yourself. Heavily damages and slows nearby enemies every second, while slowly harming you in return."
	cost = 180
	spell_path = /datum/action/cooldown/spell/rot
	required_sin = SIN_GLUTTONY

/datum/demon_ability/forcewall_gluttony
	name = "Gluttonous Wall"
	desc = "Create a magical barrier that only allows fat people to pass through."
	cost = 300
	spell_path = /datum/action/cooldown/spell/forcewall/gluttony
	required_sin = SIN_GLUTTONY

// Greed sin abilities
/datum/demon_ability/cursed_items
	name = "Summon Cursed Item"
	desc = "Manifest a random cursed object from hell beneath you."
	cost = 150
	spell_path = /datum/action/cooldown/spell/conjure/cursed_item
	required_sin = SIN_GREED

/datum/demon_ability/midas_touch
	name = "Midas Touch"
	desc = "Touch a target to transmute it into heavy, useless golden statue."
	cost = 200
	spell_path = /datum/action/cooldown/spell/touch/midas_touch
	required_sin = SIN_GREED

/datum/demon_ability/greed_slots
	name = "Summon Slotmachine"
	desc = "Summon forth a temporary slot machine of greed, allowing you to offer patrons a deadly game where the price is their lifes."
	cost = 777
	spell_path = /datum/action/cooldown/spell/conjure/summon_greedslots
	required_sin = SIN_GREED

// Sloth sin abilities
/datum/demon_ability/sleep_hand
	name = "Mimir"
	desc = "You make sleep energy, which forces all yawns, and stuns target."
	cost = 160
	spell_path = /datum/action/cooldown/spell/touch/sleepy
	required_sin = SIN_SLOTH

/datum/demon_ability/timestop
	name = "Slothful Stasis"
	desc = "This spell stops time for everyone INCLUDE you."
	cost = 220
	spell_path = /datum/action/cooldown/spell/timestop/sloth
	required_sin = SIN_SLOTH

// Wrath sin abilities
/datum/demon_ability/ignite
	name = "Ignite"
	desc = "Channels the fires of hell to set your target ablaze."
	cost = 100
	spell_path = /datum/action/cooldown/spell/pointed/ignite
	required_sin = SIN_WRATH

/datum/demon_ability/executioners_roar
	name = "Executioner's Roar"
	desc = "Unleash a terrifying infernal roar that shatters nearby lights and glass, causing mortals to tremble and drop their weapons."
	cost = 180
	spell_path = /datum/action/cooldown/spell/aoe/executioners_roar
	required_sin = SIN_WRATH

/datum/demon_ability/bloodlust
	name = "Bloodlust"
	desc = "Surrender to blind rage for 12 seconds, becoming immune to stuns and dealing lethal brute damage with your bare hands, at the cost of exhaustion afterward."
	cost = 220
	spell_path = /datum/action/cooldown/spell/bloodlust
	required_sin = SIN_WRATH

// Envy sin abilities
/datum/demon_ability/envy_hand
	name = "Vanity Steal"
	desc = "Engulfs your arm in a jealous might, allowing you to steal the look of the first human-like struck with it. Note, the form change is not reversible."
	cost = 150
	spell_path = /datum/action/cooldown/spell/touch/envy
	required_sin = SIN_ENVY

/datum/demon_ability/shadow_mimic
	name = "Shadow Mimic"
	desc = "Conjure an illusory decoy of yourself that rushes toward your target while you vanish into the shadows for a few seconds."
	cost = 180
	spell_path = /datum/action/cooldown/spell/pointed/shadow_mimic
	required_sin = SIN_ENVY

// Pride sin abilities
/datum/demon_ability/sunder
	name = "Sunder"
	desc = "Your pride refuses to suffer mortal wounds. Strike a target to swap your remaining health percentages with theirs (minimum 20%)."
	cost = 150
	spell_path = /datum/action/cooldown/spell/touch/sunder
	required_sin = SIN_PRIDE

/datum/demon_ability/blinding_radiance
	name = "Blinding Radiance"
	desc = "Unleash a dazzling flash of golden pride around yourself, blinding nearby mortals who dare look upon your glory."
	cost = 180
	spell_path = /datum/action/cooldown/spell/aoe/blinding_radiance
	required_sin = SIN_PRIDE

/datum/demon_ability/untouchable_ego
	name = "Untouchable Ego"
	desc = "Surround yourself with an aura of supreme arrogance for 8 seconds, reflecting incoming projectiles back at your attackers."
	cost = 300
	spell_path = /datum/action/cooldown/spell/untouchable_ego
	required_sin = SIN_PRIDE

/datum/antagonist/sinfuldemon
	name = "Sinful Demon"
	roundend_category = "demons of sin"
	antagpanel_category = "Demon"
	antag_hud_name = "demon"
	pref_flag = ROLE_SINFULDEMON
	hud_icon = 'modular_meta/features/antagonists/icons/sinful_demon/demon_icons.dmi'
	ui_name = "AntagInfoSinfulDemon"
	var/demonsin
	var/static/list/demonsins = list(SIN_GLUTTONY, SIN_GREED, SIN_WRATH, SIN_ENVY, SIN_PRIDE, SIN_SLOTH)

	var/ui_force_refresh_timer = 0
	var/sin_points = 0
	var/list/available_shop_abilities = list()
	var/objective_refresh_timer = 0
	var/has_rerolled_sin = FALSE
	var/currently_corrupting = FALSE
	var/list/corrupted_tiles = list()

	var/static/list/sinfuldemon_traits = list(
		TRAIT_GENELESS,
		TRAIT_STABLEHEART,
		TRAIT_NOCRITDAMAGE,
	)

/datum/antagonist/sinfuldemon/New()
	. = ..()
	if(!demonsin)
		demonsin = pick(demonsins)

/datum/antagonist/sinfuldemon/forge_objectives()
	if(!owner)
		return

	var/datum/objective/survive/survive = new()
	survive.owner = owner
	survive.explanation_text = "Spread the sin of [demonsin] and survive until the end of the shift."
	objectives += survive

	generate_rotating_objectives()

/datum/antagonist/sinfuldemon/proc/generate_rotating_objectives()
	if(!owner)
		return

	var/list/objective_pool = subtypesof(/datum/objective/demon)
	objective_pool = shuffle(objective_pool)

	var/added_count = 0
	for(var/obj_type in objective_pool)
		if(added_count >= 2)
			break

		var/datum/objective/demon/new_objective = new obj_type()

		if(istype(new_objective, /datum/objective/demon/absorb_highrisk))
			var/datum/objective/demon/absorb_highrisk/absorb = new_objective
			var/item_exists = FALSE
			for(var/obj/item/I in world)
				var/turf/I_turf = get_turf(I)
				if(I_turf && is_station_level(I_turf.z) && I.type == absorb.target_type && !(I in GLOB.demon_absorbed_highrisk_items))
					item_exists = TRUE
					break
			if(!item_exists)
				qdel(new_objective)
				continue

		if(istype(new_objective, /datum/objective/demon/find_relic))
			var/datum/objective/demon/find_relic/relic = new_objective
			if(QDELETED(relic.target_relic))
				qdel(new_objective)
				continue

		new_objective.owner = owner
		objectives += new_objective
		added_count++

/datum/antagonist/sinfuldemon/can_be_owned(datum/mind/new_owner)
	. = ..()
	return . && (ishuman(new_owner.current) || iscyborg(new_owner.current))

/datum/antagonist/sinfuldemon/admin_add(datum/mind/new_owner, mob/admin)
	var/choices = demonsins + "Random"
	var/chosen_sin = input(admin, "What kind ?", "Sin kind") as null|anything in choices
	if(!chosen_sin)
		return
	if(chosen_sin in demonsins)
		demonsin = chosen_sin
	new_owner.add_antag_datum(src)
	message_admins("[key_name_admin(admin)] has demonized [key_name_admin(new_owner)].")
	log_admin("[key_name(admin)] has demonized [key_name(new_owner)].")

/datum/antagonist/sinfuldemon/antag_listing_name()
	return ..() + " (demon of [demonsin])"

/datum/antagonist/sinfuldemon/greet()
	to_chat(owner.current, span_warning("<b>You remember your link to the infernal. You are a demon of [demonsin] released from hell to spread sin amongst the living.</b>"))
	to_chat(owner.current, span_warning("<b>Your half demon, half human form grants you increased fortitude, allowing you to resist more damage before going down.</b>"))
	to_chat(owner.current, span_warning("<b>However, your infernal form is not without weaknesses.</b>"))
	to_chat(owner.current, "You are incredibly vulnerable to holy artifacts and influence.")
	to_chat(owner.current, "While blessed with the unholy ability to transform into your true form, this form is extremely obvious and vulnerable to holy weapons.")
	to_chat(owner.current, "[span_warning("Do your best to complete your objectives without unnessecary death, unless you are a wrathful demon.")]<br>")

	if(objectives && length(objectives))
		to_chat(owner.current, span_notice("Your Current Objectives, they can change aftertime:"))
		for(var/datum/objective/objective in objectives)
			to_chat(owner.current, " - [objective.explanation_text]")

	SEND_SOUND(owner.current, sound('sound/effects/magic/ethereal_exit.ogg'))

/datum/antagonist/sinfuldemon/on_gain()
	owner.current.add_faction(FACTION_HELL)
	for(var/all_traits in sinfuldemon_traits)
		ADD_TRAIT(owner.current, all_traits, SINFULDEMON_TRAIT)
	forge_objectives()
	InitializeShop()
	START_PROCESSING(SSprocessing, src)

	RegisterSignal(src, "demon_give_points", PROC_REF(handle_points_signal))

	greet()
	ui_interact(owner.current)

	switch(demonsin)
		if(SIN_GLUTTONY)
			var/datum/movespeed_modifier/fatty/fatty = new(owner.current)
			fatty.New(owner.current)
	return ..()

/datum/antagonist/sinfuldemon/proc/handle_points_signal(datum/source, amount)
	SIGNAL_HANDLER
	if(amount > 0)
		add_sin_points(amount)

/datum/antagonist/sinfuldemon/on_removal()
	STOP_PROCESSING(SSprocessing, src)
	if(owner && owner.current)
		UnregisterSignal(src, "demon_give_points")
		owner.current.remove_faction(FACTION_HELL)
		var/datum/component/infernal_sight/sight = owner.current.GetComponent(/datum/component/infernal_sight)
		if(sight)
			qdel(sight)
		for(var/datum/demon_ability/ability in available_shop_abilities)
			if(ability.unlocked)
				ability.revoke(owner.current)
		for(var/all_status_traits in owner.current._status_traits)
			REMOVE_TRAIT(owner.current, all_status_traits, SINFULDEMON_TRAIT)
		for(var/datum/action/cooldown/spell in owner.current.actions)
			QDEL_NULL(spell)
			owner.current.actions -= spell
	to_chat(owner.current, span_userdanger("Your infernal link has been severed!"))
	return ..()

/datum/antagonist/sinfuldemon/apply_innate_effects(mob/living/mob_override)
	var/mob/living/current_mob = mob_override || owner.current
	handle_clown_mutation(current_mob, mob_override ? null : "Your infernal nature has allowed you to overcome your clownishness.")
	RegisterSignal(current_mob, COMSIG_LIVING_LIFE, PROC_REF(sinfuldemon_life))
	var/datum/demon_ability/infernal_sight/sight_ability = locate() in available_shop_abilities
	if(sight_ability?.unlocked)
		current_mob.AddComponent(/datum/component/infernal_sight, sight_ability.sin_color, sight_ability.sin_cutoffs)

/datum/antagonist/sinfuldemon/remove_innate_effects(mob/living/mob_override)
	var/mob/living/current_mob = mob_override || owner.current
	UnregisterSignal(current_mob, COMSIG_LIVING_LIFE)
	qdel(current_mob.GetComponent(/datum/component/infernal_sight))
	return ..()

/datum/antagonist/sinfuldemon/process(seconds_per_tick)
	if(!owner || !owner.current)
		return
	var/mob/living/living = owner.current
	if(living.stat == DEAD || !is_station_level(living.z))
		return

	if(living.health >= (living.maxHealth * 0.9))
		var/final_points = (10 / 60) * seconds_per_tick
		add_sin_points(final_points)
	else
		SStgui.update_uis(living)

	for(var/datum/objective/demon/objective in objectives)
		objective.on_tick(living, src, seconds_per_tick)

	if(!is_refresh_paused())
		objective_refresh_timer += seconds_per_tick
		if(objective_refresh_timer >= 600)
			objective_refresh_timer = 0
			refresh_objectives()

	ui_force_refresh_timer += seconds_per_tick
	if(ui_force_refresh_timer >= 5)
		ui_force_refresh_timer = 0
		var/datum/tgui/ui = SStgui.get_open_ui(living, src)
		if(ui)
			ui.send_full_update()

/datum/antagonist/sinfuldemon/proc/refresh_objectives()
	var/mob/living/living = owner?.current
	if(!living || !owner)
		return

	var/list/objectives_to_remove = list()
	for(var/datum/objective/demon/objective in objectives)
		objective.on_rotation(living, src)
		objectives_to_remove += objective

	for(var/datum/objective/objective_to_qdel in objectives_to_remove)
		objectives -= objective_to_qdel
		qdel(objective_to_qdel)

	generate_rotating_objectives()

	to_chat(living, span_purple("The shifting tides of hell have updated your dark objectives! Check your Infernal Legacy menu."))
	SStgui.update_uis(living)

/datum/antagonist/sinfuldemon/proc/is_refresh_paused()
	if(currently_corrupting)
		return TRUE
	var/mob/living/living = owner?.current
	if(!living)
		return FALSE

	for(var/datum/objective/demon/objective in objectives)
		if(objective.blocks_rotation(living, src))
			return TRUE
	return FALSE

/datum/antagonist/sinfuldemon/proc/sinfuldemon_life(mob/living/source, seconds_per_tick, times_fired)
	var/mob/living/carbon/carbon_source = source
	if(!carbon_source)
		return
	if(istype(get_area(carbon_source), /area/station/service/chapel))
		demon_burn()

/datum/antagonist/sinfuldemon/proc/demon_burn()
	var/mob/living/living = owner.current
	if(!living)
		return
	if(living.stat != DEAD)
		if(prob(50) && living.health >= 50)
			switch(living.health)
				if(85 to 100)
					living.visible_message(span_warning("[living]'s skin begins to heat up and darken!"), span_danger("Your flesh begins to sear..."))
				if(60 to 85)
					living.visible_message(span_warning("[living]'s skin begins to melt apart!"), span_danger("Your skin is melting!"), "You hear sizzling.")
			living.adjust_fire_loss(5)
		else if(living.health < 60)
			if(!living.on_fire)
				living.visible_message(span_warning("[living] lights up in a holy blaze!"), span_danger("Your skin catches fire!"))
				living.emote("scream")
			else
				living.visible_message(span_warning("[living] continues to burn!"), span_danger("You continue to burn!"))
			living.adjust_fire_stacks(5)
			living.ignite_mob()
	return

/datum/antagonist/sinfuldemon/roundend_report()
	var/list/parts = list()
	parts += printplayer(owner)

	var/list/visible_objectives = list()
	if(objectives && length(objectives))
		for(var/datum/objective/objective in objectives)
			if(istype(objective, /datum/objective/demon))
				continue
			visible_objectives += objective
	parts += printobjectives(visible_objectives)
	return parts.Join("<br>")

/datum/antagonist/sinfuldemon/proc/InitializeShop()
	if(!available_shop_abilities)
		available_shop_abilities = list()

	var/list/all_shop_types = subtypesof(/datum/demon_ability)
	var/mob/living/living = owner?.current

	for(var/ability_type in all_shop_types)
		var/already_exists = FALSE
		for(var/datum/demon_ability/existing in available_shop_abilities)
			if(existing.type == ability_type)
				already_exists = TRUE
				break
		if(already_exists)
			continue

		var/datum/demon_ability/ability_instance = new ability_type()

		if(ability_instance.is_valid_for_sin(demonsin))
			ability_instance.sin_sync(demonsin)
			available_shop_abilities += ability_instance

			if(ability_instance.cost == 0 && !ability_instance.unlocked && living)
				ability_instance.unlocked = TRUE
				ability_instance.on_purchase(living)
		else
			qdel(ability_instance)

/datum/antagonist/sinfuldemon/proc/add_sin_points(amount)
	sin_points += amount
	if(owner && owner.current)
		SStgui.update_uis(owner.current)

/datum/antagonist/sinfuldemon/proc/purchase_ability(mob/living/user, datum/demon_ability/ability)
	if(ability.unlocked)
		to_chat(user, span_warning("You have already purchased this ability!"))
		return FALSE
	if(sin_points < ability.cost)
		to_chat(user, span_warning("Inadequate sin points! Required: [ability.cost]"))
		return FALSE

	sin_points -= ability.cost
	ability.unlocked = TRUE
	ability.on_purchase(user)
	return TRUE

/datum/antagonist/sinfuldemon/proc/reroll_sin(mob/living/living)
	if(has_rerolled_sin || !living)
		return
	if(sin_points < 666)
		to_chat(living, span_warning("Inadequate sin points! Required 666 of it."))
		return

	sin_points -= 666
	has_rerolled_sin = TRUE

	var/demon_old_sin = demonsin
	demonsin = pick(demonsins - demonsin)
	to_chat(living, span_userdanger("Your essence shifts! You are no longer a demon of [demon_old_sin]. You have become a Demon of [uppertext(demonsin)]!"))

	var/list/abilities_to_keep = list()

	for(var/datum/demon_ability/ability in available_shop_abilities)
		var/old_spell_path = ability.spell_path
		ability.sin_sync(demonsin)

		if(ability.is_valid_for_sin(demonsin))
			if(ability.unlocked && ability.spell_path != old_spell_path)
				ability.revoke(living)
				ability.unlocked = TRUE
				ability.on_purchase(living)
			abilities_to_keep += ability
			continue

		if(!ability.unlocked)
			if(ability.persistent)
				abilities_to_keep += ability
			else
				qdel(ability)
			continue

		abilities_to_keep += ability

	available_shop_abilities = abilities_to_keep
	InitializeShop()
	refresh_objectives()
	SStgui.update_uis(living)

/datum/antagonist/sinfuldemon/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "AntagInfoSinfulDemon", "Infernal Legacy")
		ui.open()

/datum/antagonist/sinfuldemon/ui_data(mob/user)
	var/list/data = list()
	data["fluff"] = "You are a Sinful Demon!"
	data["explain_attack"] = TRUE
	data["demonsin"] = demonsin
	data["points"] = round(sin_points)
	data["next_refresh_in"] = max(0, 600 - objective_refresh_timer)
	data["refresh_paused"] = is_refresh_paused()
	data["can_reroll_sin"] = !has_rerolled_sin

	var/list/objective_list = list()
	if(objectives && length(objectives))
		for(var/datum/objective/objective in objectives)
			var/list/objective_data = list()
			if(istype(objective, /datum/objective/demon))
				var/datum/objective/demon/initial_objective = objective
				objective_data["explanation"] = initial_objective.get_progress_text()
			else
				objective_data["explanation"] = objective.explanation_text
			objective_data["completed"] = objective.completed
			objective_list += list(objective_data)
	data["objectives"] = objective_list

	var/list/abilities_list = list()
	if(available_shop_abilities && length(available_shop_abilities))
		for(var/datum/demon_ability/ability in available_shop_abilities)
			var/list/ab_data = list()
			ab_data["name"] = ability.name
			ab_data["desc"] = ability.desc
			ab_data["cost"] = ability.cost
			ab_data["unlocked"] = ability.unlocked
			ab_data["ref"] = REF(ability)
			abilities_list += list(ab_data)
	data["abilities"] = abilities_list

	return data

/datum/antagonist/sinfuldemon/ui_act(action, list/params, datum/tgui/ui, state)
	. = ..()
	if(.)
		return TRUE

	switch(action)
		if("buy_ability")
			var/datum/demon_ability/ability = locate(params["ref"]) in available_shop_abilities
			if(ability && !ability.unlocked)
				purchase_ability(ui.user, ability)
			return TRUE

		if("reroll_sin")
			reroll_sin(ui.user)
			return TRUE

	return FALSE

/datum/antagonist/sinfuldemon/get_preview_icon()
	var/datum/universal_icon/sinfuldemon_icon = uni_icon('modular_meta/features/antagonists/icons/sinful_demon/passport_photo.dmi', "sinfuldemon")

	sinfuldemon_icon.scale(ANTAGONIST_PREVIEW_ICON_SIZE, ANTAGONIST_PREVIEW_ICON_SIZE)

	return sinfuldemon_icon
