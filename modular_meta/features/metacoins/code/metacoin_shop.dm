GLOBAL_DATUM(metacoin_shop_controller, /datum/metacoin_shop_controller)

/proc/get_metacoin_controller()
	RETURN_TYPE(/datum/metacoin_shop_controller)
	if(!GLOB.metacoin_shop_controller)
		GLOB.metacoin_shop_controller = new /datum/metacoin_shop_controller()
		GLOB.metacoin_shop_controller.register_signals()
	return GLOB.metacoin_shop_controller

/datum/metacoin_shop_controller
	var/datum/metacoins_controller/wallet
	var/datum/metacoinshop/slot/slot
	var/datum/metacoinshop/persistent/persistent
	var/list/preround_catalog = list()
	var/list/persistent_catalog = list()
	var/list/preround_pending_by_ckey = list()
	var/default_listing_fallback_icon = "question-circle"

/datum/metacoin_shop_controller/New()
	. = ..()
	wallet = get_metacoins_controller()
	slot = new(src)
	persistent = new(src)
	setup_catalog()

/datum/metacoin_shop_controller/Destroy()
	QDEL_NULL(slot)
	QDEL_NULL(persistent)
	return ..()

/datum/metacoin_shop_controller/proc/register_signals()
	RegisterSignal(SSdcs, COMSIG_GLOB_JOB_AFTER_SPAWN, PROC_REF(on_spawn))
	RegisterSignal(SSdcs, COMSIG_GLOB_JOB_AFTER_LATEJOIN_SPAWN, PROC_REF(on_latejoin))
	RegisterSignal(SSticker, COMSIG_TICKER_ENTER_SETTING_UP, PROC_REF(on_entering_setup))
	SSticker.OnRoundend(CALLBACK(src, PROC_REF(on_round_end)))

/datum/metacoin_shop_controller/proc/setup_catalog()
	preround_catalog = make_catalog(/datum/metacoinshop/listing/preround)
	persistent_catalog = make_catalog(/datum/metacoinshop/listing/persistent)
	var/datum/preference/choiced/ghost_form/form_preference = GLOB.preference_entries[/datum/preference/choiced/ghost_form]
	for(var/form in form_preference.ghost_forms - form_preference.create_default_value())
		var/datum/metacoinshop/listing/persistent/ghost_form/listing = new(form, form_preference.ghost_forms[form])
		persistent_catalog[listing.id] = listing

/datum/metacoin_shop_controller/proc/make_catalog(listing_type)
	var/list/catalog = alist()
	for(var/listing_path in subtypesof(listing_type))
		var/datum/metacoinshop/listing/listing = new listing_path
		if(!listing.id)
			qdel(listing)
			continue
		if(listing.item_type && !listing.icon)
			var/obj/item/type_cast_item_path = listing.item_type
			listing.icon = initial(type_cast_item_path.icon)
			listing.icon_state = initial(type_cast_item_path.icon_state)

		catalog[listing.id] = listing
	return catalog

/datum/metacoin_shop_controller/proc/on_round_end()
	for(var/listing_id in preround_catalog)
		var/datum/metacoinshop/listing/listing = preround_catalog[listing_id]
		listing.reset(src)

	for(var/target_ckey in preround_pending_by_ckey.Copy())
		refund_items(target_ckey, "Your preround purchases were not delivered this round.", get_mob_by_ckey(target_ckey))

	preround_pending_by_ckey = list()

/datum/metacoin_shop_controller/proc/is_open()
	return SSticker?.current_state == GAME_STATE_PREGAME

/// whether this player can buy preround listings now: anyone before roundstart, lobby players while the round goes on
/datum/metacoin_shop_controller/proc/is_open_for(client/player_client)
	if(is_open())
		return TRUE
	// late to the party, still allowed to bring snacks
	return SSticker.current_state == GAME_STATE_PLAYING && isnewplayer(player_client.mob)

/datum/metacoin_shop_controller/proc/get_listing(listing_id)
	return persistent_catalog[listing_id] || preround_catalog[listing_id]

/datum/metacoin_shop_controller/proc/refund_items(target_ckey, failure_text, mob/notify_mob)
	var/list/items_to_refund = preround_pending_by_ckey[target_ckey]
	if(!length(items_to_refund))
		return FALSE

	var/sum_to_refund = 0
	for(var/item in items_to_refund)
		var/datum/metacoinshop/listing/listing = preround_catalog[item]
		sum_to_refund += listing.price

	preround_pending_by_ckey -= target_ckey
	if(sum_to_refund > 0)
		wallet.add_metacoins(target_ckey, sum_to_refund)
		to_chat(notify_mob, span_warning(failure_text))
		notify_mob?.playsound_local(notify_mob, 'sound/machines/compiler/compiler-failure.ogg', 40, TRUE, use_reverb = FALSE)
		return TRUE

/// Returns coins to the player and tells them the outcome in chat, unless they are offline.
/datum/metacoin_shop_controller/proc/refund_and_notify(target_ckey, amount, failure_text, mob/notify_mob)
	wallet.add_metacoins(target_ckey, amount)
	if(isnull(notify_mob))
		return
	to_chat(notify_mob, span_warning("[failure_text] [amount] metacoins were refunded."))
	notify_mob.playsound_local(notify_mob, 'sound/machines/compiler/compiler-failure.ogg', 40, TRUE, use_reverb = FALSE)

/// Tells the player about a purchase in chat with a sound and refreshes their shop window.
/datum/metacoin_shop_controller/proc/notify_bought(mob/player_mob, message)
	if(!player_mob)
		return

	to_chat(player_mob, span_boldnicegreen(message))
	player_mob.playsound_local(player_mob, 'sound/effects/kaching.ogg', 40, TRUE, use_reverb = FALSE)
	SStgui.update_user_uis(player_mob)

/datum/metacoin_shop_controller/proc/catalog_ui(target_ckey, balance, list/catalog, list/owned_items)
	var/list/catalog_data = list()
	for(var/listing_id in catalog)
		var/datum/metacoinshop/listing/listing = catalog[listing_id]
		catalog_data += list(listing.serialize(src, target_ckey, balance, owned_items))

	return catalog_data

/datum/metacoin_shop_controller/proc/get_pending_items(target_ckey)
	if(!target_ckey)
		return list()

	var/list/pending_items = preround_pending_by_ckey[target_ckey]
	if(!islist(pending_items))
		return list()

	return pending_items.Copy()

/// Returns the player's preround listings bought for this round mapped to their variants, creating the list on first use.
/datum/metacoin_shop_controller/proc/pending_items_for(target_ckey)
	RETURN_TYPE(/list)
	var/list/pending_items = preround_pending_by_ckey[target_ckey]
	if(isnull(pending_items))
		pending_items = list()
		preround_pending_by_ckey[target_ckey] = pending_items
	return pending_items

/datum/metacoin_shop_controller/proc/get_pending_variant(target_ckey, item_id)
	if(!target_ckey || !item_id)
		return null

	var/list/pending_items = preround_pending_by_ckey[target_ckey]
	if(!islist(pending_items))
		return null

	return pending_items[item_id]

/datum/metacoin_shop_controller/proc/buy(target_ckey, item_id, role_id = null, client/player_client = null, variant = null)
	target_ckey = ckey(target_ckey || player_client?.ckey)
	if(!target_ckey || !item_id)
		return list("ok" = FALSE, "error" = "invalid_request")

	var/datum/metacoinshop/listing/listing = get_listing(item_id)
	if(!listing)
		return list("ok" = FALSE, "error" = "unknown_item")

	return listing.buy(src, target_ckey, player_client, variant, role_id)

/datum/metacoin_shop_controller/proc/on_spawn(datum/source, datum/job/job, mob/living/spawned, client/player_client)
	SIGNAL_HANDLER
	INVOKE_ASYNC(src, PROC_REF(hand_out_spawn_purchases), spawned, player_client)

/// Gives a roundstart player their purchases, async since the metacoin queries can sleep
/datum/metacoin_shop_controller/proc/hand_out_spawn_purchases(mob/living/spawned, client/player_client)
	if(!player_client)
		return

	var/target_ckey = ckey(player_client.ckey)
	if(SSticker?.HasRoundStarted())
		return
	if(!target_ckey)
		return

	for(var/listing_id in preround_catalog)
		var/datum/metacoinshop/listing/listing = preround_catalog[listing_id]
		listing.on_spawn(src, target_ckey, spawned, player_client)

	persistent.grant(target_ckey, spawned, player_client)
	deliver_items(target_ckey, spawned, player_client)

/datum/metacoin_shop_controller/proc/deliver_items(target_ckey, mob/living/spawned, client/player_client)
	if(!ishuman(spawned))
		refund_items(target_ckey, "We were unable to deliver your preround items", spawned)
		return

	var/list/pending_items = preround_pending_by_ckey[target_ckey]
	if(!islist(pending_items) || !length(pending_items))
		return

	var/mob/living/carbon/human/human_spawned = spawned

	for(var/item_id in pending_items.Copy())
		var/datum/metacoinshop/listing/listing = preround_catalog[item_id]
		if(!listing)
			continue
		listing.deliver(src, target_ckey, human_spawned, player_client)
		pending_items -= item_id

	preround_pending_by_ckey -= target_ckey

	to_chat(human_spawned, span_boldnicegreen("Your preround purchases were delivered."))

	human_spawned.playsound_local(human_spawned, 'sound/misc/server-ready.ogg', 25, TRUE, use_reverb = FALSE)

/datum/metacoin_shop_controller/proc/on_latejoin(datum/source, datum/job/job, mob/living/spawned)
	SIGNAL_HANDLER
	INVOKE_ASYNC(src, PROC_REF(hand_out_latejoin_purchases), spawned)

/// Gives a latejoining player their purchases, async since the metacoin queries can sleep
/datum/metacoin_shop_controller/proc/hand_out_latejoin_purchases(mob/living/spawned)
	var/target_ckey = spawned.ckey

	if(ishuman(spawned) && length(get_autobuy_variants(spawned.client)))
		run_autobuy(list("[target_ckey]" = spawned.client))
	persistent.grant(target_ckey, spawned, spawned.client)
	deliver_items(target_ckey, spawned, spawned.client)
	for(var/listing_id in preround_catalog)
		var/datum/metacoinshop/listing/listing = preround_catalog[listing_id]
		listing.on_latejoin(src, target_ckey, spawned)

/datum/metacoinshop/panel
	var/client/owner
	var/interface_id

/datum/metacoinshop/panel/New(client/owner, mob/viewer)
	src.owner = owner
	ui_interact(viewer)

/datum/metacoinshop/panel/ui_state(mob/user)
	return GLOB.always_state

/datum/metacoinshop/panel/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, interface_id)
		ui.open()

/// Returns the player-facing text for a shop error code.
/datum/metacoin_shop_controller/proc/error_text(error_code)
	var/static/list/error_messages = list(
		"shop_closed" = "Shop is only available before round start.",
		"lobby_only" = "Preround listings are sold before round start, or in the lobby while the round is running.",
		"open_antag_panel" = "Choose an antagonist role first.",
		"already_owned" = "You already own this listing.",
		"butt_already_bought" = "You already bought a butt for this round.",
		"sold_out" = "No antag tokens are left for this round.",
		"job_banned" = "You are jobbanned from this antagonist role.",
		"disabled_by_config" = "This role is disabled by dynamic config.",
		"min_pop" = "Current population is too low for this role.",
		"not_enough" = "Not enough metacoins.",
		"db_unavailable" = "Database error. Try again later.",
		"db_failed" = "Database error. Try again later.",
		"unknown_role" = "Selected role is not valid.",
		"invalid_variant" = "Selected variant is not valid.",
		"unknown_item" = "This listing does not exist.",
		"autobuy_enabled" = "Turn off auto-buy to buy this listing by hand.",
		"invalid_request" = "Invalid purchase request.",
		"autobuy_cooldown" = "Please wait before changing auto-buy again.",
		"balance_changed" = "Your balance changed while it was being charged.",
	)
	var/message = error_messages[error_code]
	if(isnull(message))
		stack_trace("Metacoin shop error code \"[error_code]\" has no message")
		return "Something went wrong."
	return message

/datum/metacoinshop/panel/proc/send_error(mob/user, error_code)
	if(!user)
		return

	to_chat(user, span_warning(get_metacoin_controller().error_text(error_code)))
	user.playsound_local(user, 'sound/machines/compiler/compiler-failure.ogg', 40, TRUE, use_reverb = FALSE)

/datum/metacoinshop/panel/shop
	interface_id = "MetaCoinShop"
	COOLDOWN_DECLARE(autobuy_cooldown)

/datum/metacoinshop/panel/shop/ui_static_data(mob/user)
	var/list/category_types = subtypesof(/datum/metacoin_category)
	sortTim(category_types, GLOBAL_PROC_REF(cmp_metacoin_categories))
	var/list/categories = list()
	for(var/datum/metacoin_category/category_type as anything in category_types)
		categories += list(list(
			"id" = category_type,
			"name" = initial(category_type.name),
			"icon" = initial(category_type.icon),
		))
	return list("preroundCategories" = categories)

/datum/metacoinshop/panel/shop/ui_data(mob/user)
	var/list/data = list()
	var/client_ckey = owner?.ckey
	var/datum/metacoin_shop_controller/shop = get_metacoin_controller()
	var/balance = shop.wallet.fetch_balance(client_ckey)

	data["isOpen"] = shop.is_open_for(owner)
	data["isPregame"] = shop.is_open()
	data["balance"] = isnull(balance) ? 0 : balance
	data["preroundItems"] = shop.catalog_ui(client_ckey, balance, shop.preround_catalog, shop.get_pending_items(client_ckey))
	data["persistentItems"] = shop.catalog_ui(client_ckey, balance, shop.persistent_catalog, shop.persistent.get_owned(client_ckey))
	data["autoBuy"] = shop.get_autobuy_variants(owner)

	return data

/datum/metacoinshop/panel/shop/ui_act(action, params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return

	if(action == "open_slots")
		new /datum/metacoinshop/panel/slot(owner, ui.user)
		return TRUE

	if(action == "open_settings")
		new /datum/metacoinshop/panel/settings(owner, ui.user)
		return TRUE

	if(action == "open_antag_token")
		new /datum/metacoinshop/panel/antag_token(owner, ui.user)
		return TRUE

	if(action == "buy_preround")
		return buy(params["itemId"], params["variant"], ui?.user)

	if(action == "buy_persistent")
		return buy(params["itemId"], null, ui?.user)

	if(action == "enable_autobuy" || action == "disable_autobuy")
		if(!COOLDOWN_FINISHED(src, autobuy_cooldown))
			send_error(ui.user, "autobuy_cooldown")
			return FALSE
		COOLDOWN_START(src, autobuy_cooldown, 1 SECONDS)
		var/datum/metacoin_shop_controller/shop = get_metacoin_controller()
		var/list/result
		if(action == "enable_autobuy")
			result = shop.enable_autobuy(owner, params["itemId"], params["variant"])
		else
			result = shop.disable_autobuy(owner, params["itemId"])
		if(!result["ok"])
			send_error(ui.user, result["error"])
		return result["ok"]

	return FALSE

/datum/metacoinshop/panel/shop/proc/buy(listing_id, variant, mob/user)
	if(!listing_id)
		return FALSE

	if(listing_id in get_metacoin_controller().get_autobuy_variants(owner))
		send_error(user, "autobuy_enabled")
		return FALSE

	var/result = get_metacoin_controller().buy(owner?.ckey, listing_id, null, owner, variant)
	if(result["ok"])
		return TRUE

	send_error(user, result["error"])
	return FALSE

GAME_VERB_DESC(/client, view_metacoin_shop, "View Metacoin Shop", "Open metacoin shop window.", "OOC")

	new /datum/metacoinshop/panel/shop(src, usr)
