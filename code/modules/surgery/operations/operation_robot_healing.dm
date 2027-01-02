/datum/surgery_operation/basic/robot_repair
	name = "repair robotic limbs"
	rnd_name = "Repair Robotic Limbs (Basic)"
	desc = "Provide repairs and maintenance to a patient's robotic limbs. \
		Is slightly more efficient when the patient is severely damaged."
	implements = list(
		TOOL_CROWBAR = 1,
		TOOL_WIRECUTTER = 1,
	)
	time = 2.5 SECONDS
	operation_flags = OPERATION_LOOPING | OPERATION_IGNORE_CLOTHES | OPERATION_MECHANIC
	required_biotype = NONE
	required_bodytype = BODYTYPE_ROBOTIC
	any_surgery_states_required = ALL_SURGERY_SKIN_STATES
	replaced_by = /datum/surgery_operation/basic/robot_repair/upgraded
	/// Flat amount of damage repaired per operation
	var/healing_amount = 10
	/// Repairs an extra point of damage per this much missing damage, smaller means more
	var/missing_health_bonus = 15

/datum/surgery_operation/basic/robot_repair/get_default_radial_image()
	return image(/obj/item/crowbar)

/datum/surgery_operation/basic/robot_repair/all_required_strings()
	return ..() + list("the patient must have dents (crowbar) or damaged wiring (wirecutters)")

/datum/surgery_operation/basic/robot_repair/snowflake_check_availability(mob/living/patient, mob/living/surgeon, obj/item/tool, operated_zone)
	return has_damage_for(patient, tool)

/datum/surgery_operation/basic/robot_repair/proc/has_damage_for(mob/living/patient, obj/item/tool)
	if(tool.tool_behaviour == TOOL_CROWBAR)
		return patient.getBruteLoss() > 0
	if(tool.tool_behaviour == TOOL_WIRECUTTER)
		return patient.getFireLoss() > 0
	return FALSE

/datum/surgery_operation/basic/robot_repair/can_loop(mob/living/patient, mob/living/operating_on, mob/living/surgeon, obj/item/tool, list/operation_args)
	. = ..()
	if(!.)
		return FALSE
	return has_damage_for(patient, tool)

/datum/surgery_operation/basic/robot_repair/on_preop(mob/living/patient, mob/living/surgeon, obj/item/tool, list/operation_args)
	var/woundtype = tool.tool_behaviour == TOOL_CROWBAR ? "dents" : "wiring"
	display_results(
		surgeon,
		patient,
		span_notice("You attempt to fix some of [patient]'s [woundtype]."),
		span_notice("[surgeon] attempts to fix some of [patient]'s [woundtype]."),
		span_notice("[surgeon] attempts to fix some of [patient]'s [woundtype]."),
	)

/datum/surgery_operation/basic/robot_repair/on_success(mob/living/patient, mob/living/surgeon, obj/item/tool, list/operation_args)
	var/self_message = "You succeed in fixing some of [patient]'s damage"
	var/other_message = "[surgeon] fixes some of [patient]'s damage"
	var/healed_brute = tool.tool_behaviour == TOOL_CROWBAR ? healing_amount : 0
	var/healed_burn = tool.tool_behaviour == TOOL_WIRECUTTER ? healing_amount : 0

	var/bonus_divisor = patient.stat == DEAD ? missing_health_bonus * 5 : missing_health_bonus
	healed_brute += round(patient.getBruteLoss() / bonus_divisor, DAMAGE_PRECISION)
	healed_burn += round(patient.getFireLoss() / bonus_divisor, DAMAGE_PRECISION)

	if(!patient.is_location_accessible(BODY_ZONE_CHEST, IGNORED_OPERATION_CLOTHING_SLOTS))
		healed_brute *= 0.55
		healed_burn *= 0.55
		self_message += " as best as you can while they have clothing on"
		other_message += " as best as they can while [patient] has clothing on"

	tool.play_tool_sound(patient)
	patient.heal_bodypart_damage(healed_brute, healed_burn, required_bodytype = BODYTYPE_ROBOTIC)

	if(surgeon.is_holding_item_of_type(/obj/item/healthanalyzer))
		if(patient.getBruteLoss())
			self_message += ". Remaining brute: <font color='#ff3333'>[patient.getBruteLoss()]</font>"
		if(patient.getFireLoss())
			self_message += ". Remaining burn: <font color='#ff9933'>[patient.getFireLoss()]</font>"

	display_results(
		surgeon,
		patient,
		span_notice("[self_message]."),
		span_notice("[other_message]."),
		span_notice("[other_message]."),
	)

/datum/surgery_operation/basic/robot_repair/on_failure(mob/living/patient, mob/living/surgeon, obj/item/tool, list/operation_args)
	display_results(
		surgeon,
		patient,
		span_warning("You screwed up!"),
		span_warning("[surgeon] screws up!"),
		span_notice("[surgeon] fixes some of [patient]'s damage."),
		target_detailed = TRUE,
	)
	var/brute_dealt = tool.tool_behaviour == TOOL_CROWBAR ? healing_amount * 0.8 : 0
	var/burn_dealt = tool.tool_behaviour == TOOL_WIRECUTTER ? healing_amount * 0.8 : 0
	brute_dealt += round(patient.getBruteLoss() / (missing_health_bonus * 2), DAMAGE_PRECISION)
	burn_dealt += round(patient.getFireLoss() / (missing_health_bonus * 2), DAMAGE_PRECISION)
	patient.take_bodypart_damage(brute_dealt, burn_dealt, wound_bonus = CANT_WOUND)

/datum/surgery_operation/basic/robot_repair/upgraded
	rnd_name = "Repair Robotic Limbs (Adv.)"
	desc = "Provide highly effective repairs and maintenance to a patient's robotic limbs. \
		Is somewhat more efficient when the patient is severely damaged."
	operation_flags = parent_type::operation_flags | OPERATION_LOCKED
	replaced_by = /datum/surgery_operation/basic/robot_repair/upgraded/experimental
	time = 2.3 SECONDS
	healing_amount = 12
	missing_health_bonus = 11

/datum/surgery_operation/basic/robot_repair/upgraded/experimental
	rnd_name = "Repair Robotic Limbs (Exp.)"
	desc = "Quickly provide highly effective repairs and maintenance to a patient's robotic limbs. \
		Is moderately more efficient when the patient is severely damaged."
	replaced_by = null
	time = 2 SECONDS
	healing_amount = 14
	missing_health_bonus = 8
