shader_type spatial;

group_uniforms Textures;
uniform sampler2D albedo_alpha_texture: source_color;
uniform sampler2D orm_texture;
uniform sampler2D normal_map_texture: hint_normal;
group_uniforms;

group_uniforms Glass;
uniform float reciprocal_ior = 1.0;
uniform sampler2D depth_texture: hint_depth_texture;
uniform sampler2D screen_texture: hint_screen_texture, filter_linear;
group_uniforms;

varying vec3 world_pos;

const float min_alpha = 0.15;

#include "res://shaders/dice/floor_ao.gdshaderinc"

void vertex() {
	world_pos = ( MODEL_MATRIX * vec4( VERTEX, 1.0 ) ).xyz;
}

void fragment() {
	// Normal PBR stuff
	vec4 albedo_alpha_sample = texture( albedo_alpha_texture, UV );
	vec3 albedo = albedo_alpha_sample.rgb;
	float alpha = albedo_alpha_sample.a;

	vec3 orm = texture( orm_texture, UV ).rgb;
	ROUGHNESS = orm.g;
	METALLIC = orm.b;

	vec3 normal_map = texture( normal_map_texture, UV ).rgb;
	NORMAL_MAP = normal_map;

	float ao = floor_ao(
		normal_map,
		world_pos,
		TANGENT, BINORMAL, NORMAL,
		VIEW_MATRIX,
		NODE_POSITION_WORLD );
	AO = 1.0 - ( ( 1.0 - ao ) * alpha );
	
	// Depth-aware refraction
	float aspect_ratio = VIEWPORT_SIZE.y / VIEWPORT_SIZE.x;
	// Refract forward vector in viewspace
	vec3 refraction_normal = refract( 
		vec3( 0.0, 0.0, -1.0 ), NORMAL, reciprocal_ior
	);
	vec2 uv_offset = refraction_normal.xy;
	uv_offset.x *= -aspect_ratio;
	
	// Get depth difference in viewspace. 
	// https://docs.godotengine.org/en/stable/tutorials/shaders/advanced_postprocessing.html

	float depth_sample = texture( depth_texture, SCREEN_UV ).r;
	vec3 ndc = vec3( SCREEN_UV * 2.0 - 1.0, depth_sample );
	vec4 depth_view = INV_PROJECTION_MATRIX * vec4( ndc, 1.0 );
	depth_view.xyz /= depth_view.w;
	
	float frontface_depth = -VERTEX.z;
	float backface_depth = -depth_view.z;
	
	float depth_difference = backface_depth - frontface_depth;
	depth_difference *= depth_view.w;
	// And here's the magic line:
	uv_offset *= depth_difference;
	
	vec2 uv = SCREEN_UV - uv_offset;
	vec2 my_uv = mod( uv / 2.0, 1.0 ) * 2.0;
	my_uv = 1.0 - ( 0.98 * abs( my_uv - 1.0 ) + 0.01 );
	vec3 screen_sample = texture( screen_texture, my_uv ).rgb;
	ALBEDO = mix( screen_sample, albedo, alpha );
	RADIANCE = vec4( 1.0, 1.0, 1.0, 1.0 - alpha );
}

void light() {
	// Whereami: Accurate stuff in here: Right now we're just putting the screen
	// sample into ALBEDO, implicitly reflecting stuff off it
	// as if it were a normal, opaque surface: Is that real?
	
	// A: No: The refractions should not be darkened by lack of light.
	
	// We should also check behaviour for, say, a purple tinted die.
	// Sidenote: We have concluded that putting objects _inside_ the die
	// is annoying and stupid because we can't put anything
	// in there without also writing to the depth buffer, which fucks with
	// the refraction.
}