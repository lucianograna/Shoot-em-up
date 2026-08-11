extends Line2D

@export var marker_alvo: Marker2D
@export var tamanho_maximo: int = 10

# Opcional: Se quiser desativar o rastro do inimigo em momentos específicos (ex: ao morrer)
var ativo: bool = true

func _process(_delta: float) -> void:
	if not is_instance_valid(marker_alvo):
		return
	
	if ativo:
		# Adiciona a posição do marker do propulsor arredondada ao pixel
		add_point(marker_alvo.global_position.round())
		
		# Mantém o rastro no tamanho configurado
		while get_point_count() > tamanho_maximo:
			remove_point(0)
	else:
		# Consome o rastro existente caso 'ativo' seja mudado para false
		if get_point_count() > 0:
			remove_point(0)
