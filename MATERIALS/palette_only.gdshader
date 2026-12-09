shader_type canvas_item;
#pragma disable_preprocessor

uniform sampler2D palette_list;
uniform int palette_index;


vec4 get_color(int index) {
	return texelFetch(palette_list, ivec2(index, palette_index), 0);
}


void fragment() {
	int index = min(int(COLOR.r * 256.00), 0xFF);
	vec4 color = get_color(index);
	COLOR = color;
}
