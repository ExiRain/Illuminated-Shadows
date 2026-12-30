shader_type canvas_item;

const vec3 EYE_MARKER = vec3(1.0, 0.0, 1.0);
const float SOUL_LIGHT_RADIUS = 20.0;

uniform vec3 eye_color : source_color = vec3(1.0, 0.18, 0.27);
uniform vec3 soul_color : source_color = vec3(0.45, 0.8, 0.95);
instance uniform float flash : hint_range(0.0, 1.0) = 0.0;
instance uniform vec3 soul_light = vec3(0.0);

varying vec2 point;

void vertex() {
	point = VERTEX;
}

void fragment() {
	vec3 texel = texture(TEXTURE, UV).rgb;
	float soul = soul_light.z * max(1.0 - distance(point, soul_light.xy) / SOUL_LIGHT_RADIUS, 0.0);
	COLOR.rgb = mix(COLOR.rgb, eye_color, step(distance(texel, EYE_MARKER), 0.01));
	COLOR.rgb = mix(COLOR.rgb, soul_color, 0.5 * soul * soul);
	COLOR.rgb = mix(COLOR.rgb, vec3(1.0), flash);
}
