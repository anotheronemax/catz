shader_type spatial;
render_mode unshaded;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {	
	ALBEDO = COLOR.rgb*2.0;
}
