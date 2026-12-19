
/datum/surgery_operation/limb/filter_blood
	name = "blood filtration"
	rnd_name = "Hemodialysis (Blood Filtration)"
	desc = "Remove unwanted chemicals from a patient's bloodstream."
	implements = list(TOOL_BLOODFILTER = 1.05)
	time = 2.5 SECONDS
	operation_flags = OPERATION_LOOPING
	required_bodytype = ~BODYTYPE_ROBOTIC
	success_sound = 'sound/machines/ping.ogg'
	replaced_by = /datum/surgery_operation/limb/filter_blood/upgraded
	all_surgery_states_required = SURGERY_SKIN_OPEN|SURGERY_VESSELS_CLAMPED
	/// The factor by which to purge the volume of reagents in the patient's blood
	var/chem_purge_factor = 0.2
	/// The factor by which to heal the patient's toxin damage
	var/tox_heal_factor = 0

/datum/surgery_operation/limb/filter_blood/all_required_strings()
	. = list()
	. += "operate on chest (target chest)"
	. += ..()
	. += "the patient must not be husked"

/datum/surgery_operation/limb/filter_blood/get_default_radial_image()
	return image(/obj/item/blood_filter)

/datum/surgery_operation/limb/filter_blood/state_check(obj/item/bodypart/limb)
	return limb.body_zone == BODY_ZONE_CHEST && !HAS_TRAIT(limb.owner, TRAIT_HUSK)

/datum/surgery_operation/limb/filter_blood/can_loop(mob/living/patient, obj/item/bodypart/limb, mob/living/surgeon, tool, list/operation_args)
	return ..() && (has_filterable_chems(limb.owner, tool) || (tox_heal_factor && limb.owner.getToxLoss() > 0))

/datum/surgery_operation/limb/filter_blood/on_preop(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	. = ..()
	display_pain(limb.owner, "You feel a throbbing pain in your chest!")

/datum/surgery_operation/limb/filter_blood/on_success(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	var/mob/living/patient = limb.owner
	var/obj/item/blood_filter/bloodfilter = tool
	for(var/datum/reagent/chem as anything in patient.reagents?.reagent_list)
		if(!length(bloodfilter.blacklist) || !(chem.type in bloodfilter.blacklist))
			var/purge_amount = (chem.volume <= 2) ? chem.volume : min(chem.volume * chem_purge_factor, 10)
			patient.reagents.remove_reagent(chem.type, purge_amount)

	if(tox_heal_factor > 0)
		var/tox_loss = patient.getToxLoss()
		if(tox_loss <= 2)
			patient.setToxLoss(0, forced = TRUE)
		else
			patient.adjustToxLoss(-(tox_loss * tox_heal_factor), forced = TRUE) //forced so this will actually heal oozelings too

	var/list/remaining = list()
	if(can_see_results(surgeon, patient, tool))
		if(tox_heal_factor > 0 && patient.getToxLoss() > 0)
			remaining += "<font color='[COLOR_GREEN]'>[round(patient.getToxLoss(), 0.1)]</font> toxin"
		if(patient.reagents?.total_volume)
			remaining += "<font color='[COLOR_MAGENTA]'>[round(patient.reagents.total_volume, 0.1)]u</font> of reagents"
	var/remaining_text = length(remaining) ? " [english_list(remaining)] remaining." : ""

	display_results(
		surgeon,
		patient,
		span_notice("[tool] pings as it finishes filtering [patient]'s blood.[remaining_text]"),
		span_notice("[tool] pings as it stops pumping [patient]'s blood."),
		span_notice("[tool] pings as it stops pumping."),
	)

/// Whether the surgeon gets told how much is left to filter
/datum/surgery_operation/limb/filter_blood/proc/can_see_results(mob/living/surgeon, mob/living/patient, obj/item/tool)
	if(istype(tool, /obj/item/blood_filter/advanced) || surgeon.is_holding_item_of_type(/obj/item/healthanalyzer))
		return TRUE
	if(istype(patient.buckled, /obj/structure/table/optable))
		var/obj/structure/table/optable/operating_table = patient.buckled
		if(operating_table.computer)
			return TRUE
	if(istype(patient.buckled, /obj/machinery/stasis))
		var/obj/machinery/stasis/stasis_bed = patient.buckled
		if(stasis_bed.op_computer)
			return TRUE
	for(var/obj/machinery/computer/vitals_reader/vitals_reader in range(2, patient))
		if(vitals_reader.patient == patient)
			return TRUE
	return FALSE

/datum/surgery_operation/limb/filter_blood/on_failure(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	display_results(
		surgeon,
		limb.owner,
		span_warning("You screw up, bruising [limb.owner]'s chest!"),
		span_warning("[surgeon] screws up, bruising [limb.owner]'s chest!"),
		span_warning("[surgeon] screws up!"),
	)
	limb.receive_damage(5, damage_source = tool)

/datum/surgery_operation/limb/filter_blood/proc/has_filterable_chems(mob/living/carbon/target, obj/item/blood_filter/bloodfilter)
	if(!length(target.reagents?.reagent_list))
		bloodfilter.audible_message(span_notice("[bloodfilter] pings as it reports no chemicals detected in [target]'s blood."))
		return FALSE

	if(!length(bloodfilter.blacklist))
		return TRUE

	for(var/datum/reagent/chem as anything in target.reagents.reagent_list)
		if(!(chem.type in bloodfilter.blacklist))
			return TRUE

	return FALSE

/datum/surgery_operation/limb/filter_blood/upgraded
	rnd_name = parent_type::rnd_name + "+"
	desc = "Remove unwanted chemicals from a patient's bloodstream and undo toxin damage."
	operation_flags = parent_type::operation_flags | OPERATION_LOCKED
	replaced_by = /datum/surgery_operation/limb/filter_blood/upgraded/femto
	time = 1.85 SECONDS
	tox_heal_factor = 0.075

/datum/surgery_operation/limb/filter_blood/upgraded/femto
	rnd_name = parent_type::rnd_name + "+"
	replaced_by = null
	time = 1 SECONDS
