extends Node2D

@onready var relampago = $Relampago

func _ready() -> void:
	iniciar_loop_relampago()


func iniciar_loop_relampago() -> void:
	# 1. Espera um tempo aleatório entre 6 e 18 segundos
	var tempo_espera = randf_range(3.0, 5.0)
	await get_tree().create_timer(tempo_espera).timeout
	
	# 2. Executa o relâmpago
	if is_instance_valid(relampago):
		relampago.disparar_efeito_relampago()
		# 3. Chama a função novamente para criar o próximo relâmpago (Loop infinito)
		iniciar_loop_relampago()
