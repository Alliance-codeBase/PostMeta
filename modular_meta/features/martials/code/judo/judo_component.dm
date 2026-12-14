/datum/component/judo_state
	var/judo_tier = 0
	var/judo_flow = 0
	var/judo_tier_timer = null
	var/grabbed_mob = null
	var/grabbed_timer = null
	var/gb_progress = ""
	var/atom/movable/screen/judo_tier_hud/tier_hud = null

/datum/component/judo_state/proc/set_tier(value)
	judo_tier = value
	if(ishuman(parent))
		var/mob/living/carbon/human/H = parent
		if(H.client)
			if(!tier_hud)
				tier_hud = new()
				H.client.screen += tier_hud
			tier_hud.update_tier(value)

/datum/component/judo_state/Initialize()
	. = ..()
	if(!isliving(parent))
		return COMPONENT_INCOMPATIBLE

/datum/component/judo_state/Destroy(force)
	if(judo_tier_timer)
		deltimer(judo_tier_timer)
		judo_tier_timer = null
	if(grabbed_timer)
		deltimer(grabbed_timer)
		grabbed_timer = null
	return ..()

// Проки для доступа к переменным
/datum/component/judo_state/proc/get_tier()
	return judo_tier

/datum/component/judo_state/proc/get_flow()
	return judo_flow

/datum/component/judo_state/proc/increment_flow()
	judo_flow++

/datum/component/judo_state/proc/reset()
	judo_tier = 0
	has_twisted = FALSE
	grabbed_mob = null
	if(judo_tier_timer)
		deltimer(judo_tier_timer)
		judo_tier_timer = null
	if(grabbed_timer)
		deltimer(grabbed_timer)
		grabbed_timer = null

	if(parent && ishuman(parent))
		var/mob/living/carbon/human/H = parent
		if(H.client && tier_hud)
			tier_hud.update_tier(0)

/datum/component/judo_state/proc/refresh_timer(mob/living/attacker, datum/martial_art/judo/art)
	if(judo_tier_timer)
		deltimer(judo_tier_timer)
	judo_tier_timer = addtimer(CALLBACK(src, PROC_REF(reset)), 10 SECONDS, TIMER_UNIQUE | TIMER_STOPPABLE)

/datum/component/judo_state
	var/has_twisted = FALSE

