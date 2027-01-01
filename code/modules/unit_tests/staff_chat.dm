/datum/admin_help/unit_test_ticket/New(ckey)
	id = ++ticket_counter
	initiator_ckey = ckey
	initiator_key_name = ckey
	statclick = new(null, src)
	GLOB.ahelp_tickets.active_tickets += src

/datum/unit_test/staff_chat_text

/datum/unit_test/staff_chat_text/Run()
	var/pinged = "@[ascii2text(8203)]"
	TEST_ASSERT_EQUAL(clean_chat_text("<b>Ticket</b> [html_encode("<3 & 'hi'")]"), "Ticket <3 & 'hi'", "Markup should be stripped and player text decoded")
	TEST_ASSERT_EQUAL(clean_chat_text("@everyone `run`"), "[pinged]everyone run", "Mentions and backticks should be defused")
	TEST_ASSERT_EQUAL(clean_chat_text("see https://example.com/a"), "see <https://example.com/a>", "Links should not embed")

/datum/unit_test/discord_ticket_actions

/datum/unit_test/discord_ticket_actions/Run()
	check_action("resolve", AHELP_RESOLVED)
	check_action("close", AHELP_CLOSED)
	check_action("reject", AHELP_CLOSED)
	check_action("icissue", AHELP_RESOLVED)

/datum/unit_test/discord_ticket_actions/proc/check_action(action, expected_state)
	var/datum/admin_help/unit_test_ticket/ticket = new("discordticket")
	TgsPm("discordticket", "ticket [action]", "tester")
	TEST_ASSERT_EQUAL(ticket.state, expected_state, "ticket [action] from Discord did not finish")
	TgsPm("discordticket", "ticket reopen [ticket.id]", "tester")
	TEST_ASSERT_EQUAL(ticket.state, AHELP_ACTIVE, "ticket reopen from Discord after [action] did not finish")
	ticket._interactions.Cut()
	qdel(ticket)

/datum/unit_test/discord_relay_messages

/datum/unit_test/discord_relay_messages/Run()
	var/datum/discord_feed/feed = new("1")
	var/list/staff = list("id" = "9", "username" = "staffer", "global_name" = "Staff Person")
	var/list/bot = list("id" = "7", "username" = "tgsbot", "bot" = TRUE)

	TEST_ASSERT_EQUAL(length(feed.read_messages(list(list("id" = "100", "author" = staff, "content" = "old")))), 0, "History should not be replayed")

	var/list/relayed = feed.read_messages(list(
		list("id" = "106", "author" = staff, "content" = "<@9> second <:kek:12345>\nline", "mentions" = list(staff), "type" = 19),
		list("id" = "105", "author" = staff, "content" = "<@7> ahelp 1 hi", "mentions" = list(bot)),
		list("id" = "104", "author" = staff, "content" = "!tgs ahelp 1 hi"),
		list("id" = "103", "author" = staff, "content" = "", "type" = 7),
		list("id" = "102", "author" = bot, "content" = "ASay | someone: hi"),
		list("id" = "101", "author" = staff, "content" = "first"),
	))
	TEST_ASSERT_EQUAL(feed.last_message_id, "106", "Newest message should be remembered")
	TEST_ASSERT_EQUAL(length(relayed), 2, "Only chat from people should be relayed")
	TEST_ASSERT_EQUAL(relayed[1]["message"], "first", "Messages should be oldest first")
	TEST_ASSERT_EQUAL(relayed[2]["message"], "@staffer second :kek: line", "Mentions, emoji and newlines should be readable")
	TEST_ASSERT_EQUAL(relayed[2]["sender"], "Staff Person (staffer)", "Sender should have name and tag")

/datum/unit_test/discord_mentor_command

/datum/unit_test/discord_mentor_command/Run()
	TEST_ASSERT_EQUAL(discord_mentor_command("tester", "1", "1"), "Usage: mhelp <mentorhelp #> <message>", "Missing message should show usage")
	TEST_ASSERT_EQUAL(discord_mentor_command("tester", "1", "999999 hi"), "Mentorhelp not found.", "Unknown mentorhelp should be reported")

/datum/unit_test/discord_relay_outbox

/datum/unit_test/discord_relay_outbox/Run()
	var/long = "x"
	for(var/i in 1 to 11)
		long += long
	SSdiscord_relay.outbox["test"] = list("one", "two", long, "three")
	TEST_ASSERT_EQUAL(SSdiscord_relay.take_batch("test"), "one\ntwo", "Lines should be posted together without passing the message limit")
	TEST_ASSERT_EQUAL(SSdiscord_relay.take_batch("test"), long, "A long line should be posted on its own")
	TEST_ASSERT_EQUAL(SSdiscord_relay.take_batch("test"), "three", "Waiting lines should be posted in order")
	TEST_ASSERT(!SSdiscord_relay.outbox["test"], "Channel should be empty after its last line")

/datum/unit_test/discord_msay_relay

/datum/unit_test/discord_msay_relay/Run()
	var/datum/discord_feed/mentor/feed = new("1", FALSE, TRUE)
	feed.receive(list("sender" = "Staff Person (staffer)", "message" = "hello @nobody"))
	TEST_ASSERT_NOTNULL(SSblackbox.feedback_list["mentor_say_relay"], "Msay from Discord should be relayed")
	TEST_ASSERT(!feed.is_command(list("message" = "mhelp 1 hi")), "A channel without mentorhelps should not answer them")
	var/datum/discord_feed/mentor/shared = new("1", TRUE, TRUE)
	TEST_ASSERT(shared.is_command(list("message" = "Mhelp 1 hi")), "A shared channel should answer mentorhelps")
	TEST_ASSERT(!shared.is_command(list("message" = "mhelping hard")), "Only the mhelp command should be answered")
	send2msaychat("MENTOR | someone: hi")
	TEST_ASSERT(!length(SSdiscord_relay.outbox), "Nothing should be posted without a channel")
