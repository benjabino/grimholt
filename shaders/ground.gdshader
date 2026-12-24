shader_type canvas_item;
// The floor. Every screen pixel asks which tile it stands on and picks one painted texture;
// borders are broken up by noise so paths look trodden, never airbrushed.
uniform sampler2D tex : filter_nearest, repeat_disable;
uniform sampler2D splat : filter_linear, repeat_disable;
uniform sampler2D noise : filter_linear, repeat_enable;
uniform vec2 cam; uniform vec2 size; uniform vec2 lsize;
uniform int base = 0; uniform int alt = 1; uniform int path = 1; uniform int pave = 5; uniform int wet = 8;
uniform float t; uniform sampler2D walk : filter_linear, repeat_disable; uniform bool walled = false; uniform sampler2D lightmap : filter_linear, repeat_disable;
vec3 mat(int m, vec2 w){ vec2 u = vec2(mod(w.x, 512.0), mod(w.y, 256.0) + float(m) * 256.0); return texelFetch(tex, ivec2(u), 0).rgb; }
void fragment(){
	vec2 w = floor(cam + UV * size);
	vec2 c = vec2(w.x / 64.0 + w.y / 32.0, w.y / 32.0 - w.x / 64.0);
	vec4 s = texture(splat, c / lsize);
	float n = texture(noise, w / vec2(620.0, 310.0)).r * 0.65 + texture(noise, w / vec2(96.0, 48.0)).r * 0.35 - 0.5;
	float g = n * 0.95;
	int m = base; float e = 1.0; float k;
	k = s.b + g; if (k > 0.5) { m = alt; } e = min(e, abs(k - 0.5));
	k = s.r + g; if (k > 0.5) { m = path; } e = min(e, abs(k - 0.5));
	k = s.g + g * 0.6; if (k > 0.5) { m = pave; } e = min(e, abs(k - 0.5));
	vec2 q = w; k = s.a + g * 0.25;
	bool water = false;
	if (k > 0.5) { m = wet; water = true; q += vec2(sin(t * 0.7 + w.y * 0.09) * 2.0, cos(t * 0.5 + w.x * 0.05)); }
	vec3 col = mat(m, q);
	col *= 0.80 + 0.20 * smoothstep(0.0, 0.05, e);
	if (water) { float d = k - 0.5; col *= mix(0.45, 1.0, smoothstep(0.0, 0.10, d)); if (d < 0.012) col = vec3(0.16, 0.15, 0.12); col += vec3(0.10, 0.13, 0.13) * step(0.90, texture(noise, w / vec2(210.0, 70.0) + vec2(t * 0.012, t * 0.02)).r + n * 0.3); }
	col *= 0.86 + 0.40 * texture(noise, w / vec2(1500.0, 750.0)).r;
	if (walled) { float k0 = texture(walk, c / lsize).r; float k1 = max(k0, 0.8 * max(texture(walk, (c + vec2(-0.55, 0.0)) / lsize).r, texture(walk, (c + vec2(0.0, -0.55)) / lsize).r)); col *= 1.0 - 0.72 * smoothstep(0.05, 0.95, k1); }
	if (c.x < 0.0 || c.y < 0.0 || c.x > lsize.x || c.y > lsize.y) col = vec3(0.0);
	COLOR = vec4(col * texture(lightmap, UV).rgb, 1.0);
}
