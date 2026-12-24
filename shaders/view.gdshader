shader_type canvas_item;
render_mode unshaded;
// The finished picture. Heavy blows bend it, one whole pixel at a time.
uniform vec2 size = vec2(956.0, 440.0); uniform int n = 0; uniform vec4 rip[6]; uniform float hurt = 0.0;
uniform sampler2D noise : repeat_enable, filter_linear; uniform vec2 cam; uniform float t; uniform vec4 fog = vec4(0.0); // breath of the place, drifting over the ground

void fragment(){
	vec2 p = floor(UV * size) + 0.5; vec2 o = vec2(0.0);
	for (int i = 0; i < n; i++) { vec2 d = p - rip[i].xy; d.y *= 2.0; float r = length(d) + 0.01; float q = (r - rip[i].z) / (9.0 + rip[i].z * 0.07); o += d / r * vec2(1.0, 0.5) * exp(-q * q) * rip[i].w; }
	vec3 c = texture(TEXTURE, (p - floor(o + 0.5)) / size).rgb; vec2 e = abs(UV - 0.5) * 2.0; float g = smoothstep(0.62, 1.12, length(e * vec2(0.80, 0.92))) * hurt; // your own pulse at the edge of sight
	if (fog.a > 0.01) { vec2 w = (cam + p) * vec2(1.0, 2.0) / 64.0; float m = texture(noise, w * 0.021 + vec2(t * 0.0075, -t * 0.0022)).r * 0.62 + texture(noise, w * 0.063 - vec2(t * 0.011, t * 0.004)).r * 0.38; float a = smoothstep(0.46, 0.72, m) * fog.a; c = mix(c, fog.rgb * (0.35 + dot(c, vec3(0.33)) * 0.9), a); }
	COLOR = vec4(mix(c, vec3(dot(c, vec3(0.3, 0.5, 0.2))) * vec3(0.62, 0.05, 0.04) + vec3(0.10, 0.0, 0.0), g * 0.85), 1.0);
}
