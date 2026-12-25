shader_type canvas_item;
render_mode blend_premul_alpha, unshaded;
#include "magic.gdshaderinc"
// Everything that stands up, in one sorted pile: bodies, walls, trees and airborne magic.
// Alpha of 2 or more means "this is a spell"; anything else is a sprite and takes the torchlight.
uniform sampler2D lightmap : filter_linear, repeat_disable;
uniform float day = 1.0;
varying flat vec4 v;
const vec3 DYE[12] = {vec3(1.00, 1.00, 1.00), vec3(1.08, 0.98, 0.88), vec3(0.92, 0.97, 1.08), vec3(0.97, 1.05, 0.92), vec3(1.07, 0.93, 0.93), vec3(1.24, 1.05, 0.72), vec3(0.78, 0.92, 1.22), vec3(0.94, 0.50, 0.46), vec3(0.80, 1.16, 0.80), vec3(0.68, 0.68, 0.78), vec3(0.66, 0.54, 0.80), vec3(1.16, 1.12, 1.02)};
const vec3 GOD[12] = {vec3(0.839, 0.863, 0.918), vec3(1.000, 0.416, 0.110), vec3(0.561, 0.894, 1.000), vec3(0.361, 0.549, 1.000), vec3(0.643, 0.322, 1.000), vec3(0.541, 0.878, 0.157), vec3(1.000, 0.824, 0.235), vec3(0.918, 0.165, 0.165), vec3(0.141, 0.863, 0.753), vec3(1.000, 0.565, 0.706), vec3(0.173, 0.588, 0.863), vec3(1.000, 0.949, 0.769)};
vec3 rp(vec3 a, vec3 b, vec3 c, float x){ return x < 0.5 ? mix(a, b, x * 2.0) : mix(b, c, x * 2.0 - 1.0); }
void vertex(){ v = COLOR; }
void fragment(){
	if (v.a > 1.8) { vec2 sz = 1.0 / vec2(length(vec2(dFdx(UV.x), dFdy(UV.x))), length(vec2(dFdx(UV.y), dFdy(UV.y)))); vec4 c = magic(v - vec4(0.0, 0.0, 0.0, 2.0), UV, sz, FRAGCOORD.xy); if (c.a <= 0.0 && c.r + c.g + c.b <= 0.0) discard; COLOR = c; }
	else {
		vec4 c = texture(TEXTURE, UV); vec3 l = texture(lightmap, SCREEN_UV).rgb; float dy = day / (1.0 + (day - 1.0) * 0.60 * max(c.r, max(c.g, c.b)) * max(l.r, max(l.g, l.b))); l *= dy;
		if (v.a > 1.04) { // something is happening to this body. It keeps its shading: only the colours are led astray
			int m = int((v.a - 1.0) * 20.0 + 0.5); float k = v.r; float L = clamp(dot(c.rgb, vec3(0.34, 0.46, 0.20)) * 1.25, 0.0, 1.0); vec2 tp = UV / TEXTURE_PIXEL_SIZE; float n = ns(tp * 0.021) * 0.55 + ns(tp * 0.067) * 0.45; vec3 b = c.rgb * l; vec3 ll = l * 0.75 + 0.25;
			if (m == 1) { float th = 0.22 + k * 0.62; if (n < th && k > 0.0) discard; float e = smoothstep(0.075, 0.0, n - th) * step(0.02, k); float vein = smoothstep(0.030, 0.0, abs(n - 0.52)) * (1.0 - k); b = L * vec3(0.46, 0.37, 0.32) * ll + vec3(1.0, 0.36, 0.05) * (e * 1.1 + vein * 0.8) + vec3(1.0, 0.8, 0.4) * e * e * 0.6; }
			else if (m == 2) { float mid = 1.0 - pow(abs(L * 2.0 - 0.85), 2.0); vec3 g = rp(vec3(0.03, 0.07, 0.02), vec3(0.24, 0.46, 0.08), vec3(0.78, 0.98, 0.42), L); float dr = smoothstep(0.60, 0.66, ns(vec2(tp.x * 0.13, tp.y * 0.014 - t * 0.22))); b = mix(b, g * ll, clamp(mid, 0.25, 1.0) * 0.16 * k) + vec3(0.22, 0.42, 0.05) * dr * 0.55 * k; }
			else if (m == 3) { b = mix(b, rp(vec3(0.05, 0.10, 0.22), vec3(0.27, 0.48, 0.72), vec3(0.90, 0.98, 1.0), min(1.0, L * 1.1)) * ll, 0.50 * k); b += vec3(0.7, 0.9, 1.0) * smoothstep(0.66, 0.74, n) * 0.45 * k; }
			else if (m == 4) { b = k > 0.5 ? rp(vec3(0.04, 0.05, 0.16), vec3(0.30, 0.44, 0.95), vec3(1.0), pow(1.0 - L, 1.5)) : L * vec3(0.16, 0.18, 0.36); }
			else if (m == 5) { if (n < k * 0.95) discard; float e = smoothstep(0.09, 0.0, n - k * 0.95) * step(0.02, k); b = mix(b, rp(vec3(0.26, 0.13, 0.02), vec3(0.92, 0.58, 0.14), vec3(1.0, 0.97, 0.76), L), 0.78) + vec3(1.0, 0.9, 0.55) * e; }
			else if (m == 6) { float a6 = min(texture(TEXTURE, UV + vec2(TEXTURE_PIXEL_SIZE.x, 0.0)).a, texture(TEXTURE, UV - vec2(TEXTURE_PIXEL_SIZE.x, 0.0)).a); b = mix(b * 0.55, rp(vec3(0.05, 0.02, 0.10), vec3(0.27, 0.16, 0.42), vec3(0.80, 0.68, 0.96), L), 0.72) + vec3(0.46, 0.20, 0.80) * (1.0 - a6) * 0.75; }
			else if (m == 7) { float a4 = min(min(texture(TEXTURE, UV + vec2(TEXTURE_PIXEL_SIZE.x, 0.0)).a, texture(TEXTURE, UV - vec2(TEXTURE_PIXEL_SIZE.x, 0.0)).a), min(texture(TEXTURE, UV + vec2(0.0, TEXTURE_PIXEL_SIZE.y)).a, texture(TEXTURE, UV - vec2(0.0, TEXTURE_PIXEL_SIZE.y)).a)); b = mix(c.rgb * ll * (1.0 + 0.55 * k), vec3(1.0, 0.94, 0.84), 0.20 * k) + (1.0 - a4) * vec3(0.8, 0.66, 0.46) * 0.62 * k; }
			else if (m == 8) { vec2 px8 = TEXTURE_PIXEL_SIZE; float a8 = min(min(texture(TEXTURE, UV + vec2(px8.x, 0.0)).a, texture(TEXTURE, UV - vec2(px8.x, 0.0)).a), min(texture(TEXTURE, UV + vec2(0.0, px8.y)).a, texture(TEXTURE, UV - vec2(0.0, px8.y)).a)); float mx8 = max(c.r, max(c.g, c.b)); float mt = smoothstep(0.42, 0.62, mx8) * smoothstep(0.34, 0.14, (mx8 - min(c.r, min(c.g, c.b))) / max(mx8, 0.02)); vec3 e8 = pal(int(k + 0.5), 0.62); b = mix(b * 1.10, pal(int(k + 0.5), 0.10 + L * 0.80) * ll, 0.07 + 0.55 * mt); b += e8 * (1.0 - a8) * (0.62 + 0.20 * sin(t * 3.0)); } // the power sits in the iron and along the edges, not in the cloth
			else if (m == 10) { float gy = dot(l, vec3(0.32, 0.46, 0.22)); vec3 lh = mix(vec3(max(gy, 0.62)), l, 0.14) * 0.98 + 0.05; vec3 h = c.rgb; float g0 = dot(h, vec3(0.32, 0.46, 0.22)); int id = int(k + 0.5); int gd = id / 12 - 1; h = max(vec3(0.0), mix(vec3(g0), h, 1.42));
				float mx1 = max(h.r, max(h.g, h.b)); float mn1 = min(h.r, min(h.g, h.b)); float metal = smoothstep(0.30, 0.16, (mx1 - mn1) / max(mx1, 0.02)) * smoothstep(0.10, 0.22, mx1); h = mix(h, g0 * vec3(1.05, 1.06, 1.09), metal * 0.72); float hh = (h.g - h.b) / max(h.r - h.b, 0.001); float skin = step(h.g, h.r) * step(h.b, h.g) * smoothstep(0.18, 0.30, (mx1 - mn1) / max(mx1, 0.02)) * smoothstep(0.08, 0.18, hh) * (1.0 - smoothstep(0.72, 0.86, hh)) * (1.0 - metal); /* dye is for iron and cloth, never for the man inside */ h *= mix(vec3(1.0), DYE[id - (gd + 1) * 12], (0.60 + 0.12 * metal) * (1.0 - 0.92 * skin)); if (gd >= 0) h = mix(h, (g0 * 1.35 + 0.03) * GOD[gd] * 1.5, (0.44 + 0.10 * sin(TIME * 3.0)) * (1.0 - 0.8 * skin)); h *= 1.0 - 0.17 * metal; /* better iron looks like better iron */
				 float up = texture(TEXTURE, UV - vec2(0.0, TEXTURE_PIXEL_SIZE.y)).a; float sd2 = min(texture(TEXTURE, UV + vec2(TEXTURE_PIXEL_SIZE.x, 0.0)).a, texture(TEXTURE, UV - vec2(TEXTURE_PIXEL_SIZE.x, 0.0)).a); b = h * lh + mix(vec3(0.95, 0.93, 0.84), vec3(1.0, 0.84, 0.58), v.b * 0.7) * (1.0 - min(up, sd2)) * (0.13 + 0.42 * v.b); }
			else if (m == 11) { float a4 = min(min(texture(TEXTURE, UV + vec2(TEXTURE_PIXEL_SIZE.x, 0.0)).a, texture(TEXTURE, UV - vec2(TEXTURE_PIXEL_SIZE.x, 0.0)).a), min(texture(TEXTURE, UV + vec2(0.0, TEXTURE_PIXEL_SIZE.y)).a, texture(TEXTURE, UV - vec2(0.0, TEXTURE_PIXEL_SIZE.y)).a)); b = mix(b, vec3(0.92, 0.10, 0.06) * (0.30 + 0.95 * L), 0.40 * k) + (1.0 - a4) * vec3(1.0, 0.16, 0.08) * 0.95 * k; } // you, hurt: red, and only ever you
			else if (m == 12) { float a4 = min(min(texture(TEXTURE, UV + vec2(TEXTURE_PIXEL_SIZE.x, 0.0)).a, texture(TEXTURE, UV - vec2(TEXTURE_PIXEL_SIZE.x, 0.0)).a), min(texture(TEXTURE, UV + vec2(0.0, TEXTURE_PIXEL_SIZE.y)).a, texture(TEXTURE, UV - vec2(0.0, TEXTURE_PIXEL_SIZE.y)).a)); b = c.rgb * max(ll, vec3(0.75)) * 1.25 + (1.0 - a4) * pal(int(k + 0.5), 0.72) * 0.95; } // you, seen through whatever stands before you
			else if (m == 9) { float f = ns(vec2(tp.x * 0.05, tp.y * 0.035 + t * 0.9)); b = b * 0.72 + vec3(1.0, 0.40, 0.07) * smoothstep(0.50, 0.70, f) * 0.62; }
			c.a *= v.g; if (c.a < 0.004) discard; COLOR = vec4(b * c.a, c.a);
		} else {
			c.rgb *= v.rgb * l; c.a *= v.a; if (c.a < 0.004) discard; COLOR = vec4(c.rgb * c.a, c.a);
		}
	}
}
