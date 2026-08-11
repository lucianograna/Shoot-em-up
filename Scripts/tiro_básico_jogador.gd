extends Area2D

@export var velocidade: float = 900.0
@export var dano: int = 0

@onready var sprite = $Sprite2D
@onready var tiro = $Line2D

const FAISCA_CENA = preload("res://Scenes/faiscas.tscn")

func _ready():
	# Limpa pontos pré-existentes
	tiro.clear_points()
	
	# Adiciona os pontos (aumentei um pouco o comprimento de 30 para 50 para o feixe ficar mais estilizado)
	tiro.add_point(Vector2(0, 0))   # Ponta
	tiro.add_point(Vector2(0, 50))  # Cauda
	
	# Define a espessura da linha
	tiro.width = 5.0 # Aumente a largura para dar espaço de ver as bordas azuis!
	
	# Pontas retas para não deformar o UV do Shader nas extremidades
	tiro.begin_cap_mode = Line2D.LINE_CAP_NONE
	tiro.end_cap_mode = Line2D.LINE_CAP_NONE
	
	z_index = 10

func _physics_process(delta):
	# Move o projétil para a direção para onde ele está apontado
	position += Vector2.UP.rotated(rotation) * velocidade * delta
	
	# Destrói o projétil ao sair da tela
	if position.y < -50 or position.y > 2000 or position.x < -50 or position.x > 770:
		queue_free()

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("inimigo"):
		set_deferred("monitoring", false)
		
		# 1. Aplica o Dano no Inimigo
		if area.has_method("receber_dano"):
			area.receber_dano(dano)
		
		# 2. Tenta disparar a luz no CanvasGroup do inimigo
		_aplicar_brilho_no_inimigo(area)
		
		# 3. Spawna as faíscas soltas no mapa
		criar_faisca()
		
		queue_free()

func _aplicar_brilho_no_inimigo(inimigo: Area2D) -> void:
	# Procura o nó CanvasGroup dentro do inimigo
	var canvas_group = inimigo.get_node_or_null("CanvasGroup")
	
	if canvas_group:
		# Verifica se o CanvasGroup tem a função de aplicar impacto
		if canvas_group.has_method("aplicar_impacto"):
			canvas_group.aplicar_impacto(global_position)
		else:
			# Caso você tenha colocado a luz direto no CanvasGroup sem o script próprio
			var luz = canvas_group.get_node_or_null("PointLight2D") as PointLight2D
			if luz:
				luz.global_position = global_position
				var tween = inimigo.create_tween()
				luz.energy = 2.5
				tween.tween_property(luz, "energy", 0.0, 0.12)

func criar_faisca() -> void:
	var faisca = FAISCA_CENA.instantiate()
	
	# Posiciona as faíscas no ponto de colisão
	faisca.global_position = global_position + Vector2(0, -30)
	faisca.definir_direcao(faisca.DirecaoImpacto.BAIXO)
	
	get_tree().current_scene.add_child(faisca)
