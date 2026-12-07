
/datum/surgery_operation/limb/add_dental_implant
	name = "add dental implant"
	desc = "Implant a pill into a patient's teeth."
	implements = list(
		/obj/item/reagent_containers/pill = 1,
	)
	time = 1.6 SECONDS
	all_surgery_states_required = SURGERY_SKIN_OPEN|SURGERY_VESSELS_CLAMPED|SURGERY_BONE_DRILLED

/datum/surgery_operation/limb/add_dental_implant/all_required_strings()
	. = list()
	. += "operate on mouth (target mouth)"
	. += ..()

/datum/surgery_operation/limb/add_dental_implant/get_default_radial_image()
	return image('icons/hud/implants.dmi', "reagents")

/datum/surgery_operation/limb/add_dental_implant/snowflake_check_availability(atom/movable/operating_on, mob/living/surgeon, tool, operated_zone)
	return ..() && surgeon.canUnEquip(tool) && operated_zone == BODY_ZONE_PRECISE_MOUTH

/datum/surgery_operation/limb/add_dental_implant/state_check(obj/item/bodypart/head/limb)
	return istype(limb)

/datum/surgery_operation/limb/add_dental_implant/on_preop(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	display_results(
		surgeon,
		limb.owner,
		span_notice("You begin to wedge [tool] in [limb.owner]'s [limb.plaintext_zone]..."),
		span_notice("[surgeon] begins to wedge \the [tool] in [limb.owner]'s [limb.plaintext_zone]."),
		span_notice("[surgeon] begins to wedge something in [limb.owner]'s [limb.plaintext_zone]."),
	)
	display_pain(limb.owner, "Something's being jammed into your [limb.plaintext_zone]!")

/datum/surgery_operation/limb/add_dental_implant/on_success(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	surgeon.transferItemToLoc(tool, limb.owner, TRUE)

	var/datum/action/item_action/hands_free/activate_pill/pill_action = new(tool)
	pill_action.name = "Activate [tool.name]"
	pill_action.build_all_button_icons()
	pill_action.target = tool
	pill_action.Grant(limb.owner) //The pill never actually goes in an inventory slot, so the owner doesn't inherit actions from it

	display_results(
		surgeon,
		limb.owner,
		span_notice("You wedge [tool] into [limb.owner]'s [limb.plaintext_zone]."),
		span_notice("[surgeon] wedges [tool] into [limb.owner]'s [limb.plaintext_zone]!"),
		span_notice("[surgeon] wedges something into [limb.owner]'s [limb.plaintext_zone]!"),
	)

/datum/surgery_operation/limb/remove_dental_implant
	name = "remove dental implant"
	desc = "Remove a dental implant from a patient's teeth."
	implements = list(
		TOOL_HEMOSTAT = 1,
		IMPLEMENT_HAND = 1,
	)
	time = 3.2 SECONDS
	all_surgery_states_required = SURGERY_BONE_DRILLED|SURGERY_SKIN_OPEN|SURGERY_VESSELS_CLAMPED

/datum/surgery_operation/limb/remove_dental_implant/get_default_radial_image()
	return image(/obj/item/reagent_containers/pill)

/datum/surgery_operation/limb/remove_dental_implant/snowflake_check_availability(atom/movable/operating_on, mob/living/surgeon, tool, operated_zone)
	return ..() && operated_zone == BODY_ZONE_PRECISE_MOUTH

/datum/surgery_operation/limb/remove_dental_implant/get_time_modifiers(atom/movable/operating_on, mob/living/surgeon, tool)
	. = ..()
	for(var/obj/item/flashlight/light in surgeon)
		if(light.light_on) // Hey I can see a better!
			. *= 0.8

/datum/surgery_operation/limb/remove_dental_implant/on_preop(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	display_results(
		surgeon,
		limb.owner,
		span_notice("You begin looking in [limb.owner]'s mouth for dental implants..."),
		span_notice("[surgeon] begins to look in [limb.owner]'s mouth."),
		span_notice("[surgeon] begins to examine [limb.owner]'s teeth."),
	)
	display_pain(limb.owner, "You feel fingers poke around at your teeth.")

/datum/surgery_operation/limb/remove_dental_implant/on_success(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	var/list/pills = list()
	for(var/datum/action/item_action/hands_free/activate_pill/implanted in limb.owner.actions)
		if(implanted.target)
			pills += implanted.target
	if(!length(pills))
		display_results(
			surgeon,
			limb.owner,
			span_notice("You don't find any dental implants in [limb.owner]'s [limb.plaintext_zone]."),
			span_notice("[surgeon] doesn't find any dental implants in [limb.owner]'s [limb.plaintext_zone]."),
			span_notice("[surgeon] finishes examining [limb.owner]'s [limb.plaintext_zone]."),
		)
		return

	var/obj/item/reagent_containers/pill/yoinked = pick(pills)
	for(var/datum/action/item_action/hands_free/activate_pill/associated_action in limb.owner.actions)
		if(associated_action.target == yoinked)
			qdel(associated_action)

	INVOKE_ASYNC(surgeon, TYPE_PROC_REF(/mob, put_in_hands), yoinked)
	display_results(
		surgeon,
		limb.owner,
		span_notice("You carefully remove [yoinked] from [limb.owner]'s [limb.plaintext_zone]."),
		span_notice("[surgeon] carefully removes [yoinked] from [limb.owner]'s [limb.plaintext_zone]."),
		span_notice("[surgeon] carefully removes something from [limb.owner]'s [limb.plaintext_zone]."),
	)

/datum/action/item_action/hands_free/activate_pill
	name = "Activate Pill"

/datum/action/item_action/hands_free/activate_pill/Trigger(trigger_flags)
	if(!..())
		return FALSE
	var/obj/item/item_target = target
	to_chat(owner, span_notice("You grit your teeth and burst the implanted [item_target.name]!"))
	owner.log_message("swallowed an implanted pill, [target]", LOG_ATTACK)
	if(item_target.reagents.total_volume)
		item_target.reagents.trans_to(owner, item_target.reagents.total_volume, transferred_by = owner, methods = INGEST)
	qdel(target)
	return TRUE
