GLOBAL_LIST_EMPTY(demon_absorbed_highrisk_items)

/datum/objective/demon/proc/on_tick(mob/living/living_mob, datum/antagonist/sinfuldemon/demon, seconds_per_tick)
	return

/datum/objective/demon/proc/blocks_rotation(mob/living/living_mob, datum/antagonist/sinfuldemon/demon)
	return FALSE

/datum/objective/demon/proc/on_rotation(mob/living/living_mob, datum/antagonist/sinfuldemon/demon)
	return

/datum/objective/demon/proc/get_progress_text()
	return explanation_text

/datum/objective/demon/absorb_highrisk
	explanation_text = "Locate a high-risk item on the station, hold it in your hands for 10 seconds to absorb its essence."
	var/target_type
	var/target_name = "high-risk item"
	var/time_held = 0
	var/required_hold_time = 10
	var/static/list/highrisk_types = list(
		/obj/item/disk/nuclear,
		/obj/item/blackbox,
		/obj/item/hand_tele,
		/obj/item/tank/jetpack/captain,
		/obj/item/clothing/shoes/magboots/advance,
		/obj/item/reagent_containers/hypospray/cmo,
		/obj/item/clothing/suit/armor/reactive/teleport,
		/obj/item/gun/energy/e_gun/hos,
		/obj/item/gun/ballistic/shotgun/automatic/combat/compact,
		/obj/item/blueprints,
	)

/datum/objective/demon/absorb_highrisk/New()
	..()
	target_type = pick(highrisk_types)

	var/obj/item/dummy = target_type
	if(dummy)
		target_name = initial(dummy.name)

	explanation_text = "Locate the exact [target_name] on the station, hold it in your hands for 10 seconds to absorb its infernal essence. Reward is 300 Sin Points."
	RegisterSignal(src, "absorb_item_tick", PROC_REF(process_tick))

/datum/objective/demon/absorb_highrisk/on_tick(mob/living/living_mob, datum/antagonist/sinfuldemon/demon, seconds_per_tick)
	SEND_SIGNAL(src, "absorb_item_tick", living_mob, seconds_per_tick)

/datum/objective/demon/absorb_highrisk/get_progress_text()
	if(completed)
		return "SUCCESS: Absorbed the essence of the [target_name]!"
	return "Hold the [target_name] in your hands. Progress: [round(time_held)]s / [required_hold_time]s"

/datum/objective/demon/absorb_highrisk/proc/process_tick(datum/source, mob/living/carbon/human/human, seconds_per_tick)
	SIGNAL_HANDLER
	if(completed)
		return

	var/obj/item/held_item = human.get_active_held_item() || human.get_inactive_held_item()
	if(!held_item)
		time_held = max(0, time_held - seconds_per_tick)
		SStgui.update_uis(human)
		return

	var/is_valid = FALSE
	if(target_type)
		if(held_item.type == target_type)
			is_valid = TRUE
	else
		if(highrisk_types.Find(held_item.type))
			is_valid = TRUE

	if(!is_valid)
		time_held = max(0, time_held - seconds_per_tick)
		SStgui.update_uis(human)
		return

	time_held += seconds_per_tick
	SStgui.update_uis(human)

	if(time_held >= required_hold_time)
		trigger_absorption(human, held_item)

/datum/objective/demon/absorb_highrisk/proc/trigger_absorption(mob/living/carbon/human/human, obj/item/item)
	completed = TRUE
	to_chat(human, span_purple("You successfully absorb the essence of the [item.name]! It turns blood-red!"))

	item.color = COLOR_RED
	GLOB.demon_absorbed_highrisk_items += item

	var/datum/antagonist/sinfuldemon/demon = human.mind?.has_antag_datum(/datum/antagonist/sinfuldemon)
	if(demon)
		SEND_SIGNAL(demon, "demon_give_points", 300)
		demon.objectives -= src

	var/turf/open/turf = get_turf(item)
	if(turf)
		new /obj/effect/particle_effect/fluid/smoke(turf)

	var/list/turfs = list()
	for(var/turf/open/floor/station_floor in world)
		if(is_station_level(station_floor.z))
			turfs += station_floor

	if(length(turfs))
		var/turf/new_loc = pick(turfs)
		var/area/new_area = get_area(new_loc)

		log_game("[key_name(human)] absorbed [item.name] ([item.type]). The item teleported to [new_area ? new_area.name : "Unknown Area"].")

		message_admins("[key_name_admin(human)] absorbed high-risk [item.name]. Teleported to: <b>[new_area ? new_area.name : "Unknown Area"]</b>.")

		item.forceMove(new_loc)
		new /obj/effect/particle_effect/fluid/smoke(new_loc)
	else
		log_game("[key_name(human)] absorbed [item.name] ([item.type]). Item was hard-deleted (qdel) due to missing valid station turfs.")
		message_admins("[key_name_admin(human)] absorbed high-risk [item.name]. Item was DELETED (qdel) because no valid station floors were found.")
		qdel(item)

	qdel(src)

/datum/objective/demon/corrupt_area
	explanation_text = "Lurk in a vital department or room to break the lights."
	var/area/target_area
	var/total_valid_turfs = 0
	var/corrupted_count = 0
	var/reward_points = 0

/datum/objective/demon/corrupt_area/New()
	..()
	pick_target_area()
	RegisterSignal(src, "corrupt_area_tick", PROC_REF(process_tick))

/datum/objective/demon/corrupt_area/on_tick(mob/living/living_mob, datum/antagonist/sinfuldemon/demon, seconds_per_tick)
	process_tick(src, living_mob, seconds_per_tick)

/datum/objective/demon/corrupt_area/proc/pick_target_area()
	var/list/valid_areas = list()
	for(var/area/area in world)
		if(!is_station_level(area.z) || !length(area.contents))
			continue
		if(istype(area, /area/station/hallway) || istype(area, /area/station/maintenance) || istype(area, /area/station/engineering/supermatter) || istype(area, /area/station/service/chapel) || istype(area, /area/station/ai) || istype(area, /area/space))
			continue
		valid_areas += area
	if(length(valid_areas))
		target_area = pick(valid_areas)
		calculate_area_reward()
		explanation_text = "Lurk inside [target_area.name] to completely corrupt its floor and smash the lights. Reward is [reward_points] Sin Points."

/datum/objective/demon/corrupt_area/proc/calculate_area_reward()
	if(!target_area)
		return
	var/valid_count = 0
	for(var/turf/turf in get_area_turfs(target_area))
		if(istype(turf, /turf/closed))
			continue
		valid_count++

	total_valid_turfs = valid_count
	reward_points = total_valid_turfs * 5

/datum/objective/demon/corrupt_area/get_progress_text()
	if(completed)
		return "SUCCESS: Plunged [target_area ? target_area.name : "the area"] into dark corruption!"
	if(!target_area)
		return "Corrupt a vital station department."
	if(!total_valid_turfs)
		return "Lurk inside [target_area.name] to begin corruption."

	var/percent = round((corrupted_count / total_valid_turfs) * 100)
	return "Corrupt [target_area.name]. Progress: [corrupted_count] / [total_valid_turfs] tiles ([percent]%) — Reward: [reward_points] SP"

/datum/objective/demon/corrupt_area/proc/process_tick(datum/source, mob/living/living_mob, seconds_per_tick, mob/living/bystander)
	SIGNAL_HANDLER
	if(completed || !target_area)
		return

	var/area/current_area = get_area(living_mob)
	if(!current_area || !istype(current_area, target_area.type))
		return

	var/datum/antagonist/sinfuldemon/demon = living_mob.mind?.has_antag_datum(/datum/antagonist/sinfuldemon)
	if(!demon)
		return

	var/list/area_turfs = get_area_turfs(target_area)
	var/valid_count = 0
	var/current_corrupted = 0

	for(var/turf/turf in area_turfs)
		if(istype(turf, /turf/closed))
			continue
		valid_count++
		if(demon.corrupted_tiles && (turf in demon.corrupted_tiles))
			current_corrupted++

	total_valid_turfs = valid_count
	corrupted_count = current_corrupted

	SStgui.update_uis(demon)

	if(total_valid_turfs > 0 && corrupted_count >= total_valid_turfs)
		trigger_corruption(living_mob)
		return

	demon.corrupt_tiles(area_turfs, living_mob, target_area, TRUE)

/datum/objective/demon/corrupt_area/proc/trigger_corruption(mob/living/living_mob)
	completed = TRUE
	to_chat(living_mob, span_userdanger("The darkness takes over! The lights in [target_area.name] shatter from your presence!"))

	var/datum/antagonist/sinfuldemon/demon = living_mob.mind?.has_antag_datum(/datum/antagonist/sinfuldemon)
	if(demon)
		SEND_SIGNAL(demon, "demon_give_points", reward_points)
		demon.objectives -= src

	for(var/obj/machinery/light/L_fixture in target_area)
		L_fixture.break_light_tube()

	qdel(src)

/// Args:
/// - Tiles to corrupt - list of tiles to corrupt.
/// - beam_source - atom, our demon or anything to cast a beam from.
/// - Shuffle - boolean, whether shall be var/list/valid_tiles shuffled and cd applied.
/datum/antagonist/sinfuldemon/proc/corrupt_tiles(list/tiles_to_corrupt, atom/movable/beam_source, area/target_area, shuffle = TRUE)
	set waitfor = FALSE
	var/mob/demon_mob = beam_source

	if(currently_corrupting)
		return

	currently_corrupting = TRUE

	if(!corrupted_tiles)
		corrupted_tiles = list()

	var/list/valid_tiles = list()

	for(var/turf/valid_tile in tiles_to_corrupt)
		if(istype(valid_tile, /turf/closed))
			continue
		else
			valid_tiles += valid_tile

	if(shuffle)
		valid_tiles = shuffle(valid_tiles)

	for(var/turf/area_turf in valid_tiles)
		if(QDELETED(beam_source) || !demon_mob.mind.has_antag_datum(/datum/antagonist/sinfuldemon) || get_area(beam_source) != target_area)
			currently_corrupting = FALSE
			break

		if(area_turf in corrupted_tiles)
			continue

		if(istype(area_turf, /turf/closed))
			continue

		corrupted_tiles += area_turf
		new /obj/effect/temp_visual/cult/turf/floor(area_turf)
		playsound(area_turf, 'sound/effects/magic/enter_blood.ogg', 100, TRUE)
		sleep(0.5 SECONDS)
		if(!QDELETED(area_turf) && !istype(area_turf, /turf/closed))
			area_turf.add_atom_colour(COLOR_RED, FIXED_COLOUR_PRIORITY)
		if(beam_source)
			send_unique_beam(area_turf, beam_source)
		if(shuffle) // if it's not shuffled, why bother delaying it?
			sleep(1 SECONDS)

	currently_corrupting = FALSE

/datum/antagonist/sinfuldemon/proc/send_unique_beam(target_turf, atom/movable/source, time = 0.3 SECONDS, by_type = TRUE)
	source ||= owner?.current
	if(!source || !target_turf || get_turf(source) == get_turf(target_turf))
		return

	var/static/list/beam_colors = list(
		SIN_GLUTTONY = COLOR_GREEN,
		SIN_GREED = COLOR_DARK_ORANGE,
		SIN_WRATH = COLOR_MEDIUM_DARK_RED,
		SIN_ENVY = COLOR_EMERALD,
		SIN_PRIDE = COLOR_GOLD,
		SIN_SLOTH = COLOR_TEAL,
	)
	var/datum/beam/sin_beam = source.Beam(target_turf, icon_state = "sendbeam", time = time, beam_color = by_type ? beam_colors[demonsin] : null)
	if(by_type)
		animate(sin_beam.visuals, color = COLOR_RED, time = time)
	return sin_beam

/// todo:
/*
obj lurk - shall be visually represented, aka tile effect or etc
gameplay wise - it should give buffs demon (when corrupted)
corrupted tiles should slowdown people.
*/

/obj/item/demon_relic
	name = "pulsating infernal relic"
	desc = "A jagged, obsidian relic humming with dark resonance. A demon can draw immense power by keeping it close and shortening his powers recharge."
	icon = 'icons/obj/devices/artefacts.dmi'
	w_class = WEIGHT_CLASS_SMALL
	resistance_flags = LAVA_PROOF | FIRE_PROOF | ACID_PROOF
	light_range = 2
	light_power = 1
	light_color = COLOR_VIVID_RED
	var/mob/living/registered_owner

/obj/item/demon_relic/Initialize(mapload)
	.=..()
	icon_state = "necrotech[rand(1, 6)]"

/obj/item/demon_relic/equipped(mob/user, slot, initial)
	. = ..()
	register_buff(user)

/obj/item/demon_relic/dropped(mob/user, silent)
	. = ..()
	if(registered_owner && !(locate(/obj/item/demon_relic) in registered_owner.get_all_contents()))
		unregister_buff()

/obj/item/demon_relic/Destroy()
	unregister_buff()
	return ..()

/obj/item/demon_relic/proc/register_buff(mob/living/user)
	if(!isliving(user) || registered_owner == user)
		return
	if(!user.mind?.has_antag_datum(/datum/antagonist/sinfuldemon))
		return

	unregister_buff()
	registered_owner = user
	RegisterSignal(registered_owner, COMSIG_MOB_ABILITY_STARTED, PROC_REF(on_demon_ability), override = TRUE)

/obj/item/demon_relic/proc/unregister_buff()
	if(registered_owner)
		UnregisterSignal(registered_owner, COMSIG_MOB_ABILITY_STARTED)
		registered_owner = null

/obj/item/demon_relic/proc/on_demon_ability(mob/living/source, datum/action/cooldown/ability)
	SIGNAL_HANDLER
	var/datum/antagonist/sinfuldemon/demon_datum = source.mind?.has_antag_datum(/datum/antagonist/sinfuldemon)
	if(!demon_datum || ability.owner != demon_datum)
		return

	var/remaining = ability.next_use_time - world.time
	if(remaining > 0)
		ability.next_use_time -= remaining * 0.2

/datum/objective/demon/find_relic
	explanation_text = "Locate a hidden infernal relic and keep it in your inventory until the next objective rotation."
	var/obj/item/demon_relic/target_relic
	var/area/spawn_area
	var/reward_points = 300
	var/was_picked_up = FALSE

/datum/objective/demon/find_relic/New()
	..()
	spawn_hidden_relic()
	RegisterSignal(src, "find_relic_tick", PROC_REF(process_tick))

/datum/objective/demon/find_relic/on_tick(mob/living/living_mob, datum/antagonist/sinfuldemon/demon, seconds_per_tick)
	process_tick(src, living_mob, seconds_per_tick)

/datum/objective/demon/find_relic/on_rotation(mob/living/living_mob, datum/antagonist/sinfuldemon/demon)
	check_rotation_completion(living_mob, demon)

/datum/objective/demon/find_relic/proc/spawn_hidden_relic()
	var/list/candidate_turfs = list()

	for(var/area/area in world)
		if(!is_station_level(area.z))
			continue
		if(!istype(area, /area/station/maintenance))
			continue
		for(var/turf/open/floor/turf in get_area_turfs(area))
			if(turf.is_blocked_turf(exclude_mobs = TRUE))
				continue
			candidate_turfs += turf

	if(!length(candidate_turfs))
		return

	var/turf/chosen_turf = pick(candidate_turfs)
	spawn_area = get_area(chosen_turf)
	target_relic = new /obj/item/demon_relic(chosen_turf)
	was_picked_up = FALSE

	var/sector_text = get_station_sector_name(chosen_turf)
	explanation_text = "Find an infernal relic hidden in the [sector_text], at [spawn_area.name] and keep it until the objectives rotate. Reward is [reward_points] Sin Points."

/datum/objective/demon/find_relic/proc/get_station_sector_name(turf/target_turf)
	var/turf/center_turf = locate(round(world.maxx * 0.5), round(world.maxy * 0.5), target_turf.z)
	if(!center_turf)
		return "unknown"

	if(get_dist(center_turf, target_turf) <= 25)
		return "central"

	var/dir_to_relic = get_dir(center_turf, target_turf)
	return dir2text(dir_to_relic) || "central"

/datum/objective/demon/find_relic/get_progress_text()
	if(completed)
		return "SUCCESS: Held an infernal relic until the tides of hell shifted!"

	var/mob/living/living_mob = owner?.current
	if(living_mob && (locate(/obj/item/demon_relic) in living_mob.get_all_contents()))
		return "STATUS: Relic secured! Keep it in your inventory until rotation! — Reward: [reward_points] SP"

	var/loc_name = spawn_area ? spawn_area.name : "maintenance"
	return "Locate an infernal relic in [loc_name] and keep it on you until rotation, and get reward in [reward_points] SP"

/datum/objective/demon/find_relic/proc/process_tick(datum/source, mob/living/living_mob, seconds_per_tick)
	SIGNAL_HANDLER
	if(completed || !living_mob)
		return

	var/obj/item/demon_relic/held_relic = locate(/obj/item/demon_relic) in living_mob.get_all_contents()

	if(held_relic)
		if(!was_picked_up)
			was_picked_up = TRUE
			to_chat(living_mob, span_purple("You have secured [held_relic]! Keep it on your person until the next objective rotation to claim [reward_points] SP!"))
			SStgui.update_uis(living_mob)
		return

	was_picked_up = FALSE

	var/turf/relic_turf = get_turf(target_relic)
	if(QDELETED(target_relic) || !relic_turf || !is_station_level(relic_turf.z))
		spawn_hidden_relic()
		to_chat(living_mob, span_warning("An infernal relic reforms elsewhere in the shadows! Check your objectives."))

/datum/objective/demon/find_relic/proc/check_rotation_completion(mob/living/living_mob, datum/antagonist/sinfuldemon/demon)
	if(completed || !living_mob || !demon)
		return FALSE

	var/obj/item/demon_relic/held_relic = locate(/obj/item/demon_relic) in living_mob.get_all_contents()
	if(held_relic)
		completed = TRUE
		to_chat(living_mob, span_userdanger("The infernal relic dissolves into pure energy as the tides of hell shift! You gain [reward_points] Sin Points!"))
		new /obj/effect/decal/cleanable/ash(get_turf(living_mob))
		if(held_relic == target_relic)
			target_relic = null
		qdel(held_relic)
		SEND_SIGNAL(demon, "demon_give_points", reward_points)
		return TRUE

	return FALSE

/datum/objective/demon/find_relic/Destroy()
	if(!QDELETED(target_relic) && isturf(target_relic.loc))
		QDEL_NULL(target_relic)
	else
		target_relic = null
	return ..()
