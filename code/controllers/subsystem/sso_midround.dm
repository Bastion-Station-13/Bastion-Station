SUBSYSTEM_DEF(sso_midround)
	name = "Security Special Operative Midround"
	flags = SS_BACKGROUND | SS_NO_INIT
	wait = 1 MINUTES
	runlevels = RUNLEVEL_GAME
	dependencies = list(
		/datum/controller/subsystem/job,
		/datum/controller/subsystem/polling,
		/datum/controller/subsystem/security_level,
	)
	var/polling_for_sso = FALSE

/datum/controller/subsystem/sso_midround/fire()
	try_spawn()

/datum/controller/subsystem/sso_midround/proc/force_spawn()
	try_spawn(force = TRUE)

/datum/controller/subsystem/sso_midround/proc/try_spawn(force = FALSE)
	if(!SSticker.IsRoundInProgress())
		return
	if(polling_for_sso)
		return

	var/datum/job/security_special_operative/operative_job = SSjob.GetJobType(/datum/job/security_special_operative)
	if(!operative_job || operative_job.current_positions >= operative_job.total_positions || has_existing_operative())
		return
	if(operative_job.midround_lock_round_start_time == SSticker.round_start_time)
		return

	var/list/crew_counts = count_crew()
	var/chance = calculate_spawn_chance(crew_counts["dead"], crew_counts["total"], SSsecurity_level.get_current_level_as_number() >= SEC_LEVEL_RED)
	if(!force && (chance <= 0 || !prob(chance)))
		return

	if(force)
		log_game("An admin/gm has tried to force-spawn a Security Special Operative!")
	else
		log_game("A midround Security Special Operative deployment has rolled at [chance]% chance.")
	polling_for_sso = TRUE
	INVOKE_ASYNC(src, PROC_REF(poll_and_deploy), operative_job, SSticker.round_start_time)

/datum/controller/subsystem/sso_midround/proc/count_crew()
	var/total_crew = 0
	var/dead_crew = 0
	for(var/datum/mind/crew_mind as anything in SSticker.minds)
		if(!crew_mind.assigned_role || !(crew_mind.assigned_role.job_flags & JOB_CREW_MEMBER))
			continue
		total_crew++
		if(!considered_alive(crew_mind, FALSE))
			dead_crew++
	return list("total" = total_crew, "dead" = dead_crew)

/datum/controller/subsystem/sso_midround/proc/has_existing_operative()
	for(var/datum/mind/crew_mind as anything in SSticker.minds)
		if(istype(crew_mind.assigned_role, /datum/job/security_special_operative))
			return TRUE
	return FALSE

/datum/controller/subsystem/sso_midround/proc/calculate_spawn_chance(dead_crew, total_crew, red_alert)
	var/chance = red_alert ? 2 : 0
	if(total_crew > 0)
		// after 25% of the crew is dead we start increasing the chance of a midround SSO spawn by 1% for every 12% of the crew that is dead (and red alert is a base 2% added onto that if its active)
		var/dead_percentage = round(dead_crew * 100 / total_crew)
		if(dead_percentage >= 25)
			chance += CEILING((dead_percentage - 24) / 12, 1)
	return chance

/datum/controller/subsystem/sso_midround/proc/poll_and_deploy(datum/job/security_special_operative/operative_job, roll_round_start_time)
	var/selected_ghost = SSpolling.poll_ghost_candidates(
		"Would you like to play as a Security Special Operative?",
		check_jobban = JOB_SECURITY_SPECIAL_OPERATIVE,
		poll_time = 30 SECONDS,
		role_name_text = JOB_SECURITY_SPECIAL_OPERATIVE,
		amount_to_pick = 1,
	)
	polling_for_sso = FALSE
	if(!SSticker.IsRoundInProgress() || SSticker.round_start_time != roll_round_start_time)
		return
	if(!ismob(selected_ghost))
		log_game("The midround Security Special Operative deployment rolled, but no eligible ghost volunteered so The latejoin role remains available")
		return
	if(operative_job.current_positions >= operative_job.total_positions || has_existing_operative())
		log_game("The midround Security Special Operative deployment was cancel because the SSO position filled during the poll.")
		return

	var/turf/arrival_turf = get_arrivals_hallway_turf()
	if(!arrival_turf)
		message_admins("The midround Security Special Operative rolled, but no unblocked turf was available in the arrivals hallway.")
		stack_trace("No unblocked turf was available in /area/station/hallway/secondary/entry for the Security Special Operative pod.")
		return

	var/mob/dead/observer/ghost = selected_ghost
	var/mob/living/carbon/human/operative = make_body(ghost)
	if(!operative?.mind || !operative.client)
		message_admins("A selected Security Special Operative volunteer could not be given a body")
		stack_trace("A selected Security Special Operative volunteer could not be given a body")
		return

	operative.dna.remove_all_mutations()
	SSjob.EquipRank(operative, operative_job, operative.client)
	operative_job.current_positions++
	operative_job.midround_lock_round_start_time = roll_round_start_time
	operative_job.after_latejoin_spawn(operative)
	operative.mind.add_antag_datum(/datum/antagonist/security_special_operative)

	var/obj/structure/closet/supplypod/centcompod/operative_pod = new(null)
	operative.forceMove(operative_pod)
	new /obj/effect/pod_landingzone(arrival_turf, operative_pod)

	log_game("[key_name(operative)] was deployed as a midround Security Special Operative.")
	message_admins("[ADMIN_LOOKUPFLW(operative)] was deployed as a midround Security Special Operative.")
	notify_ghosts(
		"Security Special Operative inbound!",
		source = operative,
		action = NOTIFY_ORBIT,
		header = "Something Interesting!",
	)

/datum/controller/subsystem/sso_midround/proc/get_arrivals_hallway_turf()
	var/area/station/hallway/secondary/entry/arrivals_area = GLOB.areas_by_type[/area/station/hallway/secondary/entry]
	if(!arrivals_area)
		return

	var/list/turf/available_turfs = list()
	for(var/list/zlevel_turfs as anything in arrivals_area.get_zlevel_turf_lists())
		for(var/turf/arrival_turf as anything in zlevel_turfs)
			if(arrival_turf.is_blocked_turf(TRUE))
				continue
			available_turfs += arrival_turf

	return length(available_turfs) ? pick(available_turfs) : null
