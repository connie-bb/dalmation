shader_type spatial;
render_mode unshaded;

uniform sampler2D flame_texture: source_color;
uniform sampler2D wiggle_noise;
uniform float flame_flicker: hint_range( 0.0, 1.0 ) = 0.5;

const float wiggle_intensity = 0.6;
const float wiggle_speed = 0.4; //UV units/s
const float overdrive = 2.0;
const float prop_delay = 0.1; //seconds, propogation from bottom to top

void vertex() {
	// Flame wiggles side to side.
	// Combine two looping noise samples to create non-looping behaviour.
	vec2 uv = vec2( TIME * wiggle_speed * 0.43, TIME * wiggle_speed );
	uv.y += ( UV.y * prop_delay );	// Top of flame is delayed.
	float noise_sample = texture( wiggle_noise, uv ).x;
	float offset = noise_sample - 0.5;
	offset *= 1.0 - UV.y;	// Flame doesn't move as much at the bottom.
	offset *= wiggle_intensity;
	VERTEX.x += offset;
	
	// Flame brightness changes over time.
	// Flame scales with flame brightness.
	VERTEX *= ( 0.7 + ( flame_flicker * 0.3 ) );
}

void fragment() {
	vec4 flame_tex_sample = texture( flame_texture, UV );
	ALPHA = flame_tex_sample.a;
	ALBEDO = flame_tex_sample.rgb * overdrive;
}