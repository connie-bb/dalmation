extends Node

var dice_roller: DiceRoller
var die_positions: Array[ Vector3 ]

# A float that randomly moves anywhere between 0 and 1.
# Used to supply various shaders and lights with the same flickering pattern.
var flame_flicker: float = 0.5
# Stuff used to generate flame_flicker.
var flame_sample_pos: float = 0.0
const flame_flicker_speed: float = 40 # Pixels per second. Very arbitrary :/
var flame_noise: Noise = preload( "res://shaders/env/flame_noise.tres" )

func _ready():
	die_positions.resize( 30 )
	# ^ Hardcoded because shader array size cannot change at runtime.

func _process( delta: float ):
	# Update die_positions for shaders to use.
	if dice_roller == null: return
	die_positions.fill( Vector3( 1000, 0, 0 ) ) # nice and far offscreen
	var die_count = min( dice_roller.current_roll.die_list.size(), 30 )
	for die_idx in die_count:
		var die: PhysicalDie = dice_roller.current_roll.die_list[ die_idx ]
		die_positions[ die_idx ] = die.global_position

	# Update flame_flicker shader global
	flame_sample_pos += flame_flicker_speed * delta
	var flame_sample: float = flame_noise.get_noise_1d( flame_sample_pos ) + 0.5
	flame_flicker = flame_sample
