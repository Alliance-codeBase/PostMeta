/datum/action/cooldown/spell/shapeshift/demon/wrath //emergency get out of jail card, but better.
	name = "Wrath Demon Form"
	possible_shapes = list(/mob/living/basic/lesserdemon/wrath)

/mob/living/basic/lesserdemon/wrath //slightly more damage.
	name = "wrathful demon"
	real_name = "wrathful demon"
	melee_damage_lower = 19
	melee_damage_upper = 21
	icon_state = "lesserdaemon_wrath"
	icon_living = "lesserdaemon_wrath"

#define WRATHFUL_FIRE_AMOUNT 5

/datum/action/cooldown/spell/pointed/ignite
	name = "Ignite"
	desc = "This ranged spell sets a person on fire."
	button_icon = 'icons/mob/effects/onfire.dmi'
	button_icon_state = "generic_fire"
	active_msg = "You prepare to ignite a target..."
	ranged_mousepointer = 'icons/effects/mouse_pointers/throw_target.dmi'
	background_icon_state = "bg_demon"
	overlay_icon_state = "bg_demon_border"

	invocation = "BURN IN HELL!!"
	invocation_type = INVOCATION_SHOUT

	sound = 'sound/effects/magic/fireball.ogg'
	cooldown_time = 1 MINUTES
	active_msg = span_notice("You ignite in a flash of hellfire!")
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC

/datum/action/cooldown/spell/pointed/ignite/InterceptClickOn(mob/living/clicker, params, atom/target)
	. = ..()
	if(!.)
		return FALSE

	if(!isliving(target))
		return FALSE

	var/mob/living/turf = target
	turf.adjust_fire_stacks(WRATHFUL_FIRE_AMOUNT)
	turf.ignite_mob()

	return TRUE

#undef WRATHFUL_FIRE_AMOUNT

/datum/action/cooldown/spell/jaunt/ethereal_jaunt/sin/wrath
	name = "Greater Demonic Jaunt"
	desc = "Briefly turn to cinder and ash, allowing you to freely pass through objects. Lasts slightly shorter than normal, but is more easily used."

	cooldown_time = 80 SECONDS

	jaunt_duration = 2 SECONDS

/datum/action/cooldown/spell/aoe/executioners_roar
	name = "Executioner's Roar"
	desc = "Shatter nearby lights and glass with a deafening roar, forcing enemies to drop what they are holding."
	button_icon_state = "terrify"
	background_icon_state = "bg_demon"
	overlay_icon_state = "bg_demon_border"

	invocation = "GWAAAAAAAARRRHHH!!"
	invocation_type = INVOCATION_SHOUT

	cooldown_time = 40 SECONDS
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC

	aoe_radius = 4

/datum/action/cooldown/spell/aoe/executioners_roar/cast(atom/cast_on)
	. = ..()
	var/mob/living/caster = owner
	if(!isliving(caster))
		return FALSE

	var/turf/epicenter = get_turf(caster)
	playsound(epicenter, 'sound/effects/magic/demon_dies.ogg', 100, TRUE)
	caster.visible_message(
		span_userdanger("[caster] lets out a bone-chilling, deafening roar of pure wrath!"),
		span_purple("You unleash a terrifying roar that shakes the very air around you!")
	)

	for(var/obj/machinery/light/lights in range(aoe_radius, epicenter))
		lights.break_light_tube()

	for(var/obj/structure/window/windows in range(aoe_radius, epicenter))
		if(!windows.reinf)
			windows.take_damage(windows.max_integrity, BRUTE, sound_effect = TRUE)

	for(var/mob/living/carbon/victim in range(aoe_radius, epicenter))
		if(victim == caster || victim.stat == DEAD)
			continue
		if(victim.can_block_magic())
			to_chat(victim, span_notice("You steel your nerves against [caster]'s terrifying roar."))
			continue

		victim.set_jitter(6 SECONDS)
		victim.adjust_stutter(4 SECONDS)
		to_chat(victim, span_userdanger("Terror grips your heart as [caster] roars! Your hands shake uncontrollably!"))

		var/obj/item/held = victim.get_active_held_item()
		if(held && victim.dropItemToGround(held))
			to_chat(victim, span_warning("You drop [held] in sheer panic!"))

	return TRUE

/datum/action/cooldown/spell/bloodlust
	name = "Bloodlust"
	desc = "Enter a state of unstoppable wrath for 12 seconds. You become immune to stuns and hit with lethal force, but suffer brief exhaustion afterward."
	button_icon = 'icons/mob/actions/actions_items.dmi'
	button_icon_state = "berserk_mode"
	background_icon_state = "bg_demon"
	overlay_icon_state = "bg_demon_border"

	invocation = "RAAAAAAAARGH!!"
	invocation_type = INVOCATION_SHOUT

	cooldown_time = 50 SECONDS
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC

/datum/action/cooldown/spell/bloodlust/can_cast_spell(feedback = TRUE)
	. = ..()
	return . && isliving(owner)

/datum/action/cooldown/spell/bloodlust/cast(atom/cast_on)
	. = ..()
	var/mob/living/caster = owner
	caster.apply_status_effect(/datum/status_effect/bloodlust)
	playsound(get_turf(caster), 'sound/effects/magic/enter_blood.ogg', 85, TRUE)
	caster.visible_message(
		span_userdanger("[caster]'s eyes burn with blinding crimson fury!"),
		span_userdanger("RAGE CONSUMES YOU! Pain and stuns mean nothing!")
	)
	return TRUE

/datum/status_effect/bloodlust
	id = "bloodlust"
	duration = 12 SECONDS
	alert_type = null

/datum/status_effect/bloodlust/on_apply()
	ADD_TRAIT(owner, TRAIT_STUNIMMUNE, id)
	ADD_TRAIT(owner, TRAIT_IGNORESLOWDOWN, id)
	owner.add_filter("rage_glow", 2, list("type" = "outline", "color" = "#ff0000aa", "size" = 2))
	owner.set_light(3, 2, COLOR_RED)
	RegisterSignal(owner, COMSIG_LIVING_UNARMED_ATTACK, PROC_REF(on_unarmed_attack))
	return TRUE

/datum/status_effect/bloodlust/proc/on_unarmed_attack(mob/living/carbon/human/source, atom/target, proximity)
	SIGNAL_HANDLER
	if(!proximity || !isliving(target) || target == source)
		return NONE
	var/mob/living/victim = target
	victim.apply_damage(15, BRUTE)
	playsound(get_turf(victim), 'sound/items/weapons/punch4.ogg', 75, TRUE)
	return NONE

/datum/status_effect/bloodlust/on_remove()
	UnregisterSignal(owner, COMSIG_LIVING_UNARMED_ATTACK)
	REMOVE_TRAIT(owner, TRAIT_STUNIMMUNE, id)
	REMOVE_TRAIT(owner, TRAIT_IGNORESLOWDOWN, id)
	if(!QDELETED(owner))
		owner.remove_filter("rage_glow")
		owner.set_light(0)
		to_chat(owner, span_warning("Your bloodlust subsides, leaving you momentarily exhausted..."))
		owner.add_movespeed_modifier(/datum/movespeed_modifier/wrath_exhaustion)
		addtimer(CALLBACK(owner, TYPE_PROC_REF(/mob, remove_movespeed_modifier), /datum/movespeed_modifier/wrath_exhaustion), 5 SECONDS, TIMER_UNIQUE | TIMER_OVERRIDE)

/datum/movespeed_modifier/wrath_exhaustion
	multiplicative_slowdown = 1.2
