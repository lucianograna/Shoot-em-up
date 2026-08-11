extends Node

@export var cena_inimigo_base: PackedScene = preload("res://Scenes/inimigo_1.tscn")
@export var ondas: Array[OndaData] = [] ## Lista de Resources com as ondas da fase
@onready var timer: Timer = $Timer

@export_group("Área de Spawn")
@export var limite_esquerda: float = 200.0
@export var limite_direita: float = 500.0

## Posição Y no topo da tela para spawnar antes de descerem
@export var altura_spawn_y: float = -50.0 

var onda_atual_index: int = 0
var inimigos_spawnados_na_onda: int = 0
var _ondas_locais: Array[OndaData] = [] # Cópia isolada em memória

var _posicoes_x_disponiveis: Array[float] = []


func _ready() -> void:
	GameEvents.inimigo_abatido.connect(_on_inimigo_abatido)
	timer.timeout.connect(_on_timer_timeout)
	
	# Clona a lista de ondas em memória profunda para não alterar os Resources originais do projeto
	_ondas_locais.clear()
	for onda in ondas:
		if onda:
			_ondas_locais.append(onda.duplicate(true) as OndaData)

	_iniciar_onda_atual()


func _iniciar_onda_atual() -> void:
	if onda_atual_index >= _ondas_locais.size():
		timer.stop()
		print("Fase Concluída!")
		return

	var dados_onda = _ondas_locais[onda_atual_index]
	inimigos_spawnados_na_onda = 0
	
	_gerar_posicoes_x_homogeneas(dados_onda.quantidade_inimigos)
	
	timer.wait_time = dados_onda.tempo_entre_spawns
	timer.start()


func _gerar_posicoes_x_homogeneas(quantidade: int) -> void:
	_posicoes_x_disponiveis.clear()
	
	if quantidade <= 0:
		return

	if quantidade == 1:
		_posicoes_x_disponiveis.append((limite_esquerda + limite_direita) / 2.0)
		return

	var largura_util = limite_direita - limite_esquerda
	var passo = largura_util / (quantidade - 1)

	for i in range(quantidade):
		var x_base = limite_esquerda + (passo * i)
		var jitter = randf_range(-15.0, 15.0) 
		var x_final = clamp(x_base + jitter, limite_esquerda, limite_direita)
		
		_posicoes_x_disponiveis.append(x_final)

	_posicoes_x_disponiveis.shuffle()


func _on_timer_timeout() -> void:
	# Trava de segurança para evitar out of bounds se o timer disparar após o fim das ondas
	if onda_atual_index >= _ondas_locais.size():
		timer.stop()
		return

	var dados_onda = _ondas_locais[onda_atual_index]

	if dados_onda.inimigos_possiveis.is_empty():
		return

	if inimigos_spawnados_na_onda < dados_onda.quantidade_inimigos:
		_spawnar_inimigo(dados_onda)
	else:
		timer.stop()


func _spawnar_inimigo(dados_onda: OndaData) -> void:
	var resource_inimigo_origem: InimigoData = dados_onda.inimigos_possiveis.pick_random()
	if not resource_inimigo_origem:
		return

	var novo_inimigo = cena_inimigo_base.instantiate() as InimigoBasico

	# DUPLICAÇÃO INDIVIDUAL DO RESOURCE DO INIMIGO
	novo_inimigo.data = resource_inimigo_origem.duplicate(true) as InimigoData

	var x_pos: float
	if not _posicoes_x_disponiveis.is_empty():
		x_pos = _posicoes_x_disponiveis.pop_back()
	else:
		x_pos = randf_range(limite_esquerda, limite_direita)

	# 1. Define a posição GLOBAL antes de inserir na árvore
	novo_inimigo.global_position = Vector2(x_pos, altura_spawn_y)

	# 2. Adiciona o inimigo no pai do Spawner
	get_parent().add_child(novo_inimigo)

	# 3. Adiciona ao grupo para contagem precisa
	novo_inimigo.add_to_group("inimigo")

	inimigos_spawnados_na_onda += 1

	if inimigos_spawnados_na_onda >= dados_onda.quantidade_inimigos:
		timer.stop()


func _on_inimigo_abatido() -> void:
	if onda_atual_index >= _ondas_locais.size():
		return

	var dados_onda = _ondas_locais[onda_atual_index]

	# Aguarda 1 frame para garantir que o nó destruído/em queue_free seja processado
	await get_tree().process_frame
	
	if not is_inside_tree():
		return

	# Filtra apenas inimigos realmente vivos e presentes na árvore
	var inimigos_vivos = get_tree().get_nodes_in_group("inimigo").filter(
		func(node): return is_instance_valid(node) and not node.is_queued_for_deletion()
	)
	
	# A próxima onda só inicia se TODOS os inimigos da onda atual já spawnaram
	# E se NÃO restar nenhum inimigo vivo na tela
	if inimigos_spawnados_na_onda >= dados_onda.quantidade_inimigos and inimigos_vivos.is_empty():
		onda_atual_index += 1
		_iniciar_onda_atual()
