extends Node

@export var proj_cena: PackedScene
var dano_ataque: int = 1

@onready var timer_cadencia: Timer = $Timer

var cadencia_base: float = 1.0 
var cadencia_minima: float = 0.12
var ganho_velocidade: float = 0.07


func _ready() -> void:
	timer_cadencia.one_shot = false
	timer_cadencia.timeout.connect(_on_timer_cadencia_timeout)


func inicializar_arma() -> void:
	if proj_cena == null:
		timer_cadencia.stop()
		return
		
	timer_cadencia.wait_time = cadencia_base
	timer_cadencia.start()


func aumentar_cadencia() -> void:
	var nova_cadencia = max(timer_cadencia.wait_time - ganho_velocidade, cadencia_minima)
	timer_cadencia.wait_time = nova_cadencia


func _on_timer_cadencia_timeout() -> void:
	disparar(get_parent().global_position)


func disparar(pos: Vector2) -> void:
	if proj_cena == null:
		return

	var proj = proj_cena.instantiate() 
	
	# Injeta o dano configurado no inimigo diretamente na instância do projétil
	if "dano_do_tiro" in proj:
		proj.dano_do_tiro = dano_ataque
		
	get_tree().current_scene.add_child(proj)
	proj.add_to_group("projectiles")
	proj.global_position = pos + Vector2(0, 20)
	
