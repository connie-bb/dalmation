shader_type spatial;
render_mode unshaded;

uniform float flame_flicker: hint_range( 0.0, 1.0 ) = 0.5;
const float flicker_intensity = 0.5;

group_uniforms textures;
uniform sampler2D bg_albedo;
uniform sampler2D candlelight_albedo;
group_uniforms;

void fragment() {
	vec3 albedo_sample = texture( bg_albedo, UV ).rgb;
	float candlelight_alpha = ( 1.0 - flicker_intensity )
		+ ( flame_flicker * flicker_intensity );
	albedo_sample += texture( candlelight_albedo, UV ).rgb * candlelight_alpha;
	
	ALBEDO = albedo_sample;
}