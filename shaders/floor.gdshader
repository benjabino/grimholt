shader_type canvas_item;
render_mode blend_premul_alpha, unshaded;
#include "magic.gdshaderinc"
// Light lying on the ground: under every foot, and never through a wall.
uniform vec2 cam; uniform sampler2D walk : filter_nearest, repeat_disable; uniform vec2 lsize; uniform bool walled = false;
varying flat vec4 v;
void vertex(){ v = COLOR; }
vec2 tile(vec2 w){ return vec2(w.x / 64.0 + w.y / 32.0, w.y / 32.0 - w.x / 64.0); }
void fragment(){
	vec2 sz = 1.0 / vec2(abs(dFdx(UV.x)), abs(dFdy(UV.y)));
	if (walled) {
		vec2 w = cam + FRAGCOORD.xy; vec2 a = tile(w - (UV - 0.5) * sz); vec2 b = tile(w); float hit = 0.0;
		for (int i = 1; i <= 16; i++) hit += texture(walk, mix(a, b, float(i) / 16.0) / lsize).r;
		if (hit > 0.5) discard;
	}
	vec4 c = magic(v - vec4(0.0, 0.0, 0.0, 2.0), UV, sz, FRAGCOORD.xy); if (c.a <= 0.0 && c.r + c.g + c.b <= 0.0) discard; COLOR = c;
}
