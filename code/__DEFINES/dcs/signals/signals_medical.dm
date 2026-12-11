/// From /obj/item/shockpaddles/do_help, after the defib do_after is complete, but before any effects are applied: (mob/living/defibber, obj/item/shockpaddles/source)
#define COMSIG_DEFIBRILLATOR_PRE_HELP_ZAP "carbon_being_defibbed"
	/// Return to stop default defib handling
	#define COMPONENT_DEFIB_STOP (1<<0)

/// From /obj/item/shockpaddles/proc/do_success(): (obj/item/shockpaddles/source)
#define COMSIG_DEFIBRILLATOR_SUCCESS "defib_success"
	// #define COMPONENT_DEFIB_STOP (1<<0) // Same return, to stop default defib handling

/// From /obj/item/ph_meter/interact_with_atom(): (atom/source, mob/user)
#define COMSIG_ON_REAGENT_SCAN "on_reagent_scan"

/// From /datum/surgery_operation/try_perform(): (datum/surgery_operation/operation, atom/movable/operating_on, tool)
#define COMSIG_LIVING_SURGERY_STARTED "living_surgery_started"
/// From /datum/surgery_operation/try_perform(): (datum/surgery_operation/operation, atom/movable/operating_on, tool)
#define COMSIG_LIVING_SURGERY_FINISHED "living_surgery_finished"
/// From /datum/surgery_operation/success(): (datum/surgery_operation/operation, atom/movable/operating_on, tool)
#define COMSIG_LIVING_SURGERY_SUCCESS "living_surgery_success"
/// From /datum/surgery_operation/failure(): (datum/surgery_operation/operation, atom/movable/operating_on, tool)
#define COMSIG_LIVING_SURGERY_FAILED "living_surgery_failed"

/// Sent from /mob/living/perform_surgery: (mob/living/patient, list/possible_operations)
#define COMSIG_LIVING_OPERATING_ON "living_operating_on"
/// Sent from /mob/living/perform_surgery: (mob/living/patient, list/possible_operations)
#define COMSIG_LIVING_BEING_OPERATED_ON "living_being_operated_on"
/// From /datum/surgery_operation/organ/brainwash/sleeper/on_brainwash(), sent to the surgeon: (mob/living/patient)
#define COMSIG_LIVING_SLEEPER_AGENT_IMPLANTED "living_sleeper_agent_implanted"
