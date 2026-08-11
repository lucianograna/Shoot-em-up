extends Area2D
class_name XpOrbe

@export var velocidade_massa: float = 500.0  ## Velocidade máxima de atração até a nave
@export var aceleracao: float = 1200.0        ## Quão rápido ela ganha velocidade em direção ao player


var escala_minima: float = 0.5  ## Tamanho reduzido (estrela menor)
var escala_maxima: float = 1.0  ## Tamanho normal (1.0)

@onready var sprite: Sprite2D = $Sprite2D

var alvo_player: Node2D = null
var velocidade_atual: Vector2 = Vector2.ZERO
var tempo_decorrido: float = 0.0


func _ready() -> void:
	area_entered.connect(_on_area_entered)
	
	# 1. Aplica o tamanho aleatório (Sorteia uma escala entre escala_minima e escala_maxima)
	var escala_sorteada = randf_range(escala_minima, escala_maxima)
	scale = Vector2(escala_sorteada, escala_sorteada)
	
	# 2. Busca o jogador na cena assim que nasce (usando o grupo "jogador")
	var players = get_tree().get_nodes_in_group("jogador")
	if not players.is_empty():
		alvo_player = players[0]

	# 3. Impulso inicial aleatório (Efeito "Pop" / Salto da explosão)
	# Garante que ela dê um saltinho para os lados/baixo antes de ir até o player
	var angulo = randf_range(-PI, PI)
	
	# Opcional: Estrelas menores ganham um impulso levemente diferente para um visual dinâmico
	var forca_salto = randf_range(80.0, 160.0) * randf_range(0.9, 1.1)
	velocidade_atual = Vector2(cos(angulo), sin(angulo)) * forca_salto


func _process(delta: float) -> void:
	tempo_decorrido += delta
	_aplicar_efeito_brilho()
	_atualizar_movimento(delta)


func _atualizar_movimento(delta: float) -> void:
	if alvo_player and is_instance_valid(alvo_player):
		# Calcula a direção apontando para a nave
		var direcao_desejada = (alvo_player.global_position - global_position).normalized()
		var velocidade_desejada = direcao_desejada * velocidade_massa
		
		# Curva suavemente a velocidade atual na direção do jogador (Interpolação/Steering)
		velocidade_atual = velocidade_atual.move_toward(velocidade_desejada, aceleracao * delta)
	else:
		# Caso o jogador não exista ou tenha morrido, apenas desacelera o pulo
		velocidade_atual = velocidade_atual.move_toward(Vector2.ZERO, 200.0 * delta)

	# Aplica o movimento na posição global
	global_position += velocidade_atual * delta


func _aplicar_efeito_brilho() -> void:
	# Cria uma oscilação senoidal suave entre 0.6 e 1.3
	# Multiplica a opacidade/brilho do sprite sem alterar a textura original
	var pulso = (sin(tempo_decorrido * 12.0) + 1.0) / 2.0  # Converte de [-1, 1] para [0, 1]
	var brilho = lerp(0.6, 1.3, pulso)
	
	sprite.modulate = Color(brilho, brilho, brilho, 1.0)


func _on_area_entered(area) -> void:
	if area.is_in_group("jogador"):
		queue_free()
