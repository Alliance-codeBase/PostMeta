/mob/dead/observer/Login()
	. = ..()
	if(!. || !client)
		return FALSE

	ghost_accs = client.prefs.read_preference(/datum/preference/choiced/ghost_accessories)
	ghost_others = client.prefs.read_preference(/datum/preference/choiced/ghost_others)
	var/preferred_form = null

	if(client.prefs.unlock_content)
		preferred_form = client.prefs.read_preference(/datum/preference/choiced/ghost_form)
		ghost_orbit = client.prefs.read_preference(/datum/preference/choiced/ghost_orbit)
	//MASSMETA EDIT ADDITION BEGIN (metacoins)
	var/chosen_form = client.prefs.read_preference(/datum/preference/choiced/ghost_form)
	preferred_form = client.owns_ghost_form(chosen_form) ? chosen_form : null
	//MASSMETA EDIT ADDITION END

	update_icon(ALL, preferred_form)
	updateghostimages()
	client.set_right_click_menu_mode(FALSE)
	lighting_cutoff = default_lighting_cutoff()
	update_sight()


