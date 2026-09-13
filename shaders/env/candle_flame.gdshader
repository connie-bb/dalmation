shader_type spatial;
render_mode unshaded;

uniform sampler2D flame_texture: source_color;
uniform sampler2D wiggle_noise;
uniform float flame_intensity: hint_range( 0.0, 1.0 ) = 0.5;

const float wiggle_intensity = 0.6;
const float overdrive = 2.0;
const float wiggle_speed = 0.4; //UV units/s
const float prop_delay = 0.1; //seconds, propogation from bottom to top

void vertex() {
	// Wiggle that shit.
	// Combine two looping noise samples to create dynamic behaviour.
	vec2 uv = vec2( TIME * wiggle_speed * 0.43, TIME * wiggle_speed );
	
	// Top of flame is delayed.
	uv.y += ( UV.y * prop_delay );
	
	vec4 noise_sample = texture( wiggle_noise, uv );
	float offset = ( noise_sample.x + noise_sample.y ) / 2.0 - 0.5;
	
	// Flame doesn't move as much at the bottom.
	offset *= 1.0 - UV.y;
	offset *= wiggle_intensity;
	VERTEX.x += offset;
	
	// Flame scales with flame intensity.
	VERTEX *= ( 0.9 + ( flame_intensity * 0.1 ) );
}

void fragment() {
	vec4 flame_tex_sample = texture( flame_texture, UV );
	ALPHA = flame_tex_sample.a;
	ALBEDO = flame_tex_sample.rgb * overdrive;
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
