@tool
extends CPUParticles2D

# Tipos de Direção Fixa para facilitar
enum DirecaoImpacto { BAIXO, CIMA, DIREITA, ESQUERDA, LIVRE }

@export_group("Direção do Impacto")
@export var direcao_fixa: DirecaoImpacto = DirecaoImpacto.BAIXO

@export_group("Comportamento do Impacto")
@export var velocidade_impacto: float = 500.0
@export var desaceleracao: float = 400.0

@export_group("Aparência & Cores (Gradiente Térmico)")
@export var modo_brilho_add: bool = true:
	set(valor):
		modo_brilho_add = valor
		_atualizar_material()

@export var cor_1_ignicao: Color = Color("ff9933ff") 
@export var cor_2_voo: Color = Color("ff7711ff")       
@export_range(0.01, 0.99) var pos_cor_2: float = 0.3
@export var cor_3_resfriamento: Color = Color("ff5500aa") 
@export_range(0.01, 0.99) var pos_cor_3: float = 0.7
@export var cor_4_extincao: Color = Color(1.0, 0.3, 0.0, 0.0)


func _ready() -> void:
	z_as_relative = false
	z_index = 100
	_configurar_padrao_faisca()
	definir_direcao(direcao_fixa)
	
	if not Engine.is_editor_hint():
		restart()
		emitting = true
		await get_tree().create_timer(lifetime).timeout
		queue_free()


func definir_direcao(tipo: DirecaoImpacto) -> void:
	match tipo:
		DirecaoImpacto.BAIXO:
			direction = Vector2.DOWN
		DirecaoImpacto.CIMA:
			direction = Vector2.UP
		DirecaoImpacto.DIREITA:
			direction = Vector2.RIGHT
		DirecaoImpacto.ESQUERDA:
			direction = Vector2.LEFT


func _configurar_padrao_faisca() -> void:
	one_shot = true
	explosiveness = 1.0
	lifetime = 1.0
	amount = 9
	
	spread = 45.0
	gravity = Vector2.ZERO
	
	initial_velocity_min = velocidade_impacto * 0.7
	initial_velocity_max = velocidade_impacto
	damping_min = desaceleracao * 0.8
	damping_max = desaceleracao
	
	var curva_escala = Curve.new()
	curva_escala.add_point(Vector2(0.0, 2.5))
	curva_escala.add_point(Vector2(1.0, 0.0))
	scale_amount_curve = curva_escala
	
	var gradiente = Gradient.new()
	gradiente.set_color(0, cor_1_ignicao)
	gradiente.add_point(pos_cor_2, cor_2_voo)
	gradiente.add_point(pos_cor_3, cor_3_resfriamento)
	gradiente.set_color(1, cor_4_extincao)
	
	color_ramp = gradiente
	_atualizar_material()


func _atualizar_material() -> void:
	if modo_brilho_add:
		var mat = CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = mat
	else:
		material = null
