extends MovimentoBase
class_name MovimentoPerseguir

@export var suavidade_curva: float = 5.0 ## Quão rápido ele vira na direção da nave

func atualizar_movimento(inimigo: InimigoBasico, delta: float) -> void:
	var vel = 500.0
	var player = inimigo.alvo_player
	
	if player and is_instance_valid(player):
		# Calcula a direção apontando para o jogador
		var direcao_desejada = (player.global_position - inimigo.global_position).normalized()
		# Interpola suavemente na direção do player
		inimigo.global_position += direcao_desejada * vel * delta
	else:
		# Se o player não existir/morrer, continua descendo reto
		inimigo.global_position.y += vel * delta
