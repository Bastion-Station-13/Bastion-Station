/// Surgery operations anyone abducting for the mothership can use to swap a heart for a gland
GLOBAL_LIST_INIT(abductor_surgery_operations, list(
	/datum/surgery_operation/limb/incise_skin/abductor,
	/datum/surgery_operation/limb/retract_skin/abductor,
	/datum/surgery_operation/limb/clamp_bleeders/abductor,
	/datum/surgery_operation/limb/unclamp_bleeders/abductor,
	/datum/surgery_operation/limb/close_skin/abductor,
	/datum/surgery_operation/limb/organ_manipulation/internal/abductor,
))

/datum/species/abductor/proc/add_abductor_surgeries(datum/source, mob/living/patient, list/operations)
	SIGNAL_HANDLER
	operations |= GLOB.abductor_surgery_operations

/obj/item/implant/abductor/proc/add_abductor_surgeries(datum/source, mob/living/patient, list/operations)
	SIGNAL_HANDLER
	operations |= GLOB.abductor_surgery_operations
