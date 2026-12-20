/obj/machinery/vending/security/Initialize(mapload)
	// (RefreshParts -> build_inventories -> restock), so the item must be added BEFORE the parent call.
	premium += list(/obj/item/storage/belt/security/judo = 3)
	. = ..()
