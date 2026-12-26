/datum/surgery_operation/limb/repair_internal_bleeding
	name = "repair internal bleeding"
	desc = "Repair a patient's ruptured arteries to stop internal bleeding."
	implements = list(
		TOOL_HEMOSTAT = 1,
		TOOL_BLOODFILTER = 1,
		TOOL_WIRECUTTER = 2.5,
		/obj/item/stack/sticky_tape/surgical = 3.33,
		/obj/item/stack/cable_coil = 10,
		/obj/item/stack/sticky_tape = 10,
	)
	time = 6 SECONDS
	preop_sound = 'sound/items/handling/surgery/hemostat1.ogg'
	success_sound = 'sound/items/handling/surgery/organ2.ogg'
	operation_flags = OPERATION_LOOPING | OPERATION_NO_SELF_SURGERY | OPERATION_AFFECTS_MOOD | OPERATION_PRIORITY_NEXT_STEP
	required_bodytype = ~BODYTYPE_ROBOTIC
	all_surgery_states_required = SURGERY_SKIN_OPEN|SURGERY_VESSELS_CLAMPED

/datum/surgery_operation/limb/repair_internal_bleeding/get_default_radial_image()
	return image(/obj/item/hemostat)

/datum/surgery_operation/limb/repair_internal_bleeding/all_required_strings()
	return list("the limb must have internal bleeding") + ..()

/datum/surgery_operation/limb/repair_internal_bleeding/state_check(obj/item/bodypart/limb)
	return !!(locate(/datum/wound/bleed_internal) in limb.wounds)

/datum/surgery_operation/limb/repair_internal_bleeding/on_preop(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	var/in_where = "[limb.owner]'s [limb.plaintext_zone]"
	display_results(
		surgeon,
		limb.owner,
		span_notice("You begin repair the arteries in [in_where]..."),
		span_notice("[surgeon] begins to repair the arteries in [in_where] with [tool]."),
		span_notice("[surgeon] begins to repair the arteries in [in_where]."),
	)
	display_pain(limb.owner, "You feel a horrible stabbing pain in your [limb.plaintext_zone]!")

/datum/surgery_operation/limb/repair_internal_bleeding/on_success(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	var/datum/wound/bleed_internal/bleeding = locate() in limb.wounds
	if(isnull(bleeding))
		return

	var/in_where = "[limb.owner]'s [limb.plaintext_zone]"
	if((bleeding.severity - 1) <= WOUND_SEVERITY_TRIVIAL)
		qdel(bleeding)
		display_results(
			surgeon,
			limb.owner,
			span_green("You've finished repairing all the arterial damage in [in_where]."),
			span_green("[surgeon] finishes repairing all the arterial damage in [in_where] with [tool]!"),
			span_green("[surgeon] finishes repairing all the arterial damage in [in_where]!"),
		)
		return

	bleeding.severity--
	display_results(
		surgeon,
		limb.owner,
		span_notice("You successfully repair some of the arteries in [in_where] with [tool]."),
		span_notice("[surgeon] successfully repairs some of the arteries in [in_where] with [tool]!"),
		span_notice("[surgeon] successfully repairs some of the arteries in [in_where]!"),
	)
	limb.receive_damage(3, wound_bonus = CANT_WOUND, damage_source = tool)

/datum/surgery_operation/limb/repair_internal_bleeding/on_failure(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	var/in_where = "[limb.owner]'s [limb.plaintext_zone]"
	display_results(
		surgeon,
		limb.owner,
		span_warning("You tear some of the arteries in [in_where]!"),
		span_warning("[surgeon] tears some of the arteries in [in_where] with [tool]!"),
		span_warning("[surgeon] tears some of the arteries in [in_where]!"),
	)
	limb.receive_damage(rand(4, 8), wound_bonus = 10, sharpness = SHARP_EDGED, damage_source = tool)
