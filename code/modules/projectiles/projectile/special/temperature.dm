/obj/projectile/temp
	name = "freeze beam"
	icon_state = "ice_2"
	damage = 0
	damage_type = BURN
	armor_flag = ENERGY
	/// What temp to trend the target towards
	var/temperature = -60
	var/min = 200
	var/max = 400
	/// How much temp per shot to apply
	var/temperature_mod_per_shot = 0.8

/obj/projectile/temp/is_hostile_projectile()
	return BODYTEMP_NORMAL - temperature != 0 // our damage is done by cooling or heating (casting to boolean here)

/obj/projectile/temp/on_hit(atom/target, blocked = 0, pierce_hit)
	. = ..()
<<<<<<< HEAD
	if(isliving(target))
		var/mob/living/M = target
		var/temp_adjust = temperature_mod_per_shot * ((100-blocked) / 100) * (temperature)
		if(temp_adjust != 0)
			M.apply_status_effect(/datum/status_effect/thermally_destabilized)

		M.adjust_bodytemperature(temp_adjust, min, max, use_insulation = TRUE)
=======
	if(iscarbon(target))
		var/mob/living/carbon/hit_mob = target
		var/thermal_protection = 1 - hit_mob.get_insulation_protection(hit_mob.bodytemperature + temperature)

		// The new body temperature is adjusted by the bullet's effect temperature
		// Reduce the amount of the effect temperature change based on the amount of insulation the mob is wearing
		hit_mob.adjust_bodytemperature((thermal_protection * temperature) + temperature)

	else if(isliving(target))
		var/mob/living/living_target = target
		// the new body temperature is adjusted by the bullet's effect temperature
		living_target.adjust_bodytemperature((1 - blocked) * temperature)

	if(isobj(target))
		var/obj/objectification = target

		if(objectification.reagents)
			var/datum/reagents/reagents = objectification.reagents
			reagents?.expose_temperature(temperature)
>>>>>>> 695070f8f (Nerf watchers (#13253))

/obj/projectile/temp/hot
	name = "heat beam"
	icon_state = "lava"
	temperature =  60

/obj/projectile/temp/cryo
	name = "cryo beam"
	range = 3
	temperature = -60
	min = 150
	temperature_mod_per_shot = 2.5 // get this guy really chilly really fast

/obj/projectile/temp/cryo/on_hit(atom/target, blocked, pierce_hit)
	. = ..()
	if(isopenturf(target))
		var/turf/open/T = target
		T.freeze_turf()

/obj/projectile/temp/cryo/on_range()
	var/turf/T = get_turf(src)
	if(isopenturf(T))
		var/turf/open/O = T
		O.freeze_turf()
	return ..()

/obj/projectile/temp/pyro
	name = "hot beam"
	icon_state = "firebeam" // sets on fire, diff sprite!
	range = 9
	temperature = 240
	max = 1000

/obj/projectile/temp/pyro/on_hit(atom/target, blocked, pierce_hit)
	. = ..()
	if(!.)
		return
	var/mob/living/living_target = target
	if(!istype(living_target))
		return
	living_target.adjust_fire_stacks(2)
	living_target.ignite_mob()

/obj/projectile/temp/pyro/on_range()
	var/turf/location = get_turf(src)
	new /obj/effect/hotspot(location)
	location.hotspot_expose(700, 50, 1)
