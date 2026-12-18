/datum/preference/choiced/metacoin_notify
	category = PREFERENCE_CATEGORY_GAME_PREFERENCES
	savefile_identifier = PREFERENCE_PLAYER
	savefile_key = "metacoin_notify"

/datum/preference/choiced/metacoin_notify/init_possible_values()
	return list("Both", "Only sound", "Only chat notification", "Nothing")

/datum/preference/choiced/metacoin_notify/create_default_value()
	return "Both"

/datum/metacoinshop/panel/settings
	interface_id = "MetacoinSettings"
	COOLDOWN_DECLARE(pref_cooldown)

/datum/metacoinshop/panel/settings/ui_data(mob/user)
	var/datum/metacoin_shop_controller/shop = get_metacoin_controller()
	var/datum/metacoinshop/persistent/persistent = shop.persistent
	var/user_ckey = user.ckey
	var/list/ui_data = list()
	var/list/rewards_data = list()

	for(var/reward_id in persistent.get_owned(user_ckey))
		var/datum/metacoinshop/listing/persistent/listing = shop.persistent_catalog[reward_id]
		if(!listing?.has_settings)
			continue

		rewards_data += list(list(
			"id" = listing.id,
			"name" = listing.name,
			"desc" = listing.desc,
			"icon" = listing.icon,
			"iconState" = listing.icon_state,
			"fallbackIcon" = shop.default_listing_fallback_icon,
			"enabled" = persistent.is_enabled(user_ckey, reward_id),
			"variant" = persistent.get_variant(user_ckey, reward_id),
			"variantOptions" = listing.serialize_variants(),
		))

	ui_data["rewards"] = rewards_data
	return ui_data

/datum/metacoinshop/panel/settings/ui_act(action, params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return

	var/datum/metacoin_shop_controller/controller = get_metacoin_controller()
	var/datum/metacoinshop/persistent/persistent = controller.persistent
	var/owner_ckey = owner?.ckey
	if(!COOLDOWN_FINISHED(src, pref_cooldown))
		to_chat(ui.user, span_warning("Please wait before changing your preferences again"))
		return FALSE
	COOLDOWN_START(src, pref_cooldown, 1 SECONDS)

	if(action == "toggle_persistent")
		var/reward_id = params["rewardId"]
		if(!reward_id || !owner_ckey)
			return FALSE

		if(!persistent.owns(owner_ckey, reward_id))
			return FALSE

		var/enabled = persistent.is_enabled(owner_ckey, reward_id)
		if(isnull(enabled))
			return FALSE
		return persistent.set_enabled(owner_ckey, reward_id, !enabled)

	if(action == "set_variant")
		var/reward_id = params["rewardId"]
		var/variant = params["variant"]
		if(!reward_id || !owner_ckey)
			return FALSE

		if(!persistent.owns(owner_ckey, reward_id))
			return FALSE

		return persistent.set_variant(owner_ckey, reward_id, variant)

	return FALSE
