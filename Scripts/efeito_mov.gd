extends AnimatedSprite2D

# --- CONFIGURAÇÕES ---
@export_group("Deformação por Impulso")
@export var encolher_maximo: float = 0.10 ## Quanto encolhe no avanço e laterais (0.10 = 10% menor)
@export var aumentar_re: float = 0.08      ## Quanto aumenta ao dar ré (0.08 = 8% maior)

@export_group("Resposta da Mola")
@export var velocidade_mola: float = 12.0

# --- REFERÊNCIAS E ESTADO ---
@onready var pai: Area2D = get_parent() as Area2D
var _escala_original: Vector2 = Vector2.ONE


func _ready() -> void:
	_escala_original = scale


func _process(delta: float) -> void:
	if not pai:
		return

	var direcao: Vector2 = Vector2.ZERO
	if "direcao_input" in pai:
		direcao = pai.direcao_input

	_aplicar_deformacao(direcao, delta)


func _aplicar_deformacao(direcao: Vector2, delta: float) -> void:
	var escala_alvo = _escala_original

	if direcao != Vector2.ZERO:
		var fator: float = 1.0

		# Se está dando ré (Y positivo no 2D), aumenta a escala
		if direcao.y > 0.0:
			var intensidade_re: float = clamp(direcao.y, 0.0, 1.0)
			fator += intensidade_re * aumentar_re
		else:
			# Para avanço (cima) e laterais (esquerda/direita), encolhe a escala
			var intensidade: float = clamp(direcao.length(), 0.0, 1.0)
			fator -= intensidade * encolher_maximo

		escala_alvo = _escala_original * fator

	# Retorno suave para a escala original
	scale = scale.lerp(escala_alvo, velocidade_mola * delta)
