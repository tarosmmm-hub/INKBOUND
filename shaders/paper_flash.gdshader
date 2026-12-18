// Destello de impacto: el personaje se vuelve "blanco papel" un instante (documento: Daño,
// cuadro 1). Respeta la transparencia y el contorno de tinta.
shader_type canvas_item;

uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(0.969, 0.945, 0.886, 1.0);
// Ojos de luz / aviso de ataque: tiñe ligeramente de azul frío.
uniform float warn : hint_range(0.0, 1.0) = 0.0;
uniform vec4 warn_color : source_color = vec4(0.62, 0.71, 0.9, 1.0);

void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	c.rgb = mix(c.rgb, flash_color.rgb, flash);
	float lum = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	c.rgb = mix(c.rgb, c.rgb + warn_color.rgb * 0.35 * lum, warn);
	COLOR = c;
}
