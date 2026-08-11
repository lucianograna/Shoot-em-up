class_name LançaChamas
extends Node2D

@onready var particulas = $CPUParticles2D
@onready var timer = $Timer
@onready var area_2d: Area2D = $Area2D

@export var dano = 1

var _inicializado = false

func _ready() -> void:
	particulas.initial_velocity_min = 1200.0
	particulas.initial_velocity_max = 1500.0
	particulas.emitting = true
	
	# CONEXÃO MANUAL DO SINAL: Garante que o Area2D avise quando algo entrar
	if not area_2d.area_entered.is_connected(_on_area_entered):
		area_2d.area_entered.connect(_on_area_entered)

func _process(delta: float) -> void:
	_seguir_jogador()
	
	# Se o fogo estiver aceso, causa dano contínuo a quem estiver parado DENTRO do cone
	if particulas.emitting:
		_causar_dano_continuo(delta)

func inicializar(pos_inicial, dados = null) -> void:
	_inicializado = true
	if dados and "dano_base" in dados:
		dano = dados.dano_base

func _on_timer_timeout() -> void:
	particulas.emitting = false

# Chamado no momento em que um inimigo ENTRA no leque
func _on_area_entered(area: Area2D) -> void:
	if not particulas.emitting:
		return
		
	_tentar_causar_dano(area)

# Chamado no _process para quem permanece dentro do leque
func _causar_dano_continuo(delta: float) -> void:
	var areas_dentro = area_2d.get_overlapping_areas()
	for area in areas_dentro:
		_tentar_causar_dano(area)

func _tentar_causar_dano(area: Area2D) -> void:
	if area.is_in_group("inimigo"):
		if area.has_method("receber_dano"):
			area.receber_dano(dano)
	else:
		print("Encontrou o inimigo ", area.name, ", mas falta o método 'receber_dano'.")

func _seguir_jogador() -> void:
	var jogador = get_tree().get_first_node_in_group("jogador")
	if jogador:
		global_position = jogador.global_position + Vector2(0, -50)
