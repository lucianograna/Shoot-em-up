class_name Nave
extends Area2D

@onready var luz_propulsor: PointLight2D = $ReflexoPropulsores # Ajuste para o caminho real do nó

# --- CONFIGURAÇÕES ---
@export_group("Movimentação")
@export var velocidade_maxima: float = 500.0
@export var aceleracao: float = 12.0
@export var multiplicador_impulso: float = 1.6

@export_group("Limites da Tela")
@export var margem_extra_lateral: float = 32.0

@onready var faiscas_esquerdas = $JatoEsquerdo/FaiscasNave
@onready var faiscas_direitas = $JatoDireito/FaiscasNave

# --- CONTROLES E ESTADO ---
var tecla_esquerda: String = "esquerda"
var tecla_direita: String = "direita"
var tecla_cima: String = "cima"
var tecla_baixo: String = "baixo"

var metade_sprite_x: float = 32.0
var metade_sprite_y: float = 32.0

var velocidade_atual: Vector2 = Vector2.ZERO
var direcao_input: Vector2 = Vector2.ZERO
var estava_movendo: bool = false # Variável de controle para o gatilho do clarão

var limite_esquerda: float
var limite_direita: float
var limite_cima: float
var limite_baixo: float


func _ready() -> void:
	_configurar_limites()


func _physics_process(delta: float) -> void:
	direcao_input = Input.get_vector(tecla_esquerda, tecla_direita, tecla_cima, tecla_baixo)
	
	_processar_impulso()
	_atualizar_propulsores()
	_mover_nave(delta)
	_aplicar_limites_tela()


func _configurar_limites() -> void:
	limite_esquerda = 25.0 - margem_extra_lateral
	limite_direita = 700.0 + margem_extra_lateral
	limite_cima = 420.0
	limite_baixo = 1590.0


func _processar_impulso() -> void:
	var inicio_movimento: bool = (
		Input.is_action_just_pressed(tecla_esquerda) or
		Input.is_action_just_pressed(tecla_direita) or
		Input.is_action_just_pressed(tecla_cima) or
		Input.is_action_just_pressed(tecla_baixo)
	)
	
	# Verifica se realmente existe intenção de movimento no momento
	var esta_movendo: bool = inicio_movimento and direcao_input != Vector2.ZERO
	
	if esta_movendo:
		velocidade_atual = direcao_input * (velocidade_maxima * multiplicador_impulso)
	
	# Só dispara o evento de luz se o estado de movimento mudou (evita spam de 60x por segundo)
	if esta_movendo != estava_movendo:
		estava_movendo = esta_movendo
		GameEvents.clarao_propulsor.emit(esta_movendo)


func _atualizar_propulsores() -> void:
	# Verifica se há alguma direção sendo pressionada neste exato momento
	var tem_input: bool = direcao_input != Vector2.ZERO
	

	
	# Controla as partículas (Faíscas)
	if faiscas_esquerdas and faiscas_direitas:
		faiscas_esquerdas.emitting = tem_input
		faiscas_direitas.emitting = tem_input
		
	# Controla a luz do propulsor
	if luz_propulsor:
		luz_propulsor.enabled = tem_input
		if tem_input:
			luz_propulsor.color = Color("ff7711")
			luz_propulsor.energy = 2.5
		


func _mover_nave(delta: float) -> void:
	velocidade_atual = velocidade_atual.lerp(direcao_input * velocidade_maxima, aceleracao * delta)
	global_position += velocidade_atual * delta
	


func _aplicar_limites_tela() -> void:
	global_position.x = clamp(global_position.x, limite_esquerda, limite_direita)
	global_position.y = clamp(global_position.y, limite_cima, limite_baixo)
