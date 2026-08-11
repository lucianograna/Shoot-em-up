extends MovimentoBase
class_name MovimentoPassarReto

@export var velocidade_y: float = 600.0
@export var velocidade_x: float = 140.0

var posicao_inicial_x: float = 0.0
var direcao_x: float = 0.0
var _inicializado: bool = false


func inicializar(inimigo: InimigoBasico) -> void:
	posicao_inicial_x = inimigo.global_position.x
	
	if posicao_inicial_x < 300.0:
		direcao_x = 1.0 
	elif posicao_inicial_x < 1000.0:
		direcao_x = -1.0
	else:
		direcao_x = 0.0
		
	_inicializado = true


func atualizar_movimento(inimigo: InimigoBasico, delta: float) -> void:	
	if not _inicializado:
		inicializar(inimigo)
	
	inimigo.global_position.y += velocidade_y * delta
	inimigo.global_position.x += (velocidade_x * direcao_x) * delta
	
