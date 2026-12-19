/datum/surgery_operation/limb/dna_recovery
	name = "recover DNA"
	rnd_name = "DNA Recovery"
	desc = "Repair what is left of a patient's damaged DNA."
	rnd_desc = "An experimental surgical procedure that could fix the DNA from dead bodies. Requires rezadone, amanitin, or entropic polypnium."
	implements = list(
		/obj/item/reagent_containers/syringe = 1,
		/obj/item/pen = 3.33,
	)
	time = 15 SECONDS
	operation_flags = OPERATION_LOCKED | OPERATION_NOTABLE
	required_bodytype = ~BODYTYPE_ROBOTIC
	all_surgery_states_required = SURGERY_SKIN_OPEN|SURGERY_BONE_SAWED|SURGERY_VESSELS_CLAMPED
	var/list/required_chems = list(
		/datum/reagent/medicine/rezadone,
		/datum/reagent/toxin/amanitin,
		/datum/reagent/consumable/entpoly,
	)

/datum/surgery_operation/limb/dna_recovery/get_default_radial_image()
	return image(/obj/item/reagent_containers/syringe)

/datum/surgery_operation/limb/dna_recovery/all_required_strings()
	. = list("operate on head (target head)") + ..()
	. += "the patient must be husked or drained of DNA"

/datum/surgery_operation/limb/dna_recovery/any_required_strings()
	. = ..()
	for(var/datum/reagent/chem as anything in required_chems)
		. += "the patient must be dosed with [chem::name]"

/datum/surgery_operation/limb/dna_recovery/state_check(obj/item/bodypart/limb)
	if(limb.body_zone != BODY_ZONE_HEAD)
		return FALSE
	if(!HAS_TRAIT_FROM(limb.owner, TRAIT_BADDNA, CHANGELING_DRAIN) && !HAS_TRAIT(limb.owner, TRAIT_HUSK))
		return FALSE
	for(var/chem in required_chems)
		if(limb.owner.reagents?.has_reagent(chem))
			return TRUE
	return FALSE

/datum/surgery_operation/limb/dna_recovery/on_preop(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	display_results(
		surgeon,
		limb.owner,
		span_notice("You begin to mend what's left of [limb.owner]'s DNA..."),
		span_notice("[surgeon] begins to tinker with [limb.owner]'s brain..."),
		span_notice("[surgeon] begins to perform surgery on [limb.owner]'s brain."),
	)

/datum/surgery_operation/limb/dna_recovery/on_success(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	display_results(
		surgeon,
		limb.owner,
		span_notice("You succeed in fixing some of [limb.owner]'s DNA!"),
		span_notice("[surgeon] successfully repairs some of [limb.owner]'s DNA"),
		span_notice("[surgeon] completes the surgery on [limb.owner]'s brain."),
	)
	REMOVE_TRAIT(limb.owner, TRAIT_BADDNA, CHANGELING_DRAIN)
	limb.owner.cure_husk()
