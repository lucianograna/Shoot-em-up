extends Area2D
class_name InimigoBasico

@export var data: InimigoData

const CENA_XP = preload("res://Scenes/XpOrbe.tscn")

@onready var sprite: Sprite2D = $CanvasGroup/AnimatedSprite2DSprite2D
@onready var gerenciador_tiro: Node = $"TiroBásicoInimigo1"

var vida_atual: int
var alvo_player: Node2D = null
var _esta_morto: bool = false

# Variáveis essenciais para o MovimentoOnda
var _posicao_x_inicial: float
var _deslocamento_fase: float = 0.0
var _primeiro_frame: bool = true

# Instância ÚNICA de movimento para este inimigo
var movimento_instancia: MovimentoBase 

func _ready() -> void:
	var players = get_tree().get_nodes_in_group("jogador")
	if not players.is_empty():
		alvo_player = players[0]

	if data:
		_aplicar_dados_resource()

func _aplicar_dados_resource() -> void:
	if sprite and data.sprite_texture:
		sprite.texture = data.sprite_texture
	
	vida_atual = data.vida_maxima
	
	if data.padrao_movimento:
		movimento_instancia = data.padrao_movimento.duplicate()

	if gerenciador_tiro:
		if "proj_cena" in gerenciador_tiro:
			gerenciador_tiro.proj_cena = data.cena_tiro
		if "cadencia_base" in gerenciador_tiro:
			gerenciador_tiro.cadencia_base = data.cadencia_base
		if "dano_ataque" in gerenciador_tiro:
			gerenciador_tiro.dano_ataque = data.dano_tiro
			
		if gerenciador_tiro.has_method("inicializar_arma"):
			gerenciador_tiro.inicializar_arma()

func _physics_process(delta: float) -> void:
	if _esta_morto:
		return

	if _primeiro_frame:
		_posicao_x_inicial = global_position.x
		_deslocamento_fase = randf_range(0.0, PI * 2)
		_primeiro_frame = false

	if movimento_instancia:
		movimento_instancia.atualizar_movimento(self, delta)

	# Saiu da tela por baixo
	if global_position.y > 1590.0:
		_morrer(false) # Removemos o emit() daqui pois já tem dentro de _morrer()

func receber_dano(dano_recebido: int) -> void:
	if _esta_morto:
		return

	vida_atual -= dano_recebido
	if vida_atual <= 0:
		_morrer(true)

func _on_area_entered(area: Area2D) -> void:
	if _esta_morto:
		return

	if area.is_in_group("jogador"):
		var dano = data.dano_contato if data else 1
		PlayerStats.receber_dano(dano)
		_morrer(true) # Removemos o emit() daqui pois já tem dentro de _morrer()

func _morrer(com_explosao: bool = true) -> void:
	if _esta_morto:
		return

	_esta_morto = true

	# Remove do grupo "inimigo" imediatamente para a contagem do Spawner ser instantânea e precisa
	if is_in_group("inimigo"):
		remove_from_group("inimigo")

	for child in get_children():
		if child is CollisionShape2D:
			child.set_deferred("disabled", true)

	if com_explosao:
		explodir()
		_spawnar_xp()

	# UNIFICADO: Notifica o Spawner EXATAMENTE UMA VEZ
	GameEvents.inimigo_abatido.emit()

	queue_free()

func _spawnar_xp() -> void:
	var xp_qtd = data.quantidade_xp if data else 1
	var min_orbes = data.min_orbes_xp if data else 2
	var max_orbes = data.max_orbes_xp if data else 4
	
	PlayerStats.adicionar_xp(xp_qtd)
	
	var quantidade_orbes = randi_range(min_orbes, max_orbes) 
	for i in range(quantidade_orbes):
		var xp = CENA_XP.instantiate()
		xp.global_position = global_position
		get_tree().current_scene.add_child(xp)

func explodir() -> void:
	var explosao_cena = preload("res://Scenes/explosao.tscn")
	var explosao = explosao_cena.instantiate()
	
	explosao.global_position = global_position
	get_tree().current_scene.add_child(explosao)
