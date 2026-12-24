shader_type canvas_item;
render_mode unshaded;
// The finished picture. Heavy blows bend it, one whole pixel at a time.
uniform vec2 size = vec2(956.0, 440.0); uniform int n = 0; uniform vec4 rip[6];
void fragment(){
	vec2 p = floor(UV * size) + 0.5; vec2 o = vec2(0.0);
	for (int i = 0; i < n; i++) { vec2 d = p - rip[i].xy; d.y *= 2.0; float r = length(d) + 0.01; float q = (r - rip[i].z) / (9.0 + rip[i].z * 0.07); o += d / r * vec2(1.0, 0.5) * exp(-q * q) * rip[i].w; }
	COLOR = vec4(texture(TEXTURE, (p - floor(o + 0.5)) / size).rgb, 1.0);
}
