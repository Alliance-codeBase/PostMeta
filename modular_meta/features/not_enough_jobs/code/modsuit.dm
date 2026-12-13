#define COMSIG_ANCHOR_QDEL "mod_anchor_qdel"

/obj/item/mod/control/pre_equipped/medical/secmed
	theme = /datum/mod_theme/secmed
	applied_modules = list(
		/obj/item/mod/module/storage,
		/obj/item/mod/module/flashlight,
		/obj/item/mod/module/health_analyzer,
		/obj/item/mod/module/quick_carry/advanced,
		/obj/item/mod/module/criminalcapture,
	)

/obj/item/clothing/head/mod/secmed
	icon = 'modular_meta/features/not_enough_jobs/icons/modsuit.dmi'
	worn_icon = 'modular_meta/features/not_enough_jobs/icons/modsuit_worn.dmi'
	icon_state = "salvation-helmet"
	base_icon_state = "helmet"

/obj/item/clothing/suit/mod/secmed
	icon = 'modular_meta/features/not_enough_jobs/icons/modsuit.dmi'
	worn_icon = 'modular_meta/features/not_enough_jobs/icons/modsuit_worn.dmi'
	icon_state = "salvation-chestplate"
	base_icon_state = "chestplate"

/obj/item/clothing/gloves/mod/secmed
	icon = 'modular_meta/features/not_enough_jobs/icons/modsuit.dmi'
	worn_icon = 'modular_meta/features/not_enough_jobs/icons/modsuit_worn.dmi'
	icon_state = "salvation-gauntlets"
	base_icon_state = "gauntlets"

/obj/item/clothing/shoes/mod/secmed
	icon = 'modular_meta/features/not_enough_jobs/icons/modsuit.dmi'
	worn_icon = 'modular_meta/features/not_enough_jobs/icons/modsuit_worn.dmi'
	icon_state = "salvation-boots"
	base_icon_state = "boots"

/datum/mod_theme/secmed
	name = "secmed"
	desc = "A lightweight suit by DeForest Medical Corporation, allows for easier movement."
	extended_desc = "A originally lightweight suit produced by the DeForest Medical Corporation, based off the work of \
		Nakamura Engineering. Previois version was suited for civillian usage only, \
		providing basic protection from pathogens, toxic-gasses, acid, and no ballistic protection whatsoever. \
		This version was heavily-modified, once-again, by DeForest Medical. During a design competition several engineering teams submitted prototypes, leaving this prototype in surplus. \
		The winning design entered production as the Rescue MOD-suit, nowadays used by Nanotrasen Emergency Response Teams. \
		This one features much more resillient front-plate than the civillian counterpart. It provides great protection any types of damage user might encounter, especially bio-weaponry, laser and ballistic weaponry"

	default_skin = "salvation"
	armor_type = /datum/armor/mod_theme_security
	charge_drain = DEFAULT_CHARGE_DRAIN * 1.5
	slowdown_deployed = 0.5
	allowed_suit_storage = list(
		/obj/item/crowbar/power/paramedic,
		/obj/item/defibrillator/compact,
		/obj/item/healthanalyzer,
		/obj/item/reagent_containers/applicator,
		/obj/item/reagent_containers/cup/beaker,
		/obj/item/reagent_containers/cup/bottle,
		/obj/item/reagent_containers/cup/tube,
		/obj/item/reagent_containers/dropper,
		/obj/item/reagent_containers/hypospray,
		/obj/item/reagent_containers/hypospray/brig_physician,
		/obj/item/reagent_containers/syringe,
		/obj/item/sensor_device,
		/obj/item/stack/medical,
		/obj/item/storage/bag/bio,
		/obj/item/storage/bag/chemistry,
		/obj/item/storage/pill_bottle,
		/obj/item/reagent_containers/spray/pepper,
		/obj/item/restraints/handcuffs,
		/obj/item/assembly/flash,
		/obj/item/melee/baton,
	)
	inbuilt_modules = list(/obj/item/mod/module/tether/rescue)
	variants = list(
		"salvation" = list(
			MOD_ICON_OVERRIDE = 'modular_meta/features/not_enough_jobs/icons/modsuit.dmi',
			MOD_WORN_ICON_OVERRIDE = 'modular_meta/features/not_enough_jobs/icons/modsuit_worn.dmi',
			/obj/item/clothing/head/mod/secmed = list(
				UNSEALED_LAYER = NECK_LAYER,
				UNSEALED_CLOTHING = SNUG_FIT,
				SEALED_CLOTHING = THICKMATERIAL|STOPSPRESSUREDAMAGE|BLOCK_GAS_SMOKE_EFFECT|HEADINTERNALS,
				UNSEALED_INVISIBILITY = HIDEFACIALHAIR,
				SEALED_INVISIBILITY = HIDEMASK|HIDEEARS|HIDEEYES|HIDEFACE|HIDEHAIR|HIDESNOUT,
				SEALED_COVER = HEADCOVERSMOUTH|HEADCOVERSEYES|PEPPERPROOF,
				UNSEALED_MESSAGE = HELMET_UNSEAL_MESSAGE,
				SEALED_MESSAGE = HELMET_SEAL_MESSAGE,
			),
			/obj/item/clothing/suit/mod/secmed = list(
				UNSEALED_CLOTHING = THICKMATERIAL,
				SEALED_CLOTHING = STOPSPRESSUREDAMAGE,
				SEALED_INVISIBILITY = HIDEJUMPSUIT,
				UNSEALED_MESSAGE = CHESTPLATE_UNSEAL_MESSAGE,
				SEALED_MESSAGE = CHESTPLATE_SEAL_MESSAGE,
			),
			/obj/item/clothing/gloves/mod/secmed = list(
				UNSEALED_CLOTHING = THICKMATERIAL,
				SEALED_CLOTHING = STOPSPRESSUREDAMAGE,
				UNSEALED_MESSAGE = GAUNTLET_UNSEAL_MESSAGE,
				SEALED_MESSAGE = GAUNTLET_SEAL_MESSAGE,
			),
			/obj/item/clothing/shoes/mod/secmed = list(
				UNSEALED_CLOTHING = THICKMATERIAL,
				SEALED_CLOTHING = STOPSPRESSUREDAMAGE,
				UNSEALED_MESSAGE = BOOT_UNSEAL_MESSAGE,
				SEALED_MESSAGE = BOOT_SEAL_MESSAGE,
			),
		),
	)

/obj/item/mod/module/tether/rescue
	name = "\improper MOD emergency rescue-hook module"
	desc = "A Deforest custom-built rescue-hook powered by a winch capable of hauling the target towards the user. \
	special built-in safety mechanism disallows usage of rescue-hook on standing targets as it may cause severe or beyond-repair damage to the spine"
	var/obj/projectile/tether
	removable = FALSE

/obj/projectile/tether/rescue
	embed_type = /datum/embedding/tether_rescue
	shrapnel_type = /obj/item/tether_anchor
	damage = 0

/obj/projectile/tether/rescue/on_embedded(datum/source, obj/item/payload, atom/hit)
	if(QDELETED(firer) || QDELETED(parent_module) || HAS_TRAIT_FROM(hit, TRAIT_TETHER_ATTACHED, REF(parent_module)))
		qdel(payload)
		return

	firer.AddComponent(/datum/component/tether/rescue, hit, 7, "MODtether", payload, parent_module = parent_module, tether_trait_source = REF(parent_module))

// this overwrite of original tether's snap proc, which should help us properly delete that nasty anchor
/datum/component/tether/rescue/snap()
	var/atom/atom_target = parent
	atom_target.visible_message(span_warning("[atom_target]'s [tether_name] snaps!"), span_userdanger("Your [tether_name] snaps!"), span_hear("You hear a cable snapping."))
	playsound(atom_target, 'sound/effects/snap.ogg', 50, TRUE)

	var/obj/item/tether_anchor/anchor = embed_target
	if(!QDELETED(anchor))
		UnregisterSignal(anchor, list(COMSIG_ITEM_UNEMBEDDED, COMSIG_QDELETING))
		qdel(anchor)
	qdel(src)

/datum/component/tether/rescue/UnregisterFromParent()
	var/obj/item/tether_anchor/anchor = embed_target
	. = ..()

	if(!QDELETED(anchor))
		QDEL_IN(anchor, 0)

/datum/component/tether/rescue/on_embedded_removed(atom/source, mob/living/victim)
	qdel(src)

/datum/embedding/tether_rescue
	embed_chance = 100
	fall_chance = 0
	pain_chance = 0
	pain_mult = 0
	impact_pain_mult = 0
	remove_pain_mult = 0
	jostle_chance = 0
	jostle_pain_mult = 0
	pain_stam_pct = 0

/obj/item/mod/module/tether/rescue/on_select_use(atom/target)
	. = call(src, /obj/item/mod/module/proc/on_select_use)(target) // lol
	if(!.)
		return

	if(!ishuman(target))
		return

	var/mob/living/carbon/human/human_target = target

	if(!human_target.body_position == LYING_DOWN)
		balloon_alert(mod.wearer, "[human_target] must be lying down")
		return

	tether = new /obj/projectile/tether/rescue(mod.wearer.loc, src)
	tether.aim_projectile(human_target, mod.wearer)
	tether.firer = mod.wearer
	playsound(src, 'sound/items/weapons/batonextend.ogg', 25, TRUE)
	INVOKE_ASYNC(tether, TYPE_PROC_REF(/obj/projectile, fire))
	drain_power(use_energy_cost)
	// this is required, because we need to projectile to hit and embed in the target, only then pull it
	addtimer(CALLBACK(src, PROC_REF(reel), mod.wearer, target), 1.7 SECONDS)

/obj/item/mod/module/tether/rescue/on_deactivation(mob/activator, display_message = TRUE, deleting = FALSE)
	SEND_SIGNAL(src, COMSIG_MOD_TETHER_SNAP)

/obj/item/mod/module/tether/rescue/proc/reel(mob/user, mob/living/carbon/human/currently_hooked)
	if(QDELETED(user) || QDELETED(currently_hooked))
		return
	if(!HAS_TRAIT_FROM(user, TRAIT_TETHER_ATTACHED, REF(src)) || !HAS_TRAIT_FROM(currently_hooked, TRAIT_TETHER_ATTACHED, REF(src)))
		SEND_SIGNAL(src, COMSIG_MOD_TETHER_SNAP)
		return

	var/time = 0.3 SECONDS
	log_combat(user, currently_hooked, "used mod-suit rescue-tether", src)
	user.visible_message(
		span_notice("[user] starts reeling in [currently_hooked] with their rescue hook."),
		span_notice("You start reeling in [currently_hooked] with your rescue hook."),
	)
	while(get_dist(get_turf(user), get_turf(currently_hooked)) >= 1)

		if(QDELETED(user) || QDELETED(currently_hooked))
			return

		// this prevents runtime if rescue-hook for some reason isn't on the target yet (e.g wizard time stop)
		if(!HAS_TRAIT_FROM(user, TRAIT_TETHER_ATTACHED, REF(src)) || !HAS_TRAIT_FROM(currently_hooked, TRAIT_TETHER_ATTACHED, REF(src)))
			SEND_SIGNAL(src, COMSIG_MOD_TETHER_SNAP)
			return

		if(!currently_hooked.body_position == LYING_DOWN)
			balloon_alert(user, "[LOWER_TEXT(currently_hooked.name)] must be lying down")
			SEND_SIGNAL(src, COMSIG_MOD_TETHER_SNAP)
			return

		var/turf/user_turf = get_turf(user)
		var/turf/target_turf = get_turf(currently_hooked)
		// i'm definetly not writing code to pull people up/down through z-levels
		if(!user_turf || !target_turf || user_turf.z != target_turf.z)
			balloon_alert(user, "tether snaps suddenly!")
			SEND_SIGNAL(src, COMSIG_MOD_TETHER_SNAP)
			return

		if(currently_hooked.buckled || currently_hooked.move_resist >= MOVE_FORCE_STRONG)
			SEND_SIGNAL(src, COMSIG_MOD_TETHER_SNAP)
			balloon_alert(user, "[currently_hooked.p_they()] won't budge!")
			return

		if(!do_after(user, time, currently_hooked, timed_action_flags = IGNORE_USER_LOC_CHANGE|IGNORE_TARGET_LOC_CHANGE))
			balloon_alert(user, "tether snaps suddenly!")
			SEND_SIGNAL(src, COMSIG_MOD_TETHER_SNAP)
			return
		if(QDELETED(src) || QDELETED(user) || QDELETED(currently_hooked) || !HAS_TRAIT_FROM(currently_hooked, TRAIT_TETHER_ATTACHED, REF(src)))
			return

		playsound(src, /datum/sound_effect/reel, 50, vary = FALSE)
		step_towards(currently_hooked, get_turf(user))
		drain_power(use_energy_cost)

		if(get_dist(get_turf(user), get_turf(currently_hooked)) <= 1)
			break

	var/mob/living/carbon/human/human_user = user
	human_user.fireman_carry(currently_hooked)
	SEND_SIGNAL(src, COMSIG_MOD_TETHER_SNAP)
	var/datum/reagent/medicine/omnizine/omnizine = /datum/reagent/medicine/omnizine
	var/datum/reagents/blood = currently_hooked?.reagents
	if(blood && blood.get_reagent_amount(omnizine) + 5 < omnizine.overdose_threshold)
		blood.add_reagent(omnizine, 5)
	drain_power(use_energy_cost * 4)
	return

/obj/item/choice_beacon/space_suit/brigphys
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/choice_beacon/space_suit/brigphys/generate_display_names()
	var/static/list/suits
	if(!suits)
		suits = list()
		var/list/possible_suits = list(
			/obj/item/mod/control/pre_equipped/medical/secmed,
		)
		for(var/obj/item/suit as anything in possible_suits)
			suits[initial(suit.name)] = suit
	return suits
