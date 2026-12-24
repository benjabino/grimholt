shader_type canvas_item;
render_mode blend_premul_alpha, unshaded;
#include "magic.gdshaderinc"
// Everything that stands up, in one sorted pile: bodies, walls, trees and airborne magic.
// Alpha of 2 or more means "this is a spell"; anything else is a sprite and takes the torchlight.
uniform sampler2D lightmap : filter_linear, repeat_disable;
varying flat vec4 v;
void vertex(){ v = COLOR; }
void fragment(){
	if (v.a > 1.5) { vec2 sz = 1.0 / vec2(length(vec2(dFdx(UV.x), dFdy(UV.x))), length(vec2(dFdx(UV.y), dFdy(UV.y)))); vec4 c = magic(v - vec4(0.0, 0.0, 0.0, 2.0), UV, sz, FRAGCOORD.xy); if (c.a <= 0.0 && c.r + c.g + c.b <= 0.0) discard; COLOR = c; }
	else {
		vec4 c = texture(TEXTURE, UV); vec3 l = texture(lightmap, SCREEN_UV).rgb;
		if (v.r > 1.5) c.rgb = mix(c.rgb * l, vec3(1.0, 0.93, 0.82), min(0.30 * (v.r - 1.0), 0.7)); else c.rgb *= v.rgb * l;
		c.a *= v.a; if (c.a < 0.004) discard; COLOR = vec4(c.rgb * c.a, c.a);
	}
}
