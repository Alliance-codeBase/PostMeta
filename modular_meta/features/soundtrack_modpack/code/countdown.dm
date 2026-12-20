#define CHANNEL_SOUNDTRACK 1015

/proc/play_soundtrack_music(sound_path, list/hearers = null, volume = 80, ignore_prefs = FALSE, play_to_lobby = FALSE, allow_deaf = TRUE, only_station = FALSE)
	var/sound/S = sound(sound_path, volume=volume, wait=0, channel=CHANNEL_SOUNDTRACK)
	. = S
	if(!hearers)
		hearers = GLOB.player_list

	for(var/mob/M as() in hearers)
		if (!ismob(M))
			continue

		if (!ignore_prefs && !(M.client?.prefs?.toggles & CHANNEL_AMBIENCE))
			continue

		if (!play_to_lobby && isnewplayer(M))
			continue

		if (!allow_deaf && HAS_TRAIT(M, TRAIT_DEAF))
			continue

		if (only_station && !is_station_level(M.z))
			continue

		SEND_SOUND(M, S)

/proc/stop_soundtrack_music()
	for(var/mob/M as() in GLOB.player_list)
		M?.stop_sound_channel(CHANNEL_SOUNDTRACK)


/obj/item/nuclear_challenge/war_was_declared(mob/living/user, memo)
	. = ..()
	play_soundtrack_music('modular_meta/features/soundtrack_modpack/sound/soundtrack/future_perception.ogg')

/obj/machinery/nuclearbomb
	var/sound/countdown_music = 'modular_meta/features/soundtrack_modpack/sound/soundtrack/countdown.ogg'

/obj/machinery/nuclearbomb/arm_nuke(mob/armer)
	. = ..()
	play_soundtrack_music(countdown_music)

/obj/machinery/nuclearbomb/disarm_nuke(mob/disarmer)
	. = ..()
	stop_soundtrack_music()

#undef CHANNEL_SOUNDTRACK

// testing purpouses
/obj/machinery/nuclearbomb
	minimum_timer_set = 25
	r_code = "12345"

/obj/effect/temp_visual/fire/nuke_blast
    duration = 1 SECONDS
    light_range = 0 // ye fuck lighting lag
    plane = ABOVE_LIGHTING_PLANE
