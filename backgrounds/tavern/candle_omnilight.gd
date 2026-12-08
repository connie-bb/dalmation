extends OmniLight3D

# Take flame_flicker from VFXManager and use it to vary brightness.

const max_energy: float = 12
const min_energy: float = 8

func _process( _delta: float ):
	light_energy = lerpf(
		min_energy,
		max_energy,
		VFXManager.flame_flicker
	)
