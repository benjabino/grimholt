shader_type canvas_item;
render_mode unshaded;
// The sky, and every fire under it.
uniform vec2 cam; uniform vec2 size; uniform float t; uniform sampler2D noise : filter_linear, repeat_enable;
uniform int n = 0; uniform vec4 li[40]; uniform vec4 co[40];
uniform vec3 amb = vec3(0.3); uniform vec3 sun = vec3(0.0); uniform int mood = 0; uniform float hush = 1.0;
const float B[16] = float[16](0.0,8.0,2.0,10.0,12.0,4.0,14.0,6.0,3.0,11.0,1.0,9.0,15.0,7.0,13.0,5.0);
float ns(vec2 p){ return texture(noise, p).r; }
void fragment(){
	vec2 s = floor(UV * size); vec2 w = cam + s; vec3 l = amb; vec2 g = vec2(w.x, w.y * 2.0) / 64.0;
	if (mood == 1) { float c = ns(g * 0.0125 + vec2(t * 0.0045, t * 0.0021)) * 0.7 + ns(g * 0.031 - vec2(t * 0.003, 0.0)) * 0.3; l = mix(amb * 0.70, sun, smoothstep(0.45, 0.62, c) * 0.74); } // cloud shadow crossing open ground
	else if (mood == 2) { float c = ns(g * 0.055 + vec2(sin(t * 0.5) * 0.006, t * 0.0016)) * 0.62 + ns(g * 0.15 + vec2(t * 0.006, sin(t * 0.8) * 0.01)) * 0.38; float big = ns(g * 0.012 + 0.3); l = mix(amb * 0.74, sun, smoothstep(0.50, 0.61, c) * (0.30 + 0.70 * big)); } // sun through leaves
	else if (mood == 3) { float c = ns(vec2(g.x * 0.012 + sin(g.y * 0.10 + t * 0.12) * 0.05 + t * 0.004, g.y * 0.004)); float ray = 0.6 + 0.4 * ns(vec2(g.x * 0.09 + t * 0.02, 0.2)); l = amb + sun * smoothstep(0.50, 0.74, c) * ray * 0.17; } // the northern lights, on snow
	else if (mood == 4) { float c = ns(g * 0.020 + vec2(0.0, t * 0.006)); l = amb * (0.86 + 0.10 * sin(t * 1.7) * sin(t * 0.63)) + sun * smoothstep(0.50, 0.72, c) * (0.36 + 0.12 * sin(t * 2.3 + c * 20.0)); } // fire somewhere under the ground
	if (mood > 0 && n > 0) l *= mix(1.0, 0.62, smoothstep(170.0, 560.0, length((w - li[0].xy) * vec2(1.0, 1.65)))); // you stand in the best of the light
	l *= hush;
	for (int i = 0; i < n; i++) {
		vec2 d = w - li[i].xy; d.y *= 1.75; float q = 1.0 - length(d) / li[i].z;
		if (q > 0.0) l += co[i].rgb * (q * q * (3.0 - 2.0 * q)) * li[i].w;
	}
	l /= max(1.0, max(l.r, max(l.g, l.b)) * 0.94); // a bright light is still the same colour
	ivec2 p = ivec2(mod(s, 4.0)); float bd = (B[p.y * 4 + p.x] / 16.0 - 0.47);
	float q0 = max(max(l.r, l.g), max(l.b, 0.001)); l *= (floor(q0 * 44.0 + bd * 0.8 + 0.5) / 44.0) / q0; // step the brightness, never the hue
	COLOR = vec4(min(l, vec3(1.06)), 1.0);
}
