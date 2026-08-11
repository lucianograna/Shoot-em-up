extends Camera2D

@export var alvo: Node2D # Arraste a nave do jogador aqui

@export_group("Resolução e Centro")
@export var largura_tela: float = 720.0
@export var altura_tela: float = 1280.0

@export_group("Comportamento da Câmera")
# Distância das bordas visíveis em que a câmera começa a acompanhar
@export var margem_gatilho: float = 200.0 
# Velocidade de acompanhamento da câmera
@export var suavizacao: float = 6.0

@export_group("Limites Laterais")
# Quanto a câmera pode se deslocar no máximo para os lados
@export var limite_camera_min_x: float = 300.0
@export var limite_camera_max_x: float = 420.0

var centro_tela_x: float
var centro_tela_y: float


func _ready() -> void:
	centro_tela_x = largura_tela / 2.0
	centro_tela_y = altura_tela / 2.0
	
	# TRAVA O Y NO CENTRO DA TELA PARA NUNCA DISTORCER O SPAWN
	global_position = Vector2(centro_tela_x, centro_tela_y)
	
	# Garante que a câmera não começa dando um "pulo" no primeiro frame
	reset_smoothing()


func _process(delta: float) -> void:
	if not alvo:
		return
		
	var pos_nave_x = alvo.global_position.x
	var x_alvo_camera = centro_tela_x

	# 1. Nave se aproximando da borda ESQUERDA
	if pos_nave_x < margem_gatilho:
		var deslocamento = pos_nave_x - margem_gatilho
		x_alvo_camera = centro_tela_x + deslocamento

	# 2. Nave se aproximando da borda DIREITA
	elif pos_nave_x > (largura_tela - margem_gatilho):
		var deslocamento = pos_nave_x - (largura_tela - margem_gatilho)
		x_alvo_camera = centro_tela_x + deslocamento

	# 3. Trava nos limites permitidos
	x_alvo_camera = clamp(x_alvo_camera, limite_camera_min_x, limite_camera_max_x)

	# 4. Suaviza APENAS o eixoc X (mantendo o Y estritamente no centro da tela)
	global_position.x = lerp(global_position.x, x_alvo_camera, suavizacao * delta)
	global_position.y = centro_tela_y # Garante Y fixo absoluto
