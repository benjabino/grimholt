shader_type canvas_item;
// The menus are drawn as they always were. Only your own portrait is different: its dye goes on iron and cloth, never on skin.
varying flat vec4 v;
const vec3 DYE[12] = {vec3(1.00, 1.00, 1.00), vec3(1.08, 0.98, 0.88), vec3(0.92, 0.97, 1.08), vec3(0.97, 1.05, 0.92), vec3(1.07, 0.93, 0.93), vec3(1.24, 1.05, 0.72), vec3(0.78, 0.92, 1.22), vec3(0.94, 0.50, 0.46), vec3(0.80, 1.16, 0.80), vec3(0.68, 0.68, 0.78), vec3(0.66, 0.54, 0.80), vec3(1.16, 1.12, 1.02)};
const vec3 GOD[12] = {vec3(0.839, 0.863, 0.918), vec3(1.000, 0.416, 0.110), vec3(0.561, 0.894, 1.000), vec3(0.361, 0.549, 1.000), vec3(0.643, 0.322, 1.000), vec3(0.541, 0.878, 0.157), vec3(1.000, 0.824, 0.235), vec3(0.918, 0.165, 0.165), vec3(0.141, 0.863, 0.753), vec3(1.000, 0.565, 0.706), vec3(0.173, 0.588, 0.863), vec3(1.000, 0.949, 0.769)};
void vertex(){ v = COLOR; if (COLOR.r > 50.0) COLOR = vec4(1.0, 1.0, 1.0, COLOR.a); }
void fragment(){
	if (v.r > 50.0) {
		vec4 c = texture(TEXTURE, UV); vec3 h = c.rgb; float g0 = dot(h, vec3(0.32, 0.46, 0.22)); int id = int(v.r - 100.0 + 0.5); int gd = id / 12 - 1;
		float mx = max(h.r, max(h.g, h.b)); float mn = min(h.r, min(h.g, h.b)); float sat = (mx - mn) / max(mx, 0.02); float metal = smoothstep(0.26, 0.12, sat) * smoothstep(0.10, 0.22, mx);
		float hh = (h.g - h.b) / max(h.r - h.b, 0.001); float skin = step(h.g, h.r) * step(h.b, h.g) * smoothstep(0.14, 0.24, sat) * smoothstep(0.08, 0.18, hh) * (1.0 - smoothstep(0.72, 0.86, hh)) * (1.0 - metal);
		h *= mix(vec3(1.0), DYE[id - (gd + 1) * 12], 0.72 * (1.0 - 0.92 * skin));
		if (gd >= 0) h = mix(h, (g0 * 1.35 + 0.03) * GOD[gd] * 1.45, (0.44 + 0.10 * sin(TIME * 3.0)) * (1.0 - 0.8 * skin));
		COLOR = vec4(h * v.g, c.a * v.a);
	}
}
