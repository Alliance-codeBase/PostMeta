/datum/storage/security_belt/judo
	max_slots = 3
	open_sound = 'sound/items/handling/holster_open.ogg'
	open_sound_vary = TRUE
	rustle_sound = null

/obj/item/storage/belt/security/judo
	name = "corporate judo belt"
	desc = "A disciplined path of shitcurity."

	icon = 'modular_meta/features/martials/code/judo/icons/judo_icon.dmi'
	icon_state = "judo"

	worn_icon = 'modular_meta/features/martials/code/judo/icons/judo.dmi'
	worn_icon_state = "judo"

	lefthand_file = 'modular_meta/features/martials/code/judo/icons/judo_inhand_left.dmi'
	righthand_file = 'modular_meta/features/martials/code/judo/icons/judo_inhand_right.dmi'
	inhand_icon_state = "judo"
	content_overlays = FALSE
	storage_type = /datum/storage/security_belt/judo

/obj/item/storage/belt/security/judo/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/martial_art_giver, /datum/martial_art/judo)
