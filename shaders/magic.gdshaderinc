// All the magic, shared by the floor layer and the standing layer.
uniform float t; uniform sampler2D noise : filter_linear, repeat_enable; uniform vec4 rings[24]; uniform int ringn = 0; // every warning circle on the ground: middle, half width, how far along
const float B[16] = float[16](0.0,8.0,2.0,10.0,12.0,4.0,14.0,6.0,3.0,11.0,1.0,9.0,15.0,7.0,13.0,5.0);
float seg(vec2 p, vec2 a, vec2 b){ vec2 e = b - a; float h = clamp(dot(p - a, e) / dot(e, e), 0.0, 1.0); return length(p - a - e * h); }
vec3 pal(int e, float x){
	vec3 a; vec3 b; vec3 c;
	if (e == 0) { a = vec3(0.16,0.18,0.24); b = vec3(0.56,0.62,0.72); c = vec3(0.98,0.98,1.0); }
	else if (e == 1) { a = vec3(0.26,0.0,0.01); b = vec3(0.82,0.05,0.04); c = vec3(1.0,0.62,0.48); }
	else if (e == 2) { a = vec3(0.34,0.05,0.0); b = vec3(1.0,0.40,0.05); c = vec3(1.0,0.94,0.62); }
	else if (e == 3) { a = vec3(0.03,0.12,0.34); b = vec3(0.22,0.60,0.98); c = vec3(0.90,0.99,1.0); }
	else if (e == 4) { a = vec3(0.10,0.10,0.42); b = vec3(0.45,0.58,1.0); c = vec3(1.0,1.0,0.94); }
	else if (e == 5) { a = vec3(0.17,0.01,0.30); b = vec3(0.62,0.14,0.92); c = vec3(1.0,0.78,1.0); }
	else if (e == 6) { a = vec3(0.03,0.18,0.02); b = vec3(0.32,0.76,0.10); c = vec3(0.92,1.0,0.52); }
	else { a = vec3(0.30,0.16,0.02); b = vec3(0.98,0.68,0.16); c = vec3(1.0,0.98,0.80); }
	return x < 0.5 ? mix(a, b, x * 2.0) : mix(b, c, x * 2.0 - 1.0);
}
float ns(vec2 p){ return texture(noise, p).r; }
vec4 magic(vec4 v, vec2 uv, vec2 sz, vec2 fc){
	
	vec2 p = floor((uv - 0.5) * sz) + 0.5; float R = sz.x * 0.5;
	float age = v.r; float ang = v.g * 6.2831853; float pw = v.b; int id = int(v.a + 0.5); int k = id % 32; int el = id / 32;
	vec2 g = vec2(p.x, p.y * 2.0) / R; vec2 q = p / R; float r = length(g); float rs = length(q); float I = 0.0; float solid = 0.0;
	float sd = fract(ang * 3.7 + 0.13);
	if (k == 0) { I = pow(max(1.0 - rs, 0.0), 2.2) * 0.9; }
	else if (k == 1) { // crescent cut: white-hot leading edge, tail thinning to a thread
		float a = atan(g.y, g.x) - ang; a = mod(a + 3.14159, 6.28318) - 3.14159; float sw = 1.75; float head = mix(-sw, sw * 1.15, 1.0 - pow(1.0 - min(age * 2.2, 1.0), 3.0));
		float tail = mix(-sw, sw, smoothstep(0.25, 1.0, age)); if (a < head && a > tail) { float u = (a - tail) / max(head - tail, 0.01); float th = 0.44 * sin(clamp((a + sw) / (2.0 * sw), 0.0, 1.0) * 3.14159) * (0.25 + 0.75 * u); float d = (0.92 - r) / max(th, 0.001);
			if (d > 0.0 && d < 1.0) { I = pow(1.0 - d, 2.3) * (0.60 + 0.75 * u) + smoothstep(0.86, 1.0, 1.0 - d) * 0.5; I *= 0.72 + 0.5 * ns(vec2(a * 0.35 + sd, r * 1.6)); } } I *= 1.0 - smoothstep(0.7, 1.0, age); }
	else if (k == 20 || k == 21) { // a thrust: from the fist to the point, and gone. claws leave three
		vec2 dr = vec2(cos(ang), sin(ang)); float x = dot(q, dr); float y = dot(q, vec2(-dr.y, dr.x)); float hd = 1.0 - pow(1.0 - min(age * 2.6, 1.0), 2.0); float x0 = mix(0.10, 0.50, smoothstep(0.40, 1.0, age)); float x1 = mix(0.34, 0.95, hd); float u = (x - x0) / max(x1 - x0, 0.01);
		if (u > 0.0 && u < 1.0) { float n = k == 21 ? 3.0 : 1.0; for (float i = 0.0; i < n; i += 1.0) { float yy = y - (i - (n - 1.0) * 0.5) * 0.115 * (0.6 + 0.5 * u); float w = (k == 21 ? 0.030 : 0.066) * pow(u, 0.60) * smoothstep(1.0, 0.50, u) + 0.004; float dd = abs(yy) / w; I = max(I, max(0.0, 1.0 - dd) * (0.35 + 0.95 * u) + smoothstep(0.55, 0.0, dd) * 0.45 * u); } I *= (1.0 - smoothstep(0.62, 1.0, age)) * 1.15; } }
	else if (k == 22) { // a doorway home: a tall tear with a lit edge and slow water inside. age is how far it stands open
		vec2 e2 = vec2(p.x / (sz.x * 0.40 * max(age, 0.04)), p.y / (sz.y * 0.47 * (0.55 + 0.45 * age))); float a2 = atan(e2.y, e2.x); float w2 = ns(vec2(a2 / 6.28318 * 3.0, t * 0.30)) - 0.5; float d2 = length(e2) + w2 * 0.16;
		float sp = ns(vec2(a2 / 6.28318 * 2.0 + d2 * 1.1 - t * 0.22, d2 * 0.6 - t * 0.16)); I = smoothstep(0.20, 0.0, abs(d2 - 0.90)) * 0.95 + smoothstep(0.06, 0.0, abs(d2 - 0.90)) * 0.5 + step(d2, 0.90) * (0.10 + 0.62 * smoothstep(0.46, 0.74, sp) * (0.35 + 0.65 * d2)); solid = step(d2, 0.92) * 0.90; }
	else if (k == 2) { // ring rolling out over the ground
		float rr = 1.0 - pow(1.0 - age, 2.4); float bn = ns(g * 0.42 + vec2(sd, age * 0.3)) * 0.65 + ns(g * 1.3 + vec2(-sd, age * 0.5)) * 0.35; float d = rr * 0.97 - r - bn * 0.17 + 0.05; float w = 0.34 * (1.0 - age) + 0.04; float n = ns(vec2(atan(g.y, g.x) * 0.64 + sd, rr * 0.35 + r * 0.5));
		if (d > 0.0) I = pow(max(1.0 - d / w, 0.0), 1.8) * (1.10 - age * 0.95) * (0.55 + 0.85 * n) * smoothstep(0.0, 0.05, d) + pow(max(1.0 - abs(d - 0.05) / (w * 0.22), 0.0), 2.0) * 0.55 * (1.0 - age) * smoothstep(0.30, 0.62, bn); I += pow(max(0.0, 0.40 - age), 1.0) * pow(max(0.0, 1.0 - r / max(rr, 0.01)), 1.2) * 0.9 * (0.5 + n); }
	else if (k == 3) { // blast: flash, rolling fireball, cooling smoke, resting on the floor
		vec2 b0 = vec2(q.x, q.y > 0.42 ? (q.y - 0.42) * 2.1 : (q.y - 0.42) * 0.82); vec2 u = b0 + vec2(0.0, age * 0.14); float n = ns(u * 0.50 + vec2(sd, age * 0.34)) * 0.6 + ns(u * 1.25 + vec2(-sd, age * 0.62)) * 0.4; float grow = 1.0 - pow(1.0 - min(age * 1.8, 1.0), 3.0); float d = length(b0 * vec2(1.05, 1.0)); float b = grow * 0.88 - d; float heat = max(1.0 - age * 1.15, 0.0);
		float bil = smoothstep(0.30, 0.72, n); I = smoothstep(-0.02, 0.42, b + (n - 0.52) * (0.55 + age * 0.6)) * heat * (0.42 + 0.95 * bil) * mix(1.15, 0.8, clamp(d * 1.2, 0.0, 1.0)); if (age < 0.14) I += pow(max(0.0, 1.0 - d * 1.35), 2.0) * (1.0 - age / 0.14) * 1.5;
		float sm = smoothstep(0.0, 0.40, b + (n - 0.52) * 0.95) * (1.0 - smoothstep(0.45, 1.0, age)) * smoothstep(0.12, 0.36, age); solid = sm * 0.50 * (1.0 - clamp(I * 1.2, 0.0, 1.0)); }
	else if (k == 4) { // column from the sky, drawn to a point
		float y = uv.y; float w = (0.05 + 0.20 * y * y + 0.05 * ns(vec2(y * 0.7 - t * 1.6, sd))) * (age < 0.12 ? age / 0.12 : pow(1.0 - (age - 0.12) / 0.88, 1.4)); float d = abs(q.x + (ns(vec2(y * 0.8 + t * 0.7, sd)) - 0.5) * 0.10 * (1.0 - y)) / max(w, 0.001); I = (pow(max(0.0, 1.0 - d), 1.4) * 1.25 + pow(max(0.0, 1.0 - d * 0.40), 2.0) * 0.40) * smoothstep(0.0, 0.42, y) * smoothstep(1.0, 0.95, y); I *= 0.72 + 0.5 * ns(vec2(q.x * 0.9, y * 1.3 + t * 2.2)); }
	else if (k == 5) { // maelstrom
		float a = atan(g.y, g.x); float sp = ns(vec2(a / 6.28318 * 2.0 + r * 0.9 - t * 0.55, r * 0.55 + t * 0.18)); float arm = 0.5 + 0.5 * sin(a * 3.0 + 9.0 * r - t * 7.0); float ed = smoothstep(1.0, 0.62, r); float gr = ns(vec2(a / 6.28318 * 3.0 + r * 2.2 - t * 0.9, r * 1.7 - t * 0.3)); I = ed * (sp * 0.55 + arm * 0.42 * (0.35 + gr) - 0.26) * smoothstep(0.10, 0.34, r); I = min(I, 0.62) * (0.55 + 0.8 * gr); float f = min(age * 7.0, 1.0) * min((1.0 - age) * 6.0, 1.0); I *= f; I += pow(max(0.0, 1.0 - abs(r - 0.26) * 11.0), 2.0) * f * 0.7; solid = smoothstep(0.27, 0.17, r) * f; }
	else if (k == 6) { // ward dome
		float d = 1.0 - rs; if (d > 0.0) { float n = ns(q * 1.7 + vec2(sd, -t * 0.5)); I = pow(rs, 11.0) * smoothstep(0.30, 0.75, n) * 1.25 + pow(rs, 4.0) * 0.10; // breath on glass: only the rim, and broken
			float ax = asin(clamp(q.x / 0.93, -1.0, 1.0)) * 3.2; for (int b = 0; b < 2; b++) { float yy = (b == 0 ? 0.20 : -0.42) + 0.20 * cos(ax / 3.2); float u = ax * (b == 0 ? 1.0 : 1.3) + t * (b == 0 ? 1.1 : -0.8); float id = floor(u); vec2 c = vec2(fract(u) - 0.5, (q.y - yy) * 6.5); // two turning lines of staves
				float st = smoothstep(0.10, 0.03, abs(c.x)) * step(abs(c.y), 0.55); float sl = 0.5 - 0.35 * fract(id * 0.618); float tw = smoothstep(0.12, 0.03, abs(c.y - (c.x * (fract(id * 0.37) > 0.5 ? 1.6 : -1.6)) - sl * 0.4 + 0.1)) * step(abs(c.x), 0.30); if (abs(q.x) < 0.93) I += max(st, tw) * 0.75 * (0.5 + 0.5 * cos(ax / 3.2)); }
			I *= 0.75 + age * 0.8; } }
	else if (k == 7) { // danger circle filling up
		float n = ns(g * 0.55 + vec2(t * 0.06, sd)) * 0.6 + ns(g * 1.5 - vec2(t * 0.09, sd)) * 0.4; float rr = r + (n - 0.5) * 0.13; float e = smoothstep(0.13, 0.0, abs(rr - 0.90)); float vein = smoothstep(0.060, 0.0, abs(n - 0.5)); float fill = rr < age * 0.92 ? 0.24 : 0.05;
		float line = 1.0; float body = 1.0; float me7 = pw < 0.9 ? floor(pw * 32.0 + 0.5) - 1.0 : -1.0; // circles that touch share one edge, and the soonest of them owns the ground between
		if (me7 >= 0.0) for (int i = 0; i < ringn; i++) { if (abs(float(i) - me7) < 0.5) continue; vec2 o7 = (fc - rings[i].xy) * vec2(1.0, 2.0) / rings[i].z; float in7 = (0.90 - length(o7)) * rings[i].z; if (in7 > -2.0) { line *= 1.0 - smoothstep(-2.0, 5.0, in7); if (float(i) < me7) body *= 1.0 - smoothstep(0.0, 4.0, in7); } }
		if (rr < 1.0) I = e * line * (0.35 + 0.95 * smoothstep(0.30, 0.66, n)) + body * (fill * (0.35 + 1.1 * n) + vein * (rr < age * 0.92 ? 0.42 : 0.10) * smoothstep(1.0, 0.8, rr)); I += body * smoothstep(0.09, 0.0, abs(rr - age * 0.92)) * (me7 >= 0.0 && ringn > 3 ? 0.20 : 0.42) * (0.4 + n); pw = 1.0; }
	else if (k == 25) { // the one place that is safe: a floor of light with a hard edge, like nothing of yours
		float f = min(age * 9.0, 1.0) * min((1.0 - age) * 6.0, 1.0); float in5 = smoothstep(0.96, 0.93, r); float n5 = ns(g * 0.55 + vec2(t * 0.05, sd)) * 0.6 + ns(g * 1.6 - vec2(t * 0.07, sd)) * 0.4; I = in5 * (0.14 + 0.52 * n5 * n5 + 0.10 * r + 0.04 * sin(t * 6.0)) * f; I = max(I, in5 * smoothstep(0.055, 0.0, abs(n5 - 0.5)) * 0.62 * f); I = max(I, smoothstep(0.045, 0.020, abs(r - 0.93)) * 1.15 * f); I = max(I, smoothstep(0.022, 0.008, abs(r - 0.82)) * 0.85 * f); solid = in5 * 0.55 * f; }
	else if (k == 23 || k == 24) { // the same warning cut to another shape: 23 a wedge, 24 a lane
		float n = ns(g * 0.55 + vec2(t * 0.06, sd)) * 0.6 + ns(g * 1.5 - vec2(t * 0.09, sd)) * 0.4; vec2 dir = vec2(cos(ang), sin(ang)); float al = dot(g, dir); float ac = dot(g, vec2(-dir.y, dir.x)); float along; float dd;
		if (k == 23) { along = r; float aw = abs(atan(ac, al)); dd = min(0.985 - r, (pw - aw) * max(r, 0.12)); if (r < 0.10) dd = min(dd, r * 0.4); }
		else { along = al; dd = min(min(al - 0.01, 0.985 - al), pw - abs(ac)); }
		dd *= R / 69.0; dd += (n - 0.5) * 0.07; float on_ = step(along, age * 0.98);
		if (dd > 0.0) { float e = smoothstep(0.050, 0.0, abs(dd - 0.055)); float vein = smoothstep(0.060, 0.0, abs(n - 0.5)); I = e * (0.55 + 0.80 * smoothstep(0.30, 0.66, n)) + mix(0.07, 0.26, on_) * (0.35 + 1.1 * n) + vein * mix(0.10, 0.42, on_); I += smoothstep(0.045, 0.0, abs(along - age * 0.98)) * 0.55; }
		pw = 1.0; }
	else if (k == 8) { // a ring of runes burned into the ground
		float a = atan(g.y, g.x) + t * 0.35; float f = min(age * 6.0, 1.0) * min((1.0 - age) * 4.0, 1.0); I = pow(max(0.0, 1.0 - abs(r - 0.94) / 0.045), 1.5) + pow(max(0.0, 1.0 - abs(r - 0.72) / 0.030), 1.5) * 0.8;
		float c = a / 6.28318 * 14.0; float s = floor(c); vec2 x = vec2((fract(c) - 0.5) * 2.1, (r - 0.83) / 0.085); float h1 = fract(sin(s * 12.99) * 437.5); float h2 = fract(sin(s * 78.23) * 143.7); float d = seg(x, vec2(0.0, -0.9), vec2(0.0, 0.9)); float m = h1 > 0.5 ? 1.0 : -1.0; float y0 = h2 * 0.9 - 0.7;
		d = min(d, seg(x, vec2(0.0, y0), vec2(0.62 * m, y0 + 0.62))); if (h1 > 0.3 && h1 < 0.85) d = min(d, seg(x, vec2(0.0, y0 + 0.55), vec2(0.62 * m, y0 + 1.17))); if (h2 > 0.55) d = min(d, seg(x, vec2(0.0, y0), vec2(-0.62 * m, y0 + 0.62)));
		if (r > 0.735 && r < 0.925) I += smoothstep(0.30, 0.06, d) * 1.0; I += pow(max(0.0, 0.72 - r) / 0.72, 1.4) * 0.35; float er = ns(g * 0.8 + vec2(sd, t * 0.04)) * 0.6 + ns(g * 2.1 + vec2(t * 0.08, sd)) * 0.4; I *= f * (0.30 + 1.25 * smoothstep(0.28, 0.62, er)); I += 0.16 * f * smoothstep(0.20, 0.0, abs(r - 0.83)) * er; }
	else if (k == 9) { // flame tongue
		float y = 1.0 - uv.y; I = 0.0; for (int jf = 0; jf < 3; jf++) { float h0 = fract(sin((sd + float(jf) * 0.37) * 91.7) * 437.5); float h1 = fract(h0 * 17.3 + 0.21); // three tongues out of one root, no two the same height
			float hg = jf == 0 ? 0.82 + 0.18 * h0 : 0.38 + 0.42 * h0; float yy = y / hg; if (yy > 1.25) continue; float cx = jf == 0 ? (h1 - 0.5) * 0.22 : (jf == 1 ? -1.0 : 1.0) * (0.22 + 0.26 * h1); float nf = ns(vec2(q.x * 0.55 + sd * 5.0 + float(jf) * 1.7, y * -0.65 - t * (0.9 + 0.5 * h1) + sd * 3.0));
			float wf = (0.10 + 0.40 * pow(max(0.0, 1.0 - yy), 0.8)) * (0.55 + 0.45 * smoothstep(0.0, 0.22, yy)) * (jf == 0 ? 1.0 : 0.72); float dx = abs(q.x - cx * (1.0 - 0.45 * yy) + (nf - 0.5) * yy * 1.25) / wf; I = max(I, (1.0 - dx) * 1.30 - yy * 0.72 + (nf - 0.5) * 1.15); }
		I = max(I, 0.0) * smoothstep(0.0, 0.07, y) * (1.0 - smoothstep(0.75, 1.0, age)); }
	else if (k == 10) { // rolling mist
		float f = min(age * 6.0, 1.0) * min((1.0 - age) * 4.0, 1.0); float n = ns(g * 0.32 + vec2(t * 0.05, sd)) * 0.55 + ns(g * 0.8 - vec2(t * 0.08, sd)) * 0.45; float b = smoothstep(1.0, 0.45, r + (n - 0.5) * 0.7); I = b * (n * 1.25 - 0.18) * 0.72 * f; solid = b * 0.16 * f; }
	else if (k == 11) { // beam along x, turned by hand in the caller
		float d = abs(q.y * R); float w = R * 0.045 * (1.0 + 0.5 * ns(vec2(uv.x * 2.0 - t * 3.0, sd))) * sin(clamp(age, 0.0, 1.0) * 3.14159); I = (max(0.0, 1.0 - d / max(w, 0.1)) * 1.5 + max(0.0, 1.0 - d / max(w * 2.6, 0.1)) * 0.35) * smoothstep(0.0, 0.8, uv.x) * smoothstep(1.0, 0.93, uv.x) * (0.55 + 0.75 * ns(vec2(uv.x * 1.3 - t * 2.4, sd + q.y))); }
	else if (k == 12) { // hit star
		float a = atan(q.y, q.x) - ang; float ray = pow(abs(cos(a * 2.0)), 26.0) + 0.7 * pow(abs(cos(a * 3.0 + 1.0)), 40.0); float len = (1.0 - age); I = max(0.0, len - rs / (0.25 + ray)) * 2.2 + max(0.0, 0.35 * len - rs) * 5.0; }
	else if (k == 13) { // edges in flight: three thin trails, half of them behind you. angle < pi draws the far half
		if ((ang < 3.14159) == (q.y > 0.0)) return vec4(0.0);
		float a = atan(g.y, g.x); float wob = (ns(vec2(a * 0.32, t * 0.7)) - 0.5) * 0.10;
		for (int i = 0; i < 9; i++) { // nine hairs of torn air, no two alike
			float fi = float(i); float h1 = fract(sin(fi * 41.3) * 71.7); float h2 = fract(sin(fi * 17.9) * 93.1); float R1 = 0.97 - fi * 0.058 + wob * (0.4 + h1) + 0.02 * sin(a * 2.0 + fi); float d = mod(t * (17.0 - fi * 0.35) + (i % 2 == 0 ? 0.0 : 3.14159) + h2 * 0.9 - a, 6.28318);
			float lead = smoothstep(0.0, 0.35 + h1 * 0.5, d); float th = (0.010 + 0.022 * h1) * lead * exp(-d * 0.30) + 0.0025; float e = abs(R1 - r) / th; float br = smoothstep(0.30, 0.62, ns(vec2(d * 0.42 + fi * 0.37, fi * 0.21 + t * 0.4))); I += pow(max(0.0, 1.0 - e), 1.2) * lead * exp(-d * (0.55 + h2 * 0.5)) * (0.35 + 0.95 * br) * (0.62 + 0.5 * h1); }
		float d0 = mod(t * 17.0 - a, 3.14159); I += smoothstep(1.02, 0.80, r) * smoothstep(0.34, 0.88, r) * exp(-d0 * 1.1) * smoothstep(0.0, 0.3, d0) * 0.34 * (0.3 + ns(vec2(a * 0.4 - t, r * 1.4)));
		I *= min(age * 9.0, 1.0) * min((1.0 - age) * 7.0, 1.0); }
	else if (k == 14) { // treasure light
		float y = 1.0 - uv.y; float w = 0.16 * (1.0 - y * 0.6); I = max(0.0, 1.0 - abs(q.x) / w) * (1.0 - y) * 1.0 + max(0.0, 1.0 - abs(q.x) / (w * 3.0)) * (1.0 - y) * 0.30; I *= 0.75 + 0.35 * ns(vec2(q.x * 0.4 + sd, y * 0.6 + t * -0.35)); }
	else if (k == 15) { // aura hugging the ground
		float a = atan(g.y, g.x); float n = ns(vec2(a / 6.28318 * 3.0 + t * 0.12, r * 0.7 - t * 0.45)); I = smoothstep(1.0, 0.70, r + n * 0.25) * smoothstep(0.30, 0.86, r) * (0.35 + n * 0.8); }
	else if (k == 16) { // the ground split open, white in the cracks, then red, then black
		float a = atan(g.y, g.x); float s = a / 6.28318 * 9.0 + sd * 9.0; float wn = ((ns(vec2(r * 0.55 + sd, floor(s) * 0.173)) - 0.5) * 1.4 + (ns(vec2(r * 2.3 - sd, floor(s) * 0.31 + 0.4)) - 0.5) * 0.55) * smoothstep(0.02, 0.4, r); float c = fract(s + wn) - 0.5; float h1 = fract(sin((mod(floor(s + wn), 9.0) + sd * 31.0) * 12.99) * 437.5); float len = 0.42 + 0.56 * h1; float w = (0.017 * max(0.0, 1.0 - r / len) + 0.0035) * (0.45 + 1.2 * ns(vec2(r * 3.0 + sd, h1))); float d = abs(c) * r * 0.698;
		float grow = smoothstep(r - 0.12, r + 0.05, age * 9.0); float ln = smoothstep(w, w * 0.25, d) * step(r, len) * grow * smoothstep(0.02, 0.14, r + h1 * 0.08); float n2 = ns(g * 0.62 + vec2(sd * 3.0, -sd)); float vein = smoothstep(0.030, 0.006, abs(n2 - 0.5)) * smoothstep(0.86, 0.25, r) * grow; ln = max(ln, vein * 0.85);
		float cool = pow(1.0 - age, 3.6); I = ln * (0.16 + 0.80 * cool) * (0.75 + 0.5 * n2) + smoothstep(0.8, 0.0, r) * cool * cool * 0.20 * n2; solid = ln * 0.85 * (1.0 - smoothstep(0.65, 1.0, age)); I *= 1.0 - smoothstep(0.45, 0.9, age); }
	else if (k >= 17 && k <= 20) { // the four oaths, each drawn on the ground in its own hand
		float a = atan(g.y, g.x); float f = min(age * 5.0, 1.0) * min((1.0 - age) * 3.5, 1.0); float er = 0.25 + 1.2 * smoothstep(0.30, 0.62, ns(g * 0.8 + vec2(sd, t * 0.05)) * 0.6 + ns(g * 2.2 + vec2(t * 0.06, sd)) * 0.4);
		if (k == 17) { // a cracked shield, boss and boards
			float rim = smoothstep(0.045, 0.0, abs(r - 0.93)) + smoothstep(0.018, 0.0, abs(r - 0.84)); float boards = smoothstep(0.016, 0.0, abs(fract(g.x * 3.5 + 0.5) - 0.5) / 3.5 * 1.0) * step(r, 0.83) * step(0.27, r); float boss = smoothstep(0.05, 0.0, abs(r - 0.25)) + smoothstep(0.22, 0.0, r) * 0.5; float riv = smoothstep(0.035, 0.015, length(vec2(r - 0.885, (fract(a / 6.28318 * 16.0) - 0.5) * 0.34))); float n1 = ns(g * 0.5 + 0.3); float crk = smoothstep(0.022, 0.004, abs(n1 - 0.5)) * step(r, 0.9); I = rim * 0.8 + boards * 0.55 + boss * 0.8 + riv + crk * 0.9 * smoothstep(0.1, 0.6, age * 3.0); }
		else if (k == 18) { // the world tree, seen from below, alight
			float s0 = 0.0; for (int i = 0; i < 9; i++) { float fi = float(i); float h1 = fract(sin(fi * 31.7) * 91.3); float a0 = fi * 0.698 + h1 * 0.3; float d = mod(a - a0 - (ns(vec2(r * 0.42, fi * 0.13)) - 0.5) * 2.6 * r + 3.14159, 6.28318) - 3.14159; float w = 0.085 * pow(max(0.0, 1.0 - r / (0.62 + h1 * 0.38)), 0.8) + 0.004; s0 = max(s0, smoothstep(w, w * 0.3, abs(d) * r) * step(r, 0.62 + h1 * 0.38)); float d2 = mod(a - a0 - 0.22 - (ns(vec2(r * 0.6 + 0.4, fi * 0.21)) - 0.5) * 3.2 * r + 3.14159, 6.28318) - 3.14159; s0 = max(s0, smoothstep(0.018, 0.004, abs(d2) * r) * step(0.35, r) * step(r, 0.5 + h1 * 0.5) * 0.8); }
			float grow = smoothstep(r - 0.1, r + 0.05, age * 5.0); I = s0 * grow * (0.6 + 0.6 * ns(vec2(r * 0.8 - t * 0.5, a))) + smoothstep(0.03, 0.0, abs(r - 0.965)) * 0.35; }
		else if (k == 19) { // two wings closing, feather over feather
			vec2 w = vec2(abs(g.x) - 0.05, g.y - 0.34); float cl = smoothstep(0.0, 0.6, age); float cov = 0.0; float hw = 0.0;
			for (int i = 0; i < 11; i++) { // from the long tips down to the small ones by the back
				float fi = float(i); float a1 = -1.62 + fi * (0.205 - 0.035 * cl) + cl * 0.18; vec2 dr = vec2(cos(a1), sin(a1)); float u1 = dot(w, dr); float v1 = dot(w, vec2(-dr.y, dr.x)); float len = 1.20 - 0.052 * fi - 0.10 * abs(sin(fi * 2.1)); v1 += 0.10 * u1 * u1 - 0.02;
				float s1 = clamp((u1 - 0.12) / (len - 0.12), 0.0, 1.0); float wd = 0.098 * pow(sin(3.1416 * pow(s1, 0.62)), 0.55) + 0.001; float ins = step(0.12, u1) * step(u1, len) * step(abs(v1), wd); if (ins < 0.5) continue;
				float edg = smoothstep(wd * 0.72, wd, abs(v1)); float shaft = smoothstep(0.011, 0.003, abs(v1)); float barb = smoothstep(0.35, 0.10, abs(fract((u1 * 1.0 - abs(v1) * 1.3) * 26.0) - 0.5)); hw = 0.10 + 0.20 * s1 + edg * 0.62 + shaft * 0.70 + barb * 0.16; cov = 1.0; }
			float arm = smoothstep(0.050, 0.020, abs(length(w - vec2(0.10, 0.16)) - 0.30)) * step(0.0, w.x) * step(w.y, 0.16); hw = max(hw, arm * 0.9); cov = max(cov, arm); float inn = smoothstep(0.0, 0.16, abs(g.x)) * smoothstep(1.04, 0.92, r); I = hw * cov * inn; solid = cov * 0.55 * f * inn; er = 0.75 + 0.35 * er; }
		else { // a chart of falling stars
			float rs1 = smoothstep(0.014, 0.0, abs(r - 0.95)) + smoothstep(0.010, 0.0, abs(r - 0.62)) * 0.7 + smoothstep(0.008, 0.0, abs(r - 0.33)) * 0.6; float tick = smoothstep(0.02, 0.006, abs(fract(a / 6.28318 * 36.0) - 0.5) * r * 0.17) * step(0.89, r) * step(r, 0.95); float st = 0.0; vec2 prev = vec2(0.0); for (int i = 0; i < 11; i++) { float fi = float(i); float h1 = fract(sin(fi * 12.9) * 437.5); float h2 = fract(sin(fi * 7.3) * 143.7); vec2 p1 = vec2(cos(fi * 2.4), sin(fi * 2.4)) * (0.25 + 0.62 * h1); float d = length(g - p1); st += smoothstep(0.045, 0.0, d) * (0.6 + 0.4 * sin(t * 5.0 + fi)) + smoothstep(0.012, 0.0, min(abs(g.x - p1.x), abs(g.y - p1.y))) * smoothstep(0.13, 0.0, d); if (i > 0 && h2 > 0.3) st += smoothstep(0.009, 0.002, seg(g, prev, p1)) * 0.55; prev = p1; } I = rs1 + tick * 0.8 + st; }
		I *= f * er * 0.62; }
	if (k == 3) { float ef = smoothstep(1.0, 0.84, abs(q.x)) * smoothstep(1.0, 0.72, uv.y * 2.0 - 1.0); I *= ef; solid *= ef; }
	I *= pw; solid *= min(pw, 1.0);
	float bd = B[(int(fc.y) % 4) * 4 + int(fc.x) % 4] / 16.0 - 0.47;
	// fine steps and barely any dither: light should pour, not crumble
	float L = floor(clamp(I, 0.0, 1.3) * 30.0 + bd * 0.8 + 0.4) / 30.0;
	if (L <= 0.0) return solid > 0.01 ? vec4(vec3(0.02, 0.015, 0.02) * solid, solid) : vec4(0.0);
	vec3 c = pal(el, clamp(pow(L, 0.85), 0.0, 1.0)); vec3 o = c * min(L * 1.25, 0.94); float al = max(solid, max(o.r, max(o.g, o.b)) * 0.80);
	if (k == 3) { o *= 0.86; al *= 0.62; } // you can see who is standing in the fire
	return vec4(o, min(al, 1.0));
}
