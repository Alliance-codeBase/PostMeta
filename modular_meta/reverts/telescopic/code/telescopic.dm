/obj/item/melee/baton/telescopic
	knockdown_time = 3.5 SECONDS // actually paralyze time
	stamina_damage = 45

// keeping removed codeblocks for easy reference on what were changed, without having to look through diff
/obj/item/melee/baton/telescopic/baton_effect(mob/living/target, mob/living/user, stun_override, clumsy)
	var/trait_check = HAS_TRAIT(target, TRAIT_BATON_RESISTANCE)
	if(iscyborg(target))
		if(!affect_cyborg)
			return FALSE
		target.flash_act(affect_silicon = TRUE)
		target.Paralyze((isnull(stun_override) ? stun_time_cyborg : stun_override) * (trait_check ? 0.1 : 1))
		additional_effects_cyborg(target, user)
	else
		if(ishuman(target))
			var/mob/living/carbon/human/human_target = target
			if(prob(force_say_chance))
				human_target.force_say()
		var/armour_block = target.run_armor_check(BODY_ZONE_CHEST, armour_type_against_stun, null, null, stun_armour_penetration)
		target.apply_damage(stamina_damage, STAMINA, blocked = armour_block)
		if(!trait_check)
		//	target.Knockdown((isnull(stun_override) ? knockdown_time : stun_override))
			target.Paralyze((isnull(stun_override) ? 3 SECONDS : stun_override))
		additional_effects_non_cyborg(target, user)
	SEND_SIGNAL(target, COMSIG_MOB_BATONED, user, src)
	return TRUE


/obj/item/melee/baton/telescopic/contractor_baton
	knockdown_time = /obj/item/melee/baton::knockdown_time
	stamina_damage = /obj/item/melee/baton::stamina_damage

// keeping the original code for contractor baton as it is a subtype of telescopic baton; we don't need that buffed in any way
/obj/item/melee/baton/telescopic/contractor_baton/baton_effect(mob/living/target, mob/living/user, stun_override, clumsy)
	var/trait_check = HAS_TRAIT(target, TRAIT_BATON_RESISTANCE)
	if(iscyborg(target))
		if(!affect_cyborg)
			return FALSE
		target.flash_act(affect_silicon = TRUE)
		target.Paralyze((isnull(stun_override) ? stun_time_cyborg : stun_override) * (trait_check ? 0.1 : 1))
		additional_effects_cyborg(target, user)
	else
		if(ishuman(target))
			var/mob/living/carbon/human/human_target = target
			if(prob(force_say_chance))
				human_target.force_say()
		var/armour_block = target.run_armor_check(BODY_ZONE_CHEST, armour_type_against_stun, null, null, stun_armour_penetration)
		target.apply_damage(stamina_damage, STAMINA, blocked = armour_block)
		if(!trait_check)
			target.Knockdown((isnull(stun_override) ? knockdown_time : stun_override))
		additional_effects_non_cyborg(target, user)
	SEND_SIGNAL(target, COMSIG_MOB_BATONED, user, src)
	return TRUE
