extends Node

var proj_cena = preload("res://Scenes/TiroBasicoJogador.tscn")

@onready var timer_cadencia: Timer = $Timer

var cadencia_base: float = 0.4 
var cadencia_minima: float = 0.12
var ganho_velocidade: float = 0.07

# --- CONFIGURAÇÕES DO LEQUE ---
## Quantidade de projéteis por disparo (ex: 3 para leque triplo)
@export var quantidade_tiros: int = 3 
## Abertura total do leque em graus (ex: 20° distribui entre -10° e +10°)
@export var angulo_abertura: float = 10.0 


func _ready() -> void:
	timer_cadencia.one_shot = false
	timer_cadencia.timeout.connect(_on_timer_cadencia_timeout)
	
	# Inicia a cadência e começa a atirar imediatamente
	timer_cadencia.wait_time = cadencia_base
	timer_cadencia.start()


func aumentar_cadencia() -> void:
	var nova_cadencia = max(timer_cadencia.wait_time - ganho_velocidade, cadencia_minima)
	timer_cadencia.wait_time = nova_cadencia


func _on_timer_cadencia_timeout() -> void:
	disparar(get_parent().global_position)


func disparar(pos: Vector2) -> void:
	# Posição de saída do tiro (bico da nave)
	var pos_saida = pos + Vector2(0, -50)

	# Se for apenas 1 tiro, dispara reto sem cálculo de ângulo
	if quantidade_tiros <= 1:
		instanciar_projetil(pos_saida, 0.0)
		return

	# Passo angular entre cada tiro do leque
	var passo_angulo = angulo_abertura / (quantidade_tiros - 1)
	# Começa do lado esquerdo (metade do ângulo total para trás)
	var angulo_inicial = -angulo_abertura / 2.0

	for i in range(quantidade_tiros):
		# Calcula o ângulo individual em radianos para este projétil
		var angulo_graus = angulo_inicial + (passo_angulo * i)
		var angulo_rad = deg_to_rad(angulo_graus)
		
		instanciar_projetil(pos_saida, angulo_rad)


func instanciar_projetil(pos_inicial: Vector2, rotacao_rad: float) -> void:
	var proj = proj_cena.instantiate()
	
	get_tree().current_scene.add_child(proj)
	proj.add_to_group("projectiles")
	
	# Vetor de direção apontando para cima (rotacionado no ângulo do tiro)
	var direcao = Vector2.UP.rotated(rotacao_rad)
	
	# Recuo opcional em pixels para empurrar a base do laser ligeiramente na sua direção
	var offset_distancia: float = 40.0 
	
	# Aplica a rotação primeiro
	proj.global_rotation = rotacao_rad
	
	# Posiciona o tiro ligeiramente projetado para a frente na sua própria trajetória
	proj.global_position = pos_inicial + (direcao * offset_distancia)
