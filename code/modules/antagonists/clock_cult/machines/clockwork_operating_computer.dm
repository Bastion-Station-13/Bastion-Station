//operating computer that starts with all surgeries excluding a few like necrotic revival
/obj/machinery/computer/operating/clockwork
	name = "Clockwork Operating Computer"
	desc = "A device containing (most) of the surgery secrets of the universe."
	icon_keyboard = "ratvar_key1"
	icon_state = "ratvarcomputer"
	clockwork = TRUE
	///list of surgeries we get on Init()
	var/static/list/added_surgeries = list(
		/datum/surgery_operation/organ/lobotomy,
		/datum/surgery_operation/organ/pacify,
		/datum/surgery_operation/basic/viral_bonding,
		/datum/surgery_operation/organ/fix_wings,
		/datum/surgery_operation/basic/tend_wounds/upgraded/master,
		/datum/surgery_operation/basic/tend_wounds/combo/upgraded/master,
		/datum/surgery_operation/basic/robot_repair/upgraded/experimental,
	)

/obj/machinery/computer/operating/clockwork/Initialize(mapload)
	. = ..()
	advanced_surgeries |= added_surgeries
	advanced_surgeries |= subtypesof(/datum/surgery_operation/limb/bioware)
