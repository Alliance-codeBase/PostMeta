/atom/movable/screen/cinematic
	icon = 'modular_meta/features/nuke/icons/station_explosion.dmi'
	icon_state = null

/datum/cinematic/nuke
	var/cinematic_rewind_time = 5 SECONDS
	var/sound_to_play

/datum/cinematic/nuke/play_cinematic()
	screen.icon_state = "rewind"
	play_cinematic_sound(sound('modular_meta/features/nuke/sound/soundtrack/cassete.ogg'))
	if(sound_to_play)
		SEND_SOUND(world, sound_to_play)
	sleep(cinematic_rewind_time)
	screen.icon_state = "station_intact"
	sleep(2 SECONDS)
	play_nuke_effect()
	if(special_callback)
		special_callback.Invoke()
	if(after_nuke_summary_state)
		screen.icon_state = after_nuke_summary_state
		addtimer(CALLBACK(src, PROC_REF(show_statistics)), 9 SECONDS)

/datum/cinematic/nuke/ops_victory
	sound_to_play = 'sound/ambience/misc/ambifailure.ogg'

/datum/cinematic/nuke/ops_victory/play_nuke_effect()
	flick("nuke_blast", screen)
	play_cinematic_sound(sound('sound/effects/explosion/explosion_distant.ogg'))

/datum/cinematic/nuke/self_destruct
	sound_to_play = 'sound/ambience/misc/ambifailure.ogg'

/datum/cinematic/nuke/self_destruct/play_nuke_effect()
	flick("nuke_blast", screen)
	play_cinematic_sound(sound('sound/effects/explosion/explosion_distant.ogg'))

/datum/cinematic/nuke/mutual_destruction
	sound_to_play = 'sound/ambience/misc/ambifailure.ogg'

/datum/cinematic/nuke/mutual_destruction/play_nuke_effect()
	flick("nuke_blast", screen)
	play_cinematic_sound(sound('sound/effects/explosion/explosion_distant.ogg'))

/datum/cinematic/nuke/cult
	sound_to_play = 'sound/ambience/misc/ambifailure.ogg'

/datum/cinematic/nuke/cult/play_nuke_effect()
	flick("nuke_blast", screen)
	play_cinematic_sound(sound('sound/effects/explosion/explosion_distant.ogg'))

/datum/cinematic/nuke/far_explosion/play_nuke_effect()
	play_cinematic_sound(sound('sound/effects/explosion/explosion_distant.ogg'))

// TODO: make two separate procs calculate stats and show stats; show stats should have a parameter that should define
// which data are we showing; if there's no data, then we must show placeholders
/datum/cinematic/nuke/proc/show_statistics()
	var/list/roundend_data = SSticker.popcount
	var/datum/station_state/end_state = roundend_data?["end_state"]
	if(!end_state)
		return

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
	report.maptext_y = 12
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

	//some nukies stats
	var/operative_minds = get_antag_minds(/datum/antagonist/nukeop)
	//var/datum/team/nuclear/nuke_team = locate() in GLOB.antagonist_teams
	var/total_operatives = length(operative_minds)
	var/dead_operatives = 0
	var/syndie_expenses = 0 // in telecrystals
	var/list/syndie_lines = list("// SYNDICATE OPERATIVES:")

	for(var/datum/mind/operative_mind in operative_minds)
		var/operative_name = html_encode(operative_mind.name)
		if(!operative_mind.current || operative_mind.current.stat == DEAD)
			dead_operatives++
			operative_name += " ... <b style='font-size: 11px;'>K.I.A.</b>"
		syndie_lines += operative_name

		var/datum/uplink_purchase_log/purchases = LAZYACCESS(GLOB.uplink_purchase_logs_by_key, operative_mind.key)
		if(purchases)
			syndie_expenses += purchases.total_spent

	/// costs in actual money
	var/syndie_expenses_cr = round((syndie_expenses / 3) * 5000) // syndie briefcase offers 5000 cr. for 3 TC's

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
	/*
	var/progress_bar_symbol = "█"
	var/whatever_this_symbol_is = "▒"
	var/progress_bar = "SYNDICATE PRESENCE IN THE REGION:"
	var/total_points = 65
	*/

	var/list/pages = list(lines)
	/*
	if(total_operatives && nuke_team?.get_result() == NUKE_RESULT_NOSURVIVORS) // total annihillation
		syndie_lines += "Total operatives succesfully extracted ............ ERR$!"
		play_cinematic_sound(sound('sound/machines/uplink/uplinkerror.ogg'))
		syndie_lines += "Operational note: Infiltrator caught in nuclear blast, unit wiped out, no survivors expected"
		syndie_lines += "Total operation expenses .......................... [syndie_expenses_cr + 250000] cr." // le infiltrator's fucked
		syndie_lines += ""
		pages += list(syndie_lines)
	*/
	if(total_operatives)
		syndie_lines += "Total operatives succesfully extracted .............. [dead_operatives]/[total_operatives]"
		syndie_lines += "Total operation expenses .......................... [syndie_expenses_cr] cr."
		pages += list(syndie_lines)

	for(var/list/page as anything in pages)
		play_cinematic_sound(sound('sound/machines/terminal/terminal_prompt.ogg'))
		var/output = ""
		for(var/line in page)
			output += "[line]<br>"
			report.maptext = "<span style='font-family: Courier New; font-size: 9px; color: #ff0000;'>[output]</span>"
			play_cinematic_sound(sound('modular_meta/features/nuke/sound/soundtrack/electronic_peeps.ogg'))
			sleep(0.6 SECONDS)

		sleep(5 SECONDS)
	qdel(report)
/*
	play_cinematic_sound(sound('modular_meta/features/nuke/sound/soundtrack/progbar.ogg'))


	for(var/i in 0 to total_points step 5)
		var/filled_part = repeat_string(i / 5, "[progress_bar_symbol]")
		var/empty_part = repeat_string((100 - i) / 5, "[whatever_this_symbol_is]")
		prog_bar.maptext = "<span style='font-family: Courier New; font-size: 9px; color: #ff0000;'>[progress_bar]<br>[filled_part][empty_part]</span>"
		play_cinematic_sound(sound('modular_meta/features/nuke/sound/soundtrack/electronic_peeps.ogg'))
		sleep(0.6 SECONDS)

	play_cinematic_sound(sound('sound/machines/ding.ogg'))
*/
