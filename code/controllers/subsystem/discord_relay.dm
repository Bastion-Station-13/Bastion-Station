SUBSYSTEM_DEF(discord_relay)
	name = "Discord Relay"
	wait = 3 SECONDS
	flags = SS_BACKGROUND
	runlevels = RUNLEVEL_LOBBY | RUNLEVEL_SETUP | RUNLEVEL_GAME | RUNLEVEL_POSTGAME
	var/api_url = "https://discord.com/api/v10"
	var/list/datum/discord_feed/feeds = list()
	var/list/outbox = list()
	var/list/sending = list()

/datum/controller/subsystem/discord_relay/Initialize()
	if(CONFIG_GET(string/discord_relay_token))
		if(CONFIG_GET(string/discord_asay_channel))
			feeds += new /datum/discord_feed(CONFIG_GET(string/discord_asay_channel))
		var/mentor_channel = CONFIG_GET(string/discord_mentor_channel)
		var/msay_channel = CONFIG_GET(string/discord_msay_channel)
		if(mentor_channel)
			feeds += new /datum/discord_feed/mentor(mentor_channel, TRUE, mentor_channel == msay_channel)
		if(msay_channel && msay_channel != mentor_channel)
			feeds += new /datum/discord_feed/mentor(msay_channel, FALSE, TRUE)
	if(!length(feeds))
		can_fire = FALSE
		return SS_INIT_NO_NEED
	return SS_INIT_SUCCESS

/datum/controller/subsystem/discord_relay/fire(resumed)
	for(var/datum/discord_feed/feed as anything in feeds)
		feed.poll()
	flush_outbox()

/datum/controller/subsystem/discord_relay/proc/flush_outbox()
	for(var/channel in sending.Copy())
		var/datum/http_request/post = sending[channel]
		if(!post.is_complete())
			continue
		sending -= channel
		var/datum/http_response/response = post.into_response()
		if(response.errored || response.status_code >= 300)
			log_world("Discord relay could not post to [channel]: [response.error || response.status_code]")
	for(var/channel in outbox.Copy())
		if(sending[channel])
			continue
		var/datum/http_request/post = new_request(RUSTG_HTTP_METHOD_POST, channel, body = json_encode(list("content" = take_batch(channel), "allowed_mentions" = list("parse" = list()))))
		post.begin_async()
		sending[channel] = post

/// Joins the waiting lines of a channel into one message
/datum/controller/subsystem/discord_relay/proc/take_batch(channel)
	var/list/lines = outbox[channel]
	. = ""
	while(length(lines) && (!length(.) || length_char(.) + length_char(lines[1]) < 2000))
		. += "[length(.) ? "\n" : ""][lines[1]]"
		lines.Cut(1, 2)
	if(!length(lines))
		outbox -= channel

/datum/controller/subsystem/discord_relay/proc/new_request(method, channel, query = "", body = "")
	return new /datum/http_request(method, "[api_url]/channels/[channel]/messages[query]", body, list(
		"Authorization" = "Bot [CONFIG_GET(string/discord_relay_token)]",
		"Content-Type" = "application/json",
		"User-Agent" = "DiscordBot ([CONFIG_GET(string/githuburl)], 1)",
	))

/datum/controller/subsystem/discord_relay/proc/send_message(channel, content)
	LAZYADD(outbox[channel], content)

/datum/discord_feed
	var/channel
	var/last_message_id
	var/datum/http_request/request
	COOLDOWN_DECLARE(error_cooldown)

/datum/discord_feed/New(channel)
	src.channel = channel

/datum/discord_feed/proc/poll()
	if(request)
		if(!request.is_complete())
			return
		var/datum/http_response/response = request.into_response()
		request = null
		if(response.errored || response.status_code != 200)
			log_world("Discord relay could not read [channel]: [response.error || response.status_code]")
			COOLDOWN_START(src, error_cooldown, 1 MINUTES)
			return
		for(var/list/message as anything in read_messages(json_decode(response.body)))
			receive(message)
	if(!COOLDOWN_FINISHED(src, error_cooldown))
		return
	request = SSdiscord_relay.new_request(RUSTG_HTTP_METHOD_GET, channel, isnull(last_message_id) ? "?limit=1" : "?limit=50&after=[last_message_id]")
	request.begin_async()

/datum/discord_feed/proc/receive(list/message)
	relay_discord_asay(html_encode(message["sender"]), message["message"])

/// Mentor channel, answers mhelp commands and/or relays the rest as msay
/datum/discord_feed/mentor
	var/answers
	var/relays
	var/static/regex/command = regex(@"^\s*mhelp\b\s*(.*)$", "i")

/datum/discord_feed/mentor/New(channel, answers, relays)
	..()
	src.answers = answers
	src.relays = relays

/datum/discord_feed/mentor/proc/is_command(list/message)
	return answers && command.Find(message["message"])

/datum/discord_feed/mentor/receive(list/message)
	set waitfor = FALSE
	if(is_command(message))
		SSdiscord_relay.send_message(channel, discord_mentor_command(message["sender"], message["author"], command.group[1]))
	else if(relays)
		relay_discord_msay(html_encode(message["sender"]), message["message"])

/// Takes messages newest first, returns the new ones oldest first
/datum/discord_feed/proc/read_messages(list/messages)
	. = list()
	var/first_read = isnull(last_message_id)
	if(first_read)
		last_message_id = "0"
	if(!length(messages))
		return
	var/list/newest = messages[1]
	last_message_id = newest["id"]
	if(first_read)
		return
	for(var/i in length(messages) to 1 step -1)
		var/list/parsed = parse_message(messages[i])
		if(parsed)
			. += list(parsed)

/datum/discord_feed/proc/parse_message(list/message)
	var/list/author = message["author"]
	if(author["bot"] || message["webhook_id"] || (message["type"] && message["type"] != 19))
		return
	var/content = message["content"]
	if(!content || findtext(content, "!tgs") == 1)
		return
	for(var/list/mentioned as anything in message["mentions"])
		for(var/mention in list("<@[mentioned["id"]]>", "<@![mentioned["id"]]>"))
			if(mentioned["bot"] && findtext(content, mention) == 1)
				return
			content = replacetext(content, mention, "@[mentioned["username"]]")
	var/static/regex/custom_emoji = regex(@"<a?(:\w+:)\d+>", "g")
	content = custom_emoji.Replace(content, "$1")
	var/sender = author["global_name"] ? "[author["global_name"]] ([author["username"]])" : author["username"]
	return list("sender" = sender, "author" = author["id"], "message" = replacetext(content, "\n", " "))
