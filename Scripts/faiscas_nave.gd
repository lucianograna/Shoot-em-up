@tool
extends CPUParticles2D

var energia_maxima: float = 1.5

@export_group("Aparência & Cores (Gradiente Térmico)")
@export var modo_brilho_add: bool = true:
	set(valor):
		modo_brilho_add = valor
		_atualizar_material()

## 1º Ponto (0.0): Ignição / Saída (Totalmente opaco)
@export var cor_1_ignicao: Color = Color("ff9933ff") 

## 2º Ponto: Núcleo da Chama (Mantém a cor quente e totalmente opaco)
@export var cor_2_voo: Color = Color("ff7711ff")      
@export_range(0.01, 0.99) var pos_cor_2: float = 0.3

## 3º Ponto: Transição (Ainda quente, levemente translúcido para começar a sumir)
@export var cor_3_resfriamento: Color = Color("ff5500aa") 
@export_range(0.01, 0.99) var pos_cor_3: float = 0.7

## 4º Ponto (1.0): Extinção / Queima final (Totalmente transparente)
@export var cor_4_extincao: Color = Color(1.0, 0.3, 0.0, 0.0)


func _ready() -> void:
	z_as_relative = false
	z_index = 100
	_configurar_padrao_propulsor()
	atualizar_estado(false)

func _configurar_padrao_propulsor() -> void:
	# Configurações para fluxo contínuo (propulsor)
	one_shot = false
	explosiveness = 0.0
	lifetime = 0.4
	amount = 200
	
	# Direção principal para baixo (fundo da nave)
	direction = Vector2.DOWN
	spread = 15.0 # Leque mais fechado, típico de escape de motor
	gravity = Vector2.ZERO
	
	initial_velocity_min = 200.0
	initial_velocity_max = 350.0
	damping_min = 100.0
	damping_max = 200.0
	
	# Curva de Tamanho (começa pequeno, expande e some)
	var curva_escala = Curve.new()
	curva_escala.add_point(Vector2(0.0, 0.5))
	curva_escala.add_point(Vector2(0.3, 1.5))
	curva_escala.add_point(Vector2(1.0, 0.0))
	scale_amount_curve = curva_escala
	
	# Monta o Gradiente Térmico
	var gradiente = Gradient.new()
	gradiente.set_color(0, cor_1_ignicao)
	gradiente.add_point(pos_cor_2, cor_2_voo)
	gradiente.add_point(pos_cor_3, cor_3_resfriamento)
	gradiente.set_color(1, cor_4_extincao)
	
	color_ramp = gradiente
	_atualizar_material()
	


## Função chamada pela Nave para ligar/desligar o propulsor e a luz juntos
func atualizar_estado(ativo: bool) -> void:
	emitting = ativo


func _atualizar_material() -> void:
	if modo_brilho_add:
		var mat = CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = mat
	else:
		material = null
