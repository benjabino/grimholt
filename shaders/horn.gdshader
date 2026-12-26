shader_type canvas_item;
render_mode unshaded;
// A drinking horn, scraped so thin you can see what is in it. Life in one, fury in the other.
uniform float lv = 1.0; uniform vec3 c1; uniform vec3 c2; uniform float t; uniform vec2 px = vec2(96.0, 84.0); uniform float hit = 0.0; uniform float flip = 1.0; uniform float tilt = 0.0;
uniform sampler2D noise : filter_linear, repeat_enable;
const vec2 C = vec2(0.86, -0.80); const float R = 1.18;
void fragment(){
	vec2 uv = (floor(UV * px) + 0.5) / px; vec2 p = uv * 2.0 - 1.0; p.x *= flip; vec2 q = p - C; float a = atan(q.y, -q.x); // 0 at the mouth, going down and round to the tip
	float s = clamp(a / 1.62, 0.0, 1.0); float w = mix(0.47, 0.055, pow(s, 0.80)); float d = (length(q) - R) / w; // -1 inside the curve, 1 outside
	float mouth = -a * R; bool body = a >= 0.0 && a <= 1.62 && abs(d) < 1.0; float tipd = length(p - (C + R * vec2(-cos(1.62), sin(1.62)))); bool cap = tipd < 0.105;
	// the mouth is a round, seen a little from above
	vec2 m = (p - vec2(C.x - R, C.y + 0.0)) / vec2(0.50, 0.135); float mr = length(m); bool lip = mr < 1.0;
	if (!body && !cap && !lip) discard;
	float z = sqrt(max(0.0, 1.0 - d * d)); float lit = clamp(0.30 + 0.62 * z - 0.42 * d * (a < 0.8 ? 1.0 : 0.55) , 0.0, 1.25); // light from the upper left
	float grain = texture(noise, vec2(s * 0.30, d * 0.42 + 0.3)).r * 0.6 + texture(noise, vec2(s * 1.1, d * 0.9)).r * 0.4;
	vec3 bone = mix(vec3(0.23, 0.17, 0.12), vec3(0.74, 0.65, 0.50), smoothstep(0.25, 0.80, grain) * (1.0 - s * 0.62)); vec3 c = bone * lit;
	float top = mix(0.42, -0.70, lv) + sin(p.x * 8.0 + t * 2.6) * 0.016 + p.x * tilt; float inn = smoothstep(0.86, 0.76, abs(d)) * step(0.05, a) * step(s, 0.90);
	if (inn > 0.0) {
		float n = texture(noise, p * 0.34 + vec2(t * 0.020, t * 0.034)).r * 0.6 + texture(noise, p * 0.85 - vec2(t * 0.03, -t * 0.05)).r * 0.4; vec3 l;
		if (p.y > top) { l = mix(c1, c2, smoothstep(0.30, 0.72, n)) * (0.42 + 0.78 * lit); l += c2 * smoothstep(0.055, 0.0, p.y - top) * 0.60; l += c2 * hit * 0.6; float bub = texture(noise, vec2(p.x * 1.6, p.y * 1.6 + t * 0.12)).r; l += c2 * smoothstep(0.74, 0.80, bub) * 0.35; }
		else l = vec3(0.060, 0.050, 0.045) * (0.6 + lit) + c1 * 0.30 * smoothstep(0.35, 0.7, n);
		l += vec3(1.0, 0.95, 0.88) * smoothstep(0.16, 0.0, abs(d + 0.44)) * 0.20 * (1.0 - s); c = mix(c, l, inn * 0.94);
	}
	float band = min(abs(s - 0.045) / 0.045, abs(s - 0.52) / 0.022); // bronze, where a hand would hold it
	if (body && band < 1.0) { float k = texture(noise, vec2(d * 1.3, s * 9.0)).r; c = mix(vec3(0.20, 0.13, 0.06), vec3(0.92, 0.70, 0.34), clamp(lit * 0.75 + (k - 0.5) * 0.5, 0.0, 1.0)); if (s < 0.09) c *= 0.55 + 0.75 * step(0.42, fract(d * 4.0 + 0.25)); }
	if (cap) { float l2 = clamp(0.9 - length((p - (C + R * vec2(-cos(1.62), sin(1.62)))) - vec2(-0.035, -0.04)) * 8.0, 0.15, 1.0); c = mix(vec3(0.20, 0.13, 0.06), vec3(0.95, 0.74, 0.38), l2); }
	if (lip) { float rim = smoothstep(0.70, 0.80, mr); vec3 deep = (lv > 0.94 ? mix(c1, c2, 0.55) * 1.1 : vec3(0.05, 0.035, 0.03)); c = mix(deep, mix(vec3(0.24, 0.15, 0.07), vec3(1.0, 0.80, 0.44), clamp(0.55 - m.x * 0.45 - m.y * 0.35, 0.0, 1.0)), rim); }
	float e = body && !lip ? smoothstep(1.0, 0.90, abs(d)) : 1.0; c *= mix(0.25, 1.0, e);
	COLOR = vec4(floor(c * 28.0 + 0.5) / 28.0, 1.0);
}
