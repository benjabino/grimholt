shader_type canvas_item;
render_mode unshaded;
// Flat things on the ground: shadows, blood, scorch marks.
uniform sampler2D lightmap : filter_linear, repeat_disable;
void fragment(){ vec4 c = texture(TEXTURE, UV) * COLOR; COLOR = vec4(c.rgb * texture(lightmap, SCREEN_UV).rgb, c.a); }
