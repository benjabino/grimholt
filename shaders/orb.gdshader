shader_type canvas_item;
render_mode unshaded;
// A glass globe with something alive in it.
uniform float lv = 1.0; uniform vec3 c1; uniform vec3 c2; uniform float t; uniform float px = 90.0; uniform float hit = 0.0;
uniform sampler2D noise : filter_linear, repeat_enable;
void fragment(){
	vec2 p = (floor(UV * px) + 0.5) / px * 2.0 - 1.0; float r = length(p); if (r > 1.0) discard;
	float z = sqrt(1.0 - r * r); vec3 n = vec3(p, z); vec2 s = p / (0.55 + z * 0.75);
	float w = texture(noise, s * 0.30 + vec2(t * 0.020, t * 0.034)).r * 0.6 + texture(noise, s * 0.75 - vec2(t * 0.03, -t * 0.05)).r * 0.4;
	float top = 1.0 - lv * 2.0 + sin(p.x * 7.0 + t * 2.4) * 0.018 + sin(p.x * 13.0 - t * 3.1) * 0.012;
	float lit = clamp(dot(n, normalize(vec3(-0.45, -0.62, 0.62))), 0.0, 1.0); vec3 c;
	if (p.y > top) { c = mix(c1, c2, smoothstep(0.30, 0.74, w)) * (0.30 + 0.85 * lit); c += c2 * smoothstep(0.05, 0.0, p.y - top) * 0.55; c += c2 * hit * 0.6; }
	else { float em = smoothstep(0.58, 0.80, w) * (0.5 + 0.5 * sin(t * 1.3 + w * 9.0)); c = vec3(0.045, 0.038, 0.036) * (0.5 + lit) + c2 * em * 0.22 + c1 * 0.25 * smoothstep(0.35, 0.7, w); }
	c *= smoothstep(1.0, 0.80, r) * 0.75 + 0.25;
	c += vec3(1.0, 0.95, 0.88) * (smoothstep(0.30, 0.0, length((p - vec2(-0.36, -0.46)) * vec2(1.0, 1.5))) * 0.50 + smoothstep(0.10, 0.0, length(p - vec2(-0.44, -0.50))) * 0.5);
	c += c2 * pow(max(0.0, dot(n, normalize(vec3(0.5, 0.75, 0.25)))), 6.0) * 0.28;
	COLOR = vec4(floor(c * 28.0 + 0.5) / 28.0, 1.0);
}
