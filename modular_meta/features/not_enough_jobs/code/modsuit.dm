/obj/item/mod/control/pre_equipped/medical/secmed
	theme = /datum/mod_theme/secmed
	applied_modules = list(
		/obj/item/mod/module/storage,
		/obj/item/mod/module/flashlight,
		/obj/item/mod/module/health_analyzer,
		/obj/item/mod/module/quick_carry,
		/obj/item/mod/module/tether/rescue,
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
		This one features much more resillient front-plate than the civillian counterpart. It provides great protection any types of damage user might encounter, especially bio-weaponry, laser and ballistic weaponry \
		Nanotrasen rarely issues a full combat medic suite to its Spinward outposts, however it found it's usage when APSD <i> also known as DAP </i> agents were tasked to transfer or watch high value prisoners on Nanotrasen space stations, \
		due to station policies DAP's beloved MK II SWAT-suits and <b> especially ballistic weaponry </b> were disallowed even for security personnel. \
		That's when the surplus MODsuits came in handy. As for the internal competition, although having excellent features and meeting most of the specification for an unknown reason it was rejected, even though \
		many users of this prototype especially <b> liked the rescue hook module that allowed seamless rescue operations of injured personell during combat encounters, \
		allowing user to \"fish-out\" a person from a distant or a dangerous location </b>"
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

// TETHER
//

/obj/item/mod/module/tether/rescue
	var/obj/projectile/tether

/obj/projectile/tether/rescue
	embed_type = /datum/embedding/tether_rescue
	shrapnel_type = /obj/item/tether_anchor
	damage = 0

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

/obj/item/mod/module/tether/rescue/used(mob/activator)
	if(HAS_TRAIT_FROM(mod.wearer, TRAIT_TETHER_ATTACHED, REF(src)))
		balloon_alert(mod.wearer, "already tethered!")
		playsound(src, 'sound/items/weapons/gun/general/dry_fire.ogg', 25, TRUE)
		return FALSE
	return ..()

/obj/item/mod/module/tether/rescue/proc/pre_checks(atom/target)
	if(!(allow_flags & MODULE_ALLOW_INCAPACITATED) && INCAPACITATED_IGNORING(mod.wearer, INCAPABLE_GRAB))
		return FALSE
	mod.wearer.face_atom(target)
	if(!used() || (SEND_SIGNAL(target, COMSIG_ATOM_MOD_MODULE_USED, src) & COMPONENT_INTERRUPT_MODULE_USE))
		return FALSE
	return TRUE

/obj/item/mod/module/tether/rescue/on_select_use(atom/target)
	. = pre_checks(target)
	if(!.)
		return
	tether = new /obj/projectile/tether/rescue(mod.wearer.loc, src)
	tether.aim_projectile(target, mod.wearer)
	tether.firer = mod.wearer
	to_chat(mod.wearer, "yo mama")
	playsound(src, 'sound/items/weapons/batonextend.ogg', 25, TRUE)
	INVOKE_ASYNC(tether, TYPE_PROC_REF(/obj/projectile, fire))
	drain_power(use_energy_cost)
	to_chat(mod.wearer, "reeling up yo mama")
	reel(mod.wearer, target)

/obj/item/mod/module/tether/rescue/get_configuration()
	. = ..()
	.["cut_tethers"] = add_ui_configuration("Cut Tethers", "button", "scissors")

/obj/item/mod/module/tether/rescue/configure_edit(key, value)
	if (key == "cut_tethers")
		SEND_SIGNAL(src, COMSIG_MOD_TETHER_SNAP)

/obj/item/mod/module/tether/rescue/on_deactivation(mob/activator, display_message = TRUE, deleting = FALSE)
	SEND_SIGNAL(src, COMSIG_MOD_TETHER_SNAP)

/obj/item/mod/module/tether/rescue/proc/reel(mob/user, mob/living/carbon/human/currently_hooked)
	var/time = 0.3 SECONDS
	var/user_turf = get_turf(user)
	var/dying_man_turf = get_turf(currently_hooked)
	// if(DOING_INTERACTION_WITH_TARGET(user, currently_hooked))
		//return

	to_chat(user, "hooking up yo mama")

	while(get_dist(user_turf, dying_man_turf) >= 1)
		if(currently_hooked.buckled || currently_hooked.move_resist >= MOVE_FORCE_STRONG)
			SEND_SIGNAL(src, COMSIG_MOD_TETHER_SNAP)
			balloon_alert(user, "[currently_hooked.p_they()] won't budge!")
			break

		if(!do_after(user, time, currently_hooked, timed_action_flags = IGNORE_USER_LOC_CHANGE|IGNORE_TARGET_LOC_CHANGE, extra_checks = CALLBACK(src, PROC_REF(tether_check))))
			to_chat(user, "mama broke me")
			SEND_SIGNAL(src, COMSIG_MOD_TETHER_SNAP)
			break

		playsound(src, /datum/sound_effect/reel, 50, vary = FALSE)
		step_towards(currently_hooked, user_turf)
		to_chat(user, "moving her to me/myself")
		var/mob/living/carbon/human/human_user = user

		if(get_dist(user_turf, dying_man_turf) <= 1)
			to_chat(user, "carried ur mama")
			human_user.fireman_carry(currently_hooked)
			SEND_SIGNAL(src, COMSIG_MOD_TETHER_SNAP)
			break

/obj/item/mod/module/tether/rescue/proc/tether_check()
	return !HAS_TRAIT_FROM(mod.wearer, TRAIT_TETHER_ATTACHED, REF(src))
