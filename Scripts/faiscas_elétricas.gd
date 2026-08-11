@tool
extends CPUParticles2D

@export_group("Comportamento do Raio")
@export var velocidade_impacto: float = 300.0
@export var desaceleracao: float = 400.0

func _ready() -> void:
	z_as_relative = false
	z_index = 100
	_configurar_padrao_eletrico()
	
	if not Engine.is_editor_hint():
		# Garante que o material usa o modo ADD para brilhar (caso o shader não tenha o hint)
		if material is ShaderMaterial:
			var mat = material as ShaderMaterial
			# Opcional: se quiser garantir pelo código se não setar no inspector
			pass

func _configurar_padrao_eletrico() -> void:
	one_shot = true
	explosiveness = 1.0
	lifetime = 0.8
	amount = 7
	
	spread = 180.0
	gravity = Vector2.ZERO
	
	initial_velocity_min = velocidade_impacto * 0.3
	initial_velocity_max = velocidade_impacto * 0.6
	damping_min = desaceleracao * 0.8
	damping_max = desaceleracao
	
	var curva_escala = Curve.new()
	curva_escala.add_point(Vector2(0.0, 1.5))
	curva_escala.add_point(Vector2(1.0, 0.0))
	scale_amount_curve = curva_escala

func configurar_e_disparar(pos: Vector2) -> void:
	global_position = pos
	if not Engine.is_editor_hint():
		restart()
		emitting = true
		await get_tree().create_timer(lifetime).timeout
		queue_free()
