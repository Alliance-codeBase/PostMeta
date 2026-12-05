// /mob/living/carbon/check_breath(datum/gas_mixture/breath)
// 	. = ..()

// 	if(HAS_TRAIT(src, TRAIT_GODMODE))
// 		failed_last_breath = FALSE
// 		clear_alert(ALERT_NOT_ENOUGH_OXYGEN)
// 		return

// 	if(HAS_TRAIT(src, TRAIT_NOBREATH))
// 		return

// 	// Breath may be null, so use a fallback "empty breath" for convenience.
// 	if(!breath)
// 		/// Fallback "empty breath" for convenience.
// 		var/static/datum/gas_mixture/immutable/empty_breath = new(BREATH_VOLUME)
// 		breath = empty_breath

// 	// Ensure gas volumes are present.
// 	breath.assert_gases(/datum/gas/bz, /datum/gas/carbon_dioxide, /datum/gas/freon, /datum/gas/plasma, /datum/gas/pluoxium, /datum/gas/miasma, /datum/gas/nitrous_oxide, /datum/gas/nitrium, /datum/gas/oxygen)

// 	/// The list of gases in the breath.
// 	var/list/breath_moles = breath.moles
// 	/// Indicates if there are moles of gas in the breath.
// 	var/has_moles = breath.total_moles() != 0

// 	var/opasnium_pp = 0
// 	var/lucky_breather_of_opasnium = src

// 	if(has_moles)
// 		opasnium_pp = breath.get_breath_partial_pressure(breath_moles[/datum/gas/opasnium])

// 	if(opasnium_pp)
// 		breath_moles[/datum/gas/opasnium] = 0
// 		if(opasnium_pp > 0.01)
// 			to_chat(src, span_notice("О ЧЁРТ ПАРЕНЬ ЧТО ЗА... В ВОЗДУХЕ.... ЧЁРТ О БОЖЕ ОЙ...."))
// 			gib()
