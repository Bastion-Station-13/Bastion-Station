/obj/item/clothing/shoes/laceup
	name = "laceup shoes"
	desc = "The height of fashion, and they're pre-polished!"
	icon_state = "laceups"
	equip_delay_other = 50
	supports_variations_flags = CLOTHING_DIGITIGRADE_MASK
<<<<<<< HEAD
=======
	bodyshapes_with_variations = BODYSHAPE_DIGITIGRADE
	clothing_flags = parent_type::clothing_flags | CARP_STYLE_FACTOR
>>>>>>> 0fc099aec (Spookycarp (ports TG Sleeping Carp rework) (#13212))

/obj/item/clothing/shoes/laceup/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/shoesteps/tap_shoes/default_off)
