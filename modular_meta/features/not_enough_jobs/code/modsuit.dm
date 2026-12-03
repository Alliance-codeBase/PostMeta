/obj/item/mod/control/pre_equipped/medical/secmed
	theme = /datum/mod_theme/secmed
	applied_modules = list(
		/obj/item/mod/module/storage,
		/obj/item/mod/module/flashlight,
		/obj/item/mod/module/health_analyzer,
		/obj/item/mod/module/quick_carry,
	)


/datum/mod_theme/secmed
	name = "secmed"
	desc = "A lightweight suit by DeForest Medical Corporation, allows for easier movement."
	extended_desc = "A originally lightweight suit produced by the DeForest Medical Corporation, based off the work of \
		Nakamura Engineering. Previois version was suited for civillian usage only, \
		providing basic protection from pathogens, toxic-gasses, acid, and no ballistic protection whatsoever. \
		This version was heavily-modified, once-again, by DeForest Medical. During a design competition several engineering teams submitted prototypes, leaving this prototype in surplus. \
		The winning design entered production as the Rescue MOD-suit, nowadays used by Nanotrasen Emergency Response Teams. \
		This one features much more resillient front-plate than the civillian counterpat. It provides great protection any types of damage user might encounter, especially bio-weaponry, laser and ballistic weaponry \
		Nanotrasen rarely issues a full combat medic suite to its Spinward outposts, however it found it's usage when APSD <i> also known as DAP </i> agents were tasked to transfer or watch high value prisoners on Nanotrasen space stations, \
		due to station policies DAP's beloved MK II SWAT-suits and <b> especially ballistic weaponry </b> were disallowed even for security personnel. \
		That's when the surplus MODsuits came in handy. As per the internal competition, although having excellent features and meeting most of the specification for an unknown reason it was rejected, even though \
		many users of this prototype especially <b> liked the rescue hook module that allowed seamless rescue operations of injured personell during combat encounters, \
		allowing user to \"fish-out\" a person from a distant or a dangerous location </b>"
	default_skin = "medical"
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
	inbuilt_modules = list(/obj/item/mod/module/rescue_hook)

/obj/item/mod/module/rescue_hook
	removable = FALSE
	complexity = 0

/obj/item/mod/module/rescue_hook/on_activation(mob/activator)
	return

/obj/item/mod/module/rescue_hook/on_select_use(atom/target)

/obj/item/mod/module/rescue_hook/

/obj/item/mod/module/rescue_hook/used(mob/activator)





// TETHER
//
/obj/item/mod/module/tether/used()
	if(HAS_TRAIT_FROM(mod.wearer, TRAIT_TETHER_ATTACHED, REF(src)))
		balloon_alert(mod.wearer, "already tethered!")
		playsound(src, 'sound/items/weapons/gun/general/dry_fire.ogg', 25, TRUE)
		return FALSE
	return ..()

/obj/item/mod/module/tether/on_select_use(atom/target)
	. = ..()
	if(!.)
		return
	var/obj/projectile/tether = new /obj/projectile/tether(mod.wearer.loc, src)
	tether.aim_projectile(target, mod.wearer)
	tether.firer = mod.wearer
	playsound(src, 'sound/items/weapons/batonextend.ogg', 25, TRUE)
	INVOKE_ASYNC(tether, TYPE_PROC_REF(/obj/projectile, fire))
	drain_power(use_energy_cost)

/obj/item/mod/module/tether/get_configuration()
	. = ..()
	.["cut_tethers"] = add_ui_configuration("Cut Tethers", "button", "scissors")

/obj/item/mod/module/tether/configure_edit(key, value)
	if (key == "cut_tethers")
		SEND_SIGNAL(src, COMSIG_MOD_TETHER_SNAP)

/obj/item/mod/module/tether/on_deactivation(mob/activator, display_message = TRUE, deleting = FALSE)
	SEND_SIGNAL(src, COMSIG_MOD_TETHER_SNAP)
