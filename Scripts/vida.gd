extends Control

@onready var barra_vida: TextureProgressBar = $MargemVida/BarraVida
@onready var barra_escudo: TextureProgressBar = $MargemVida/BarraEscudo


func _ready() -> void:
	# A UI só escuta o sinal de gatilho
	GameEvents.jogador_tomou_dano.connect(atualizar_interface)
	atualizar_interface()


func atualizar_interface() -> void:
	var vida_maxima: float = PlayerStats.vida_maxima
	var vida_atual: float = PlayerStats.vida
	var escudo_atual: float = PlayerStats.escudo
	var escudo_maximo: float = PlayerStats.escudo_maximo

	# O tamanho MÁXIMO visual de ambas as barras deve ser o total combinado
	# Exemplo: 10 de vida + 10 de escudo = barra dividida em 20 segmentos
	var capacidade_total: float = vida_maxima + escudo_maximo

	# 1. Configura a Barra de Vida (ocupa do 0 até a vida atual)
	barra_vida.min_value = 0.0
	barra_vida.max_value = vida_maxima
	barra_vida.value = vida_atual
	
	var porcentagem_vida: float = vida_atual / vida_maxima
	if porcentagem_vida <= 0.25: # Vida menor ou igual a 25%
		barra_vida.tint_progress = Color.RED # Ou Color("ff3333")
	else:
		barra_vida.tint_progress = Color.GREEN	

	# 2. Configura a Barra de Escudo (começa no fim da VIDA ATUAL)
	barra_escudo.min_value = vida_atual
	barra_escudo.max_value = capacidade_total
	barra_escudo.value = vida_atual + escudo_atual
