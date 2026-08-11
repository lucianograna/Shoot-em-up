extends Line2D

@export var marker_alvo: Marker2D
@export var tamanho_maximo: int = 10

var ativo: bool = true

func _process(_delta: float) -> void:
	if not is_instance_valid(marker_alvo):
		return
	
	if ativo:
		# Se a nave NÃO está dando ré, desenha o rastro normalmente
		add_point(marker_alvo.global_position.round())
		
		while get_point_count() > tamanho_maximo:
			remove_point(0)
	else:
		# Se deu ré, apaga o rastro rapidamente
		if get_point_count() > 0:
			remove_point(0)		
