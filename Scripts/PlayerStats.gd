extends Node

var vida = 10
var vida_maxima = 10
var escudo = 3
var escudo_maximo = 10
var dano = 1
var xp = 0
var xp_maximo = 10

func receber_dano(dano_recebido: float) -> void:
	GameEvents.jogador_tomou_dano.emit()
	if escudo > 0:
		if escudo >= dano_recebido:
			escudo -= dano_recebido
			dano_recebido = 0
		else:
			dano_recebido -= escudo
			escudo = 0
			
	if dano_recebido > 0:
		vida -= dano_recebido
		
	if vida <= 0:
		vida = 0
		print("perdeu")
		
func adicionar_xp(xp_recebida):
	xp += xp_recebida		
	print(xp)
