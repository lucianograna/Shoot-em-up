extends Node

@export var lista_habilidades: Array[PrimariaData] = []
@onready var timer_cadencia: Timer = $Timer

var indice_habilidade = 1


func _ready() -> void:
	if not lista_habilidades.is_empty():
		var cadencia = lista_habilidades[indice_habilidade].cadencia_base
		timer_cadencia.wait_time = cadencia
		timer_cadencia.one_shot = false
		timer_cadencia.timeout.connect(_on_timer_cadencia_timeout)
		_on_timer_cadencia_timeout()
		# Inicia a cadência após disparar a primeira vez
		timer_cadencia.start()


func _on_timer_cadencia_timeout() -> void:
	if lista_habilidades.is_empty():
		return
		
	var dados_atuais = lista_habilidades[indice_habilidade]
	
	# Garante que o caminho da cena foi definido no Resource
	if dados_atuais.cena_habilidade.is_empty():
		return

	# Carrega a cena a partir do caminho salvo na String
	var cena_carregada = load(dados_atuais.cena_habilidade) as PackedScene
	if not cena_carregada:
		return

	var instancia_habilidade = cena_carregada.instantiate()
	var pos_inicial = get_parent().global_position + Vector2(0, -60)
	
	get_tree().current_scene.add_child(instancia_habilidade)
	instancia_habilidade.global_position = pos_inicial
	
	if instancia_habilidade.has_method("inicializar"):
		instancia_habilidade.inicializar(pos_inicial, dados_atuais)



	
