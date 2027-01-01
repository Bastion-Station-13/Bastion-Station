SUBSYSTEM_DEF(parallax)
	name = "Parallax"
	flags = SS_NO_FIRE | SS_NO_INIT
	var/planet_x_offset = 128
	var/planet_y_offset = 128
	//var/random_layer //monkestation removal
	//var/random_parallax_color //monkestation removal
	/// Extra parallax layer type a nebula station trait drapes over space, if any
	var/atom/movable/screen/parallax_layer/nebula_layer


//These are cached per client so needs to be done asap so people joining at roundstart do not miss these.
/datum/controller/subsystem/parallax/PreInit()
	. = ..()
	/* monkestation removal
	if(prob(70)) //70% chance to pick a special extra layer
		random_layer = pick(/atom/movable/screen/parallax_layer/random/space_gas, /atom/movable/screen/parallax_layer/random/asteroids)
		random_parallax_color = pick(COLOR_TEAL, COLOR_GREEN, COLOR_SILVER, COLOR_YELLOW, COLOR_CYAN, COLOR_ORANGE, COLOR_PURPLE)//Special color for random_layer1. Has to be done here so everyone sees the same color.
	monkestation removal end */
	planet_y_offset = rand(100, 160)
	planet_x_offset = rand(100, 160)
