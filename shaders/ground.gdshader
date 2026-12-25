shader_type canvas_item;
// The floor. Every screen pixel asks which tile it stands on and picks one painted texture;
// borders are broken up by noise so paths look trodden, never airbrushed.
uniform sampler2D tex : filter_nearest, repeat_disable;
uniform sampler2D splat : filter_linear, repeat_disable;
uniform sampler2D noise : filter_linear, repeat_enable;
uniform vec2 cam; uniform vec2 size; uniform vec2 lsize;
uniform int base = 0; uniform int alt = 1; uniform int path = 1; uniform int pave = 5; uniform int wet = 8;
uniform vec3 sky = vec3(0.3); uniform float t; uniform float day = 1.0; uniform sampler2D walk : filter_linear, repeat_disable; uniform bool walled = false; uniform bool ember = false; uniform bool drift = false; uniform sampler2D lightmap : filter_linear, repeat_disable;
vec3 mat(int m, vec2 w){ vec2 u = vec2(mod(w.x, 512.0), mod(w.y, 256.0) + float(m) * 256.0); return texelFetch(tex, ivec2(u), 0).rgb; }
void fragment(){
	vec2 w = floor(cam + UV * size);
	vec2 c = vec2(w.x / 64.0 + w.y / 32.0, w.y / 32.0 - w.x / 64.0);
	vec4 s = texture(splat, c / lsize);
	float n = texture(noise, w / vec2(620.0, 310.0)).r * 0.65 + texture(noise, w / vec2(96.0, 48.0)).r * 0.35 - 0.5;
	float g = n * 0.95;
	float gr = fract(sin(dot(mod(w, 512.0), vec2(12.9898, 78.233))) * 437.585) - 0.5; float cl = texture(noise, w / vec2(30.0, 15.0)).r - 0.5; g += gr * 0.022 + cl * 0.15; // no edge out here is a line: clumps, then whatever stands proud
	float e = 1.0; float k; vec3 col = mat(base, w); vec3 o; float h; const vec3 LU = vec3(0.34, 0.46, 0.20);
	k = s.b + g; if (k > 0.40) { o = mat(alt, w); h = smoothstep(-0.055, 0.055, k - 0.5 + dot(o - col, LU) * 0.20); col = mix(col, o, h); e = min(e, abs(h - 0.5) + (h < 0.01 || h > 0.99 ? 0.5 : 0.0)); }
	k = s.r + g; if (k > 0.40) { o = mat(path, w); h = smoothstep(-0.055, 0.055, k - 0.5 + dot(o - col, LU) * 0.20); col = mix(col, o, h); e = min(e, abs(h - 0.5) + (h < 0.01 || h > 0.99 ? 0.5 : 0.0)); }
	k = s.g + g * 0.6; if (k > 0.44) { o = mat(pave, w); h = smoothstep(-0.03, 0.03, k - 0.5 + dot(o - col, LU) * 0.30); col = mix(col, o, h); }
	vec2 q = w; k = s.a + g * 0.25;
	bool water = false;
	if (k > 0.5) { water = true; q += vec2(sin(t * 0.7 + w.y * 0.09) * 2.0, cos(t * 0.5 + w.x * 0.05)); }
	if (ember && !water) { // the fire runs in rivers. between them the rock is only rock
		float r1 = texture(noise, w / vec2(1500.0, 750.0) + 0.37).r * 0.7 + texture(noise, w / vec2(420.0, 210.0)).r * 0.3; float rv = smoothstep(0.075, 0.020, abs(r1 - 0.5)); float gl = clamp((col.r - col.b * 1.7) * 2.2, 0.0, 1.0); vec3 rock = vec3(dot(col, vec3(0.20, 0.40, 0.40))) * vec3(0.76, 0.80, 0.94) * 0.80 + 0.010;
		vec3 bas = vec3(dot(col, vec3(0.22, 0.40, 0.38))) * vec3(0.72, 0.76, 0.90) * 0.80 + 0.008; col = mix(mix(bas, rock * 0.86, gl * 0.88), mix(bas, col, 0.35 + 0.65 * gl) * (1.0 + 0.45 * gl) + vec3(0.30, 0.085, 0.012) * rv * gl, rv); }
	if (drift && !water) { // snow lies on top of the ground: it has a lit lip and throws a shadow
		vec2 w2 = w + vec2(-3.0, -2.0); vec2 c2 = vec2(w2.x / 64.0 + w2.y / 32.0, w2.y / 32.0 - w2.x / 64.0); vec4 s2 = texture(splat, c2 / lsize); float n2 = texture(noise, w2 / vec2(620.0, 310.0)).r * 0.65 + texture(noise, w2 / vec2(96.0, 48.0)).r * 0.35 - 0.5; float g2 = n2 * 0.95 + (texture(noise, w2 / vec2(30.0, 15.0)).r - 0.5) * 0.15;
		float b0 = max(max(s.b + g, s.r + g), s.g + g * 0.6); float b1 = max(max(s2.b + g2, s2.r + g2), s2.g + g2 * 0.6); float nr = smoothstep(0.11, 0.0, abs(b0 - 0.5)); float sl = clamp((b0 - b1) * 13.0, -1.0, 1.0) * nr; float sn = smoothstep(0.52, 0.46, b0); col *= 1.0 + sl * mix(0.0, 0.0, sn); col = mix(col, col * vec3(0.50, 0.56, 0.68), clamp(sl, 0.0, 1.0) * 0.85 * (1.0 - sn * 0.35)); col += vec3(0.20, 0.21, 0.23) * clamp(-sl, 0.0, 1.0) * sn; }
	if (water) col = mat(wet, q);
	col *= 0.80 + 0.20 * smoothstep(0.0, 0.5, e); // damp where they meet
	if (water) { // black water with the sky lying on it
		float d = k - 0.5; float dp = smoothstep(0.0, 0.16, d); float w1 = texture(noise, w / vec2(150.0, 46.0) + vec2(t * 0.012, t * 0.021)).r; float w2 = texture(noise, w / vec2(64.0, 22.0) - vec2(t * 0.017, t * 0.010)).r; float rip = w1 * 0.6 + w2 * 0.4;
		col = mix(col * 0.8, vec3(0.030, 0.042, 0.046) + sky * 0.055 * day, dp * 0.85); vec3 sk = mix(vec3(dot(sky, vec3(0.33))), sky, 0.45); col += sk * 0.10 * smoothstep(0.30, 0.75, texture(noise, w / vec2(420.0, 150.0) + vec2(t * 0.004, 0.0)).r) * dp; float g1 = texture(noise, w / vec2(230.0, 19.0) + vec2(t * 0.010, t * 0.016)).r; float g2 = texture(noise, w / vec2(330.0, 120.0) - vec2(t * 0.006, 0.0)).r; col += sk * 0.30 * smoothstep(0.66, 0.74, g1) * smoothstep(0.46, 0.62, g2) * dp; // long slow glints
		if (drift) { // up here it is frozen: pale ice, cracked, with the dark showing through the cracks
			float ck = texture(noise, w / vec2(210.0, 105.0) + 0.21).r; float ck2 = texture(noise, w / vec2(90.0, 45.0) + 0.63).r; float cr = smoothstep(0.022, 0.0, abs(ck - 0.5)) + 0.5 * smoothstep(0.020, 0.0, abs(ck2 - 0.5)); float cl = texture(noise, w / vec2(520.0, 260.0)).r;
			vec3 ice = mix(vec3(0.30, 0.42, 0.52), vec3(0.52, 0.64, 0.72), cl) * 0.80; ice = mix(ice, vec3(0.10, 0.17, 0.24), clamp(cr, 0.0, 1.0) * 0.55); col = mix(col, ice + sk * 0.10 * smoothstep(0.55, 0.75, g1), dp * 0.92); }
		col = mix(col, vec3(0.085, 0.070, 0.052), smoothstep(0.036, 0.0, d) * (drift ? 0.35 : 0.9)); col += sk * 0.10 * smoothstep(0.008, 0.0, abs(d - 0.040 - (w2 - 0.5) * 0.03)); }
	col *= 0.86 + 0.40 * texture(noise, w / vec2(1500.0, 750.0)).r;
	if (walled) { float k0 = texture(walk, c / lsize).r; float k1 = max(k0, 0.8 * max(texture(walk, (c + vec2(-0.55, 0.0)) / lsize).r, texture(walk, (c + vec2(0.0, -0.55)) / lsize).r)); col *= 1.0 - 0.72 * smoothstep(0.05, 0.95, k1); }
	if (c.x < 0.0 || c.y < 0.0 || c.x > lsize.x || c.y > lsize.y) col = vec3(0.0);
	col *= texture(lightmap, UV).rgb * day; col /= 1.0 + (day - 1.0) * 0.55 * max(col.r, max(col.g, col.b)); // the sun lifts the dark and leaves the bright alone
	COLOR = vec4(col, 1.0);
}
