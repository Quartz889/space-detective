shader_type canvas_item;

uniform vec4 line_color : source_color = vec4(1.0, 0.0, 0.0, 1.0);
uniform float line_thickness : hint_range(0.0, 0.5) = 0.05;
uniform float proximity_fade : hint_range(0.0, 1.0) = 0.0; // Default to 0
uniform bool active = false;

void fragment() {
	vec4 col = texture(TEXTURE, UV);
	
	if (active) {
		bool is_edge = (UV.x < line_thickness || UV.x > 1.0 - line_thickness || 
						UV.y < line_thickness || UV.y > 1.0 - line_thickness);
		
		if (is_edge) {
			// We use proximity_fade to decide how much "Red" to add over the white
			// This creates a much smoother visual fade-in
			vec4 final_color = mix(col, line_color, proximity_fade);
			COLOR = final_color;
		} else {
			COLOR = col;
		}
	} else {
		COLOR = col;
	}
}