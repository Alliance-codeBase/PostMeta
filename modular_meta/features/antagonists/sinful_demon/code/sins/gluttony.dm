/datum/action/cooldown/spell/forcewall/gluttony
	name = "Gluttonous Wall"
	desc = "Create a magical barrier that only allows fat people to pass through."
	button_icon = 'icons/mob/nonhuman-player/blob.dmi'
	button_icon_state = "blob"
	background_icon_state = "bg_demon"
	overlay_icon_state = "bg_demon_border"

	invocation = "INDULGE"
	invocation_type = INVOCATION_SHOUT

	wall_type = /obj/effect/gluttony/timed
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC

/datum/action/cooldown/spell/shapeshift/demon/gluttony //emergency get out of jail card, but better. It also eats agents 220.
	name = "Gluttony Demon Form"
	desc = "Take on your true demon form. This form is strong but very obvious. It's full demonic nature in this realm is taxing on you \
		and you will slowly lose life while in this form, while also being especially weak to holy influences. \
		Be aware low health transfers between forms. If gravely wounded, attack live mortals to siphon life energy from them! \
		Your unique form as a demon of gluttony also allows you to eat corpses to heal yourself."
	possible_shapes = list(/mob/living/basic/lesserdemon/gluttony)

/mob/living/basic/lesserdemon/gluttony //capable of devouring corpses for health
	name = "gluttonous demon"
	real_name = "gluttonous demon"
	icon_state = "lesserdaemon_gluttony"
	icon_living = "lesserdaemon_gluttony"
	speed = 1.25

/mob/living/basic/lesserdemon/gluttony/UnarmedAttack(atom/attack_target, proximity_flag, list/modifiers)
	if(!isliving(attack_target))
		return ..()
	var/mob/living/living_target = attack_target
	//Eat Corpses of agents 220 to regen health
	if(living_target.stat == DEAD)
		if(do_after(src, 3 SECONDS, living_target))
			devour(living_target)
		return
	return ..()

/mob/living/basic/lesserdemon/gluttony/proc/devour(mob/living/L)
	if(!L)
		return FALSE
	visible_message(
		span_danger("[src] devours [L]!"),
		span_userdanger("You feast on [L], restoring your health!"))
	adjust_brute_loss(-50)
	L.gib()
	return TRUE

/obj/effect/gluttony/timed
	///Time before it deletes itself.
	var/timeleft = 15 SECONDS

/obj/effect/gluttony/timed/Initialize(mapload)
	. = ..()
	if(timeleft)
		QDEL_IN(src, timeleft)

/obj/effect/gluttony/timed/CanAllowThrough(atom/movable/mover, border_dir)
	. = ..()
	if(istype(mover, /mob/living/basic/lesserdemon/gluttony))
		return TRUE

/datum/movespeed_modifier/fatty //fat prevent user to walking fast or even fly and swim
	multiplicative_slowdown = 4
	movetypes = ALL

/datum/action/cooldown/spell/rot
	name = "Rot"
	desc = "Toggle a poisonous miasma that slows and rots everything nearby including yourself. Cannot be used while starving."
	button_icon = 'icons/mob/actions/actions_minor_antag.dmi'
	button_icon_state = "infect"
	background_icon_state = "bg_demon"
	overlay_icon_state = "bg_demon_border"

	check_flags = AB_CHECK_CONSCIOUS|AB_CHECK_HANDS_BLOCKED
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC

	var/rot_active = FALSE

/datum/action/cooldown/spell/rot/is_action_active(atom/movable/screen/movable/action_button/current_button)
	return rot_active

/datum/action/cooldown/spell/rot/can_cast_spell(feedback = TRUE)
	. = ..()
	if(!.)
		return FALSE

	var/mob/living/caster = owner
	if(!isliving(caster))
		return FALSE
	if(!rot_active && caster.nutrition <= NUTRITION_LEVEL_STARVING)
		if(feedback)
			to_chat(caster, span_warning("Your stomach is too empty to produce putrid gas! Feast first!"))
		return FALSE

	return TRUE

/datum/action/cooldown/spell/rot/cast(atom/cast_on)
	. = ..()
	var/mob/living/caster = owner
	if(!isliving(caster))
		return FALSE

	if(rot_active)
		deactivate_rot(caster)
	else
		activate_rot(caster)
	return TRUE

/datum/action/cooldown/spell/rot/proc/activate_rot(mob/living/caster)
	if(rot_active)
		return
	rot_active = TRUE
	caster.apply_status_effect(/datum/status_effect/gluttony_rot, src)
	playsound(get_turf(caster), 'sound/effects/splat.ogg', 80, TRUE)
	caster.visible_message(
		span_userdanger("[caster] begins belching thick, vile clouds of putrid gas!"),
		span_purple("You unleash your Rot!")
	)
	build_all_button_icons()

/datum/action/cooldown/spell/rot/proc/deactivate_rot(mob/living/caster)
	if(!rot_active)
		return
	rot_active = FALSE
	if(!QDELETED(caster))
		caster.remove_status_effect(/datum/status_effect/gluttony_rot)
		to_chat(caster, span_notice("You contain the putrid miasma within yourself."))
	build_all_button_icons()

/datum/action/cooldown/spell/rot/Remove(mob/remove_from)
	deactivate_rot(remove_from)
	return ..()

/datum/status_effect/gluttony_rot
	id = "gluttony_rot"
	duration = STATUS_EFFECT_PERMANENT
	tick_interval = 1 SECONDS
	alert_type = null
	var/datum/action/cooldown/spell/rot/linked_spell
	var/aoe_radius = 2

/datum/status_effect/gluttony_rot/on_creation(mob/living/new_owner, datum/action/cooldown/spell/rot/source_spell)
	. = ..()
	linked_spell = source_spell

/datum/status_effect/gluttony_rot/on_apply()
	owner.add_movespeed_modifier(/datum/movespeed_modifier/rotting)
	return TRUE

/datum/status_effect/gluttony_rot/tick(seconds_between_ticks)
	if(IS_UNCONSCIOUS_OR_CRIT(owner))
		if(linked_spell)
			linked_spell.deactivate_rot(owner)
		else
			qdel(src)
		return

	if(owner.nutrition <= NUTRITION_LEVEL_STARVING)
		to_chat(owner, span_warning("Your stomach growls violently, you have run out of fuel for your Rot!"))
		if(linked_spell)
			linked_spell.deactivate_rot(owner)
		else
			qdel(src)
		return

	var/turf/epicenter = get_turf(owner)
	if(!epicenter)
		return

	if(!locate(/obj/effect/particle_effect/fluid/smoke) in epicenter)
		var/datum/effect_system/fluid_spread/smoke/gluttony/rot_smoke = new()
		rot_smoke.attach(epicenter)
		rot_smoke.start()

	for(var/mob/living/victim in range(aoe_radius, epicenter))
		if(victim == owner || victim.stat == DEAD)
			continue
		if(is_rot_protected(victim))
			continue

		victim.adjust_tox_loss(6)
		victim.add_movespeed_modifier(/datum/movespeed_modifier/under_rot)
		addtimer(CALLBACK(victim, TYPE_PROC_REF(/mob, remove_movespeed_modifier), /datum/movespeed_modifier/under_rot), 1 SECONDS, TIMER_UNIQUE | TIMER_OVERRIDE)

		if(prob(15))
			to_chat(victim, span_userdanger("The suffocating stench from [owner] rots your lungs and slows your steps!"))

	owner.adjust_nutrition(-3)
	owner.adjust_tox_loss(2)

/datum/status_effect/gluttony_rot/on_remove()
	if(!QDELETED(owner))
		owner.remove_movespeed_modifier(/datum/movespeed_modifier/rotting)
	linked_spell = null

/datum/status_effect/gluttony_rot/proc/is_rot_protected(mob/living/target)
	if(!ishuman(target))
		return FALSE

	var/mob/living/carbon/human/human = target
	var/obj/item/clothing/suit = human.wear_suit
	var/obj/item/clothing/helmet = human.head

	if(!suit || !helmet)
		return FALSE

	var/suit_protected = (suit.clothing_flags & THICKMATERIAL) && (suit.resistance_flags & ACID_PROOF)
	var/head_protected = (helmet.clothing_flags & THICKMATERIAL) && (helmet.resistance_flags & ACID_PROOF)

	return (suit_protected && head_protected)

/datum/movespeed_modifier/under_rot
	multiplicative_slowdown = 1.2

/datum/movespeed_modifier/rotting
	multiplicative_slowdown = 1.4

/obj/effect/particle_effect/fluid/smoke/gluttony
	color = COLOR_OLIVE_GREEN
	opacity = FALSE
	alpha = 80

/datum/effect_system/fluid_spread/smoke/gluttony
	effect_type = /obj/effect/particle_effect/fluid/smoke/gluttony
