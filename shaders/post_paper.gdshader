// Post-proceso del Reino Plegado: viñeta índigo, grano de papel y fibras.
// Se dibuja encima de la escena como capa semitransparente (sin leer la pantalla), así que
// es barato y funciona igual en el renderizador Compatibility.
shader_type canvas_item;

uniform vec4 vignette_color : source_color = vec4(0.043, 0.047, 0.078, 1.0);
uniform vec4 paper_color : source_color = vec4(0.93, 0.89, 0.81, 1.0);
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.6;
uniform float grain_strength : hint_range(0.0, 0.2) = 0.05;
uniform float fiber_strength : hint_range(0.0, 0.2) = 0.035;
// El grano cambia a 12 cuadros por segundo, como la animación dibujada.
uniform float frame_rate = 12.0;

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

void fragment() {
	float d = distance(UV, vec2(0.5));
	float vig = smoothstep(0.35, 0.85, d) * vignette_strength;
	float t = floor(TIME * frame_rate);
	float g = hash(floor(UV * vec2(960.0, 540.0)) + t) - 0.5;
	float fib = noise(UV * vec2(380.0, 50.0)) - 0.5;
	float speck = g + fib;
	// Puntos claros = fibras de papel; puntos oscuros = grano de tinta.
	vec3 col = speck > 0.0 ? paper_color.rgb : vignette_color.rgb;
	float a = abs(g) * grain_strength + abs(fib) * fiber_strength;
	col = mix(col, vignette_color.rgb, vig / max(vig + a, 0.0001));
	COLOR = vec4(col, clamp(vig + a, 0.0, 1.0));
}
