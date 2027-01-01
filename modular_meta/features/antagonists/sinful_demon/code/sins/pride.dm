/datum/action/cooldown/spell/touch/sunder
	name = "Sunder"
	desc = "Swaps owner's life force with their target. A portion of owner's health remains in place."
	button_icon = 'icons/obj/weapons/hand.dmi'
	button_icon_state = "star"
	background_icon_state = "bg_demon"
	overlay_icon_state = "bg_demon_border"

	invocation = "SUN'DER"
	invocation_type = INVOCATION_SHOUT

	cooldown_time = 40 SECONDS
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC

	hand_path = /obj/item/melee/touch_attack/sunder

/obj/item/melee/touch_attack/sunder
	name = "\improper Hand of Sunder"
	desc = "A pulsing mass of crimson arrogance that forces an equal exchange of life force upon contact."
	icon_state = "star"

/datum/action/cooldown/spell/touch/sunder/cast_on_hand_hit(obj/item/melee/touch_attack/hand, mob/living/victim, mob/living/carbon/caster)
	if(victim == caster)
		to_chat(caster, span_warning("You cannot swap your life force with yourself!"))
		return FALSE

	if(victim.stat == DEAD)
		to_chat(caster, span_warning("[victim] is already dead!"))
		return FALSE

	if(victim.can_block_magic())
		to_chat(caster, span_warning("[victim] resists your pride!"))
		to_chat(victim, span_warning("A deceptive feeling of pleasure dances around your mind before being suddenly dispelled."))
		..()
		return TRUE

	var/min_pct = 0.20
	var/caster_pct = clamp(caster.health / caster.maxHealth, min_pct, 1.0)
	var/victim_pct = clamp(victim.health / victim.maxHealth, min_pct, 1.0)

	var/target_caster_hp = caster.maxHealth * victim_pct
	var/target_victim_hp = victim.maxHealth * caster_pct

	caster.Beam(victim, icon_state = "drain_life", time = 0.8 SECONDS)
	playsound(caster, 'sound/effects/magic/demon_attack1.ogg', 85, TRUE)

	apply_health_swap(caster, target_caster_hp)
	apply_health_swap(victim, target_victim_hp)

	victim.visible_message(
		span_userdanger("[caster] and [victim] flash with blinding crimson energy as their life forces violently swap!"),
		span_userdanger("You feel your very life force ripped away and replaced by [caster]'s wounds!")
	)
	to_chat(caster, span_purple("You exchange your vitality with [victim]!"))

	return TRUE

/datum/action/cooldown/spell/touch/sunder/proc/apply_health_swap(mob/living/target, desired_hp)
	var/diff = desired_hp - target.health
	if(diff > 0)
		target.heal_overall_damage(diff * 0.5, diff * 0.5)
		var/remaining_heal = desired_hp - target.health
		if(remaining_heal > 0)
			target.adjust_tox_loss(-remaining_heal * 0.5)
			target.adjust_oxy_loss(-remaining_heal * 0.5)
	else if(diff < 0)
		var/damage_to_deal = abs(diff)
		target.adjust_brute_loss(damage_to_deal * 0.5)
		target.adjust_fire_loss(damage_to_deal * 0.5)
	target.updatehealth()

/datum/action/cooldown/spell/aoe/blinding_radiance
	name = "Blinding Radiance"
	desc = "Emit a blinding flash in a 3 tile radius, dazzling unprotected eyes."
	button_icon_state = "blind"
	background_icon_state = "bg_demon"
	overlay_icon_state = "bg_demon_border"

	invocation = "RAD'IANCE"
	invocation_type = INVOCATION_SHOUT

	cooldown_time = 45 SECONDS
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC

	aoe_radius = 3

/datum/action/cooldown/spell/aoe/blinding_radiance/cast(atom/cast_on)
	. = ..()
	var/mob/living/caster = owner
	if(!isliving(caster))
		return FALSE

	var/turf/epicenter = get_turf(caster)
	playsound(epicenter, 'sound/effects/magic/curse.ogg', 50, TRUE)
	new /obj/effect/temp_visual/cult/sparks(epicenter)

	caster.set_light(4, 1, COLOR_RED_LIGHT)
	addtimer(CALLBACK(caster, TYPE_PROC_REF(/atom, set_light), 0), 1 SECONDS)

	caster.visible_message(
		span_warning("[caster] erupts with an overwhelming, blinding golden radiance!"),
		span_purple("You unleash your dazzling glory upon those around you!")
	)

	for(var/mob/living/carbon/victim in range(aoe_radius, epicenter))
		if(victim == caster || victim.stat == DEAD)
			continue
		if(victim.flash_act(intensity = 1, visual = TRUE, affect_silicon = TRUE, length = 50))
			to_chat(victim, span_userdanger("Your eyes burn from [caster]'s blinding majesty!"))
			victim.set_confusion(8 SECONDS)

	return TRUE

/datum/action/cooldown/spell/untouchable_ego
	name = "Untouchable Ego"
	desc = "Become untouchable for 8 seconds, reflecting incoming projectiles back at their source."
	button_icon_state = "shield"
	background_icon_state = "bg_demon"
	overlay_icon_state = "bg_demon_border"

	invocation = "FEEL THE AURA!!"
	invocation_type = INVOCATION_SHOUT

	cooldown_time = 1 MINUTES
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC

/datum/action/cooldown/spell/untouchable_ego/can_cast_spell(feedback = TRUE)
	. = ..()
	if(!.)
		return FALSE
	return isliving(owner)

/datum/action/cooldown/spell/untouchable_ego/cast(atom/cast_on)
	. = ..()
	var/mob/living/caster = owner
	caster.apply_status_effect(/datum/status_effect/pride_untouchable_ego)
	playsound(get_turf(caster), 'sound/effects/magic/forcewall.ogg', 75, TRUE)
	caster.visible_message(
		span_warning("[caster] assumes an aura of absolute, untouchable arrogance!"),
		span_purple("Your ego manifests as a shimmering barrier! Mortals cannot touch you.")
	)
	return TRUE

/datum/status_effect/pride_untouchable_ego
	id = "pride_untouchable_ego"
	duration = 8 SECONDS
	alert_type = null
	var/mutable_appearance/shield_overlay

/datum/status_effect/pride_untouchable_ego/on_apply()
	shield_overlay = mutable_appearance('icons/effects/effects.dmi', "shield-grey", ABOVE_MOB_LAYER)
	shield_overlay.color = "#ffd700"
	owner.add_overlay(shield_overlay)
	owner.add_filter("pride_ego_outline", 2, list("type" = "outline", "color" = "#ffd70088", "size" = 1))

	RegisterSignal(owner, COMSIG_ATOM_PRE_BULLET_ACT, PROC_REF(on_bullet_hit))
	return TRUE

/datum/status_effect/pride_untouchable_ego/proc/on_bullet_hit(datum/source, obj/projectile/projectile, def_zone)
	SIGNAL_HANDLER
	if(projectile.firer == owner)
		return NONE

	owner.visible_message(
		span_danger("[projectile] bounces harmlessly off [owner]'s radiant aura!"),
		span_purple("You effortlessly deflect [projectile] with your sheer presence!")
	)
	playsound(get_turf(owner), 'sound/items/weapons/effects/blood_wisp_explode.ogg', 70, TRUE)

	var/new_angle = projectile.firer ? get_angle(owner, projectile.firer) : (projectile.angle + 180)
	var/turf/owner_turf = get_turf(owner)
	var/turf/launch_turf = get_step(owner_turf, angle2dir(new_angle)) || owner_turf

	var/obj/projectile/reflected = new projectile.type(launch_turf)
	reflected.firer = owner
	reflected.starting = launch_turf
	reflected.fire(new_angle)

	qdel(projectile)
	return TRUE

/datum/status_effect/pride_untouchable_ego/on_remove()
	UnregisterSignal(owner, COMSIG_ATOM_PRE_BULLET_ACT)
	if(!QDELETED(owner))
		owner.cut_overlay(shield_overlay)
		owner.remove_filter("pride_ego_outline")
		to_chat(owner, span_warning("Your radiant barrier of pride fades away."))
