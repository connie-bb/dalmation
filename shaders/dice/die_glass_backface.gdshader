shader_type spatial;
render_mode cull_front;

group_uniforms Textures;
uniform sampler2D albedo_alpha_texture: source_color;
uniform sampler2D orm_texture;
uniform sampler2D normal_map_texture: hint_normal;
group_uniforms;

group_uniforms Glass;
uniform float ior = 1.0;
uniform sampler2D hdri_texture: source_color, filter_linear;
group_uniforms;

varying vec3 world_pos;

#include "res://shaders/dice/floor_ao.gdshaderinc"

void vertex() {
	world_pos = ( MODEL_MATRIX * vec4( VERTEX, 1.0 ) ).xyz;
}

void fragment() {
	vec4 albedo_alpha_sample = texture( albedo_alpha_texture, UV );
	vec3 albedo = albedo_alpha_sample.rgb;
	float alpha = albedo_alpha_sample.a;
	ALBEDO = albedo;

	vec3 orm = texture( orm_texture, UV ).rgb;
	ROUGHNESS = orm.g;
	METALLIC = orm.b;

	vec3 normal_map = texture( normal_map_texture, UV ).rgb;
	normal_map = vec3( 1.0 ) - normal_map;
	NORMAL_MAP = normal_map;

	float ao = floor_ao(
		normal_map,
		world_pos,
		TANGENT, BINORMAL, NORMAL,
		VIEW_MATRIX,
		NODE_POSITION_WORLD );
	AO = ao;
	
	// Sample HDRI using refraction
	
	vec3 sample_direction = refract( VIEW, -NORMAL, 1.0 / ior );
	// From view to world space
	sample_direction = ( INV_VIEW_MATRIX * vec4( sample_direction, 0.0 ) ).xyz;
	
	// Equirectangular projection
	float latitude = atan( sample_direction.x, -sample_direction.z );
	latitude = ( latitude + PI ) / TAU;
	
	float longitude = acos( -sample_direction.y );
	longitude = longitude / PI;
	
	// Sample HDRI
	vec3 hdri = texture( hdri_texture, vec2( latitude, longitude ) ).rgb;
	
	// Mix HDRI with texture
	ALBEDO = mix( hdri, albedo, alpha );
	RADIANCE = vec4( 1.0, 1.0, 1.0, 1.0 - alpha );
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
