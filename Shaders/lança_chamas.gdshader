shader_type canvas_item;
render_mode blend_mix;

uniform sampler2D noise_texture : repeat_enable;
uniform vec4 cor_inicio : source_color = vec4(1.0, 0.95, 0.4, 1.0); // Núcleo amarelado
uniform vec4 cor_meio : source_color = vec4(1.0, 0.3, 0.0, 1.0);   // Laranja/Vermelho vívido
uniform vec4 cor_fim : source_color = vec4(0.15, 0.15, 0.15, 0.0);  // Fumaça cinza (Alpha 0!)

void fragment() {
	// 1. Mascara circular para eliminar qualquer formato quadrado do sprite base
	vec2 centro = UV - vec2(0.5);
	float dist_centro = length(centro) * 2.0; // 0 no centro, 1 nas bordas
	float mascara_suave = smoothstep(1.0, 0.2, dist_centro); // Desvanece do centro para fora
	
	// 2. Animação do ruído
	vec2 uv_ruido = UV + vec2(0.0, TIME * -1.5);
	float ruido = texture(noise_texture, uv_ruido).r;
	
	// 3. Combina a máscara circular suave com o ruído
	float intensidade = mascara_suave * ruido;
	
	// 4. Mistura de cores baseada na intensidade
	vec4 cor_final;
	if (intensidade > 0.5) {
		cor_final = mix(cor_meio, cor_inicio, (intensidade - 0.5) * 2.0);
	} else if (intensidade > 0.1) {
		cor_final = mix(cor_fim, cor_meio, (intensidade - 0.1) * 2.5);
	} else {
		cor_final = vec4(cor_fim.rgb, 0.0);
	}
	
	// 5. O Alpha combina a máscara suave, o desvanecimento da partícula (COLOR.a) e o ruído
	float alpha_final = cor_final.a * COLOR.a * mascara_suave;
	
	COLOR = vec4(cor_final.rgb, alpha_final);
}