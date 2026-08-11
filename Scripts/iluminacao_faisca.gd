class_name HitFeedback
extends CanvasGroup

@export_group("Configurações da Luz")
@export var energia_maxima: float = 2.5
@export var duracao_brilho: float = 0.12

@onready var luz_impacto: PointLight2D = $PointLight2D

func _ready() -> void:

	if luz_impacto:
		luz_impacto.energy = 0.0

func aplicar_impacto(posicao_global: Vector2, duracao_override: float = -1.0) -> void:
	if not luz_impacto:
		return
		
	# Força a luz a ficar visível e ativa imediatamente
	luz_impacto.visible = true
	luz_impacto.enabled = true
	luz_impacto.global_position = posicao_global
	luz_impacto.energy = energia_maxima
	
	
	# Mata qualquer tween anterior da luz para evitar conflitos
	var tween = create_tween()
	var tempo_efetivo = duracao_override if duracao_override > 0.0 else duracao_brilho
	
	tween.tween_property(luz_impacto, "energy", 0.0, tempo_efetivo)
	tween.tween_callback(func(): 
		if is_instance_valid(luz_impacto):
			luz_impacto.enabled = false
	)
		
