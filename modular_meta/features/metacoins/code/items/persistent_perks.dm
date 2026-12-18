#define GHOST_FORM_LISTING_ID(form) "ghost_form_[form]"

/// extra character slots bought one at a time, every purchase is its own row
/datum/metacoinshop/listing/persistent/character_slot
	id = "character_slot"
	name = "Character slot"
	desc = "One more character slot. For when the clown, the captain and the lizard chef are just not enough personalities."
	price = 1500
	icon = 'icons/obj/card.dmi'
	icon_state = "card_grey"
	has_settings = FALSE
	/// how many slots can be bought on top of the default ones
	// six spare lives, after that see the psychologist
	var/max_bought_slots = 6

/// returns how many slots the player owning owned_items has bought
/datum/metacoinshop/listing/persistent/character_slot/proc/bought_slots(list/owned_items)
	var/bought = 0
	for(var/slot_index in 1 to max_bought_slots)
		if("[id]_[slot_index]" in owned_items)
			bought++
	return bought

/datum/metacoinshop/listing/persistent/character_slot/is_owned(target_ckey, list/owned_items)
	return bought_slots(owned_items) >= max_bought_slots

/datum/metacoinshop/listing/persistent/character_slot/purchase_row_id(list/owned_items)
	return "[id]_[bought_slots(owned_items) + 1]"

/datum/metacoinshop/listing/persistent/character_slot/on_bought(datum/metacoin_shop_controller/shop, target_ckey, mob/player_mob, client/player_client, balance_after, role_id = null)
	// one more face for the crew to forget
	player_client.prefs.max_save_slots++
	player_client.prefs.tainted_character_profiles = TRUE
	return TRUE

/// a single ghost form
/datum/metacoinshop/listing/persistent/ghost_form
	price = 2000
	icon = 'icons/mob/simple/mob.dmi'
	has_settings = FALSE
	/// forms that cost more than the base price
	// the afterlife has a premium tier
	var/static/list/form_prices = list(
		"ghost_blazeit" = 5000,
		"ghost_camo" = 5000,
		"ghost_fire" = 5000,
		"ghost_funkypurp" = 5000,
		"ghost_mellow" = 5000,
		"ghost_pinksherbert" = 5000,
		"ghost_purpleswirl" = 5000,
		"ghost_rainbow" = 5000,
		"catghost" = 7331,
		"skeleghost" = 7331,
		"ghostian2" = 7331,
		"ghostking" = 10000,
	)

/datum/metacoinshop/listing/persistent/ghost_form/New(form, form_name)
	. = ..()
	if(isnull(form))
		return
	id = GHOST_FORM_LISTING_ID(form)
	name = "Ghost form: [form_name]"
	desc = "Haunt the station in style. Wear it from Game Preferences, death is no excuse to look boring."
	icon_state = form
	if(form in form_prices)
		price = form_prices[form]

/datum/metacoinshop/listing/persistent/ghost_form/on_bought(datum/metacoin_shop_controller/shop, target_ckey, mob/player_mob, client/player_client, balance_after, role_id = null)
	// already picked it while broke, put it on now
	var/datum/preference/choiced/ghost_form/form_preference = GLOB.preference_entries[/datum/preference/choiced/ghost_form]
	form_preference.apply_to_client(player_client, player_client.prefs.read_preference(/datum/preference/choiced/ghost_form))
	return TRUE

/// whether this player may wear the ghost form
/client/proc/owns_ghost_form(form)
	// supporters already paid in real money, the whole wardrobe is theirs
	if(ckey in GLOB.supporters)
		return TRUE
	var/datum/preference/choiced/ghost_form/form_preference = GLOB.preference_entries[/datum/preference/choiced/ghost_form]
	return form == form_preference.create_default_value() || (GHOST_FORM_LISTING_ID(form) in metacoin_purchases)

/// returns the ghost forms this player may wear, the preferences menu offers only these
/client/proc/owned_ghost_forms()
	var/datum/preference/choiced/ghost_form/form_preference = GLOB.preference_entries[/datum/preference/choiced/ghost_form]
	var/list/owned_forms = list()
	for(var/form in form_preference.get_choices())
		if(owns_ghost_form(form))
			owned_forms += form
	return owned_forms

/client
	/// persistent metacoin listings this player owns, loaded on connect and added to on every purchase
	var/list/metacoin_purchases = list()

/// loads the persistent metacoin listings this player owns
/client/proc/load_metacoin_purchases()
	var/list/owned_listings = get_metacoin_controller().persistent.get_owned(ckey)
	if(isnull(owned_listings))
		return
	metacoin_purchases = owned_listings

/// adds the character slots the player bought on top of the ones they have
/datum/preferences/proc/apply_bought_slots()
	// random appearance mannequins wear mock clients, no wallet there
	if(!istype(parent, /client))
		return
	var/datum/metacoinshop/listing/persistent/character_slot/slot_listing = get_metacoin_controller().persistent_catalog[/datum/metacoinshop/listing/persistent/character_slot::id]
	max_save_slots += slot_listing.bought_slots(parent.metacoin_purchases)

#undef GHOST_FORM_LISTING_ID
