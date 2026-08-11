shader_type canvas_item;

void fragment() {
    // Centraliza a coordenada UV da partícula (-1 a 1)
    vec2 uv = UV * 2.0 - 1.0;
    
    // Deforma o formato para parecer uma faísca/fagulha alongada e fina
    uv.x *= 3.0; 
    
    // Cria um gradiente radial/esférico para o núcleo da fagulha
    float dist = length(uv);
    float intensidade = 1.0 - smoothstep(0.0, 1.0, dist);
    
    // Adiciona um ruído dinâmico baseado no tempo e na posição para simular energia piscando
    float ruido = sin(UV.y * 25.0 + TIME * 35.0) * 0.5 + 0.5;
    intensidade *= mix(0.6, 1.4, ruido);
    
    // Cor pura solicitada (#3399ff convertida para vec3)
    vec3 cor_eletrica = vec3(0.2, 0.6, 1.0); 
    
    // Aplica a cor pura multiplicando pela intensidade e pelo ruído para dar volume
    vec3 cor_final = cor_eletrica * (intensidade * 1.2);
    
    // Aplica o fade alfa nas bordas da faísca
    float alpha = smoothstep(1.0, 0.0, dist) * COLOR.a;
    
    // Multiplica o brilho (Glow) para manter o destaque elétrico
    COLOR = vec4(cor_final * 3.0, alpha);
}