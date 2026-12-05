/obj/machinery/vending/autodrobe/Initialize(mapload)
	var/static/mm_costumes_added = FALSE
	if(!mm_costumes_added)
		mm_costumes_added = TRUE
		GLOB.autodrobe_costumes_items += list(
			/obj/item/clothing/under/costume/mm/lad/red_hawaii = 1,
			/obj/item/clothing/under/costume/mm/lad/black_hawaii = 1,
			/obj/item/clothing/shoes/laceup/mm_brown = 1,
			/obj/item/clothing/under/costume/mm/lad/maddog = 1,
			/obj/item/clothing/shoes/mm_metalcomb = 1,
			/obj/item/clothing/under/costume/mm/lad/brawler = 1,
			/obj/item/clothing/suit/costume/mm/brawler_blazer = 1,
			/obj/item/clothing/shoes/laceup/mm_lgray = 1,
		)
		GLOB.autodrobe_premium_items += list(
			/obj/item/clothing/suit/costume/sponge_dude = 1,
		)
		GLOB.autodrobe_contraband_items += list(
			/obj/item/clothing/head/costume/celebrant_headband = 2,
		)
	return ..()
