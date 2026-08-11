shader_type canvas_item;
render_mode blend_add; // Faz o raio somar com a tela e brilhar mesmo no modo Compatibilidade

// --- CONFIGURAÇÕES DE PIXEL ART ---
uniform vec2 resolucao_pixel = vec2(8.0, 8.0); // Resolução da sua partícula (8x8)
uniform float passos_de_cor : hint_range(2.0, 16.0) = 4.0; // Passos de posterização das cores

// Controla a rolagem da textura ao longo do raio
uniform float velocidade_offset = 1.0;

// CORES DO RAIO
uniform vec4 cor_nucleo : source_color = vec4(1.0, 1.0, 1.0, 1.0); // Núcleo Branco
uniform vec4 cor_aura : source_color = vec4(0.2, 0.6, 1.0, 1.0);   // Aura Azul Elétrico

// LARGURA E INTENSIDADES
uniform float largura_nucleo : hint_range(0.01, 0.5) = 0.15;
uniform float intensidade_nucleo : hint_range(0.0, 2.0) = 1.0;
uniform float intensidade_glow : hint_range(1.0, 10.0) = 3.0;

// PARÂMETROS DO RUÍDO (PULSAÇÃO)
uniform float velocidade_ruido : hint_range(0.0, 100.0) = 15.0;
uniform float frequencia_ruido : hint_range(1.0, 100.0) = 8.0;

void fragment() {
	// 1. PIXELIZAÇÃO DE UV
	// Mantém o Y fixo na grade 8px e aplica a rolagem contínua no X
	vec2 uv_pixelada = floor(UV * resolucao_pixel) / resolucao_pixel;
	vec2 uv_textura = vec2(fract(UV.x + velocidade_offset), uv_pixelada.y);

	// 2. COLETA A TEXTURA DA PARTÍCULA (8x8)
	vec4 tex_color = texture(TEXTURE, uv_textura);

	// 3. CÁLCULO DE DISTÂNCIA E RUÍDO PIXELADO
	float dist_centro = abs(uv_pixelada.y - 0.5);

	float ruido_bruto = sin((uv_pixelada.x + velocidade_offset) * frequencia_ruido + TIME * velocidade_ruido) * 0.2 + 0.8;
	float ruido_pixelado = floor(ruido_bruto * passos_de_cor) / passos_de_cor;
	float fator_ruido = mix(0.5, 1.5, ruido_pixelado);

	// 4. CAMADAS DE COR EM DEGRAUS (PIXEL ART)
	// Aura azul em degraus
	float mascara_glow = step(dist_centro, 0.5) * (1.0 - (dist_centro * 2.0));
	mascara_glow = floor(mascara_glow * passos_de_cor) / passos_de_cor;
	float fator_glow = mascara_glow * intensidade_glow * fator_ruido;

	// Núcleo com corte rígido por pixel
	float fator_nucleo = step(dist_centro, largura_nucleo) * intensidade_nucleo;

	// 5. MISTURA FINAL DAS CORES
	// Combina as cores de aura e núcleo sem escurecer
	vec4 cor_efeito = (cor_aura * fator_glow) + (cor_nucleo * fator_nucleo);
	
	// Preserva a textura original e a modulação do nó
	vec4 cor_final = cor_efeito * COLOR;

	// Alfa respeita o formato desenhado na textura 8x8
	float alfa_corte = step(0.05, tex_color.a);
	cor_final.a = alfa_corte * tex_color.a * COLOR.a;

	COLOR = cor_final;
}