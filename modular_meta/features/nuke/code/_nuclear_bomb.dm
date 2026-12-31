#define NUKE_RADIUS 127

/obj/machinery/nuclearbomb/really_actually_explode(detonation_status)
	stop_soundtrack_music()
	SEND_SOUND(world, 'modular_meta/features/nuke/sound/soundtrack/nuke.ogg')
	var/drop_level = TRUE
	switch(detonation_status)
		if(DETONATION_HIT_STATION)
		//	nuke_effects(SSmapping.levels_by_trait(ZTRAIT_STATION))
			drop_level = FALSE

		if(DETONATION_HIT_SYNDIE_BASE)
			priority_announce(
				"Long Range Scanners indicate that the nuclear device has detonated on a previously unknown base, we assume \
				the base to be of Syndicate Origin. Good work crew.",
				"Nuclear Operations Command",
			)

			var/datum/turf_reservation/syndicate_base = SSmapping.lazy_load_template(LAZY_TEMPLATE_KEY_NUKIEBASE)
			ASYNC
				for(var/turf/turf as anything in syndicate_base.reserved_turfs)
					for(var/mob/living/about_to_explode in turf)
						nuke_gib(about_to_explode, src)
					CHECK_TICK

		else
			priority_announce(
				"Long Range Scanners indicate that the nuclear device has detonated; however seismic activity on the station \
				is minimal. We anticipate that the device has not detonated on the station itself.",
				"Nuclear Operations Command",
			)

	if(drop_level)
		SSsecurity_level.set_level(SEC_LEVEL_RED)

	explode_for_real(detonation_status)
	qdel(src)
	return TRUE


/obj/machinery/nuclearbomb/proc/explode_for_real(detonation_status)
	var/turf/bomb_loc = get_turf(src)
	var/processed = 0
	for(var/turf/turf as anything in prepare_explosion_turfs(NUKE_RADIUS, bomb_loc))
		var/dist = CHEAP_HYPOTENUSE(turf.x, turf.y, bomb_loc.x, bomb_loc.y)
		if(dist >= NUKE_RADIUS)
			continue

		for(var/obj/effect/weakpoint/crack in turf) // nuclear blast keeps creating more and more cracks, generally not good for observer's ears
			qdel(crack)
			continue

		if(dist < NUKE_RADIUS * 0.5)
			turf.nuclear_act()
		else
			EX_ACT(turf, EXPLODE_DEVASTATE)

		new /obj/effect/temp_visual/fire/nuke_blast(turf)

		if(++processed >= 85 || (processed >= 40 && TICK_CHECK))
			processed = 0
			sleep(world.tick_lag)

	var/cinematic = get_cinematic_type(detonation_status)
	if(!isnull(cinematic))

		if(detonation_status == DETONATION_HIT_STATION)
			SSticker.popcount = SSticker.gather_roundend_feedback()

		var/datum/cinematic/playing = play_cinematic(cinematic, world)
		sleep(playing.cleanup_time)

/turf/proc/nuclear_act()
	for(var/obj/object in src)
		if(object.resistance_flags & INDESTRUCTIBLE)
			continue
		object.obj_flags |= NO_DEBRIS_AFTER_DECONSTRUCTION // kill the nasty pipe debris
		if(istype(object, /obj/structure/grille))
			qdel(object)
			continue
		if(istype(object, /obj/structure/reagent_dispensers/fueltank))
			qdel(object)
			continue

		EX_ACT(object, EXPLODE_DEVASTATE)

	for(var/mob/living/living_mob in src)
	// sorry my roaches, you ain't surviving a nuclear blast
	/*
	if(HAS_TRAIT(living_mob, TRAIT_NUKEIMMUNE))
		continue
	*/
		living_mob.dust(TRUE, FALSE)
		living_mob.visible_message(
			span_bolddanger("[living_mob] is overruned by a wave of plasma hot air dusting them!"),
			span_bolddanger("You feel the lights suddenly go out as the nuclear blast finally reaches you, dusting to fine ashes in process"),
		)

	ScrapeAway(INFINITY)

#undef NUKE_RADIUS
