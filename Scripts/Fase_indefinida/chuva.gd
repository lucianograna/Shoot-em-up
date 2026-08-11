class_name Chuva2D
extends GPUParticles2D

@export_group("Dimensionamento da Chuva")
## Largura de spawn (720px + margem para cobrir o movimento da câmera)
@export var largura_cobertura: float = 2000.0 
@export var quantidade_gotas: int = 2000

@export_group("Física da Chuva")
@export var velocidade_min: float = 1000.0
@export var velocidade_max: float = 3000.0
## Inclinação lateral (x). Ex: 0.0 é totalmente reto, -50.0 dá um vento leve pra esquerda
@export var vento_horizontal: float = 4000.0 

@export_group("Aparência")
@export_range(0.1, 1.0) var opacidade: float = 0.65
@export var variacao_tamanho_min: float = 0.8
@export var variacao_tamanho_max: float = 1.3


func _ready() -> void:
	configurar_chuva()


func configurar_chuva() -> void:
	# 1. Configurações gerais do nó GPUParticles2D
	amount = quantidade_gotas
	lifetime = 1.5 # Tempo de vida suficiente para cruzar a tela de 1280px
	preprocess = 2.0 # Faz a chuva já começar caindo no frame 1 (sem esperar encher a tela)
	visibility_rect = Rect2(-100, -50, largura_cobertura + 200, 1400)
	
	# Transparência geral para não cobrir demais a visão do jogador
	self_modulate.a = opacidade

	# 2. Criamos o material de processo via código
	var mat = ParticleProcessMaterial.new()

	# --- ÁREA DE EMISSÃO ---
	# Emite em uma linha horizontal no topo
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	mat.emission_box_extents = Vector3(largura_cobertura / 2.0, 1.0, 1.0)

	# --- DIREÇÃO E VELOCIDADE ---
	# Aponta a força para baixo (Y = 1.0) com um toque de vento no X
	mat.direction = Vector3(vento_horizontal / velocidade_max, 4.0, 0.0)
	mat.spread = 2.0 # Leve variação no ângulo das gotas
	
	mat.initial_velocity_min = velocidade_min
	mat.initial_velocity_max = velocidade_max
	
	# Desativa gravidade padrão (pois já usamos velocidade inicial direta)
	mat.gravity = Vector3.ZERO

	# --- ROTAÇÃO DO SPRITE DA GOTA ---
	# Alinha o sprite do risco automaticamente com a direção que a gota está caindo!
	mat.particle_flag_align_y = true

	# --- VARIAÇÃO DE ESCALA (Profundidade) ---
	mat.scale_min = variacao_tamanho_min
	mat.scale_max = variacao_tamanho_max

	# Aplica o material gerado ao nó de partículas
	process_material = mat


# --- FUNÇÃO BÔNUS: Para mudar o clima em tempo real ---
func definir_intensidade(fator: float) -> void:
	## fator = 1.0 (Normal), fator = 2.0 (Tempestade forte)
	amount = int(quantidade_gotas * fator)
	if process_material is ParticleProcessMaterial:
		var mat = process_material as ParticleProcessMaterial
		mat.initial_velocity_min = velocidade_min * fator
		mat.initial_velocity_max = velocidade_max * fator
