extends Node

# Lista com todas as fases do jogo (arraste as cenas .tscn no inspetor)
@export var fases: Array[PackedScene] = []

var indice_fase_atual: int = 0
var instancia_fase_atual: Node = null

# Nó contêiner na CenaPrincipal onde a fase vai rodar
@onready var container_fase: Node = $FaseContainer 

func _ready() -> void:
	carregar_fase(indice_fase_atual)

func carregar_fase(indice: int) -> void:
	# 1. Se existir uma fase rodando, limpa da memória
	if instancia_fase_atual:
		instancia_fase_atual.queue_free()
	
	# 2. Verifica se ainda existem fases no Array
	if indice < fases.size():
		instancia_fase_atual = fases[indice].instantiate()
		container_fase.add_child(instancia_fase_atual)
		print("Carregou a fase: ", indice + 1)
	else:
		# Se acabou o array, o jogador zerou o jogo!
		print("Parabéns! Você concluiu todas as fases!")
		# Ex: ir para a tela de vitória / créditos

func proxima_fase() -> void:
	indice_fase_atual += 1
	carregar_fase(indice_fase_atual)
