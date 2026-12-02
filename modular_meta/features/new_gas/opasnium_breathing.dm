/mob/living/carbon/check_breath(datum/gas_mixture/breath)
	. = ..()

	var/opasnium_pp = 0
	var/lucky_breather_of_opasnium = src

	if(has_moles)
		opasnium_pp = breath.get_breath_partial_pressure(breath_moles[/datum/gas/opasnium])

	if(opasnium_pp)
		breath_moles[/datum/gas/opasnium] = 0
		if(opasnium_pp > gas_stimulation_min)
			to_chat(src, span_notice("О ЧЁРТ ПАРЕНЬ ЧТО ЗА... В ВОЗДУХЕ.... ЧЁРТ О БОЖЕ ОЙ...."))
			gib()
