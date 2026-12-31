//Will dynamically scale the size of belts based on items inside - more than 1 normal sized item causes the belt to be bulky.

/// Will fail if the belt is in a storage item and inserting an item would cause it to be bulky.
/datum/storage/belt/can_insert(obj/item/to_insert, mob/user, messages, force)
	. = ..()
	if(.)
		if(to_insert.w_class < WEIGHT_CLASS_NORMAL)
			return

		var/obj/item/parent_item = astype(parent, /obj/item)
		if(isnull(parent_item))
			return

		if(parent_item.w_class == WEIGHT_CLASS_NORMAL)
			var/has_normal_item = FALSE
			for(var/obj/item/contained_item in real_location.contents)
				if(contained_item.w_class >= WEIGHT_CLASS_NORMAL)
					has_normal_item = TRUE
					break

			if(has_normal_item)
				//If we are in another storage object - fail. Otherwise, return TRUE but increase our parent's size.
				if(parent_item.loc.atom_storage)
					if(user)
						user.balloon_alert(user, "It can't fit while the [parent_item] is in a container!")
					return FALSE
				else
					parent_item.w_class = WEIGHT_CLASS_BULKY
					return TRUE
			else
				return TRUE //If we are the first normal sized item going in, that's fine
		else
			return TRUE

/// Will never fail when the parent proc would otherwise succeed - will set the belt to be normal sized if there is less than 2 normal sized items remaining inside it.
/datum/storage/belt/attempt_remove(obj/item/thing, atom/newLoc, silent, visual_updates, sound, sound_vary)
	. = ..()
	if(.)
		if(thing.w_class < WEIGHT_CLASS_NORMAL)
			return

		var/obj/item/parent_item = astype(parent, /obj/item)
		if(isnull(parent_item))
			return

		if(parent_item.w_class < WEIGHT_CLASS_BULKY)
			return

		var/normal_item_count = 0
		for(var/obj/item/contained_item in real_location.contents)
			if(contained_item.w_class >= WEIGHT_CLASS_NORMAL)
				normal_item_count++

		if(normal_item_count < 2)
			parent_item.w_class = WEIGHT_CLASS_NORMAL


