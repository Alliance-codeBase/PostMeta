/datum/action/cooldown/spell/conjure/summon_greedslots
	name = "Summon Slotmachine"
	desc = "Summon forth a temporary slot machine of greed, allowing you to offer patrons a deadly game where the price is their life (and some money if you'd like) and the possible prize is a one use die of fate."
	button_icon = 'modular_meta/features/antagonists/icons/actions_minor_antag.dmi'
	button_icon_state = "slots"
	background_icon_state = "bg_demon"
	overlay_icon_state = "bg_demon_border"

	invocation = "Just one game?"
	invocation_type = INVOCATION_WHISPER
	check_flags = AB_CHECK_CONSCIOUS|AB_CHECK_HANDS_BLOCKED
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC

	cooldown_time = 180 SECONDS
	summon_lifespan = 1 MINUTES
	summon_radius = 0 //spawns on top of us
	summon_type = list(/obj/structure/cursed_slot_machine/betterchance)

//cursed slot machine betterchance
/obj/structure/cursed_slot_machine/betterchance
	win_prob = 10

/datum/action/cooldown/spell/conjure/cursed_item //conjure a random unique cursed item, which can impart various benefits, but always at a cost...
	name = "Summon Cursed Item"
	desc = "Manifest a random cursed object from hell beneath you. They have powerful applications, though often times with unintended consequences. Perfect for selling, or even using yourself if in a bind. Be aware, many of their effects can harm you too if used."
	button_icon = 'modular_meta/features/antagonists/icons/actions_minor_antag.dmi'
	button_icon_state = "moneybag"
	background_icon_state = "bg_demon"
	overlay_icon_state = "bg_demon_border"

	invocation = "Power beyond measure"
	invocation_type = INVOCATION_WHISPER
	check_flags = AB_CHECK_CONSCIOUS|AB_CHECK_HANDS_BLOCKED
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC

	cooldown_time = 180 SECONDS //no farming a bunch of items
	summon_type = list(
		/obj/item/katana/greedcursed,
		/obj/item/reagent_containers/applicator/pill/greedcursed,
		/obj/item/book_of_babel/greedcursed,
		/obj/item/greedcursed_bottle
	)

/datum/action/cooldown/spell/conjure/cursed_item/post_summon(atom/summoned_object)
	. = ..()
	if(isitem(summoned_object) && isliving(owner))
		var/mob/living/caster = owner
		caster.put_in_hands(summoned_object)

/obj/item/katana/greedcursed //quite a bit weaker katana (zero), like sanabi dlc, still deals good damage, but also siphons part of your health every hit.
	name = "gilded cursed katana"
	desc = "A razor-sharp blade inlaid with shifting gold. It hungers for the blood of those unworthy to wield it."
	icon = 'modular_meta/features/antagonists/icons/sinful_demon/items.dmi'
	icon_state = "katana"
	force = 24
	block_chance = 10
	armour_penetration = 15
	sharpness = SHARP_EDGED

/obj/item/katana/greedcursed/attack(mob/target, mob/living/carbon/human/user)
	if(user.mind?.has_antag_datum(/datum/antagonist/sinfuldemon))
		user.adjust_stamina_loss(-10)
		return ..()

	to_chat(user, span_userdanger("[src] bites deeply into your palms, drinking your greed!"))
	user.apply_damage(12, BRUTE, pick(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM))
	user.blood_volume = max(0, user.blood_volume - 25)
	return ..()

/obj/item/reagent_containers/applicator/pill/greedcursed //has a good amount of healing chems, you just have to deal with being set on fire first
	name = "brimstone pill"
	desc = "It smells strongly of sulphur and gold. Only a creature of hell could stomach this safely."
	volume = 25
	list_reagents = list(/datum/reagent/hellwater = 15, /datum/reagent/toxin/mutagen = 10)
	icon_state = "pill21"

/obj/item/reagent_containers/applicator/pill/greedcursed/on_consumption(mob/living/consumer, mob/living/feeder)
	if(consumer.mind?.has_antag_datum(/datum/antagonist/sinfuldemon))
		consumer.reagents.remove_reagent(/datum/reagent/hellwater, 15)
		consumer.reagents.remove_reagent(/datum/reagent/toxin/mutagen, 10)
		consumer.heal_overall_damage(40, 40)
		to_chat(consumer, span_purple("The hellfire within the pill soothes your demonic flesh!"))
		return
	return ..()

/obj/item/book_of_babel/greedcursed
	desc = "An ancient tome written in countless tongues. Reading it grants forbidden knowledge at a crippling cost to mortal souls."

/obj/item/book_of_babel/greedcursed/attack_self(mob/living/carbon/human/user)
	if(!istype(user) || !user.can_read(src))
		return FALSE

	user.grant_all_languages()
	var/datum/antagonist/sinfuldemon/demon = user.mind?.has_antag_datum(/datum/antagonist/sinfuldemon)
	if(demon)
		to_chat(user, span_purple("You absorb the forbidden knowledge effortlessly, gaining 50 Sin Points!"))
		SEND_SIGNAL(demon, "demon_give_points", 50)
	else
		to_chat(user, span_userdanger("The pages sear your mind and drain your very life force as they turn to ash!"))
		user.maxHealth = max(30, user.maxHealth - 35)
		user.adjust_organ_loss(ORGAN_SLOT_BRAIN, 30)
		user.adjust_eye_blur(15)

	new /obj/effect/decal/cleanable/ash(get_turf(user))
	qdel(src)
	return TRUE

/obj/item/greedcursed_bottle //recovers a portion of your max health, at the cost of being cursed into a shadowsanabies
	name = "vial of gilded ichor"
	desc = "Thick, dark blood flecked with gold. Restores a demon's vitality, but curses mortals who dare drink it."
	icon = 'icons/obj/antags/eldritch.dmi'
	icon_state = "phylactery_1"

/obj/item/greedcursed_bottle/attack_self(mob/living/carbon/human/user)
	if(!istype(user))
		return

	playsound(user.loc, 'sound/items/drink.ogg', 50, TRUE)
	if(user.mind?.has_antag_datum(/datum/antagonist/sinfuldemon))
		user.maxHealth = max(user.maxHealth, initial(user.maxHealth))
		user.revive()
		to_chat(user, span_purple("The gilded ichor restores your infernal vigor!"))
	else
		to_chat(user, span_userdanger("Your greed twists your body! Your flesh burns into fragile shadow!"))
		user.set_species(/datum/species/shadow)
		user.maxHealth = max(40, user.maxHealth - 15)

	qdel(src)

#define TRAIT_MIDAS_GOLD "midas_gold"

/datum/action/cooldown/spell/touch/midas_touch
	name = "Midas Touch"
	desc = "Charge your hand with golden greed to transmute your target into solid gold."
	button_icon = 'modular_meta/features/antagonists/icons/actions_minor_antag.dmi'
	button_icon_state = "midas"
	background_icon_state = "bg_demon"
	overlay_icon_state = "bg_demon_border"

	invocation = "MI'DAS"
	invocation_type = INVOCATION_SHOUT

	cooldown_time = 50 SECONDS
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC

	hand_path = /obj/item/melee/touch_attack/midas_touch

/obj/item/melee/touch_attack/midas_touch
	name = "\improper Midas Grasp"
	desc = "Everything you touch turns to cold, heavy gold."
	color = COLOR_GOLD
	icon_state = "greyscale"

/datum/action/cooldown/spell/touch/midas_touch/cast_on_hand_hit(obj/item/melee/touch_attack/hand, mob/living/victim, mob/living/carbon/caster)
	if(victim == caster)
		return FALSE

	if(victim.can_block_magic())
		to_chat(caster, span_warning("[victim] resists your golden curse!"))
		return TRUE

	var/turf/target_turf = get_turf(victim)

	playsound(target_turf, 'sound/effects/magic/fleshtostone.ogg', 85, TRUE)
	victim.visible_message(
		span_userdanger("[caster]'s golden touch petrifies [victim], turning them into a gleaming statue of solid gold!"),
		span_userdanger("Cold, heavy gold spreads across your skin, freezing you into a statue!")
	)

	var/obj/structure/statue/gold/midas/statue = new(target_turf)
	statue.appearance = victim.appearance
	statue.name = "golden statue of [victim.name]"
	statue.desc = "A lifelike statue of [victim.name] cast in gleaming, solid gold. It seems to faintly tremble."
	statue.dir = victim.dir
	statue.anchored = TRUE
	statue.add_atom_colour(COLOR_GOLD, FIXED_COLOUR_PRIORITY)

	victim.forceMove(statue)

	addtimer(CALLBACK(src, PROC_REF(release_golden_statue), statue), 8 SECONDS)
	return TRUE

/datum/action/cooldown/spell/touch/midas_touch/proc/revert_golden_item(obj/item/target_item, list/old_materials, old_mat_flags, old_w_class, old_slowdown)
	if(QDELETED(target_item))
		return
	target_item.material_flags = old_mat_flags
	target_item.set_custom_materials(old_materials)
	REMOVE_TRAIT(target_item, TRAIT_MIDAS_GOLD, type)
	target_item.w_class = old_w_class
	target_item.slowdown = old_slowdown
	target_item.visible_message(span_notice("The golden sheen fades from [target_item], restoring it to normal."))

/datum/action/cooldown/spell/touch/midas_touch/proc/release_golden_statue(obj/structure/statue/gold/statue)
	if(QDELETED(statue))
		return
	playsound(statue, 'sound/effects/glass/glassbr1.ogg', 65, TRUE)
	qdel(statue)

/obj/structure/statue/gold/midas

/obj/structure/statue/gold/midas/Destroy()
	var/turf/release_turf = get_turf(src)
	if(release_turf)
		for(var/mob/living/victim in src)
			victim.forceMove(release_turf)
			to_chat(victim, span_warning("The golden curse cracks and shatters, freeing you!"))
	return ..()

#undef TRAIT_MIDAS_GOLD
