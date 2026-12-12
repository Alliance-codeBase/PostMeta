/obj/effect/mapping_helpers/airlock/access/any/security/brig_physician
	name = "brig physician"

// use this to mark airlock as brig-physician only, potentially preventing redshirts from hoarding meds on a roundstart
/obj/effect/mapping_helpers/airlock/access/any/security/brig_physician/get_access()
	return list(ACCESS_BRIG_PHYSICIAN, ACCESS_HOS)
