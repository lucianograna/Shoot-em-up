extends PointLight2D

@onready var nave: Node2D = get_parent()

# Variáveis para controlar a suavidade da transição
var energia_atual: float = 0.6
var cor_atual: Color = Color("ffaa55")

func _ready() -> void:
	self.enabled = true
	self.color = cor_atual
	self.energy = energia_atual
	position = Vector2(0.0, 40.0)

func _process(delta: float) -> void:
	self.enabled = true
	var esta_andando: bool = false
	if nave and "velocidade_atual" in nave:
		esta_andando = nave.velocidade_atual.length() > 5.0
	
	var energia_alvo: float = 0.6
	var cor_alvo: Color = Color("ffaa55")
	
	if esta_andando:
		energia_alvo = 5
		cor_alvo = Color("ffaa55")
	else:
		energia_alvo = 2 + sin(Time.get_ticks_msec() * 0.005) * 1
		cor_alvo = Color("ffaa55")
	
	energia_atual = lerp(energia_atual, energia_alvo, 20.0 * delta)
	cor_atual = cor_atual.lerp(cor_alvo, 20.0 * delta)
	
	self.energy = energia_atual
	self.color = cor_atual
