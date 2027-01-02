/datum/unit_test/light_source_owner

/datum/unit_test/light_source_owner/Run()
	var/obj/structure/table/owner = allocate(/obj/structure/table)
	owner.set_light(l_outer_range = 3, l_power = 1)
	var/datum/light_source/source = owner.light
	TEST_ASSERT_NOTNULL(source, "No light source was made")
	owner.set_light(l_power = 0, update = FALSE)
	source.update_corners()
	TEST_ASSERT(QDELETED(source), "Unpowered light source was not deleted")
	TEST_ASSERT_NULL(owner.light, "Deleted light source is still held by its owner")
