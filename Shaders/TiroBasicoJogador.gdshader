shader_type canvas_item;

uniform vec4 cor_nucleo : source_color = vec4(3.0, 3.0, 3.0, 1.0); // Branco HDR
uniform vec4 cor_borda : source_color = vec4(0.0, 0.6, 3.0, 1.0);  // Azul Neon HDR

uniform float espessura_nucleo_px : hint_range(0.5, 20.0) = 2.0; // Espessura do núcleo em PIXELS
uniform float suavidade_borda : hint_range(0.1, 1.0) = 0.5;

varying float x_local;

void vertex() {
	// Salva a posição X real dos vértices da linha
	x_local = VERTEX.x;
}

void fragment() {
	// Distância absoluta do centro do feixe em pixels
	float dist_px = abs(x_local);
	
	// Núcleo branco fixo em pixels ao longo de todo o comprimento
	float fator_nucleo = smoothstep(espessura_nucleo_px, 0.0, dist_px);
	vec4 cor_final = mix(cor_borda, cor_nucleo, fator_nucleo);
	
	// Transparência na borda externa
	float alpha = smoothstep(1.0, 0.0, dist_px * 0.1 * suavidade_borda);
	
	COLOR = cor_final;
	COLOR.a *= alpha;
}