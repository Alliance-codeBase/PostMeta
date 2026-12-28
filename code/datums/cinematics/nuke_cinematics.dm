/// Simple, base cinematic for all animations based around a nuke detonating.
/datum/cinematic/nuke
	/// If set, this is the summary screen that pops up after the nuke is done.
	var/after_nuke_summary_state
	var/cinematic_rewind_time = 5 SECONDS

/datum/cinematic/nuke/play_cinematic()
// MASSMETA EDIT CHANGE START (nuke)
	screen.icon_state = "rewind"
	play_cinematic_sound(sound('modular_meta/features/soundtrack_modpack/sound/soundtrack/cassete.ogg'))
	SEND_SOUND(world, 'sound/ambience/misc/ambifailure.ogg')
	sleep(cinematic_rewind_time)
	screen.icon_state = "station_intact"
	sleep(2 SECONDS)
// MASSMETA EDIT CHANGE END (nuke)
	play_nuke_effect()
	if(special_callback)
		special_callback.Invoke()
	if(after_nuke_summary_state)
		screen.icon_state = after_nuke_summary_state
		addtimer(CALLBACK(src, PROC_REF(show_statistics)), 9 SECONDS)

/// Specific effects for each type of cinematics goes here.
/datum/cinematic/nuke/proc/play_nuke_effect()
	return

/// The syndicate nuclear bomb was activated, and destroyed the station!
/datum/cinematic/nuke/ops_victory
	after_nuke_summary_state = "summary_nukewin"

/datum/cinematic/nuke/ops_victory/play_nuke_effect()
	flick("nuke_blast", screen)
	play_cinematic_sound(sound('sound/effects/explosion/explosion_distant.ogg'))

/// The syndicate nuclear bomb was activated, but just barely missed the station!
/datum/cinematic/nuke/ops_miss
	after_nuke_summary_state = "summary_nukefail"

/datum/cinematic/nuke/ops_miss/play_nuke_effect()
	flick("station_intact_fade_red", screen)
	play_cinematic_sound(sound('sound/effects/explosion/explosion_distant.ogg'))

/// The self destruct, or another station-destroying entity like a blob, destroyed the station!
/datum/cinematic/nuke/self_destruct
	after_nuke_summary_state = "summary_selfdes"

/datum/cinematic/nuke/self_destruct/play_nuke_effect()
	flick("nuke_blast", screen)
	play_cinematic_sound(sound('sound/effects/explosion/explosion_distant.ogg'))

/// The self destruct was activated, yet somehow avoided destroying the station!
/datum/cinematic/nuke/self_destruct_miss
	after_nuke_summary_state = "station_intact"

/datum/cinematic/nuke/self_destruct_miss/play_nuke_effect()
	play_cinematic_sound(sound('sound/effects/explosion/explosion_distant.ogg'))
	special_callback?.Invoke()

/// The syndicate nuclear bomb was activated, and the nuclear operatives failed to extract on their shuttle before it detonated on the station!
/datum/cinematic/nuke/mutual_destruction
	after_nuke_summary_state = "summary_totala"

/datum/cinematic/nuke/mutual_destruction/play_nuke_effect()
	flick("nuke_blast", screen)
	play_cinematic_sound(sound('sound/effects/explosion/explosion_distant.ogg'))

/// A blood cult summoned Nar'sie, but central command deployed a nuclear package to stop them.
/datum/cinematic/nuke/cult
	after_nuke_summary_state = "summary_cult"

/datum/cinematic/nuke/cult/play_nuke_effect()
	flick("nuke_blast", screen)
	play_cinematic_sound(sound('sound/effects/explosion/explosion_distant.ogg'))

/// A fake version of the nuclear detonation, where it winds up, but doesn't explode.
/datum/cinematic/nuke/fake
	cleanup_time = 10 SECONDS

/datum/cinematic/nuke/fake/play_nuke_effect()
	play_cinematic_sound(sound('sound/items/bikehorn.ogg'))
	flick("summary_selfdes", screen) //???

/// The clown operative nuclear bomb was activated and clowned the station!
/datum/cinematic/nuke/clown
	cleanup_time = 10 SECONDS

/datum/cinematic/nuke/clown/play_nuke_effect()
	play_cinematic_sound(sound('sound/items/airhorn/airhorn.ogg'))
	flick("summary_selfdes", screen) //???

/// A fake version of the nuclear detonation, where it winds up, but doesn't explode as the nuke core within was missing.
/datum/cinematic/nuke/no_core
	cleanup_time = 10 SECONDS

/datum/cinematic/nuke/no_core/play_nuke_effect()
	flick("station_intact", screen)
	play_cinematic_sound(sound('sound/ambience/misc/signal.ogg'))
	stoplag(10 SECONDS)

/// The syndicate nuclear bomb was activated, but just missed the station by a whole z-level!
/datum/cinematic/nuke/far_explosion
	cleanup_time = 0 SECONDS

/datum/cinematic/nuke/far_explosion/play_nuke_effect()
	play_cinematic_sound(sound('sound/effects/explosion/explosion_distant.ogg'))


// TODO: make two separate procs calculate stats and show stats; show stats should have a parameter that should define
// which data are we showing; if there's no data, then we must show placeholders
/datum/cinematic/nuke/proc/show_statistics()
	/*
	var/atom/movable/screen/prog_bar = new()
	prog_bar.maptext_width = 480
	prog_bar.maptext_height = 35
	prog_bar.maptext_x = 22
	prog_bar.maptext_y = 23
	prog_bar.plane = SPLASHSCREEN_PLANE
	prog_bar.icon = null
	// this makes text easier to read
	prog_bar.color = list(
	1, 0, 0, 0, // Red
	0, 1, 0, 0, // Green
	0, 0, 1, 0, // Blue
	0, 0, 0, 255, // Alpha
	0, 0, 0, -127,
)
*/
	var/atom/movable/screen/report = new()
	report.maptext_width = 480
	report.maptext_height = 170
	report.maptext_x = 22
	report.maptext_y = 50
	report.plane = SPLASHSCREEN_PLANE
	report.icon = null
	// see above
	report.color = list(
	1, 0, 0, 0,
	0, 1, 0, 0,
	0, 0, 1, 0,
	0, 0, 0, 255,
	0, 0, 0, -127,
)

	screen.vis_contents += report
//	screen.vis_contents += prog_bar


	var/list/roundend_data = SSticker.popcount
	var/datum/station_state/end_state = roundend_data["end_state"]

	//some nukies stats
	var/operative_minds = get_antag_minds(/datum/antagonist/nukeop)
	var/total_operatives = length(operative_minds)
	var/dead_operatives = 0
	var/syndie_expenses = 0 // in telecrystals
	var/syndie_expenses_cr = 0 // in actual money

	for(var/datum/mind/operative_mind in operative_minds)
		if(!operative_mind.current || operative_mind.current.stat == DEAD)
			dead_operatives++

		var/datum/uplink_purchase_log/purchases = LAZYACCESS(GLOB.uplink_purchase_logs_by_key, operative_mind.key)
		if(purchases)
			syndie_expenses += purchases.total_spent

	// Some Nanotrasen stats
	var/total_crew = length(get_crewmember_minds())
	var/missing_in_action = roundend_data[POPCOUNT_SURVIVORS] - roundend_data[POPCOUNT_ESCAPEES]
	var/killed_in_action = total_crew - roundend_data[POPCOUNT_SURVIVORS]
	var/escapees = roundend_data[POPCOUNT_ESCAPEES]
	var/credits_lost_per_crew = PAYCHECK_CREW * 100 // 5 000 cr. per one crewmember
	var/human_resource_losses = credits_lost_per_crew * killed_in_action
	var/infrastructure_losses = 0
	// all numbers in credits
	infrastructure_losses += max(0, GLOB.start_state.floor - end_state.floor) * 2.5
	infrastructure_losses += max(0, GLOB.start_state.wall - end_state.wall) * 20
	infrastructure_losses += max(0, GLOB.start_state.r_wall - end_state.r_wall) * 15
	infrastructure_losses += max(0, GLOB.start_state.window - end_state.window) * 10
	infrastructure_losses += max(0, GLOB.start_state.grille - end_state.grille) * 5
	infrastructure_losses += max(0, GLOB.start_state.door - end_state.door) * 100
	infrastructure_losses += max(0, GLOB.start_state.mach - end_state.mach) * 300
	play_cinematic_sound(sound('sound/machines/terminal/terminal_prompt.ogg'))


	// no define for station integrity :(
	var/list/lines = list(
		"// STANDBY FOR DEBRIEF:",
		"Structural integrity ........................... [roundend_data["station_integrity"]]%",
		"Total personnel killed in action ............... [killed_in_action]/[total_crew]",
		"Total personnel missing in action .............. [missing_in_action]/[total_crew]",
		"Total evacuees ................................. [escapees] crewmembers",
		"// FINANCIAL ASSESSMENT",
		"Estimated human resource losses ................ [human_resource_losses] cr.",
		"Estimated infrastructure losses ................ [infrastructure_losses] cr.",
		"Total estimated losses ......................... [infrastructure_losses + human_resource_losses] cr."
	)
	var/progress_bar_symbol = "█"
	var/fuckass_symbol = "▒"
	var/progress_bar = "SYNDICATE PRESENCE IN THE REGION:"
	var/total_points = 65


	var/output = ""
	for(var/line in lines)
		output += "[line]<br>"
		report.maptext = "<span style='font-family: Courier New; font-size: 9px; color: #ff0000;'>[output]</span>"
		play_cinematic_sound(sound('modular_meta/features/soundtrack_modpack/sound/soundtrack/electronic_peeps.ogg'))
		sleep(0.6 SECONDS)
/*
	play_cinematic_sound(sound('modular_meta/features/soundtrack_modpack/sound/soundtrack/progbar.ogg'))


	for(var/i in 0 to total_points step 5)
		var/filled_part = repeat_string(i / 5, "[progress_bar_symbol]")
		var/empty_part = repeat_string((100 - i) / 5, "[fuckass_symbol]")
		prog_bar.maptext = "<span style='font-family: Courier New; font-size: 9px; color: #ff0000;'>[progress_bar]<br>[filled_part][empty_part]</span>"
		play_cinematic_sound(sound('modular_meta/features/soundtrack_modpack/sound/soundtrack/electronic_peeps.ogg'))
		sleep(0.6 SECONDS)

	play_cinematic_sound(sound('sound/machines/ding.ogg'))
*/
