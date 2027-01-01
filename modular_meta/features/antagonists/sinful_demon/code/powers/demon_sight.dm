/datum/component/infernal_sight
	var/atom/movable/screen/fullscreen/infernal_sight/screen_overlay
	var/sight_color = COLOR_MEDIUM_DARK_RED
	var/list/color_cutoffs = list(25, 5, 5)

/datum/component/infernal_sight/Initialize(new_color, list/new_cutoffs)
	if(!isliving(parent))
		return COMPONENT_INCOMPATIBLE

	if(new_color)
		sight_color = new_color
	if(new_cutoffs)
		color_cutoffs = new_cutoffs

	var/mob/living/owner = parent
	RegisterSignal(owner, COMSIG_MOB_UPDATE_SIGHT, PROC_REF(on_update_sight))
	RegisterSignal(owner, COMSIG_MOB_LOGIN, PROC_REF(apply_screen_effect))

	owner.update_sight()
	apply_screen_effect(owner)

/datum/component/infernal_sight/proc/update_sight_color(new_color, list/new_cutoffs)
	sight_color = new_color
	color_cutoffs = new_cutoffs
	var/mob/living/owner = parent
	if(!QDELETED(owner))
		owner.update_sight()
		if(screen_overlay)
			screen_overlay.color = sight_color

/datum/component/infernal_sight/proc/on_update_sight(mob/living/source)
	SIGNAL_HANDLER
	source.lighting_cutoff = max(source.lighting_cutoff, 25)
	source.lighting_color_cutoffs = color_cutoffs.Copy()

/datum/component/infernal_sight/proc/apply_screen_effect(mob/living/source)
	SIGNAL_HANDLER
	if(!source.client)
		return
	screen_overlay = source.overlay_fullscreen("infernal_sight", /atom/movable/screen/fullscreen/infernal_sight)
	if(screen_overlay)
		screen_overlay.color = sight_color

/datum/component/infernal_sight/Destroy(force)
	var/mob/living/owner = parent
	UnregisterSignal(owner, list(COMSIG_MOB_UPDATE_SIGHT, COMSIG_MOB_LOGIN))
	if(!QDELETED(owner))
		owner.clear_fullscreen("infernal_sight")
		owner.update_sight()
	screen_overlay = null
	return ..()

/atom/movable/screen/fullscreen/infernal_sight
	icon_state = "passage1"
	color = COLOR_MEDIUM_DARK_RED
	alpha = 100
