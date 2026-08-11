extends MovimentoBase
class_name MovimentoOnda

@export_group("Parâmetros de Descida")
@export var velocidade_descida: float = 500.0
@export var parada_y_min: float = 200.0
@export var parada_y_max: float = 500.0

@export_group("Parâmetros da Onda")
@export var amplitude: float = 40.0
@export var frequencia: float = 3.0

var _tempo_acumulado: float = 0.0
var _altura_parada_sorteada: float = 0.0 # Guardará o valor individual desta nave
var _inicializado = false
var _onda = true


func inicializar(inimigo: InimigoBasico) -> void:
	_altura_parada_sorteada = randf_range(parada_y_min, parada_y_max)
	inimigo._posicao_x_inicial = inimigo.global_position.x
	_inicializado = true


func atualizar_movimento(inimigo: InimigoBasico, delta: float) -> void:
	if not _inicializado:
		inicializar(inimigo)
	# FREIO: Checa contra a altura sorteada individualmente
	if inimigo.global_position.y >= _altura_parada_sorteada:
		_onda = false
		inimigo.global_position.y = _altura_parada_sorteada
		return

	
	if _onda:
		_tempo_acumulado += delta * frequencia
		inimigo.global_position.y += velocidade_descida * delta
	
		var offset_x = sin(_tempo_acumulado) * amplitude
		inimigo.global_position.x = inimigo._posicao_x_inicial + offset_x
