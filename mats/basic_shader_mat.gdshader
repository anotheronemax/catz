shader_type spatial;
render_mode unshaded;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	ALBEDO = COLOR.rgb;
}

//void light() {
	//float diffuse_factor = 0.5 + round(max(0.5, dot(NORMAL, LIGHT)) * 2.0) / 2.0 * 0.5;
    //DIFFUSE_LIGHT += ATTENUATION * 1.0 * diffuse_factor;
//}
