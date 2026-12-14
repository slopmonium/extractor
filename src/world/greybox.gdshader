// Flat colour with a one-metre world-space grid, for blocking out levels.
// The grid makes distance and speed readable without any textures.
shader_type spatial;

uniform vec4 albedo : source_color = vec4(0.55, 0.57, 0.6, 1.0);
uniform vec4 line_color : source_color = vec4(0.0, 0.0, 0.0, 0.25);
uniform float cell_size = 1.0;
uniform float line_width = 0.03;

varying vec3 world_position;
varying vec3 world_normal;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

float grid(vec2 uv) {
	vec2 cell = abs(fract(uv / cell_size + 0.5) - 0.5) * cell_size;
	vec2 width = vec2(line_width) + fwidth(uv) * 0.5;
	vec2 lines = 1.0 - smoothstep(width * 0.5, width, cell);
	return max(lines.x, lines.y);
}

void fragment() {
	vec3 n = abs(world_normal);
	vec2 uv = n.y > max(n.x, n.z) ? world_position.xz : (n.x > n.z ? world_position.zy : world_position.xy);
	ALBEDO = mix(albedo.rgb, line_color.rgb, grid(uv) * line_color.a);
	ROUGHNESS = 1.0;
	SPECULAR = 0.1;
}
