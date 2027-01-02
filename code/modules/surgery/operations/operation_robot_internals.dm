#define PLATING_WELD_DAMAGE 30
#define PLATING_IRON_COST 5

/datum/surgery_operation/limb/pry_plating
	name = "pry off plating"
	desc = "Pry the protective panels off of a mechanical patient's chest."
	implements = list(
		TOOL_CROWBAR = 1,
		TOOL_HEMOSTAT = 1.33,
	)
	time = 1.4 SECONDS
	operation_flags = OPERATION_MECHANIC
	required_bodytype = BODYTYPE_ROBOTIC
	all_surgery_states_required = SURGERY_SKIN_OPEN|SURGERY_BONE_SAWED
	any_surgery_states_blocked = SURGERY_PLATING_PRIED

/datum/surgery_operation/limb/pry_plating/get_default_radial_image()
	return image(/obj/item/crowbar)

/datum/surgery_operation/limb/pry_plating/state_check(obj/item/bodypart/limb)
	return limb.body_zone == BODY_ZONE_CHEST

/datum/surgery_operation/limb/pry_plating/on_preop(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	display_results(
		surgeon,
		limb.owner,
		span_notice("You begin to pry off [limb.owner]'s [limb.plaintext_zone] plating..."),
		span_notice("[surgeon] begins to pry off [limb.owner]'s [limb.plaintext_zone] plating."),
		span_notice("[surgeon] begins to pry off [limb.owner]'s [limb.plaintext_zone] plating."),
	)

/datum/surgery_operation/limb/pry_plating/on_success(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	. = ..()
	do_sparks(rand(5, 9), FALSE, limb.owner.loc)
	limb.add_surgical_state(SURGERY_PLATING_PRIED)

/datum/surgery_operation/limb/weld_plating
	name = "slice inner plating"
	desc = "Slice the inner protective panels out of a mechanical patient's chest."
	implements = list(
		TOOL_WELDER = 1,
	)
	time = 2 SECONDS
	operation_flags = OPERATION_MECHANIC
	required_bodytype = BODYTYPE_ROBOTIC
	all_surgery_states_required = SURGERY_SKIN_OPEN|SURGERY_BONE_SAWED|SURGERY_PLATING_PRIED
	any_surgery_states_blocked = SURGERY_PLATING_CUT

/datum/surgery_operation/limb/weld_plating/get_default_radial_image()
	return image(/obj/item/weldingtool)

/datum/surgery_operation/limb/weld_plating/state_check(obj/item/bodypart/limb)
	return limb.body_zone == BODY_ZONE_CHEST && limb.owner.stat == DEAD

/datum/surgery_operation/limb/weld_plating/all_required_strings()
	return ..() + list("the patient must be deceased")

/datum/surgery_operation/limb/weld_plating/tool_check(obj/item/tool)
	return tool.get_temperature() > 0

/datum/surgery_operation/limb/weld_plating/on_preop(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	display_results(
		surgeon,
		limb.owner,
		span_notice("You begin to slice the inner protective panels from [limb.owner]'s braincase..."),
		span_notice("[surgeon] begins to slice the inner protective panels from [limb.owner]'s braincase."),
		span_notice("[surgeon] begins to slice the inner protective panels from [limb.owner]'s braincase."),
	)

/datum/surgery_operation/limb/weld_plating/on_success(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	. = ..()
	tool.use(1)
	limb.add_surgical_state(SURGERY_PLATING_CUT)
	limb.owner.apply_damage(PLATING_WELD_DAMAGE, BRUTE, limb.body_zone, wound_bonus = CANT_WOUND)

/datum/surgery_operation/limb/add_plating
	name = "add plating"
	desc = "Add new protective panels to a mechanical patient's chest."
	implements = list(
		/obj/item/stack/sheet/iron = 1,
	)
	time = 3 SECONDS
	operation_flags = OPERATION_MECHANIC
	required_bodytype = BODYTYPE_ROBOTIC
	all_surgery_states_required = SURGERY_SKIN_OPEN|SURGERY_PLATING_CUT

/datum/surgery_operation/limb/add_plating/get_default_radial_image()
	return image(/obj/item/stack/sheet/iron)

/datum/surgery_operation/limb/add_plating/all_required_strings()
	return ..() + list("requires [PLATING_IRON_COST] sheets of iron")

/datum/surgery_operation/limb/add_plating/snowflake_check_availability(obj/item/bodypart/limb, mob/living/surgeon, obj/item/stack/tool, operated_zone)
	return tool.get_amount() >= PLATING_IRON_COST

/datum/surgery_operation/limb/add_plating/on_preop(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	display_results(
		surgeon,
		limb.owner,
		span_notice("You begin to add new panels to [limb.owner]'s braincase..."),
		span_notice("[surgeon] begins to add new panels to [limb.owner]'s braincase."),
		span_notice("[surgeon] begins to add new panels to [limb.owner]'s braincase."),
	)

/datum/surgery_operation/limb/add_plating/on_success(obj/item/bodypart/limb, mob/living/surgeon, obj/item/stack/tool, list/operation_args)
	. = ..()
	if(!tool.use(PLATING_IRON_COST - 1))
		return
	limb.remove_surgical_state(SURGERY_PLATING_PRIED|SURGERY_PLATING_CUT)
	limb.owner.heal_bodypart_damage(brute = PLATING_WELD_DAMAGE, target_zone = limb.body_zone)

/datum/surgery_operation/limb/positronic_restoration
	name = "reboot posibrain"
	rnd_name = "Posibrain Reboot (Revival)"
	desc = "Force a reboot in a deactivated synthetic's posibrain."
	implements = list(
		TOOL_MULTITOOL = 1,
		/obj/item/shockpaddles = 1.43,
		/obj/item/melee/touch_attack/shock = 1.43,
		/obj/item/melee/baton/security = 2.85,
		/obj/item/gun/energy = 10,
	)
	time = 5 SECONDS
	operation_flags = OPERATION_MECHANIC | OPERATION_NOTABLE
	required_bodytype = BODYTYPE_ROBOTIC
	all_surgery_states_required = SURGERY_SKIN_OPEN|SURGERY_BONE_SAWED|SURGERY_ORGANS_CUT|SURGERY_PLATING_PRIED|SURGERY_PLATING_CUT

/datum/surgery_operation/limb/positronic_restoration/get_default_radial_image()
	return image(/obj/item/multitool)

/datum/surgery_operation/limb/positronic_restoration/state_check(obj/item/bodypart/limb)
	return limb.body_zone == BODY_ZONE_CHEST && limb.owner.stat == DEAD && limb.owner.get_organ_slot(ORGAN_SLOT_BRAIN)

/datum/surgery_operation/limb/positronic_restoration/all_required_strings()
	return ..() + list("the patient must be deceased and have a brain")

/datum/surgery_operation/limb/positronic_restoration/on_preop(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	display_results(
		surgeon,
		limb.owner,
		span_notice("You begin to force a reboot in [limb.owner]'s posibrain..."),
		span_notice("[surgeon] begins to force a reboot in [limb.owner]'s posibrain."),
		span_notice("[surgeon] begins to force a reboot in [limb.owner]'s posibrain."),
	)
	limb.owner.notify_revival("Someone is trying to reboot your posibrain.", source = limb.owner)

/datum/surgery_operation/limb/positronic_restoration/on_success(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	var/mob/living/patient = limb.owner
	if(patient.mind && HAS_TRAIT(patient.mind, TRAIT_DEFIB_BLACKLISTED))
		INVOKE_ASYNC(patient, TYPE_PROC_REF(/mob, emote), "buzz")
		patient.visible_message(span_warning("...[patient] does not respond. [patient.p_Their()] personality matrix appears corrupted."))
		return
	if(patient.health <= SYNTH_BRAIN_WAKE_THRESHOLD)
		INVOKE_ASYNC(patient, TYPE_PROC_REF(/mob, emote), "buzz")
		patient.visible_message(span_warning("...[patient] convulses, then goes offline. [patient.p_They()] appear too damaged to reboot."))
		return

	patient.revive()
	patient.cure_husk()
	patient.grab_ghost()
	patient.updatehealth()
	INVOKE_ASYNC(patient, TYPE_PROC_REF(/mob, emote), "chime")
	patient.visible_message(span_notice("...[patient] reactivates, [patient.p_their()] chassis coming online!"))

/datum/surgery_operation/limb/positronic_restoration/on_failure(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	display_results(
		surgeon,
		limb.owner,
		span_warning("You screw up the reboot!"),
		span_warning("[surgeon] screws up the reboot!"),
		span_notice("[surgeon] finishes working on [limb.owner]."),
	)
	limb.owner.adjustOrganLoss(ORGAN_SLOT_BRAIN, 5, 130)

/datum/surgery_operation/organ/repair/brain/mechanic/posibrain
	name = "reset posibrain logic"
	rnd_name = "Reset Posibrain Logic (Brain Surgery)"
	desc = "Restore the default behavior logic and personality matrix of a synthetic's posibrain."
	implements = list(
		TOOL_MULTITOOL = 1,
		TOOL_HEMOSTAT = 2,
		/obj/item/pen = 6.67,
	)
	time = 12 SECONDS
	target_type = /obj/item/organ/internal/brain/positronic
	all_surgery_states_required = SURGERY_SKIN_OPEN|SURGERY_BONE_SAWED|SURGERY_ORGANS_CUT|SURGERY_PLATING_PRIED

/datum/surgery_operation/organ/repair/brain/mechanic/posibrain/state_check(obj/item/organ/internal/brain/organ)
	return TRUE

/datum/surgery_operation/organ/repair/brain/mechanic/posibrain/can_loop(mob/living/patient, obj/item/organ/internal/brain/operating_on, mob/living/surgeon, tool, list/operation_args)
	. = ..()
	if(!.)
		return FALSE
	return operating_on.damage > 0

/datum/surgery_operation/organ/repair/brain/mechanic/posibrain/on_preop(obj/item/organ/internal/brain/organ, mob/living/surgeon, obj/item/tool, list/operation_args)
	display_results(
		surgeon,
		organ.owner,
		span_notice("You begin to clear system corruption from [organ.owner]'s posibrain..."),
		span_notice("[surgeon] begins to fix [organ.owner]'s posibrain."),
		span_notice("[surgeon] begins to perform surgery on [organ.owner]'s posibrain."),
	)

/datum/surgery_operation/organ/repair/brain/mechanic/posibrain/on_success(obj/item/organ/internal/brain/organ, mob/living/surgeon, obj/item/tool, list/operation_args)
	display_results(
		surgeon,
		organ.owner,
		span_notice("You succeed in clearing system corruption from [organ.owner]'s posibrain."),
		span_notice("[surgeon] successfully fixes [organ.owner]'s posibrain!"),
		span_notice("[surgeon] completes the surgery on [organ.owner]'s posibrain."),
	)
	organ.owner.mind?.remove_antag_datum(/datum/antagonist/brainwashed)
	organ.set_organ_damage(organ.damage - 60)
	organ.cure_all_traumas(TRAUMA_RESILIENCE_LOBOTOMY)
	if(organ.damage > 0)
		to_chat(surgeon, "[organ.owner]'s posibrain still has some lasting system damage that can be cleared.")

/datum/surgery_operation/organ/repair/brain/mechanic/posibrain/on_failure(obj/item/organ/internal/brain/organ, mob/living/surgeon, obj/item/tool, list/operation_args)
	display_results(
		surgeon,
		organ.owner,
		span_warning("You screw up, fragmenting their data!"),
		span_warning("[surgeon] screws up, causing damage to the circuits!"),
		span_notice("[surgeon] completes the surgery on [organ.owner]'s posibrain."),
	)
	organ.apply_organ_damage(60)
	organ.gain_trauma_type(BRAIN_TRAUMA_SEVERE, TRAUMA_RESILIENCE_LOBOTOMY)

/datum/surgery_operation/limb/clear_debris
	name = "clear component debris"
	rnd_name = "Clean Components of Debris (Repair Suffocation)"
	desc = "Clear the debris from the ventilation and temperature regulation systems of a deactivated mechanical chassis."
	implements = list(
		IMPLEMENT_HAND = 1,
	)
	time = 5 SECONDS
	operation_flags = OPERATION_MECHANIC | OPERATION_STANDING_ALLOWED | OPERATION_NO_SELF_SURGERY
	required_bodytype = BODYTYPE_ROBOTIC
	all_surgery_states_required = SURGERY_SKIN_OPEN|SURGERY_BONE_SAWED|SURGERY_ORGANS_CUT

/datum/surgery_operation/limb/clear_debris/get_default_radial_image()
	return image(/obj/item/organ/internal/lungs/cybernetic)

/datum/surgery_operation/limb/clear_debris/state_check(obj/item/bodypart/limb)
	return limb.body_zone == BODY_ZONE_CHEST && limb.owner.stat == DEAD && HAS_TRAIT(limb.owner, TRAIT_NOBREATH) && limb.owner.getOxyLoss() > 0

/datum/surgery_operation/limb/clear_debris/all_required_strings()
	return ..() + list("the patient must be a deceased non-breather with suffocation damage")

/datum/surgery_operation/limb/clear_debris/on_preop(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	display_results(
		surgeon,
		limb.owner,
		span_notice("You begin to clear the dust and debris inside of [limb.owner]'s [limb.plaintext_zone] components..."),
		span_notice("[surgeon] begins to clear the dust and debris inside of [limb.owner]'s [limb.plaintext_zone] components."),
		span_notice("[surgeon] begins to clear the dust and debris inside of [limb.owner]'s [limb.plaintext_zone] components."),
	)
	display_pain(limb.owner, "You feel someone reaching around inside of your [limb.plaintext_zone] as debris is removed from your components.", TRUE)

/datum/surgery_operation/limb/clear_debris/on_success(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	. = ..()
	limb.owner.setOxyLoss(0, TRUE, TRUE)
	display_results(
		surgeon,
		limb.owner,
		span_notice("You clear debris out of [limb.owner]'s [limb.plaintext_zone] components."),
		span_notice("[surgeon] clears the debris out of [limb.owner]'s [limb.plaintext_zone] components."),
		span_notice("[surgeon] clears the debris out of [limb.owner]'s [limb.plaintext_zone] components."),
	)

/datum/surgery_operation/limb/clean_corrosion
	name = "remove corrosion"
	rnd_name = "Clear Corrosive Buildup (Repair Toxins)"
	desc = "Remove corrosion and chemical buildup from the components of a deactivated synthetic chassis."
	implements = list(
		/obj/item/soap = 1,
		TOOL_CROWBAR = 1.33,
		TOOL_SCALPEL = 2,
	)
	time = 5 SECONDS
	preop_sound = 'sound/items/unsheath.ogg'
	success_sound = 'sound/items/unsheath.ogg'
	operation_flags = OPERATION_MECHANIC | OPERATION_STANDING_ALLOWED | OPERATION_NO_SELF_SURGERY
	required_bodytype = BODYTYPE_ROBOTIC
	all_surgery_states_required = SURGERY_SKIN_OPEN|SURGERY_BONE_SAWED|SURGERY_ORGANS_CUT

/datum/surgery_operation/limb/clean_corrosion/get_default_radial_image()
	return image(/obj/item/soap)

/datum/surgery_operation/limb/clean_corrosion/state_check(obj/item/bodypart/limb)
	if(limb.body_zone != BODY_ZONE_CHEST || limb.owner.stat != DEAD || limb.owner.getToxLoss() <= 0)
		return FALSE
	var/datum/dna/patient_dna = limb.owner.has_dna()
	return !!(patient_dna?.species?.reagent_tag & PROCESS_SYNTHETIC)

/datum/surgery_operation/limb/clean_corrosion/all_required_strings()
	return ..() + list("the patient must be a deceased synthetic with toxin damage")

/datum/surgery_operation/limb/clean_corrosion/on_preop(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	display_results(
		surgeon,
		limb.owner,
		span_notice("You begin to clear the corrosion inside of [limb.owner]'s [limb.plaintext_zone]..."),
		span_notice("[surgeon] begins to clear the corrosion inside of [limb.owner]'s [limb.plaintext_zone]."),
		span_notice("[surgeon] begins to clear the corrosion inside of [limb.owner]'s [limb.plaintext_zone]."),
	)
	display_pain(limb.owner, "You feel an unpleasant scraping in your [limb.plaintext_zone] as the corrosion is removed.", TRUE)

/datum/surgery_operation/limb/clean_corrosion/on_success(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	. = ..()
	limb.owner.setToxLoss(0, TRUE, TRUE)
	display_results(
		surgeon,
		limb.owner,
		span_notice("You clear the corrosion off of [limb.owner]'s [limb.plaintext_zone] components."),
		span_notice("[surgeon] clears the corrosion off of [limb.owner]'s [limb.plaintext_zone] components."),
		span_notice("[surgeon] clears the corrosion off of [limb.owner]'s [limb.plaintext_zone] components."),
	)

#undef PLATING_WELD_DAMAGE
#undef PLATING_IRON_COST

/datum/surgery_operation/limb/install_brain
	name = "install robotic brain"
	desc = "Install an MMI or posibrain as the brain of a synthetic patient."
	implements = list(
		/obj/item/mmi = 1,
	)
	time = 3.2 SECONDS
	operation_flags = OPERATION_MECHANIC | OPERATION_NOTABLE
	required_bodytype = BODYTYPE_ROBOTIC
	all_surgery_states_required = SURGERY_SKIN_OPEN|SURGERY_ORGANS_CUT

/datum/surgery_operation/limb/install_brain/get_recommended_tool()
	return "MMI / posibrain"

/datum/surgery_operation/limb/install_brain/get_default_radial_image()
	return image(/obj/item/mmi)

/datum/surgery_operation/limb/install_brain/state_check(obj/item/bodypart/limb)
	return limb.body_zone == BODY_ZONE_CHEST && isipc(limb.owner) && !limb.owner.get_organ_slot(ORGAN_SLOT_BRAIN) && !limb.owner.mind

/datum/surgery_operation/limb/install_brain/all_required_strings()
	return ..() + list("the patient must be a synthetic without a brain or a mind")

/datum/surgery_operation/limb/install_brain/tool_check(obj/item/tool)
	return istype(tool, /obj/item/mmi)

/datum/surgery_operation/limb/install_brain/pre_preop(obj/item/bodypart/limb, mob/living/surgeon, obj/item/mmi/tool, list/operation_args)
	. = ..()
	if(!.)
		return FALSE
	return tool.ready_for_ipc_install(surgeon)

/datum/surgery_operation/limb/install_brain/on_preop(obj/item/bodypart/limb, mob/living/surgeon, obj/item/mmi/tool, list/operation_args)
	display_results(
		surgeon,
		limb.owner,
		span_notice("You start installing [tool] into [limb.owner]'s [limb.plaintext_zone]."),
		span_notice("[surgeon] starts installing [tool] into [limb.owner]'s [limb.plaintext_zone]."),
		span_notice("[surgeon] starts installing [tool] into [limb.owner]'s [limb.plaintext_zone]."),
	)

/datum/surgery_operation/limb/install_brain/on_success(obj/item/bodypart/limb, mob/living/surgeon, obj/item/mmi/tool, list/operation_args)
	var/mob/living/carbon/human/patient = limb.owner
	if(!tool.ready_for_ipc_install(surgeon))
		to_chat(surgeon, span_warning("[tool]'s personality is no longer ready for installation."))
		return
	if(!surgeon.temporarilyRemoveItemFromInventory(tool))
		to_chat(surgeon, span_warning("You can no longer install [tool] into [patient]."))
		return
	install(limb, surgeon, tool)

/datum/surgery_operation/limb/install_brain/proc/install(obj/item/bodypart/limb, mob/living/surgeon, obj/item/mmi/tool)
	set waitfor = FALSE
	var/mob/living/carbon/human/patient = limb.owner
	if(!tool.attempt_become_ipc_organ(limb, patient, surgeon))
		surgeon.put_in_hands(tool)
		to_chat(surgeon, span_warning("You can no longer install [tool] into [patient]."))
		return
	display_results(
		surgeon,
		patient,
		span_notice("You install [tool] into [patient]'s [limb.plaintext_zone]."),
		span_notice("[surgeon] installs [tool] into [patient]'s [limb.plaintext_zone]."),
		span_notice("[surgeon] installs [tool] into [patient]'s [limb.plaintext_zone]."),
	)

/datum/surgery_operation/limb/install_brain/on_failure(obj/item/bodypart/limb, mob/living/surgeon, obj/item/mmi/tool, list/operation_args)
	display_results(
		surgeon,
		limb.owner,
		span_warning("Your hand slips, mangling the delicate connections!"),
		span_warning("[surgeon]'s hand slips, mangling the delicate connections!"),
		span_warning("[surgeon]'s hand slips!"),
	)
