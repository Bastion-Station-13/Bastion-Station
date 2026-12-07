/datum/surgery_operation/organ/debond_nif
	name = "debond NIF"
	desc = "Permanently removes a bonded NIF from the patient. Requires the patient to mentally prepare for debonding."
	implements = list(
		TOOL_SCALPEL = 1,
		/obj/item/melee/energy/sword = 1.33,
		/obj/item/knife = 1.54,
		/obj/item/shard = 2.22,
		/obj/item = 3.33,
	)
	time = 5 SECONDS
	preop_sound = 'sound/items/handling/surgery/scalpel1.ogg'
	success_sound = 'sound/items/handling/surgery/scalpel2.ogg'
	operation_flags = OPERATION_NOTABLE
	target_type = /obj/item/organ/internal/cyberimp/brain/nif
	required_organ_flag = NONE
	all_surgery_states_required = SURGERY_SKIN_OPEN|SURGERY_ORGANS_CUT|SURGERY_BONE_SAWED|SURGERY_VESSELS_CLAMPED

/datum/surgery_operation/organ/debond_nif/get_default_radial_image()
	return image(/obj/item/scalpel)

/datum/surgery_operation/organ/debond_nif/get_any_tool()
	return "Any sharp item"

/datum/surgery_operation/organ/debond_nif/tool_check(obj/item/tool)
	return tool.get_sharpness() || implements[tool.tool_behaviour]

/datum/surgery_operation/organ/debond_nif/state_check(obj/item/organ/internal/cyberimp/brain/nif/organ)
	var/obj/item/bodypart/limb = organ.get_surgery_limb()
	if(!(limb?.bodytype & BODYTYPE_ORGANIC))
		return FALSE
	return organ.is_calibrated && organ.owner.stat != DEAD && organ.owner.client && organ.owner.get_organ_slot(ORGAN_SLOT_BRAIN)

/datum/surgery_operation/organ/debond_nif/pre_preop(obj/item/organ/internal/cyberimp/brain/nif/organ, mob/living/surgeon, obj/item/tool, list/operation_args)
	var/mob/living/patient = organ.owner
	if(tgui_alert(patient, "Would you like to have your NIF debonded from you by [surgeon]?", "NIF Debonding", list("Yes", "No"), timeout = 5 SECONDS) != "Yes")
		if(surgeon && patient)
			patient.balloon_alert(surgeon, "unwilling!")
		return FALSE
	return TRUE

/datum/surgery_operation/organ/debond_nif/on_preop(obj/item/organ/internal/cyberimp/brain/nif/organ, mob/living/surgeon, obj/item/tool, list/operation_args)
	display_results(
		surgeon,
		organ.owner,
		span_notice("You begin to <i>carefully</i> cut the threads of the NIF in [organ.owner]..."),
		span_notice("[surgeon] begins to <i>carefully</i> cut the threads of the NIF in [organ.owner]."),
		span_notice("[surgeon] begins to <i>carefully</i> cut something in [organ.owner]'s head."),
	)
	display_pain(organ.owner, "You feel painful zaps in your head!")

/datum/surgery_operation/organ/debond_nif/on_success(obj/item/organ/internal/cyberimp/brain/nif/organ, mob/living/surgeon, obj/item/tool, list/operation_args)
	var/mob/living/carbon/human/patient = organ.owner
	var/obj/item/organ/internal/brain/brain = patient.get_organ_slot(ORGAN_SLOT_BRAIN)
	if(!istype(brain))
		to_chat(surgeon, span_warning("They need a brain, dingus!"))
		return

	if(!brain.modular_persistence)
		to_chat(surgeon, span_cultlarge("The ethereal forces of reality forbid debonding the NIF! Okay seriously, tell an admin lmao."))
		CRASH("[surgeon.ckey] attempted NIF debonding for [patient.ckey], but no modular persistence datum was found. This shouldn't happen.")

	display_results(
		surgeon,
		patient,
		span_notice("You successfully cut the NIF free from [patient]."),
		span_notice("[surgeon] successfully cuts the NIF free from [patient]."),
		span_notice("[surgeon] finishes performing surgery on [patient]'s head."),
	)
	organ.Remove(patient)
	INVOKE_ASYNC(surgeon, TYPE_PROC_REF(/mob, put_in_hands), organ)

	patient.save_nif_data(brain.modular_persistence, remove_nif = TRUE)
	patient.save_individual_persistence()

/datum/surgery_operation/organ/debond_nif/on_failure(obj/item/organ/internal/cyberimp/brain/nif/organ, mob/living/surgeon, obj/item/tool, list/operation_args)
	display_results(
		surgeon,
		organ.owner,
		span_notice("You mess up, damaging the NIF and brain!"),
		span_notice("[surgeon] messes up, damaging the NIF and brain!"),
		span_notice("[surgeon] messes up!"),
	)
	display_pain(organ.owner, "You feel a horrible spike of pain in your head!")
	organ.owner.adjustOrganLoss(ORGAN_SLOT_BRAIN, rand(30, 50))
	organ.adjust_durability(-rand(10, 20))
