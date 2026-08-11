extends ColorRect

@export_group("Filtro Noturno (Base)")
@export var cor_filtro_escuro: Color = Color("121824") # Tom bem escuro para o ambiente
@export_range(0.0, 1.0) var escuridao_base: float = 0.55 # Ajuste o quão escuro fica o jogo

@export_group("Relâmpago")
@export var cor_flash: Color = Color("e0f7fa") # Branco/ciano brilhante


func _ready() -> void:
	# Define a cor e opacidade escura base do jogo
	color = cor_filtro_escuro
	color.a = escuridao_base
	z_index = 9


func disparar_efeito_relampago() -> void:
	var mat_add = CanvasItemMaterial.new()
	mat_add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	
	var mat_mix = CanvasItemMaterial.new()
	mat_mix.blend_mode = CanvasItemMaterial.BLEND_MODE_MIX

	var tween = create_tween()

	# 1. Muda para modo ADD e coloca a cor do flash em 100%
	tween.tween_callback(func(): 
		material = mat_add
		color = cor_flash
		color.a = 1.0
	)
	
	# Primeiras piscadas rápidas (0.02s e 0.03s)
	tween.tween_interval(0.02)
	tween.tween_property(self, "color:a", 0.2, 0.03)
	
	
	# 2. Esmaece o flash
	tween.tween_property(self, "color:a", 0.0, 0.15)
	tween.tween_property(self, "color:a", 0.2, 0.03)
	tween.tween_property(self, "color:a", 0.0, 0.15)
	
	# 3. Restaura o filtro escuro normal do jogo (Modo MIX)
	tween.tween_callback(func():
		material = mat_mix
		color = cor_filtro_escuro
		color.a = escuridao_base
	)
	
