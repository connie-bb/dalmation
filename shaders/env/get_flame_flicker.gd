extends MeshInstance3D
# Take flame_flicker from VFXManager and stuff it into the shader params.
# This is used to synchronize flickers across various VFX.

@onready var shader_material: ShaderMaterial \
	= get_surface_override_material( 0 ) as ShaderMaterial

func _process( _delta: float ):
	shader_material.set_shader_parameter(
		"flame_flicker", VFXManager.flame_flicker
	)
