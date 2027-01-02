/// Takes input from /client/Topic and sends them a PM, fetching messages if needed. src is the sender and chosen_client is the target client
/client/proc/cmd_mentor_pm(whom, msg)
	var/client/chosen_client
	if(ismob(whom))
		var/mob/potential_mobs = whom
		chosen_client = potential_mobs.client
	else if(istext(whom))
		chosen_client = GLOB.directory[ckey(whom)]
	else if(istype(whom, /client))
		chosen_client = whom
	if(chosen_client?.prefs.muted & MUTE_ADMINHELP)
		to_chat(src,
			type = MESSAGE_TYPE_MODCHAT,
			html = "<span class='danger'>Error: MentorPM: You are muted from Mentorhelps. (muted).</span>",
			avoid_highlighting = TRUE,
			confidential = TRUE)
		return
	if(!chosen_client)
		if(findtext(whom, "Discord"))
			if(CONFIG_GET(string/discord_mentor_channel))
				var/reply = msg || input(src, "Message:", "Private message") as text|null
				if(reply)
					mentorhelp(reply)
				return
			to_chat(src,
				type = MESSAGE_TYPE_MODCHAT,
				html = span_warning("Unfortunately, replying to Discord mentor replys are disabled because the mentor ticket system lacks functionality that Plexora needs."),
				avoid_highlighting = TRUE,
				confidential = TRUE
			)
			return
		mentorhelp(msg)
		return

	/// Get message text, limit it's length.and clean/escape html
	if(!msg)
		msg = input(src,"Message:", "Private message") as text|null

		if(!msg)
			return

		if(!chosen_client)
			if(check_mentor_rights_for(src, R_MENTOR))
				to_chat(src,
					type = MESSAGE_TYPE_MODCHAT,
					html = "<font color='red'>Error: Mentor-PM: Client not found.</font>",
					avoid_highlighting = TRUE,
					confidential = TRUE)
			else
				/// Mentor we are replying to has vanished, Mentorhelp instead
				mentorhelp(msg)
				return

		/// Neither party is a mentor, and the chosen client doesnt have mentor rights, they shouldn't be PMing!
		if(!check_mentor_rights_for(chosen_client, R_MENTOR) && !check_mentor_rights_for(src, R_MENTOR))
			return

	msg = sanitize(copytext(msg,1,MAX_MESSAGE_LEN))
	if(!msg)
		return

	log_mentor("Mentor PM: [key_name(src)]->[key_name(chosen_client)]: [msg]")

	var/client/asker
	if(!check_mentor_rights_for(src, R_MENTOR))
		asker = src
	else if(!check_mentor_rights_for(chosen_client, R_MENTOR))
		asker = chosen_client
	if(asker)
		relay_mentor_pm(asker, "[key] -> [chosen_client?.key]: [msg]")

	msg = emoji_parse(msg)
	SEND_SOUND(chosen_client, 'sound/items/bikehorn.ogg')
	var/list/all_requests = GLOB.mentor_requests.requests
	var/list/chosen_requests = all_requests[chosen_client.ckey]
	var/chosen_requests_len = length(chosen_requests)
	if(check_mentor_rights_for(chosen_client, R_MENTOR))
		if(check_mentor_rights_for(src, R_MENTOR))
			/// Both are Mentors
			to_chat(chosen_client,
				type = MESSAGE_TYPE_MODCHAT,
				html = "<font color='purple'>Mentor PM from-<b>[key_name_mentor(src, chosen_client, TRUE, FALSE)]</b>: <span class='message linkify'>[msg]</span></font>",
				confidential = TRUE)
			to_chat(src,
				type = MESSAGE_TYPE_MODCHAT,
				html = "<font color='green'>Mentor PM to-<b>[key_name_mentor(chosen_client, chosen_client, TRUE, FALSE)]</b>: <span class='message linkify'>[msg]</span></font>",
				avoid_highlighting = TRUE,
				confidential = TRUE)
		else
			/// Sender is a Non-Mentor
			to_chat(chosen_client,
				type = MESSAGE_TYPE_MODCHAT,
				html = "<font color='purple'>Reply PM from-<b>[key_name_mentor(src, chosen_client, TRUE, FALSE)]</b>: <span class='message linkify'>[msg]</span></font>",
				confidential = TRUE)
			to_chat(src,
				type = MESSAGE_TYPE_MODCHAT,
				html = "<font color='green'>Mentor PM to-<b>[key_name_mentor(chosen_client, chosen_client, TRUE, FALSE)]</b>: <span class='message linkify'>[msg]</span></font>",
				avoid_highlighting = TRUE,
				confidential = TRUE)
			var/datum/request/request = chosen_requests[chosen_requests_len]
			if(request)
				SSplexora.mticket_pm(request, src.mob, chosen_client.mob, html_decode(msg))
	else
		if(check_mentor_rights_for(src, R_MENTOR))
			/// Reciever is a Non-Mentor - Left unsorted so people that Mentorhelp with Mod chat off will still get it, otherwise they'll complain.
			to_chat(chosen_client, "<font color='purple'>Mentor PM from-<b>[key_name_mentor(src, chosen_client, TRUE, FALSE, FALSE)]</b>: [msg]</font>", confidential = TRUE)
			to_chat(src,
				type = MESSAGE_TYPE_MODCHAT,
				html = "<font color='green'>Mentor PM to-<b>[key_name_mentor(chosen_client, chosen_client, TRUE, FALSE)]</b>: <span class='message linkify'>[msg]</span></font>",
				avoid_highlighting = TRUE,
				confidential = TRUE)
			var/datum/request/request = chosen_requests[chosen_requests_len]
			SSplexora.mticket_pm(request, src.mob, chosen_client.mob, html_decode(msg))

	var/id = "None"

	if(!check_mentor_rights_for(src, R_MENTOR))
		var/list/our_requests = all_requests[ckey]
		var/our_requests_len = length(our_requests)
		var/datum/request/request = our_requests[our_requests_len]
		if(request)
			id = "[request.id]"
	else
		var/datum/request/request = chosen_requests[chosen_requests_len]
		if(request)
			id = "[request.id]"

	if(check_mentor_rights_for(src, R_MENTOR) && check_mentor_rights_for(chosen_client, R_MENTOR))
		id = "Both Mentors, ID Retrival may be wrong: [id]"

	/// We don't use message_Mentors here because the sender/receiver might get it too
	for(var/client/honked_clients in GLOB.mentors | GLOB.admins)
		/// Check client/honked_clients is an Mentor and isn't the Sender/Recipient
		if(honked_clients.key!=key && honked_clients.key!=chosen_client.key)
			to_chat(honked_clients,
				type = MESSAGE_TYPE_MODCHAT,
				html = "<B><font color='green'>Mentor PM: [key_name_mentor(src, honked_clients, FALSE, FALSE)]-&gt;[key_name_mentor(chosen_client, honked_clients, FALSE, FALSE)]:</B> <font color = #5c00e6> <span class='message linkify'>[msg]</span></font>",
				confidential = TRUE)

/proc/relay_mentor_pm(client/asker, line)
	var/list/asked = GLOB.mentor_requests.requests[asker.ckey]
	if(!length(asked))
		return
	var/datum/request/latest = asked[length(asked)]
	send2mentorchat("Mentorhelp #[latest.id] | [line]")

/proc/discord_mentor_command(sender, discord_id, params)
	if(CONFIG_GET(flag/secure_chat_commands) && !CONFIG_GET(flag/admin_legacy_system) && SSdbcore.Connect())
		var/linked_ckey = ckey(SSplexora.lookup_ckey(discord_id))
		if(!linked_ckey || !(GLOB.mentor_datums[linked_ckey] || GLOB.dementors[linked_ckey] || GLOB.admin_datums[linked_ckey] || GLOB.deadmins[linked_ckey]))
			return "Error: Your discord account is not linked to a mentor."

	var/split = findtext(params, " ")
	var/message = split && trim(copytext(params, split + 1))
	if(!message)
		return "Usage: mhelp <mentorhelp #> <message>"
	var/id = text2num(replacetext(copytext(params, 1, split), "#", ""))
	var/datum/request/request = GLOB.mentor_requests.requests_by_id["[id]"]
	if(!request)
		return "Mentorhelp not found."
	var/client/recipient = GLOB.directory[request.owner_ckey]
	if(!recipient)
		return "[request.owner_ckey] is not connected."
	discord_mentor_pm(recipient, sender, message)
	return "Sent to [recipient.key]."

/proc/discord_mentor_pm(client/recipient, sender, message)
	message = emoji_parse(copytext_char(sanitize(message), 1, MAX_MESSAGE_LEN))
	sender = html_encode(sender)
	log_mentor("Mentor PM: [sender] (Discord)->[key_name(recipient)]: [message]")
	SEND_SOUND(recipient, 'sound/items/bikehorn.ogg')
	to_chat(recipient,
		type = MESSAGE_TYPE_MODCHAT,
		html = "<font color='purple'>Mentor PM from-<b><a href='byond://?_src_=mentor;mentor_msg=discord;[MentorHrefToken(TRUE)]'>[sender] (Discord)</a></b>: <span class='message linkify'>[message]</span></font>",
		confidential = TRUE)
	for(var/client/mentor as anything in GLOB.mentors | GLOB.admins)
		if(mentor == recipient)
			continue
		to_chat(mentor,
			type = MESSAGE_TYPE_MODCHAT,
			html = "<B><font color='green'>Mentor PM: [sender] (Discord)-&gt;[key_name_mentor(recipient, mentor, FALSE, FALSE)]:</B> <font color = #5c00e6> <span class='message linkify'>[message]</span></font>",
			confidential = TRUE)

/proc/format_mhelp_embed_simple(msg, id, ckey)
	if(!msg)
		return
	var/datum/discord_embed/embed = new()
	embed.title = "Mentor Reply"
	embed.description = CONFIG_GET(string/roundend_webhook_description)
	embed.fields = list(
		"MENTOR ID" = id,
		"From:" = ckey,
		"Contents" = msg,
	)
	return embed
