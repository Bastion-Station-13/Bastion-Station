/// A colour matrix that turns whatever colours a sprite has into glowing yellows, keeping its brightness
#define ARCFIEND_YELLOW_TINT list(0.45, 0.41, 0.135, 0.885, 0.805, 0.265, 0.165, 0.15, 0.05)

#define ARCFIEND_COST_LABEL_COLOR "#ffe94d"

#define ARCFIEND_EMAG_OBJECT_COST 40
/// What the electric emag costs to use on a cyborg, its most expensive hack (I really don't want to make arcfiends get a borg army THAT easily)
#define ARCFIEND_EMAG_CYBORG_COST 1500
/// How much of the full price each electric emag upgrade level pays
#define ARCFIEND_EMAG_LEVEL_MULTIPLIERS list(1, 0.75, 0.5)

/// How much nutrition an arcfiend gets for every unit of power they sap, up to being full but never fat
#define ARCFIEND_NUTRITION_PER_POWER 0.25

/// The highest upgrade level any power has. Level 1 is the base power.
#define ARCFIEND_MAX_POWER_LEVEL 3

/// How much power a new arcfiend starts with
#define ARCFIEND_STARTING_POWER 300
#define ARCFIEND_PROD_MAX_CHARGES 4
#define ARCFIEND_PROD_ZAP_DELAY (2 SECONDS)

/// How much charge an ethereal loses for every unit of power an arcfiend drains out of them
#define ARCFIEND_ETHEREAL_CHARGE_PER_POWER 0.5

/// How much nutrition (an IPC's battery charge) an IPC loses for every unit of power an arcfiend drains out of them
#define ARCFIEND_IPC_NUTRITION_PER_POWER 0.25

/// Joules of station energy that one unit of arcfiend power is worth
#define ARCFIEND_JOULES_PER_POWER 2000
/// Joules an SMES loses for each unit of power an arcfiend gets from it, a very inefficient conversion
#define ARCFIEND_SMES_JOULES_PER_POWER (ARCFIEND_JOULES_PER_POWER * 5)

// Power gained per second of Sap Power, by source
#define ARCFIEND_DRAIN_APC 30
#define ARCFIEND_DRAIN_SMES 30
#define ARCFIEND_DRAIN_CABLE 10
#define ARCFIEND_DRAIN_MOB 40
#define ARCFIEND_DRAIN_CYBORG 40
#define ARCFIEND_DRAIN_MACHINE_MAX 8

/// Power gained per second by Grid Leech, for each level of it
#define ARCFIEND_LEECH_RATE 1
/// How many tiles away Grid Leech can reach
#define ARCFIEND_LEECH_RANGE 5

/// Burn damage per second dealt to a human being sapped
#define ARCFIEND_SAP_MOB_BURN 5
/// Stamina damage per second dealt to a human being sapped
#define ARCFIEND_SAP_MOB_STAMINA 10
/// Burn damage per second dealt to a cyborg being sapped
#define ARCFIEND_SAP_CYBORG_BURN 3
/// Chance per second that sapping an APC breaks it
#define ARCFIEND_SAP_APC_BREAK_PROB 4

/// How much power must be drained from a mind, in total, before it counts towards the arcfiend's unlocks
#define ARCFIEND_MIND_DRAIN_REQUIRED 80

#define ARCFIEND_RIDE_ENTRY_COST 75
#define ARCFIEND_RIDE_TILE_COST 2
/// Power drained each second while riding the cables, even when standing still
#define ARCFIEND_RIDE_UPKEEP 1
#define ARCFIEND_RIDE_TRANSITION_TIME (1 SECONDS)
#define ARCFIEND_RIDE_EMP_STUN (4 SECONDS)
#define ARCFIEND_RIDE_CUT_STUN (3 SECONDS)

#define ARCFIEND_JOLT_CHARGE_DURATION (10 SECONDS)
/// How long Jolt is unusable after a touch.
#define ARCFIEND_JOLT_COOLDOWN (2 MINUTES)

/// How much the dark is lifted by Ampullary Sense. Ordinary night vision is LIGHTING_CUTOFF_HIGH (30).
#define ARCFIEND_NIGHT_VISION_CUTOFF 50
#define ARCFIEND_NIGHT_VISION_CUTOFF_UPGRADED 75

/// Burn damage an arcfiend takes from a heavy EMP
#define ARCFIEND_EMP_HEAVY_DAMAGE 20
/// Burn damage an arcfiend takes from a light EMP
#define ARCFIEND_EMP_LIGHT_DAMAGE 10
/// Fraction of its stored power an arcfiend loses to a heavy EMP
#define ARCFIEND_EMP_HEAVY_POWER_LOSS 0.25
/// Fraction of its stored power an arcfiend loses to a light EMP
#define ARCFIEND_EMP_LIGHT_POWER_LOSS 0.1

/// The percent chance Magnetic Shield has of stopping a projectile
#define ARCFIEND_SHIELD_BLOCK_CHANCE 50

/// How long Surge Reflex stops you from being stunned or slowed down by damage
#define ARCFIEND_SURGE_IMMUNITY_TIME (5 SECONDS)

// The sounds of the arcfiend powers. Anything missing here has no sound of its own and uses a stock one.
#define ARCFIEND_SOUND_STINGER 'bastionstation/sound/arcfiend/arcfiend_stinger.ogg'
#define ARCFIEND_SOUND_TOGGLE_ON 'bastionstation/sound/arcfiend/toggle_on.ogg'
#define ARCFIEND_SOUND_TOGGLE_OFF 'bastionstation/sound/arcfiend/toggle_off.ogg'
#define ARCFIEND_SOUND_ITEM_GROW 'bastionstation/sound/arcfiend/item_grow.ogg'
#define ARCFIEND_SOUND_ITEM_CRUMBLE 'bastionstation/sound/arcfiend/item_crumble.ogg'
#define ARCFIEND_SOUND_SAP_START 'bastionstation/sound/arcfiend/sap_start.ogg'
#define ARCFIEND_SOUND_SAP_LOOP 'bastionstation/sound/arcfiend/sap_loop.ogg'
#define ARCFIEND_SOUND_CHARGE 'bastionstation/sound/arcfiend/charge_refill.ogg'
#define ARCFIEND_SOUND_RIDE_ENTER 'bastionstation/sound/arcfiend/ride_enter.ogg'
#define ARCFIEND_SOUND_RIDE_EXIT 'bastionstation/sound/arcfiend/ride_exit.ogg'
#define ARCFIEND_SOUND_RIDE_EJECTED 'bastionstation/sound/arcfiend/ride_ejected.ogg'
#define ARCFIEND_SOUND_SURGE_REFLEX 'bastionstation/sound/arcfiend/surge_reflex.ogg'
#define ARCFIEND_SOUND_BRAIN_SCRAMBLE 'bastionstation/sound/arcfiend/brain_scramble.ogg'
#define ARCFIEND_SOUND_ARC_DISCHARGE 'bastionstation/sound/arcfiend/arc_discharge.ogg'
#define ARCFIEND_SOUND_THUNDERCLAP_WINDUP 'bastionstation/sound/arcfiend/thunderclap_windup.ogg'
#define ARCFIEND_SOUND_THUNDERCLAP_BOOM 'bastionstation/sound/arcfiend/thunderclap_boom.ogg'
#define ARCFIEND_SOUND_SMASH_HIT 'bastionstation/sound/arcfiend/smash_hit.ogg'
#define ARCFIEND_SOUND_JOLT_WINDUP 'bastionstation/sound/arcfiend/jolt_windup.ogg'
#define ARCFIEND_SOUND_JOLT_STOP 'bastionstation/sound/arcfiend/jolt_stop.ogg'
#define ARCFIEND_SOUND_JOLT_RESTART 'bastionstation/sound/arcfiend/jolt_restart.ogg'
#define ARCFIEND_SOUND_COILGUN_FIRE 'bastionstation/sound/arcfiend/coilgun_fire.ogg'
#define ARCFIEND_SOUND_COILGUN_RELOAD 'bastionstation/sound/arcfiend/coilgun_reload.ogg'
#define ARCFIEND_SOUND_TETHER_FIRE 'bastionstation/sound/arcfiend/tether_fire.ogg'
#define ARCFIEND_SOUND_LASER_FIRE 'bastionstation/sound/arcfiend/lateral_laser_fire.ogg'
#define ARCFIEND_SOUND_LASER_RELOAD 'bastionstation/sound/arcfiend/laser_reload.ogg'
#define ARCFIEND_SOUND_LASER_MODE 'bastionstation/sound/arcfiend/laser_mode_click.ogg'
#define ARCFIEND_SOUND_PROD_HIT 'bastionstation/sound/arcfiend/prod_hit.ogg'
#define ARCFIEND_SOUND_PROD_ZAP 'bastionstation/sound/arcfiend/prod_zap.ogg'
#define ARCFIEND_SOUND_PROD_RECHARGED 'bastionstation/sound/arcfiend/prod_recharged.ogg'
#define ARCFIEND_SOUND_SHIELD_UP 'bastionstation/sound/arcfiend/magnetic_shield_up.ogg'
#define ARCFIEND_SOUND_SHIELD_DOWN 'bastionstation/sound/arcfiend/magnetic_shield_down.ogg'
#define ARCFIEND_SOUND_SHIELD_BLOCK 'bastionstation/sound/arcfiend/magnetic_shield_block.ogg'
#define ARCFIEND_SOUND_SHIELD_EMP 'bastionstation/sound/arcfiend/magnetic_shield_emp.ogg'
#define ARCFIEND_SOUND_VAPORIZE 'bastionstation/sound/arcfiend/vaporize_restraints.ogg'
#define ARCFIEND_SOUND_JUMPSTART_LOOP 'bastionstation/sound/arcfiend/jumpstart_charging_loop.ogg'
#define ARCFIEND_SOUND_JUMPSTART_REVIVE 'bastionstation/sound/arcfiend/jumpstart_revive.ogg'
