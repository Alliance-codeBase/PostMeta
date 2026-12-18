#define THROW_COMBO "GD"
#define SPIN_COMBO "GGD"
#define WHIRL_COMBO "GEGE"

#define GROUND_COMBO "GG"
#define KNEE_STRIKE_COMBO "GD"
#define KNEE_BAR_COMBO "GH"
#define FISTING_COMBO "GEGH"

#define GB_SEG_1 "EDEG"
#define GB_SEG_2 "DDGE"
#define GB_SEG_3 "DDGH"

/datum/martial_art/judo
	name = "corporate judo"
	id = "corporate judo"
	help_verb = "Remember the basics of judo"
	smashes_tables = FALSE
	display_combos = TRUE
	max_streak_length = 10
	combo_timer = 5 SECONDS
	grab_escape_chance_modifier = -10
	var/datum/component/tackler/tackle_comp

/datum/martial_art/judo/activate_style(mob/living/new_holder)
	. = ..()
	new_holder.AddComponent(/datum/component/judo_state)
	RegisterSignal(new_holder, COMSIG_MOB_EQUIPPED_ITEM, PROC_REF(check_baton))
	for(var/obj/item/item in new_holder.held_items)
		check_baton(equipped_item = item, slot = ITEM_SLOT_HANDS)
	tackle_comp = new_holder.AddComponent(/datum/component/tackler, \
		stamina_cost = 25, \
		base_knockdown = 1 SECONDS, \
		range = 3, \
		speed = 1, \
		skill_mod = 1, \
		min_distance = 1, \
		silent_gain = TRUE, \
	)
	to_chat(new_holder, span_userdanger("The nanites of this belt grant you mastery of corporate judo!"))

/datum/martial_art/judo/deactivate_style(mob/living/remove_from)
	var/datum/component/judo_state/state = remove_from.GetComponent(/datum/component/judo_state)
	if(state)
		if(state.tier_hud)
			remove_from.client?.screen -= state.tier_hud
			qdel(state.tier_hud)
			state.tier_hud = null
		state.reset()
		qdel(state)
	UnregisterSignal(holder, COMSIG_MOB_EQUIPPED_ITEM)
	QDEL_NULL(tackle_comp)
	to_chat(remove_from, span_userdanger("You are forgetting the mastery of corporate judo..."))
	return ..()

/datum/martial_art/judo/proc/check_baton(datum/source, obj/item/equipped_item, slot)
	SIGNAL_HANDLER
	if(!istype(equipped_item, /obj/item/melee/baton))
		return
	if(slot != ITEM_SLOT_HANDS)
		return
	to_chat(holder, span_warning("Your hands are rejecting the [equipped_item] against your will!"))
	holder.dropItemToGround(equipped_item)

// озвучка тира
/datum/martial_art/judo/proc/play_style_sound(mob/living/attacker, tier)
	var/list/sounds = list()
	if(tier >= 3)
		sounds = list(
			'sound/items/style/combo_brutal1.ogg',
			'sound/items/style/combo_brutal2.ogg',
			'sound/items/style/combo_brutal3.ogg',
		)
	else if(tier >= 2)
		sounds = list(
			'sound/items/style/combo_cool1.ogg',
			'sound/items/style/combo_cool2.ogg',
			'sound/items/style/combo_cool3.ogg',
		)
	else
		sounds = list(
			'sound/items/style/combo_dull1.ogg',
			'sound/items/style/combo_dull2.ogg',
			'sound/items/style/combo_dull3.ogg',
		)
	playsound(attacker, pick(sounds), 50, TRUE, -1)

//интенты
/datum/martial_art/judo/harm_act(mob/living/attacker, mob/living/defender)
	var/datum/component/judo_state/state = attacker.GetComponent(/datum/component/judo_state)
	if(!state)
		return MARTIAL_ATTACK_FAIL

	if(state.grabbed_mob == defender)
		if(state.has_twisted)
			to_chat(attacker, span_warning("Already twisted [defender]!"))
			return FALSE
		return twist(attacker, defender)

	if(defender.has_status_effect(/datum/status_effect/staggered) && attacker.body_position == LYING_DOWN)
		defender.Knockdown(3 SECONDS)
		defender.apply_damage(10, BRUTE)
		defender.remove_status_effect(/datum/status_effect/staggered)
		defender.visible_message(
			span_danger("[attacker] sweeps [defender] off their feet!"),
			span_userdanger("[attacker] takes you down!"),
			span_hear("You hear a thud!"),
			null,
			attacker,
		)
		to_chat(attacker, span_danger("You take down [defender]!"))
		reset_streak()
		log_combat(attacker, defender, "swept off feet (Judo)")
		return MARTIAL_ATTACK_SUCCESS

	if(defender.check_block(attacker, 10, attacker.name, UNARMED_ATTACK))
		return MARTIAL_ATTACK_FAIL

	add_to_streak("H", defender)
	if(check_streak(attacker, defender))
		return MARTIAL_ATTACK_SUCCESS

	attacker.do_attack_animation(defender)
	var/picked_hit_type = pick("robust", "strike", "punch")
	var/bonus_damage = 12
	defender.apply_damage(bonus_damage, BRUTE)
	playsound(defender, 'sound/effects/hit_punch.ogg', 50, TRUE, -1)
	defender.visible_message(
		span_danger("[attacker] [picked_hit_type]ed [defender]!"),
		span_userdanger("You're [picked_hit_type]ed by [attacker]!"),
		span_hear("You hear a sickening sound of flesh hitting flesh!"),
		COMBAT_MESSAGE_RANGE,
		attacker,
	)
	to_chat(attacker, span_danger("You [picked_hit_type] [defender]!"))
	log_combat(attacker, defender, "attacked ([picked_hit_type]'d)(judo)")
	return MARTIAL_ATTACK_SUCCESS

/datum/martial_art/judo/disarm_act(mob/living/attacker, mob/living/defender)
	var/datum/component/judo_state/state = attacker.GetComponent(/datum/component/judo_state)
	if(!state)
		return MARTIAL_ATTACK_FAIL

	add_to_streak("D", defender)
	if(check_streak(attacker, defender))
		return MARTIAL_ATTACK_SUCCESS

	if(defender.check_block(attacker, 0, attacker.name, UNARMED_ATTACK))
		return MARTIAL_ATTACK_FAIL

	if(attacker == defender)
		return MARTIAL_ATTACK_FAIL
	return MARTIAL_ATTACK_INVALID

/datum/martial_art/judo/grab_act(mob/living/attacker, mob/living/defender)
	var/datum/component/judo_state/state = attacker.GetComponent(/datum/component/judo_state)
	if(!state)
		return MARTIAL_ATTACK_FAIL

	if(attacker == defender)
		return MARTIAL_ATTACK_INVALID

	if(defender.check_block(attacker, 0, attacker.name, UNARMED_ATTACK))
		return MARTIAL_ATTACK_FAIL

	add_to_streak("G", defender)
	if(check_streak(attacker, defender))
		return MARTIAL_ATTACK_SUCCESS

	if(state.grabbed_mob)
		return MARTIAL_ATTACK_INVALID

	if(attacker.body_position == LYING_DOWN && defender.body_position == LYING_DOWN)
		defender.apply_damage(5, STAMINA)
		to_chat(attacker, span_notice("You struggle on the ground with [defender]."))
		log_combat(attacker, defender, "grappled (Judo)")
		return MARTIAL_ATTACK_SUCCESS

	if(attacker.body_position == LYING_DOWN)
		if(defender.has_status_effect(/datum/status_effect/staggered))
			defender.Knockdown(3 SECONDS)
			defender.remove_status_effect(/datum/status_effect/staggered)
			defender.visible_message(
				span_danger("[attacker] drags [defender] down!"),
				span_userdanger("[attacker] drags you down!"),
				span_hear("You hear a thud!"),
				null,
				attacker,
			)
			to_chat(attacker, span_danger("You drag [defender] down to the ground!"))
			reset_streak()
			log_combat(attacker, defender, "dragged down (Judo)")
			return MARTIAL_ATTACK_SUCCESS
		else
			defender.apply_status_effect(/datum/status_effect/staggered)
			to_chat(attacker, span_warning("You stagger [defender]! Any attack will bring them down."))
			to_chat(defender, span_warning("[attacker] sweeps at your legs, staggering you!"))
			log_combat(attacker, defender, "staggered (Judo)")
			return MARTIAL_ATTACK_SUCCESS

	return MARTIAL_ATTACK_INVALID

/datum/martial_art/judo/help_act(mob/living/attacker, mob/living/defender)
	var/datum/component/judo_state/state = attacker.GetComponent(/datum/component/judo_state)
	if(!state)
		return MARTIAL_ATTACK_FAIL

	add_to_streak("E", defender)
	if(check_streak(attacker, defender))
		return MARTIAL_ATTACK_SUCCESS

	if(defender.body_position == LYING_DOWN)
		defender.Stun(0.5 SECONDS)
		return MARTIAL_ATTACK_SUCCESS

	attacker.changeNext_move(CLICK_CD_MELEE / 4)
	return MARTIAL_ATTACK_SUCCESS

//прерывание комбо
/datum/martial_art/judo/proc/valid_start(mob/living/attacker, mob/living/defender)
	if(!length(streak))
		return TRUE

	if(findtext(GB_SEG_1, streak) == 1 || findtext(GB_SEG_2, streak) == 1 || findtext(GB_SEG_3, streak) == 1)
		return TRUE

	if(attacker.body_position == STANDING_UP)
		if(findtext(THROW_COMBO, streak) == 1) return TRUE
		if(findtext(SPIN_COMBO, streak) == 1) return TRUE
		if(findtext(WHIRL_COMBO, streak) == 1) return TRUE

	if(attacker.body_position == LYING_DOWN && defender.body_position == LYING_DOWN)
		if(findtext(GROUND_COMBO, streak) == 1) return TRUE
		if(findtext(FISTING_COMBO, streak) == 1) return TRUE
		if(findtext("GD", streak) == 1) return TRUE
		if(findtext("GH", streak) == 1) return TRUE

	return FALSE


/datum/martial_art/judo/proc/check_streak(mob/living/attacker, mob/living/defender)
	var/datum/component/judo_state/state = attacker.GetComponent(/datum/component/judo_state)
	if(!state)
		return FALSE

	if(!valid_start(attacker, defender))
		reset_streak()
		return FALSE

	// ===ГОЛДЕН БЛАСТ===
	if(findtext(streak, GB_SEG_3))
		if(state.get_tier() >= 2)
			reset_streak()
			return golden_blast_3(attacker, defender)
		else
			reset_streak()
			return FALSE

	if(findtext(streak, GB_SEG_2))
		if(state.get_tier() >= 1)
			reset_streak()
			return golden_blast_2(attacker, defender)
		else
			reset_streak()
			return FALSE

	if(findtext(streak, GB_SEG_1))
		reset_streak()
		return golden_blast_1(attacker, defender)

	// ===СТОЙКА===
	if(attacker.body_position == STANDING_UP)
		if(streak == WHIRL_COMBO)
			if(state.get_tier() >= 2)
				reset_streak()
				return whirl(attacker, defender)
			else
				reset_streak()
				return FALSE

		if(streak == SPIN_COMBO)
			if(state.get_tier() >= 1)
				reset_streak()
				return Throw2(attacker, defender)
			else
				reset_streak()
				return FALSE

		if(streak == THROW_COMBO)
			reset_streak()
			return Throw(attacker, defender)

	// ===ПАРТЕР===
	if(attacker.body_position == LYING_DOWN && defender.body_position == LYING_DOWN)
		if(streak == FISTING_COMBO)
			if(state.get_tier() >= 2)
				reset_streak()
				return fisting(attacker, defender)
			else
				reset_streak()
				return FALSE

		if(streak == "GD")
			if(state.get_tier() >= 1)
				reset_streak()
				return knee_strike(attacker, defender)
			else
				reset_streak()
				return FALSE

		if(streak == "GH")
			if(state.get_tier() >= 1)
				reset_streak()
				return kneebar(attacker, defender)
			else
				reset_streak()
				return FALSE

		if(streak == "GG")
			reset_streak()
			return ground(attacker, defender)

	return FALSE

// ============= ГОЛДЕН БЛАСТ =============
/datum/martial_art/judo/proc/golden_blast_1(mob/living/attacker, mob/living/defender)
	defender.Stun(3 SECONDS)
	defender.apply_damage(20, STAMINA)
	do_sparks(5, FALSE, defender)
	defender.SpinAnimation(10, 1)
	defender.set_confusion(7 SECONDS)
	defender.visible_message(
		span_danger("[attacker] hits [defender] with a flurry of strikes!"),
		span_userdanger("[attacker] hits you with a flurry!"),
		span_hear("You hear a series of slaps!"),
		null,
		attacker,
	)
	to_chat(attacker, span_danger("You hit [defender] with a flurry of strikes!"))
	play_style_sound(attacker, 1)
	log_combat(attacker, defender, "golden blast1 ([src])")

	var/datum/component/judo_state/state = attacker.GetComponent(/datum/component/judo_state)
	state.set_tier(1)
	state.refresh_timer(attacker, src)
	return TRUE

/datum/martial_art/judo/proc/golden_blast_2(mob/living/attacker, mob/living/defender)
	defender.Paralyze(3 SECONDS)
	defender.apply_damage(35, STAMINA)
	do_sparks(5, FALSE, defender)
	defender.SpinAnimation(10, 1)
	defender.set_confusion(7 SECONDS)
	defender.visible_message(
		span_danger("[attacker] strikes [defender] with a devastating combo!"),
		span_userdanger("[attacker] strikes you with a devastating combo!"),
		span_hear("You hear a sickening crunch!"),
		null,
		attacker,
	)
	to_chat(attacker, span_danger("You strike [defender] with a devastating combo!"))
	play_style_sound(attacker, 2)
	log_combat(attacker, defender, "golden blast2 ([src])")

	var/datum/component/judo_state/state = attacker.GetComponent(/datum/component/judo_state)
	state.set_tier(2)
	state.refresh_timer(attacker, src)
	return TRUE

/datum/martial_art/judo/proc/golden_blast_3(mob/living/attacker, mob/living/defender)
	defender.apply_damage(150, STAMINA)
	do_sparks(5, FALSE, defender)
	defender.SpinAnimation(10, 1)
	defender.Knockdown(30 SECONDS)
	defender.set_confusion(30 SECONDS)
	attacker.say("GOLDEN BLAST!")
	defender.visible_message(
		span_danger("[attacker] delivers the final blow to [defender]!"),
		span_userdanger("[attacker] delivers the final blow to you!"),
		span_hear("You hear a loud crash!"),
		null,
		attacker,
	)
	to_chat(attacker, span_danger("You deliver the final blow to [defender]!"))
	play_style_sound(attacker, 3)
	log_combat(attacker, defender, "golden blast3 ([src])")

	var/datum/component/judo_state/state = attacker.GetComponent(/datum/component/judo_state)
	state.set_tier(3)
	state.refresh_timer(attacker, src)
	return TRUE

// ============= СТОЙКА =============
/datum/martial_art/judo/proc/Throw(mob/living/attacker, mob/living/defender)
	if(attacker.body_position != STANDING_UP)
		return FALSE
	if(defender.body_position != STANDING_UP)
		return FALSE

	attacker.do_attack_animation(defender)
	playsound(attacker, 'sound/items/weapons/slam.ogg', 50, TRUE, -1)
	play_style_sound(attacker, 1)

	defender.visible_message(
		span_danger("[attacker] grabs [defender] and starts spinning!"),
		span_userdanger("[attacker] spins you!"),
		span_hear("You hear the sound of swirling air!"),
		null,
		attacker,
	)
	to_chat(attacker, span_danger("You whirl [defender]!"))

	attacker.start_pulling(defender)
	defender.Stun(3 SECONDS)

	attacker.setDir(turn(attacker.dir, 90))
	var/turf/side_turf = get_step(attacker, attacker.dir)
	var/turf/start_turf = defender.loc
	var/direction = get_dir(defender, attacker)

	if((start_turf && isturf(start_turf) && start_turf.Exit(defender, direction)) && (side_turf && isturf(side_turf) && side_turf.Enter(attacker)))
		defender.forceMove(side_turf)
		defender.setDir(direction)

	addtimer(CALLBACK(src, PROC_REF(finish_throw), attacker, defender), 0.25 SECONDS)
	return TRUE

/datum/martial_art/judo/proc/finish_throw(mob/living/attacker, mob/living/defender)
	if(!attacker || !defender)
		return

	var/back_dir = turn(attacker.dir, 180)
	var/turf/behind_attacker = get_step(attacker, back_dir)

	if(behind_attacker && !behind_attacker.density)
		defender.forceMove(behind_attacker)
		defender.dir = turn(defender.dir, 180)
	else
		defender.forceMove(attacker.loc)

	attacker.stop_pulling()

	defender.apply_damage(15, OXY)
	defender.apply_damage(30, STAMINA)
	defender.Paralyze(7 SECONDS)
	defender.Knockdown(7 SECONDS)

	defender.visible_message(
		span_danger("[attacker] slams [defender] into the ground!"),
		span_userdanger("You're slammed into the ground by [attacker]!"),
		span_hear("You hear a sickening thud!"),
		null,
		attacker,
	)
	to_chat(attacker, span_danger("You slam [defender] into the ground!"))
	log_combat(attacker, defender, "slammed T1 (Judo)")

	var/datum/component/judo_state/state = attacker.GetComponent(/datum/component/judo_state)
	if(state)
		state.set_tier(1)
		state.refresh_timer(attacker, src)

/datum/martial_art/judo/proc/Throw2(mob/living/attacker, mob/living/defender)
	if(defender.body_position != LYING_DOWN)
		attacker.do_attack_animation(defender)
		playsound(attacker, 'sound/items/weapons/slam.ogg', 50, TRUE, -1)
		play_style_sound(attacker, 2)
		playsound(get_turf(attacker), 'sound/effects/magic/tail_swing.ogg', 50, TRUE)
		defender.SpinAnimation(10, 1)
		defender.apply_damage(15, STAMINA)
		defender.Paralyze(7 SECONDS)
		defender.Knockdown(7 SECONDS)

		defender.visible_message(
			span_danger("[attacker] brutally throws [defender] down!"),
			span_userdanger("You're brutally thrown down by [attacker]!"),
			span_hear("You hear a sickening thud!"),
			null,
			attacker,
		)
		to_chat(attacker, span_danger("You brutally throw [defender] down!"))
		log_combat(attacker, defender, "slammed T2 (Judo)")

		var/datum/component/judo_state/state = attacker.GetComponent(/datum/component/judo_state)
		if(!state)
			return FALSE
		state.set_tier(2)
		state.refresh_timer(attacker, src)
		return TRUE

	attacker.do_attack_animation(defender)
	playsound(attacker, 'sound/effects/woodhit.ogg', 50, TRUE, -1)
	playsound(attacker, 'sound/items/weapons/slam.ogg', 50, TRUE, -1)
	play_style_sound(attacker, 2)

	defender.SpinAnimation(10, 1)
	animate(defender, pixel_y = defender.base_pixel_y + 14, time = 3, easing = LINEAR_EASING)
	addtimer(CALLBACK(src, PROC_REF(finish_throw2), attacker, defender), 0.7 SECONDS)
	return TRUE

/datum/martial_art/judo/proc/finish_throw2(mob/living/attacker, mob/living/defender)
	if(!attacker || !defender)
		return

	animate(defender, pixel_y = defender.base_pixel_y, time = 0.5, easing = LINEAR_EASING)
	defender.dir = turn(defender.dir, 180)
	defender.apply_damage(30, STAMINA)
	defender.Paralyze(7 SECONDS)
	defender.Knockdown(7 SECONDS)

	defender.visible_message(
		span_danger("[attacker] strikes [defender] on the ground!"),
		span_userdanger("You're struck by [attacker] on the ground!"),
		span_hear("You hear a sickening thud!"),
		null,
		attacker,
	)
	to_chat(attacker, span_danger("You strike [defender] on the ground!"))
	log_combat(attacker, defender, "T2 ground strike (Judo)")

	var/datum/component/judo_state/state = attacker.GetComponent(/datum/component/judo_state)
	if(!state)
		return FALSE
	state.set_tier(2)
	state.refresh_timer(attacker, src)
	return TRUE

/datum/martial_art/judo/proc/whirl(mob/living/attacker, mob/living/defender)
	set waitfor = FALSE
	if(attacker.body_position != STANDING_UP)
		return FALSE

	defender.visible_message(
		span_danger("[attacker] grabs [defender] and starts spinning!"),
		span_userdanger("[attacker] spins you!"),
		span_hear("You hear the sound of swirling air!"),
		null,
		attacker,
	)
	to_chat(attacker, span_danger("You whirl [defender]!"))
	attacker.emote("scream")
	playsound(get_turf(attacker), 'sound/effects/magic/tail_swing.ogg', 50, TRUE)
	play_style_sound(attacker, 3)
	attacker.start_pulling(defender)
	defender.Stun(3 SECONDS)
	for (var/i in 1 to 8)
		if (QDELETED(attacker) || QDELETED(defender) || get_dist(attacker, defender) > 1)
			to_chat(attacker, span_warning("You lose [defender]!"))
			attacker.stop_pulling()
			return FALSE

		attacker.setDir(turn(attacker.dir, 90))
		var/turf/T = get_step(attacker, attacker.dir)
		var/turf/S = defender.loc
		var/direction = get_dir(defender, attacker)

		if ((S && isturf(S) && S.Exit(defender, direction)) && (T && isturf(T) && T.Enter(attacker)))
			defender.forceMove(T)
			defender.setDir(direction)

		sleep(0.4)

	if (attacker && defender)
		attacker.stop_pulling()
		defender.forceMove(attacker.loc)
		defender.visible_message(
			span_danger("[attacker] throws [defender] with immense force!"),
			span_userdanger("You were thrown by [attacker]!"),
			span_hear("You hear a loud crash!"),
			null,
			attacker,
		)
		to_chat(attacker, span_danger("You throw [defender]!"))
		playsound(attacker.loc, 'sound/items/weapons/slam.ogg', 50, TRUE)
		var/turf/T = get_edge_target_turf(attacker, attacker.dir)
		if (T && isturf(T))
			if (!IS_UNCONSCIOUS_OR_CRIT(defender))
				defender.emote("scream")
			defender.throw_at(T, 4, 3, attacker, TRUE, TRUE, callback = CALLBACK(defender, TYPE_PROC_REF(/mob/living, Paralyze), 20))
			defender.apply_damage(90, STAMINA)
			log_combat(attacker, defender, "whirled (Judo)")

	var/datum/component/judo_state/state = attacker.GetComponent(/datum/component/judo_state)
	if(state)
		state.set_tier(3)
		state.refresh_timer(attacker, src)
	return TRUE
// ============= ПАРТЕР =============
/datum/martial_art/judo/proc/ground(mob/living/attacker, mob/living/defender)
	if(attacker.body_position != LYING_DOWN || defender.body_position != LYING_DOWN)
		return FALSE

	var/datum/component/judo_state/state = attacker.GetComponent(/datum/component/judo_state)
	if(!state || state.grabbed_mob)
		return FALSE

	attacker.visible_message(span_danger("[attacker] starts to grapple [defender]!"), span_notice("You start to grapple [defender]..."))
	if(!do_after(attacker, 1 SECONDS, target = defender))
		to_chat(attacker, span_warning("Your grapple was interrupted!"))
		return FALSE

	state.grabbed_mob = defender
	state.has_twisted = FALSE
	attacker.Immobilize(5 SECONDS)
	defender.Knockdown(5 SECONDS)
	defender.drop_all_held_items()
	defender.visible_message(
		span_danger("[attacker] locks [defender] in a grapple!"),
		span_userdanger("[attacker] locks you in a grapple!"),
		span_hear("You hear sounds of struggle!"),
		null,
		attacker,
	)
	to_chat(attacker, span_danger("You lock [defender] in a grapple!"))
	log_combat(attacker, defender, "grappled (Judo)")

	for (var/i in 1 to 5)
		if (state.grabbed_mob != defender)
			break

		if (!do_after(attacker, 1 SECONDS, target = defender))
			to_chat(attacker, span_warning("Your hold on [defender] was broken!"))
			end_ground(attacker, defender)
			defender.Knockdown(3 SECONDS)
			return FALSE

		defender.apply_damage(10, STAMINA)
		to_chat(attacker, span_notice("You continue to exhaust [defender]."))

	if (state.grabbed_mob == defender)
		to_chat(attacker, span_danger("You have fully exhausted [defender]!"))
		end_ground(attacker, defender)

	defender.Knockdown(3 SECONDS)
	play_style_sound(attacker, 1)

	state.set_tier(1)
	state.refresh_timer(attacker, src)
	return TRUE

/datum/martial_art/judo/proc/twist(mob/living/attacker, mob/living/defender)
	var/datum/component/judo_state/state = attacker.GetComponent(/datum/component/judo_state)
	if(!state || state.grabbed_mob != defender)
		return FALSE

	var/obj/item/bodypart/arm = pick(list(
		defender.get_bodypart(BODY_ZONE_L_ARM),
		defender.get_bodypart(BODY_ZONE_R_ARM)
	))
	if(!arm)
		return FALSE

	attacker.do_attack_animation(defender)
	defender.apply_damage(25, BRUTE, arm.body_zone)
	defender.apply_damage(20, STAMINA)
	defender.Paralyze(5 SECONDS)
	defender.visible_message(
		span_danger("[attacker] violently twists [defender]'s arm!"),
		span_userdanger("[attacker] violently twists your arm!"),
		span_hear("You hear a sickening crunch!"),
		null,
		attacker,
	)
	to_chat(attacker, span_danger("You violently twist [defender]'s arm!"))
	play_style_sound(attacker, 2)
	log_combat(attacker, defender, "twisted arm (Judo)")
	state.has_twisted = TRUE
	end_ground(attacker, defender)
	reset_streak()
	state.set_tier(1)
	state.refresh_timer(attacker, src)
	return TRUE

/datum/martial_art/judo/proc/knee_strike(mob/living/attacker, mob/living/defender)
	var/datum/component/judo_state/state = attacker.GetComponent(/datum/component/judo_state)
	if(!state)
		return FALSE
	if(attacker.body_position != LYING_DOWN || defender.body_position != LYING_DOWN)
		return FALSE

	attacker.set_body_position(STANDING_UP)
	attacker.update_transform(1)

	attacker.emote("jump")
	attacker.do_attack_animation(defender)
	defender.apply_damage(20, BRUTE)
	defender.apply_damage(30, STAMINA)
	defender.Paralyze(3 SECONDS)
	defender.visible_message(
		span_danger("[attacker] drives a knee into [defender] while getting up!"),
		span_userdanger("[attacker] drives a knee into you!"),
		span_hear("You hear a sickening sound of flesh hitting flesh!"),
		null,
		attacker,
	)
	to_chat(attacker, span_danger("You drive a knee into [defender]!"))
	play_style_sound(attacker, 2)
	log_combat(attacker, defender, "knee strike (Judo)")
	end_ground(attacker, defender)
	state.set_tier(2)
	state.refresh_timer(attacker, src)
	playsound(attacker, 'sound/effects/hit_punch.ogg', 50, TRUE, -1)
	return TRUE

/datum/martial_art/judo/proc/kneebar(mob/living/attacker, mob/living/defender)
	var/datum/component/judo_state/state = attacker.GetComponent(/datum/component/judo_state)
	if(!state)
		return FALSE
	if(attacker.body_position != LYING_DOWN || defender.body_position != LYING_DOWN)
		return FALSE

	to_chat(attacker, span_notice("You start to maneuver into a kneebar..."))

	for (var/i in 1 to 3)
		defender.Paralyze(2 SECONDS)
		attacker.Immobilize(2 SECONDS)

		if(!do_after(attacker, 1.5 SECONDS, target = defender))
			to_chat(attacker, span_warning("Your kneebar attempt failed!"))
			defender.Knockdown(3 SECONDS)
			return FALSE
		to_chat(attacker, span_notice("Step [i]/3: You apply pressure to the leg..."))

	var/obj/item/bodypart/leg = pick(list(
		defender.get_bodypart(BODY_ZONE_L_LEG),
		defender.get_bodypart(BODY_ZONE_R_LEG)
	))
	if(!leg)
		return FALSE

	attacker.do_attack_animation(defender)
	defender.apply_damage(20, BRUTE, leg.body_zone)
	defender.apply_damage(30, STAMINA)
	defender.Knockdown(10 SECONDS)
	defender.visible_message(
		span_danger("[attacker] locks [defender]'s leg in a kneebar!"),
		span_userdanger("[attacker] locks your leg in a kneebar!"),
		span_hear("You hear a sickening crunch!"),
		null,
		attacker,
	)
	to_chat(attacker, span_danger("You lock [defender]'s leg in a kneebar!"))
	play_style_sound(attacker, 2)
	log_combat(attacker, defender, "kneebar (Judo)")
	end_ground(attacker, defender)
	state.set_tier(2)
	state.refresh_timer(attacker, src)
	playsound(attacker, 'sound/effects/hit_kick.ogg', 50, TRUE, -1)
	return TRUE

/datum/martial_art/judo/proc/fisting(mob/living/attacker, mob/living/defender)
	var/datum/component/judo_state/state = attacker.GetComponent(/datum/component/judo_state)
	if(!state)
		return FALSE

	attacker.visible_message(span_danger("[attacker] prepares to deliver a brutal move to [defender]!"), span_notice("You prepare your brutal move..."))
	if(!do_after(attacker, 2 SECONDS, target = defender))
		to_chat(attacker, span_warning("Your move was interrupted!"))
		return FALSE

	defender.forceMove(attacker.loc)
	attacker.do_attack_animation(defender)
	attacker.say("Your ass is mine!")
	to_chat(attacker, span_danger("You have fisted [defender]!"))
	to_chat(defender, span_userdanger("You feel a painful sensation as [attacker] fisted you!"))
	defender.visible_message(
		span_danger("[attacker] performs a brutal move on [defender]!"),
		span_userdanger("[attacker] performs a brutal move on you!"),
		span_hear("You hear a sickening sound!"),
		null,
		attacker,
	)
	defender.emote("scream")

	if(attacker.body_position == LYING_DOWN)
		attacker.set_body_position(STANDING_UP)
		attacker.update_transform(1)
		attacker.emote("jump")

	defender.apply_damage(70, STAMINA)
	defender.apply_damage(20, BRUTE)
	play_style_sound(attacker, 3)
	log_combat(attacker, defender, "fisted (Judo)")
	end_ground(attacker, defender)
	state.set_tier(3)
	state.refresh_timer(attacker, src)
	playsound(attacker, 'sound/effects/gachi.ogg', 50, TRUE, -1)
	playsound(attacker, 'sound/effects/wounds/pierce1.ogg', 50, TRUE, -1)
	return TRUE

/datum/martial_art/judo/proc/end_ground(mob/living/attacker, mob/living/defender)
	var/datum/component/judo_state/state = attacker.GetComponent(/datum/component/judo_state)
	if(!state)
		return
	state.grabbed_mob = null
	state.grabbed_timer = null
	attacker.SetImmobilized(0)
	defender.SetImmobilized(0)

#undef THROW_COMBO
#undef SPIN_COMBO
#undef GROUND_COMBO
#undef KNEE_STRIKE_COMBO
#undef KNEE_BAR_COMBO
#undef WHIRL_COMBO
#undef FISTING_COMBO
#undef GB_SEG_1
#undef GB_SEG_2
#undef GB_SEG_3
