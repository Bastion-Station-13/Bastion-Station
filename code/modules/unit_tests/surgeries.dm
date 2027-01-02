/datum/unit_test/amputation/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human/consistent)
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human/consistent)
	var/obj/item/circular_saw/saw = allocate(/obj/item/circular_saw)

	TEST_ASSERT_EQUAL(patient.get_missing_limbs().len, 0, "Patient is somehow missing limbs before surgery")

	var/datum/surgery_operation/limb/amputate/surgery = GLOB.operations.operations_by_typepath[__IMPLIED_TYPE__]
	UNLINT(surgery.success(patient.get_bodypart(BODY_ZONE_R_ARM), user, saw, list()))

	TEST_ASSERT_EQUAL(patient.get_missing_limbs().len, 1, "Patient did not lose any limbs")
	TEST_ASSERT_EQUAL(patient.get_missing_limbs()[1], BODY_ZONE_R_ARM, "Patient is missing a limb that isn't the one we operated on")

/datum/unit_test/brain_surgery/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human/consistent)
	patient.gain_trauma_type(BRAIN_TRAUMA_MILD, TRAUMA_RESILIENCE_SURGERY)
	patient.setOrganLoss(ORGAN_SLOT_BRAIN, 20)

	TEST_ASSERT(patient.has_trauma_type(), "Patient does not have any traumas, despite being given one")

	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human/consistent)
	var/obj/item/hemostat/hemostat = allocate(/obj/item/hemostat)

	var/datum/surgery_operation/organ/repair/brain/surgery = GLOB.operations.operations_by_typepath[__IMPLIED_TYPE__]
	UNLINT(surgery.success(patient.get_organ_slot(ORGAN_SLOT_BRAIN), user, hemostat, list()))

	TEST_ASSERT(!patient.has_trauma_type(), "Patient kept their brain trauma after brain surgery")
	TEST_ASSERT(patient.get_organ_loss(ORGAN_SLOT_BRAIN) < 20, "Patient did not heal their brain damage after brain surgery")

/datum/unit_test/head_transplant/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human/consistent)

	var/mob/living/carbon/human/alice = allocate(/mob/living/carbon/human/consistent)
	alice.fully_replace_character_name(null, "Alice")
	alice.set_haircolor(COLOR_LIGHT_PINK, update = FALSE)
	alice.set_hairstyle("Very Long Hair", update = FALSE)
	alice.set_facial_haircolor(COLOR_LIGHT_PINK, update = FALSE)
	alice.set_facial_hairstyle("Shaved", update = TRUE)

	var/mob/living/carbon/human/bob = allocate(/mob/living/carbon/human/consistent)
	bob.fully_replace_character_name(null, "Bob")
	bob.set_haircolor(COLOR_LIGHT_BROWN, update = FALSE)
	bob.set_hairstyle("Short Hair", update = FALSE)
	bob.set_facial_haircolor(COLOR_LIGHT_BROWN, update = FALSE)
	bob.set_facial_hairstyle("Beard (Full)", update = TRUE)

	var/obj/item/bodypart/head/alices_head = alice.get_bodypart(BODY_ZONE_HEAD)
	alices_head.drop_limb()

	var/obj/item/bodypart/head/bobs_head = bob.get_bodypart(BODY_ZONE_HEAD)
	bobs_head.drop_limb()

	TEST_ASSERT_EQUAL(alice.get_bodypart(BODY_ZONE_HEAD), null, "Alice still has a head after dismemberment")
	TEST_ASSERT_EQUAL(alice.get_visible_name(), "Unknown", "Alice's head was dismembered, but they are not Unknown")

	TEST_ASSERT_EQUAL(bobs_head.real_name, "Bob", "Bob's head does not remember that it is from Bob")

	// Put Bob's head onto Alice's body
	var/datum/surgery_operation/prosthetic_replacement/surgery = GLOB.operations.operations_by_typepath[__IMPLIED_TYPE__]
	user.put_in_active_hand(bobs_head)
	UNLINT(surgery.success(alice.get_bodypart(BODY_ZONE_CHEST), user, bobs_head, list()))

	TEST_ASSERT(!isnull(alice.get_bodypart(BODY_ZONE_HEAD)), "Alice has no head after prosthetic replacement")
	TEST_ASSERT_EQUAL(alice.get_visible_name(), "Bob", "Bob's head was transplanted onto Alice's body, but their name is not Bob")
	TEST_ASSERT_EQUAL(alice.hairstyle, "Short Hair", "Bob's head was transplanted onto Alice's body, but their hairstyle is not Short Hair")
	TEST_ASSERT_EQUAL(alice.hair_color, COLOR_LIGHT_BROWN, "Bob's head was transplanted onto Alice's body, but their hair color is not COLOR_LIGHT_BROWN")
	TEST_ASSERT_EQUAL(alice.facial_hairstyle, "Beard (Full)", "Bob's head was transplanted onto Alice's body, but their facial hairstyle is not Beard (Full)")
	TEST_ASSERT_EQUAL(alice.facial_hair_color, COLOR_LIGHT_BROWN, "Bob's head was transplanted onto Alice's body, but their facial hair color is not COLOR_LIGHT_BROWN")

/datum/unit_test/multiple_surgeries/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human/consistent)
	var/mob/living/carbon/human/patient_zero = allocate(/mob/living/carbon/human/consistent)
	var/mob/living/carbon/human/patient_one = allocate(/mob/living/carbon/human/consistent)

	for(var/mob/living/carbon/human/patient as anything in list(patient_zero, patient_one))
		patient.set_body_position(LYING_DOWN)
		ADD_TRAIT(patient, TRAIT_READY_TO_OPERATE, TRAIT_SOURCE_UNIT_TESTS)
		ADD_TRAIT(patient.get_bodypart(BODY_ZONE_CHEST), TRAIT_READY_TO_OPERATE, TRAIT_SOURCE_UNIT_TESTS)

	var/obj/item/scalpel/scalpel = allocate(/obj/item/scalpel)
	user.put_in_active_hand(scalpel)

	ASYNC
		user.perform_surgery(patient_zero, scalpel)

	TEST_ASSERT(DOING_INTERACTION(user, DOAFTER_SOURCE_SURGERY), "Surgery on patient zero was not initiated")

	ASYNC
		user.perform_surgery(patient_one, scalpel)

	TEST_ASSERT_EQUAL(DOING_INTERACTION(user, DOAFTER_SOURCE_SURGERY), 1, "Was allowed to start a second surgery without being a perfect surgeon")

	var/mob/living/carbon/human/perfect_user = allocate(/mob/living/carbon/human/consistent)
	ADD_TRAIT(perfect_user, TRAIT_PERFECT_SURGEON, TRAIT_SOURCE_UNIT_TESTS)
	var/obj/item/scalpel/second_scalpel = allocate(/obj/item/scalpel)
	perfect_user.put_in_active_hand(second_scalpel)

	ASYNC
		perfect_user.perform_surgery(patient_zero, second_scalpel)

	ASYNC
		perfect_user.perform_surgery(patient_one, second_scalpel)

	TEST_ASSERT(DOING_INTERACTION(perfect_user, patient_zero), "A perfect surgeon is not operating on patient zero")
	TEST_ASSERT(DOING_INTERACTION(perfect_user, patient_one), "A perfect surgeon could not operate on two patients at once")

/// Ensures that the tend wounds surgery can be started
/datum/unit_test/start_tend_wounds

/datum/unit_test/start_tend_wounds/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human/consistent)
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human/consistent)
	var/obj/item/hemostat/hemostat = allocate(/obj/item/hemostat)
	var/obj/item/bodypart/chest/chest = patient.get_bodypart(BODY_ZONE_CHEST)

	patient.set_body_position(LYING_DOWN)
	ADD_TRAIT(patient, TRAIT_READY_TO_OPERATE, TRAIT_SOURCE_UNIT_TESTS)
	ADD_TRAIT(chest, TRAIT_READY_TO_OPERATE, TRAIT_SOURCE_UNIT_TESTS)

	var/datum/surgery_operation/basic/tend_wounds/surgery = GLOB.operations.operations_by_typepath[__IMPLIED_TYPE__]
	patient.take_overall_damage(10, 10)
	TEST_ASSERT(!surgery.check_availability(patient, patient, user, hemostat, BODY_ZONE_CHEST), "Tend wounds was available without an incision")

	chest.add_surgical_state(SURGERY_SKIN_OPEN|SURGERY_VESSELS_CLAMPED)
	TEST_ASSERT(surgery.check_availability(patient, patient, user, hemostat, BODY_ZONE_CHEST), "Can't start basic tend wounds!")

/datum/unit_test/tend_wounds/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human/consistent)
	patient.take_overall_damage(100, 100)

	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human/consistent)
	var/obj/item/hemostat/hemostat = allocate(/obj/item/hemostat)
	var/list/brute_args = list("[OPERATION_BRUTE_HEAL]" = 5, "[OPERATION_BRUTE_MULTIPLIER]" = 0.07)
	var/list/burn_args = list("[OPERATION_BURN_HEAL]" = 5, "[OPERATION_BURN_MULTIPLIER]" = 0.07)

	// Test that tending wounds actually lowers damage
	var/datum/surgery_operation/basic/tend_wounds/surgery = GLOB.operations.operations_by_typepath[__IMPLIED_TYPE__]
	UNLINT(surgery.success(patient, user, hemostat, brute_args))
	TEST_ASSERT(patient.getBruteLoss() < 100, "Tending brute wounds didn't lower brute damage ([patient.getBruteLoss()])")

	UNLINT(surgery.success(patient, user, hemostat, burn_args))
	TEST_ASSERT(patient.getFireLoss() < 100, "Tending burn wounds didn't lower burn damage ([patient.getFireLoss()])")

	// Test that wearing clothing lowers heal amount
	var/mob/living/carbon/human/naked_patient = allocate(/mob/living/carbon/human/consistent)
	naked_patient.take_overall_damage(100)

	var/mob/living/carbon/human/clothed_patient = allocate(/mob/living/carbon/human/consistent)
	clothed_patient.equipOutfit(/datum/outfit/job/doctor, TRUE)
	clothed_patient.take_overall_damage(100)

	UNLINT(surgery.success(naked_patient, user, hemostat, brute_args))
	UNLINT(surgery.success(clothed_patient, user, hemostat, brute_args))

	TEST_ASSERT(naked_patient.getBruteLoss() < clothed_patient.getBruteLoss(), "Naked patient did not heal more from wounds tending than a clothed patient")

/// Checks all operations have a name and description
/datum/unit_test/verify_surgery_setup

/datum/unit_test/verify_surgery_setup/Run()
	for(var/datum/surgery_operation/operation as anything in GLOB.operations.get_instances_from(subtypesof(/datum/surgery_operation), filter_replaced = FALSE))
		if(isnull(operation.name))
			TEST_FAIL("Surgery operation [operation.type] has no name set")
		if(isnull(operation.desc))
			TEST_FAIL("Surgery operation [operation.type] has no description set")

/// Checks only the incision is offered on a fresh patient
/datum/unit_test/incision_check

/datum/unit_test/incision_check/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human/consistent)
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human/consistent)
	var/obj/item/scalpel/scalpel = allocate(/obj/item/scalpel)
	var/obj/item/bodypart/chest/chest = patient.get_bodypart(BODY_ZONE_CHEST)

	ADD_TRAIT(patient, TRAIT_READY_TO_OPERATE, TRAIT_SOURCE_UNIT_TESTS)
	ADD_TRAIT(chest, TRAIT_READY_TO_OPERATE, TRAIT_SOURCE_UNIT_TESTS)
	surgeon.put_in_active_hand(scalpel)

	var/list/operations = surgeon.get_available_operations(patient, scalpel, BODY_ZONE_CHEST)
	TEST_ASSERT_EQUAL(length(operations), 0, "Surgery operations were available on a standing patient")

	patient.set_body_position(LYING_DOWN)
	operations = surgeon.get_available_operations(patient, scalpel, BODY_ZONE_CHEST)
	TEST_ASSERT_EQUAL(length(operations), 1, "Expected only the incision on a fresh patient")

	var/list/found_operation_data = operations[operations[1]]
	var/datum/surgery_operation/operation = found_operation_data[1]
	TEST_ASSERT_EQUAL(operation.type, /datum/surgery_operation/limb/incise_skin, "The available surgery operation was not the incision")
	TEST_ASSERT_EQUAL(found_operation_data[2], chest, "The available surgery operation was not on the chest")

/// Checks replaced operations are filtered out
/datum/unit_test/verify_surgery_replacements

/datum/unit_test/verify_surgery_replacements/Run()
	for(var/datum/surgery_operation/operation as anything in GLOB.operations.get_instances_from(subtypesof(/datum/surgery_operation), filter_replaced = TRUE))
		if(!operation.replaced_by || operation.replaced_by == operation.type)
			continue
		TEST_FAIL("Surgery operation [operation.type] is replaced by [operation.replaced_by] but was not filtered out")

/// Checks is_location_accessible
/datum/unit_test/location_accessibility

/datum/unit_test/location_accessibility/Run()
	var/mob/living/carbon/human/test_mob = allocate(/mob/living/carbon/human/consistent)

	test_mob.equipOutfit(/datum/outfit/job/assistant/consistent)
	TEST_ASSERT(!test_mob.is_location_accessible(BODY_ZONE_CHEST), "Chest should be inaccessible when wearing a jumpsuit")

	var/obj/item/clothing/under/jumpsuit = test_mob.get_item_by_slot(ITEM_SLOT_ICLOTHING)
	jumpsuit.adjust_to_alt()
	TEST_ASSERT(test_mob.is_location_accessible(BODY_ZONE_CHEST), "Chest should be accessible after rolling jumpsuit down")
	jumpsuit.adjust_to_alt()

	jumpsuit.flags_cover |= ALLOW_SURGERY_THROUGH
	TEST_ASSERT(test_mob.is_location_accessible(BODY_ZONE_CHEST), "Chest should be accessible if it has the ALLOW_SURGERY_THROUGH flag")

/// Checks the operations which only change surgical states
/datum/unit_test/state_surgeries

/datum/unit_test/state_surgeries/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human/consistent)
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human/consistent)
	var/obj/item/scalpel/scalpel = allocate(/obj/item/scalpel)
	var/obj/item/retractor/retractor = allocate(/obj/item/retractor)
	var/obj/item/circular_saw/saw = allocate(/obj/item/circular_saw)
	var/obj/item/hemostat/hemostat = allocate(/obj/item/hemostat)
	var/obj/item/cautery/cautery = allocate(/obj/item/cautery)
	var/obj/item/bodypart/chest/chest = patient.get_bodypart(BODY_ZONE_CHEST)

	var/datum/surgery_operation/limb/incise_skin/incise = GLOB.operations.operations_by_typepath[__IMPLIED_TYPE__]
	UNLINT(incise.success(chest, surgeon, scalpel, list()))
	TEST_ASSERT(LIMB_HAS_SURGERY_STATE(chest, SURGERY_SKIN_CUT|SURGERY_VESSELS_UNCLAMPED), "Making an incision did not apply its surgical states")

	var/datum/surgery_operation/limb/retract_skin/retract = GLOB.operations.operations_by_typepath[__IMPLIED_TYPE__]
	UNLINT(retract.success(chest, surgeon, retractor, list()))
	TEST_ASSERT(!LIMB_HAS_SURGERY_STATE(chest, SURGERY_SKIN_CUT), "Retracting skin did not remove the skin cut state")
	TEST_ASSERT(LIMB_HAS_SURGERY_STATE(chest, SURGERY_SKIN_OPEN|SURGERY_VESSELS_UNCLAMPED), "Retracting skin left the wrong surgical states")

	var/datum/surgery_operation/limb/clamp_bleeders/clamp_bleeders = GLOB.operations.operations_by_typepath[__IMPLIED_TYPE__]
	UNLINT(clamp_bleeders.success(chest, surgeon, hemostat, list()))
	TEST_ASSERT(!LIMB_HAS_SURGERY_STATE(chest, SURGERY_VESSELS_UNCLAMPED), "Clamping bleeders did not remove the unclamped state")
	TEST_ASSERT(LIMB_HAS_SURGERY_STATE(chest, SURGERY_VESSELS_CLAMPED), "Clamping bleeders did not apply the clamped state")

	var/datum/surgery_operation/limb/saw_bones/saw_bones = GLOB.operations.operations_by_typepath[__IMPLIED_TYPE__]
	UNLINT(saw_bones.success(chest, surgeon, saw, list()))
	TEST_ASSERT(LIMB_HAS_SURGERY_STATE(chest, SURGERY_BONE_SAWED|SURGERY_SKIN_OPEN|SURGERY_VESSELS_CLAMPED), "Sawing bones left the wrong surgical states")

	var/datum/surgery_operation/limb/incise_organs/incise_organs = GLOB.operations.operations_by_typepath[__IMPLIED_TYPE__]
	UNLINT(incise_organs.success(chest, surgeon, scalpel, list()))
	TEST_ASSERT(LIMB_HAS_SURGERY_STATE(chest, SURGERY_ORGANS_CUT|SURGERY_BONE_SAWED|SURGERY_SKIN_OPEN|SURGERY_VESSELS_CLAMPED), "Incising organs left the wrong surgical states")

	var/datum/surgery_operation/limb/close_skin/close_skin = GLOB.operations.operations_by_typepath[__IMPLIED_TYPE__]
	UNLINT(close_skin.success(chest, surgeon, cautery, list()))
	TEST_ASSERT(!LIMB_HAS_ANY_SURGERY_STATE(chest, ALL), "Closing did not remove all surgical states")

/// Checks tools are matched to the right implement
/datum/unit_test/surgery_implement

/datum/unit_test/surgery_implement/Run()
	var/datum/surgery_operation/limb/incise_skin/surgery = GLOB.operations.operations_by_typepath[__IMPLIED_TYPE__]

	var/obj/item/scalpel/scalpel = allocate(/obj/item/scalpel)
	var/scalpel_quality = UNLINT(surgery.get_tool_quality(scalpel))
	TEST_ASSERT_EQUAL(scalpel_quality, surgery.implements[TOOL_SCALPEL], "Wrong tool quality for a scalpel")

	var/obj/item/retractor/retractor = allocate(/obj/item/retractor)
	var/retractor_quality = UNLINT(surgery.get_tool_quality(retractor))
	TEST_ASSERT_EQUAL(retractor_quality, 0, "A retractor should not be able to make an incision")

	var/obj/item/knife/knife = allocate(/obj/item/knife)
	var/knife_quality = UNLINT(surgery.get_tool_quality(knife))
	TEST_ASSERT_EQUAL(knife_quality, surgery.implements[/obj/item/knife], "Wrong tool quality for a knife")

	var/obj/item/claymore/claymore = allocate(/obj/item/claymore)
	var/claymore_quality = UNLINT(surgery.get_tool_quality(claymore))
	TEST_ASSERT_EQUAL(claymore_quality, surgery.implements[/obj/item], "Wrong tool quality for a claymore")

	var/obj/item/pillow/pillow = allocate(/obj/item/pillow)
	var/pillow_quality = UNLINT(surgery.get_tool_quality(pillow))
	TEST_ASSERT_EQUAL(pillow_quality, 0, "A pillow should not be able to make an incision")

/// Checks the surgical tools can be used for the operations listing them
/datum/unit_test/surgery_tool_behaviours

/datum/unit_test/surgery_tool_behaviours/Run()
	var/list/tools = list(
		TOOL_SCALPEL = allocate(/obj/item/scalpel),
		TOOL_HEMOSTAT = allocate(/obj/item/hemostat),
		TOOL_RETRACTOR = allocate(/obj/item/retractor),
		TOOL_CAUTERY = allocate(/obj/item/cautery),
		TOOL_SAW = allocate(/obj/item/circular_saw),
		TOOL_DRILL = allocate(/obj/item/surgicaldrill),
		TOOL_BONESET = allocate(/obj/item/bonesetter),
		TOOL_BLOODFILTER = allocate(/obj/item/blood_filter),
	)
	for(var/datum/surgery_operation/operation as anything in GLOB.operations.get_instances_from(subtypesof(/datum/surgery_operation), filter_replaced = FALSE))
		for(var/behaviour in tools)
			if(!operation.implements[behaviour])
				continue
			var/obj/item/tool = tools[behaviour]
			var/quality = UNLINT(operation.get_tool_quality(tool))
			if(!quality)
				TEST_FAIL("[operation.type] lists [behaviour] but cannot be performed with [tool.type]")

/// Checks internal bleeding can be repaired
/datum/unit_test/repair_internal_bleeding

/datum/unit_test/repair_internal_bleeding/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human/consistent)
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human/consistent)
	var/obj/item/hemostat/hemostat = allocate(/obj/item/hemostat)
	var/obj/item/bodypart/chest/chest = patient.get_bodypart(BODY_ZONE_CHEST)
	var/datum/wound/bleed_internal/wound = new()
	wound.apply_wound(chest)

	var/datum/surgery_operation/limb/repair_internal_bleeding/surgery = GLOB.operations.operations_by_typepath[__IMPLIED_TYPE__]
	for(var/attempt in 1 to 10)
		if(!(locate(/datum/wound/bleed_internal) in chest.wounds))
			break
		UNLINT(surgery.success(chest, surgeon, hemostat, list()))

	TEST_ASSERT(!(locate(/datum/wound/bleed_internal) in chest.wounds), "Internal bleeding was not repaired")

/// Checks DNA recovery cures a husk
/datum/unit_test/dna_recovery_surgery

/datum/unit_test/dna_recovery_surgery/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human/consistent)
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human/consistent)
	var/obj/item/reagent_containers/syringe/syringe = allocate(/obj/item/reagent_containers/syringe)
	patient.become_husk(TRAIT_SOURCE_UNIT_TESTS)

	var/datum/surgery_operation/limb/dna_recovery/surgery = GLOB.operations.operations_by_typepath[__IMPLIED_TYPE__]
	UNLINT(surgery.success(patient.get_bodypart(BODY_ZONE_HEAD), surgeon, syringe, list()))

	TEST_ASSERT(!HAS_TRAIT(patient, TRAIT_HUSK), "Patient is still husked after DNA recovery")

/// Checks synthetics are repaired with their own operations
/datum/unit_test/robot_surgeries

/datum/unit_test/robot_surgeries/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human/consistent)
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human/consistent)
	var/obj/item/crowbar/crowbar = allocate(/obj/item/crowbar)
	var/obj/item/hemostat/hemostat = allocate(/obj/item/hemostat)
	patient.set_species(/datum/species/ipc)
	patient.set_body_position(LYING_DOWN)
	var/obj/item/bodypart/chest/chest = patient.get_bodypart(BODY_ZONE_CHEST)
	ADD_TRAIT(patient, TRAIT_READY_TO_OPERATE, TRAIT_SOURCE_UNIT_TESTS)
	ADD_TRAIT(chest, TRAIT_READY_TO_OPERATE, TRAIT_SOURCE_UNIT_TESTS)
	chest.add_surgical_state(SURGERY_SKIN_OPEN)
	patient.take_overall_damage(50)

	var/datum/surgery_operation/basic/tend_wounds/tend_wounds = GLOB.operations.operations_by_typepath[__IMPLIED_TYPE__]
	TEST_ASSERT(!tend_wounds.check_availability(patient, patient, surgeon, hemostat, BODY_ZONE_CHEST), "Organic wound tending was offered on a synthetic")

	var/datum/surgery_operation/basic/robot_repair/repair = GLOB.operations.operations_by_typepath[__IMPLIED_TYPE__]
	TEST_ASSERT(repair.check_availability(patient, patient, surgeon, crowbar, BODY_ZONE_CHEST), "Robot repair was not offered on a damaged synthetic")
	var/damage_before = patient.getBruteLoss()
	UNLINT(repair.success(patient, surgeon, crowbar, list()))
	TEST_ASSERT(patient.getBruteLoss() < damage_before, "Robot repair did not lower brute damage")

	chest.add_surgical_state(SURGERY_BONE_SAWED)
	var/datum/surgery_operation/limb/pry_plating/pry = GLOB.operations.operations_by_typepath[__IMPLIED_TYPE__]
	UNLINT(pry.success(chest, surgeon, crowbar, list()))
	TEST_ASSERT(LIMB_HAS_SURGERY_STATE(chest, SURGERY_PLATING_PRIED), "Prying off plating did not apply its state")
	chest.add_surgical_state(SURGERY_PLATING_CUT)

	var/obj/item/stack/sheet/iron/iron = allocate(/obj/item/stack/sheet/iron, run_loc_floor_bottom_left, 4)
	var/datum/surgery_operation/limb/add_plating/plating = GLOB.operations.operations_by_typepath[__IMPLIED_TYPE__]
	TEST_ASSERT(!plating.check_availability(patient, chest, surgeon, iron, BODY_ZONE_CHEST), "Adding plating was offered without enough iron")
	iron.add(1)
	TEST_ASSERT(plating.check_availability(patient, chest, surgeon, iron, BODY_ZONE_CHEST), "Adding plating was not offered with enough iron")
	UNLINT(plating.success(chest, surgeon, iron, list()))
	TEST_ASSERT(!LIMB_HAS_ANY_SURGERY_STATE(chest, SURGERY_PLATING_PRIED|SURGERY_PLATING_CUT), "Adding plating did not close the plating")

/// Checks a widened cavity can be closed, and bone fixing closes limbs without skin
/datum/unit_test/surgery_closing

/datum/unit_test/surgery_closing/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human/consistent)
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human/consistent)
	var/obj/item/retractor/retractor = allocate(/obj/item/retractor)
	var/obj/item/bodypart/chest/chest = patient.get_bodypart(BODY_ZONE_CHEST)
	chest.add_surgical_state(SURGERY_SKIN_OPEN|SURGERY_ORGANS_CUT|SURGERY_CAVITY_WIDENED)

	var/datum/surgery_operation/limb/undo_prepare_cavity/undo = GLOB.operations.operations_by_typepath[__IMPLIED_TYPE__]
	UNLINT(undo.success(chest, surgeon, retractor, list()))
	TEST_ASSERT(!LIMB_HAS_SURGERY_STATE(chest, SURGERY_CAVITY_WIDENED), "Cavity was not closed")

	chest.add_surgical_state(SURGERY_BONE_SAWED|SURGERY_CAVITY_WIDENED)
	var/old_biological_state = chest.biological_state
	chest.biological_state = BIO_BONE
	var/datum/surgery_operation/limb/fix_bones/fix_bones = GLOB.operations.operations_by_typepath[__IMPLIED_TYPE__]
	UNLINT(fix_bones.success(chest, surgeon, retractor, list()))
	chest.biological_state = old_biological_state
	TEST_ASSERT(!LIMB_HAS_ANY_SURGERY_STATE(chest, SURGERY_BONE_SAWED|SURGERY_CAVITY_WIDENED), "Fixing bones did not close a limb without skin")

/// Checks lipoplasty cannot be repeated on the same fat
/datum/unit_test/lipoplasty_repeat

/datum/unit_test/lipoplasty_repeat/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human/consistent)
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human/consistent)
	var/obj/item/circular_saw/saw = allocate(/obj/item/circular_saw)
	var/obj/item/bodypart/chest/chest = patient.get_bodypart(BODY_ZONE_CHEST)
	patient.set_body_position(LYING_DOWN)
	ADD_TRAIT(patient, TRAIT_READY_TO_OPERATE, TRAIT_SOURCE_UNIT_TESTS)
	ADD_TRAIT(chest, TRAIT_READY_TO_OPERATE, TRAIT_SOURCE_UNIT_TESTS)
	chest.add_surgical_state(SURGERY_SKIN_OPEN|SURGERY_VESSELS_CLAMPED)
	ADD_TRAIT(patient, TRAIT_FAT, OBESITY)
	patient.overeatduration = 300 SECONDS
	patient.set_nutrition(NUTRITION_LEVEL_FULL)

	var/datum/surgery_operation/limb/lipoplasty/surgery = GLOB.operations.operations_by_typepath[__IMPLIED_TYPE__]
	TEST_ASSERT(surgery.check_availability(patient, chest, surgeon, saw, BODY_ZONE_CHEST), "Lipoplasty was not offered on a fat patient")
	UNLINT(surgery.success(chest, surgeon, saw, list()))
	TEST_ASSERT(!surgery.check_availability(patient, chest, surgeon, saw, BODY_ZONE_CHEST), "Lipoplasty was offered again right after")

/// Checks surgical tools used on an occupied operating table go to the patient
/datum/unit_test/operating_table_tools

/datum/unit_test/operating_table_tools/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human/consistent)
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human/consistent)
	var/obj/item/scalpel/scalpel = allocate(/obj/item/scalpel)
	var/obj/structure/table/optable/table = allocate(/obj/structure/table/optable)
	patient.forceMove(get_step(table, EAST))
	patient.set_body_position(LYING_DOWN)
	patient.forceMove(table.loc)
	TEST_ASSERT_EQUAL(table.patient, patient, "Operating table did not take the patient")
	ADD_TRAIT(patient, TRAIT_READY_TO_OPERATE, TRAIT_SOURCE_UNIT_TESTS)
	ADD_TRAIT(patient.get_bodypart(BODY_ZONE_CHEST), TRAIT_READY_TO_OPERATE, TRAIT_SOURCE_UNIT_TESTS)
	surgeon.put_in_active_hand(scalpel)

	ASYNC
		scalpel.melee_attack_chain(surgeon, table, list())

	TEST_ASSERT_EQUAL(scalpel.loc, surgeon, "Scalpel was placed on the occupied operating table")
	TEST_ASSERT(DOING_INTERACTION(surgeon, DOAFTER_SOURCE_SURGERY), "Using a scalpel on the table did not start surgery")

/// Checks embedded objects can be plucked during surgery
/datum/unit_test/surgery_embed_removal

/datum/unit_test/surgery_embed_removal/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human/consistent)
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human/consistent)
	var/obj/item/hemostat/hemostat = allocate(/obj/item/hemostat)
	var/obj/item/knife/knife = allocate(/obj/item/knife)
	var/obj/item/bodypart/chest/chest = patient.get_bodypart(BODY_ZONE_CHEST)
	patient.set_body_position(LYING_DOWN)
	ADD_TRAIT(patient, TRAIT_READY_TO_OPERATE, TRAIT_SOURCE_UNIT_TESTS)
	ADD_TRAIT(chest, TRAIT_READY_TO_OPERATE, TRAIT_SOURCE_UNIT_TESTS)
	knife.set_embed(/datum/embedding)
	TEST_ASSERT(knife.force_embed(patient, chest), "Could not embed the knife")
	chest.add_surgical_state(SURGERY_SKIN_OPEN|SURGERY_VESSELS_UNCLAMPED)
	surgeon.put_in_active_hand(hemostat)

	ASYNC
		hemostat.melee_attack_chain(surgeon, patient, list())

	TEST_ASSERT(!DOING_INTERACTION(surgeon, DOAFTER_SOURCE_SURGERY), "Surgery started instead of plucking")
	sleep(5 SECONDS)
	TEST_ASSERT(!(knife in chest.embedded_objects), "Embedded object was not plucked")

/// Checks the operating computer only asks to prepare unprepared patients
/datum/unit_test/operating_computer_hint

/datum/unit_test/operating_computer_hint/Run()
	var/obj/machinery/computer/operating/computer = allocate(/obj/machinery/computer/operating, get_step(run_loc_floor_bottom_left, EAST))
	var/obj/structure/table/optable/table = allocate(/obj/structure/table/optable)
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human/consistent, get_step(run_loc_floor_bottom_left, NORTH))
	patient.set_body_position(LYING_DOWN)
	patient.forceMove(table.loc)
	computer.target_zone = BODY_ZONE_CHEST

	TEST_ASSERT(has_hint(computer, patient), "Computer did not ask to prepare the patient")
	ADD_TRAIT(patient.get_bodypart(BODY_ZONE_CHEST), TRAIT_READY_TO_OPERATE, TRAIT_SOURCE_UNIT_TESTS)
	TEST_ASSERT(!has_hint(computer, patient), "Computer still asked to prepare a prepared patient")

/datum/unit_test/operating_computer_hint/proc/has_hint(obj/machinery/computer/operating/computer, mob/user)
	var/list/data = computer.ui_static_data(user)
	for(var/list/operation as anything in data["surgeries"])
		if(operation["name"] == "Prepare for surgery")
			return TRUE
	return FALSE

/// Checks an MMI can be installed into a brainless IPC with surgery
/datum/unit_test/ipc_brain_surgery

/datum/unit_test/ipc_brain_surgery/Run()
	var/mob/living/carbon/human/species/ipc/shell = allocate(/mob/living/carbon/human/species/ipc)
	var/obj/item/organ/internal/brain/positronic/default_brain = shell.get_organ_slot(ORGAN_SLOT_BRAIN)
	default_brain.Remove(shell, special = TRUE)
	qdel(default_brain)

	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human/consistent)
	var/obj/item/mmi/posibrain/posibrain = allocate(/obj/item/mmi/posibrain)
	posibrain.brainmob.mind_initialize()
	var/datum/mind/personality = posibrain.brainmob.mind
	user.put_in_active_hand(posibrain)

	var/obj/item/bodypart/chest = shell.get_bodypart(BODY_ZONE_CHEST)
	shell.set_body_position(LYING_DOWN)
	ADD_TRAIT(shell, TRAIT_READY_TO_OPERATE, TRAIT_SOURCE_UNIT_TESTS)
	ADD_TRAIT(chest, TRAIT_READY_TO_OPERATE, TRAIT_SOURCE_UNIT_TESTS)
	chest.add_surgical_state(SURGERY_SKIN_OPEN|SURGERY_ORGANS_CUT)

	var/datum/surgery_operation/limb/install_brain/surgery = GLOB.operations.operations_by_typepath[__IMPLIED_TYPE__]
	TEST_ASSERT(surgery.check_availability(shell, chest, user, posibrain, BODY_ZONE_CHEST), "Installing a brain was not offered for a brainless IPC")
	surgery.install(chest, user, posibrain)

	TEST_ASSERT_NOTNULL(shell.get_organ_slot(ORGAN_SLOT_BRAIN), "The IPC has no brain after the install operation")
	TEST_ASSERT_EQUAL(shell.mind, personality, "The posibrain's personality was not transferred to the IPC")
	TEST_ASSERT(!surgery.check_availability(shell, chest, user, posibrain, BODY_ZONE_CHEST), "Installing a brain is still offered after the IPC got one")
