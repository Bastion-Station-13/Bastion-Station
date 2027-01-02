/datum/round_event_control/sso_midround
	name = "Midround Security Special Operative"
	typepath = /datum/round_event/sso_midround
	weight = 0
	max_occurrences = 0
	earliest_start = 0
	category = EVENT_CATEGORY_FRIENDLY
	description = "Deploys a ghost-selected Security Special Operative to the arrivals hallway."

/datum/round_event/sso_midround
/datum/round_event/sso_midround/start()
	SSsso_midround.force_spawn()
