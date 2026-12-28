/datum/action/cooldown/spell/touch/envy
	name = "Vanity Steal"
	desc = "Engulfs your arm in a jealous might, allowing you to steal the look of the first human-like struck with it. Note, the form change is not reversible."
	button_icon = 'icons/mob/actions/actions_minor_antag.dmi'
	button_icon_state = "separate"
	background_icon_state = "bg_demon"
	overlay_icon_state = "bg_demon_border"

	invocation = "I'M BETTER THAN YOU!!"
	invocation_type = INVOCATION_SHOUT

	cooldown_time = 15 SECONDS
	spell_requirements = SPELL_REQUIRES_HUMAN

	hand_path = /obj/item/melee/touch_attack/envy
	///The SANABI acess we store
	var/list/stored_access

/datum/action/cooldown/spell/touch/envy/Grant(mob/living/caster)
	. = ..()
	RegisterSignal(PROC_REF(envy_access), src)

/datum/action/cooldown/spell/touch/envy/Remove(mob/living/caster)
	UnregisterSignal(src)
	return ..()

/datum/action/cooldown/spell/touch/envy/proc/envy_access(datum/source, obj/access_checker)
	return access_checker.check_access_list(stored_access)

/datum/action/cooldown/spell/touch/envy/is_valid_target(atom/cast_on)
	return ishuman(cast_on)

/datum/action/cooldown/spell/touch/envy/cast_on_hand_hit(obj/item/melee/touch_attack/hand, mob/living/carbon/human/target, mob/living/carbon/human/caster)
	if(!istype(target))
		return FALSE
	if(target.can_block_magic())
		to_chat(caster, span_warning("[target] resists your unholy jealousy!"))
		to_chat(target, span_warning("A creeping feeling of jealousy dances around your mind before being suddenly dispelled."))
		return FALSE
	playsound(caster, 'sound/effects/magic/demon_attack1.ogg', 75, TRUE)

	if(caster.real_name == target.dna.real_name)
		caster.balloon_alert(caster, "you are already [target]!")
		return FALSE

	var/obj/item/card/id/ID = target.get_idcard()
	stored_access = LAZYCOPY(ID?.access)
	caster.fully_replace_character_name(caster.real_name, target.dna.real_name)
	target.dna.copy_dna(caster.dna, COPY_DNA_SE|COPY_DNA_SPECIES)
	caster.updateappearance(mutcolor_update=1)
	caster.domutcheck()
	caster.visible_message(
	span_warning("[caster]'s appearance shifts into [target]'s!"), \
	span_boldannounce("[target.p_they(TRUE)] think[target.p_s()] [target.p_theyre()] \
				<i>sooo</i> much better than you. Not anymore, [target.p_they()] won't.")
	)

	return TRUE

/obj/item/melee/touch_attack/envy
	name = "Envious Hand"
	desc = "A writhing, burning aura of jealousy, ready to be unleashed."
	icon_state = "flagellation"

/datum/action/cooldown/spell/pointed/shadow_mimic
	name = "Shadow Mimic"
	desc = "Create an illusory clone that runs toward the targeted location while granting you brief invisibility."
	button_icon = 'icons/mob/actions/actions_minor_antag.dmi'
	button_icon_state = "ninja_cloak"
	background_icon_state = "bg_demon"
	overlay_icon_state = "bg_demon_border"

	invocation = "in'visib'ilis"
	invocation_type = INVOCATION_WHISPER

	cooldown_time = 50 SECONDS
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC

	cast_range = 6
	ranged_mousepointer = 'icons/effects/mouse_pointers/cult_target.dmi'

/datum/action/cooldown/spell/pointed/shadow_mimic/can_cast_spell(feedback = TRUE)
	. = ..()
	if(!.)
		return FALSE
	if(!isliving(owner))
		return FALSE
	return TRUE

/datum/action/cooldown/spell/pointed/shadow_mimic/cast(atom/cast_on)
	. = ..()
	var/mob/living/caster = owner
	var/turf/target_turf = get_turf(cast_on)
	if(!target_turf)
		return FALSE

	var/mob/living/basic/illusion/decoy = new(get_turf(caster))
	decoy.full_setup(caster, target_mob = null, faction_override = list(FACTION_HELL), life = 5 SECONDS, hp = 1, damage = 0, replicate = 0)
	walk_to(decoy, target_turf, 0, 2)

	new /obj/effect/temp_visual/dir_setting/ninja/shadow(get_turf(caster), caster.dir)
	playsound(get_turf(caster), 'sound/effects/magic/smoke.ogg', 50, TRUE)

	caster.apply_status_effect(/datum/status_effect/envy_shadow_cloak)
	return TRUE

/datum/status_effect/envy_shadow_cloak
	id = "envy_shadow_cloak"
	duration = 4 SECONDS
	alert_type = null
	var/old_alpha

/datum/status_effect/envy_shadow_cloak/on_apply()
	old_alpha = owner.alpha
	animate(owner, alpha = 15, time = 0.2 SECONDS)
	RegisterSignal(owner, COMSIG_ATOM_ATTACK_HAND, PROC_REF(break_cloak))
	RegisterSignal(owner, COMSIG_MOB_ITEM_ATTACK, PROC_REF(break_cloak))
	return TRUE

/datum/status_effect/envy_shadow_cloak/proc/break_cloak()
	SIGNAL_HANDLER
	qdel(src)

/datum/status_effect/envy_shadow_cloak/on_remove()
	UnregisterSignal(owner, list(COMSIG_ATOM_ATTACK_HAND, COMSIG_MOB_ITEM_ATTACK))
	if(!QDELETED(owner))
		animate(owner, alpha = old_alpha || 255, time = 0.2 SECONDS)
