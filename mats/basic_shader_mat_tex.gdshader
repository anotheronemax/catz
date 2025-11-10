shader_type spatial;
render_mode unshaded;
uniform sampler2D tex : source_color;
//global uniform vec3 player_position = vec3(0.0);
//
//varying vec3 on_screen_player;
//varying vec3 on_screen_vec;

vec3 srgb_to_linear(vec3 color) {
    return mix(pow((color + vec3(0.055)) * (1.0 / (1.0 + 0.055)), vec3(2.4)),
               color * (1.0 / 12.92),
               lessThan(color, vec3(0.04045)));
}
void vertex() {
	//vec4 clip_pos = (PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(player_position, 1.0));
	//vec3 ndc_pos = clip_pos.xyz / clip_pos.w;
	//on_screen_player.xy = (ndc_pos.xy + 1.0) / 2.0;
	//on_screen_player.z = player_position.y;
	//
	//clip_pos = (PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
	//ndc_pos = clip_pos.xyz / clip_pos.w;
	//on_screen_vec.xy = (ndc_pos.xy + 1.0) / 2.0;
	//on_screen_vec.z = VERTEX.y;
}

void fragment() {
	//vec2 proportions = vec2(1.0, VIEWPORT_SIZE.y/VIEWPORT_SIZE.x);
	//if( on_screen_vec.z>= 4.0 &&
		//length((on_screen_player.xy-on_screen_vec.xy)*proportions) <= 0.2) {
		//discard;
	//}
	ALBEDO = texture(tex, UV).rgb;
}

//void light() {
	//vec3 super_normal = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).rgb;
	//float diffuse_factor = 0.1 + round(max(0.2, dot(NORMAL, LIGHT)) * 8.0) / 8.0 * 0.9;
	//if(dot(super_normal, vec3(0.0, 1.0, 0.0)) > 0.9){
		//
    	//DIFFUSE_LIGHT += ATTENUATION * 1.0 * diffuse_factor * normalize(LIGHT_COLOR);
	//}
	//else {
		//DIFFUSE_LIGHT += vec3(diffuse_factor) * normalize(LIGHT_COLOR);
	//}
//}