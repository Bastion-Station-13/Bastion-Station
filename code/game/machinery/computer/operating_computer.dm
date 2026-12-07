/obj/machinery/computer/operating
	name = "operating computer"
	desc = "Monitors patient vitals and displays surgery steps. Can be loaded with surgery disks to perform experimental procedures. Automatically syncs to operating tables or stasis bed within its line of sight for surgical tech advancement."
	icon_screen = "crew"
	icon_keyboard = "med_key"
	circuit = /obj/item/circuitboard/computer/operating

	var/obj/structure/table/optable/table
	var/obj/machinery/stasis/sbed
	var/list/advanced_surgeries = list()
	var/datum/techweb/linked_techweb
	light_color = LIGHT_COLOR_BLUE

	var/datum/component/experiment_handler/experiment_handler
	/// Body zone the screen is showing
	var/target_zone = BODY_ZONE_CHEST
	/// Lazyassoclist of mob weakrefs to the zone they had selected when opening the screen
	var/list/zone_on_open

/obj/machinery/computer/operating/Initialize(mapload)
	. = ..()
	find_table()
	return INITIALIZE_HINT_LATELOAD

/obj/machinery/computer/operating/LateInitialize(mapload_arg)
	. = ..()
	if(!CONFIG_GET(flag/no_default_techweb_link) && !linked_techweb)
		linked_techweb = SSresearch.science_tech
	if(linked_techweb)
		link_techweb(linked_techweb)
	var/static/list/dissection_signals = list(
		COMSIG_OPERATING_COMPUTER_AUTOPSY_COMPLETE = TYPE_PROC_REF(/datum/component/experiment_handler, try_run_autopsy_experiment)
	)
	experiment_handler = AddComponent(
		/datum/component/experiment_handler, \
		allowed_experiments = list(/datum/experiment/autopsy), \
		config_flags = EXPERIMENT_CONFIG_ALWAYS_ACTIVE, \
		config_mode = EXPERIMENT_CONFIG_ALTCLICK, \
		experiment_signals = dissection_signals, \
	)

/obj/machinery/computer/operating/Destroy()
	for(var/direction in GLOB.alldirs)
		table = locate(/obj/structure/table/optable) in get_step(src, direction)
		if(table && table.computer == src)
			table.computer = null
		else
			sbed = locate(/obj/machinery/stasis) in get_step(src, direction)
			if(sbed && sbed.op_computer == src)
				sbed.op_computer = null
	QDEL_NULL(experiment_handler)
	return ..()

/obj/machinery/computer/operating/multitool_act(mob/living/user, obj/item/multitool/tool)
	var/datum/buffer = multitool_get_buffer(tool)
	if(!QDELETED(buffer) && istype(buffer, /datum/techweb))
		link_techweb(buffer)
	return TRUE

/obj/machinery/computer/operating/attackby(obj/item/O, mob/living/user, params)
	if(istype(O, /obj/item/disk/surgery))
		user.visible_message(span_notice("[user] begins to load \the [O] in \the [src]..."), \
			span_notice("You begin to load a surgery protocol from \the [O]..."), \
			span_hear("You hear the chatter of a floppy drive."))
		var/obj/item/disk/surgery/D = O
		if(do_after(user, 1 SECONDS, target = src))
			advanced_surgeries |= D.surgeries
			update_static_data_for_all_viewers()
			balloon_alert(user, "surgeries loaded")
		return TRUE
	if((O.item_flags & SURGICAL_TOOL) && !(user.istate & ISTATE_HARM))
		ui_interact(user)
		return TRUE
	return ..()

/obj/machinery/computer/operating/proc/link_techweb(datum/techweb/new_techweb)
	if(linked_techweb)
		UnregisterSignal(linked_techweb, list(COMSIG_TECHWEB_ADD_DESIGN, COMSIG_TECHWEB_REMOVE_DESIGN))
	linked_techweb = new_techweb
	RegisterSignal(linked_techweb, COMSIG_TECHWEB_ADD_DESIGN, PROC_REF(on_techweb_research))
	RegisterSignal(linked_techweb, COMSIG_TECHWEB_REMOVE_DESIGN, PROC_REF(on_techweb_unresearch))
	sync_surgeries()

/obj/machinery/computer/operating/proc/sync_surgeries()
	if(!linked_techweb)
		return
	for(var/i in linked_techweb.researched_designs)
		var/datum/design/surgery/D = SSresearch.techweb_design_by_id(i)
		if(!istype(D))
			continue
		advanced_surgeries |= D.surgery
	update_static_data_batched()

/obj/machinery/computer/operating/proc/on_techweb_research(datum/source, datum/design/surgery/design)
	SIGNAL_HANDLER

	if(!istype(design))
		return
	advanced_surgeries |= design.surgery
	update_static_data_batched()

/obj/machinery/computer/operating/proc/on_techweb_unresearch(datum/source, datum/design/surgery/design)
	SIGNAL_HANDLER

	if(!istype(design))
		return
	advanced_surgeries -= design.surgery
	update_static_data_batched()

/obj/machinery/computer/operating/proc/find_table()
	for(var/direction in GLOB.alldirs)
		table = locate(/obj/structure/table/optable) in get_step(src, direction)
		if(table)
			table.computer = src
			swap_patient(null, table.patient)
			break
		else
			sbed = locate(/obj/machinery/stasis) in get_step(src, direction)
			if(sbed)
				sbed.op_computer = src
				swap_patient(null, sbed.patient)
				break

/// Returns whoever is on our table or stasis bed
/obj/machinery/computer/operating/proc/get_patient()
	return table?.patient || sbed?.patient

/// Called by the table or stasis bed when who is on it changes
/obj/machinery/computer/operating/proc/swap_patient(mob/living/old_patient, mob/living/new_patient)
	var/static/list/watched_signals = list(
		SIGNAL_ADDTRAIT(TRAIT_READY_TO_OPERATE),
		SIGNAL_REMOVETRAIT(TRAIT_READY_TO_OPERATE),
		COMSIG_LIVING_SURGERY_FINISHED,
		COMSIG_LIVING_UPDATING_SURGERY_STATE,
	)
	if(old_patient)
		UnregisterSignal(old_patient, watched_signals)
	if(new_patient)
		RegisterSignals(new_patient, watched_signals, PROC_REF(update_static_data_batched), override = TRUE)
	update_static_data_batched()

/// Updates static data for all viewers after a short delay, to batch multiple updates together
/obj/machinery/computer/operating/proc/update_static_data_batched(...)
	SIGNAL_HANDLER

	addtimer(CALLBACK(src, TYPE_PROC_REF(/datum, update_static_data_for_all_viewers)), 0.1 SECONDS, TIMER_UNIQUE)

/obj/machinery/computer/operating/on_set_is_operational(old_value)
	update_static_data_for_all_viewers()

/obj/machinery/computer/operating/ui_status(mob/user, datum/ui_state/state)
	. = ..()
	if(isliving(user) && !issilicon(user))
		. = min(., ui_check(user))

/// Checks for special ui state conditions.
/obj/machinery/computer/operating/proc/ui_check(mob/living/user)
	// Lower states should be checked first.

	// Normally machines revert to "disabled" when non-operational,
	// but here we outright close it so people can't gleam extra info.
	if(!is_operational)
		return UI_CLOSE
	// If you're knocked out, ie anesthetic... definitely a no-go.
	if(HAS_TRAIT(user, TRAIT_KNOCKEDOUT))
		return UI_CLOSE
	// The patient itself should be blocked from viewing the computer.
	if(user.body_position == LYING_DOWN)
		return (user.loc == table?.loc) ? UI_CLOSE : UI_DISABLED
	// We have a tight range check so people can't spy on surgeries from across the room.
	// Likewise, it'd be pretty lame if you could see what was going on while incapacitated.
	if(get_dist(user, src) > 2 || user.incapacitated())
		return UI_DISABLED
	return UI_INTERACTIVE

/obj/machinery/computer/operating/ui_interact(mob/user, datum/tgui/ui)
	. = ..()
	ui = SStgui.try_update_ui(user, src, ui)
	if(ui)
		return

	if(ishuman(user))
		// the first person to open the screen sets the zone it shows
		if(!LAZYLEN(zone_on_open))
			target_zone = user.zone_selected
		LAZYSET(zone_on_open, WEAKREF(user), user.zone_selected)

	ui = new(user, src, "OperatingComputer", name)
	ui.open()

/obj/machinery/computer/operating/ui_close(mob/user)
	. = ..()
	// puts their zone selector back to what it was
	var/zone_found = LAZYACCESS(zone_on_open, WEAKREF(user))
	if(!zone_found)
		return

	var/atom/movable/screen/zone_sel/selector = user.hud_used?.zone_select
	selector?.set_selected_zone(zone_found, user, FALSE)
	LAZYREMOVE(zone_on_open, WEAKREF(user))

/obj/machinery/computer/operating/ui_assets(mob/user)
	. = ..()
	. += get_asset_datum(/datum/asset/simple/body_zones)

/obj/machinery/computer/operating/ui_data(mob/user)
	var/list/data = list()

	data["has_table"] = !!(table || sbed)
	data["target_zone"] = target_zone

	var/mob/living/carbon/patient = get_patient()
	if(isnull(patient))
		return data

	data["patient"] = list()
	switch(patient.stat)
		if(CONSCIOUS)
			data["patient"]["stat"] = "Conscious"
			data["patient"]["statstate"] = "good"
		if(SOFT_CRIT)
			data["patient"]["stat"] = "Critical Condition"
			data["patient"]["statstate"] = "average"
		if(UNCONSCIOUS, HARD_CRIT)
			data["patient"]["stat"] = "Unconscious"
			data["patient"]["statstate"] = "average"
		if(DEAD)
			data["patient"]["stat"] = "Dead"
			data["patient"]["statstate"] = "bad"
	data["patient"]["health"] = patient.health

	// check here to see if the patient has standard blood reagent, or special blood (like how ethereals bleed liquid electricity) to show the proper name in the computer
	data["patient"]["blood_type"] = patient.dna?.blood_type?.name

	data["patient"]["maxHealth"] = patient.maxHealth
	data["patient"]["minHealth"] = patient.dead_threshold
	data["patient"]["bruteLoss"] = patient.getBruteLoss()
	data["patient"]["fireLoss"] = patient.getFireLoss()
	data["patient"]["toxLoss"] = patient.getToxLoss()
	data["patient"]["oxyLoss"] = patient.getOxyLoss()
	data["patient"]["blood_level"] = patient.blood_volume
	data["patient"]["standard_blood_level"] = BLOOD_VOLUME_NORMAL
	data["patient"]["surgery_state"] = patient.get_surgery_state_as_list(deprecise_zone(target_zone))
	return data

/obj/machinery/computer/operating/ui_static_data(mob/user)
	var/list/data = list()

	data["experiments"] = list()
	data["techwebs"] = list()
	data["surgeries"] = list()
	if(!is_operational)
		return data

	var/datum/techweb/experiment_web = experiment_handler?.linked_web
	if(experiment_web)
		data["techwebs"] += list(list(
			"web_id" = experiment_web.id,
			"web_org" = experiment_web.organization,
			"selected" = TRUE,
			"ref" = REF(experiment_web),
			"all_servers" = experiment_web.techweb_servers,
		))

		for(var/datum/experiment/autopsy/experiment in experiment_web.available_experiments)
			data["experiments"] += list(list(
				"name" = experiment.name,
				"description" = experiment.description,
				"tag" = experiment.exp_tag,
				"progress" = experiment.check_progress(),
				"performance_hint" = experiment.performance_hint,
				"ref" = REF(experiment),
			))

	var/mob/living/carbon/patient = get_patient()
	var/any_recommended = FALSE
	for(var/datum/surgery_operation/operation as anything in GLOB.operations.get_instances_from(GLOB.operations.unlocked | advanced_surgeries))
		var/recommend = FALSE
		if(patient && operation.show_as_next_step(patient, target_zone))
			recommend = TRUE
			any_recommended = TRUE

		data["surgeries"] += list(list(
			"name" = operation.rnd_name || operation.name,
			"desc" = operation.rnd_desc || operation.desc,
			"tool_rec" = operation.get_recommended_tool() || "error",
			"requirements" = operation.get_requirements(),
			"show_as_next" = recommend,
			"show_in_list" = TRUE,
			"priority" = operation.operation_flags & OPERATION_PRIORITY_NEXT_STEP,
			"mechanic" = operation.operation_flags & OPERATION_MECHANIC,
		))

	if(any_recommended || isnull(patient))
		return data

	var/obj/item/bodypart/part = patient.get_bodypart(deprecise_zone(target_zone))
	if(patient.has_limbs && isnull(part))
		data["surgeries"] += list(list(
			"name" = "Prepare for [/datum/surgery_operation/prosthetic_replacement::name]",
			"desc" = "Prepare the patient's chest for prosthetic limb attachment.",
			"tool_rec" = "operate on chest",
			"show_as_next" = TRUE,
			"show_in_list" = FALSE,
		))
	else if(patient.has_limbs ? !HAS_TRAIT(part, TRAIT_READY_TO_OPERATE) : !HAS_TRAIT(patient, TRAIT_READY_TO_OPERATE))
		data["surgeries"] += list(list(
			"name" = "Prepare for surgery",
			"desc" = "Begin surgery by applying surgical drapes to the patient.",
			"tool_rec" = /obj/item/surgical_drapes::name,
			"show_as_next" = TRUE,
			"show_in_list" = FALSE,
		))

	return data

/obj/machinery/computer/operating/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	switch(action)
		if("open_experiments")
			experiment_handler.ui_interact(usr)
		if("change_zone")
			var/new_zone = params["new_zone"]
			if(!(new_zone in (GLOB.all_body_zones + GLOB.all_precise_body_zones)))
				return TRUE
			target_zone = new_zone
			var/atom/movable/screen/zone_sel/selector = ui.user.hud_used?.zone_select
			selector?.set_selected_zone(new_zone, ui.user, FALSE)
			update_static_data_for_all_viewers()
	return TRUE
