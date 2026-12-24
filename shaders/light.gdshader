shader_type canvas_item;
render_mode unshaded;
// Darkness with holes in it: every torch, spell and hero carries a pool of light.
uniform vec2 cam; uniform vec2 size;
uniform int n = 0; uniform vec4 li[40]; uniform vec4 co[40];
uniform vec3 amb = vec3(0.3);
const float B[16] = float[16](0.0,8.0,2.0,10.0,12.0,4.0,14.0,6.0,3.0,11.0,1.0,9.0,15.0,7.0,13.0,5.0);
void fragment(){
	vec2 s = floor(UV * size); vec2 w = cam + s; vec3 l = amb;
	for (int i = 0; i < n; i++) {
		vec2 d = w - li[i].xy; d.y *= 1.75; float q = 1.0 - length(d) / li[i].z;
		if (q > 0.0) l += co[i].rgb * (q * q * (3.0 - 2.0 * q)) * li[i].w;
	}
	l /= max(1.0, max(l.r, max(l.g, l.b))); // a bright light is still the same colour
	ivec2 p = ivec2(mod(s, 4.0)); float bd = (B[p.y * 4 + p.x] / 16.0 - 0.47);
	float q0 = max(max(l.r, l.g), max(l.b, 0.001)); l *= (floor(q0 * 44.0 + bd * 0.8 + 0.5) / 44.0) / q0; // step the brightness, never the hue
	COLOR = vec4(min(l, vec3(1.0)), 1.0);
}
