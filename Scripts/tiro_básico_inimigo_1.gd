extends Area2D

enum Lado { ESQUERDA = -1, DIREITA = 1, ALEATORIO = 0 }

const FAISCA_CENA = preload("res://Scenes/faiscas.tscn")

@export var velocidade: float = 900.0
@export var forca_curva: float = 0.0          # Graus/s de curvatura na trajetória
@export var angulo_inicial_graus: float = 0.0 # Angulação do disparo inicial
@export var lado_inicial: Lado = Lado.ALEATORIO

var direcao: Vector2 = Vector2.DOWN
var dano_do_tiro: int = 1  ## Armazena o dano injetado pelo inimigo/arma que disparou

@onready var tiro = $Line2D


func _ready() -> void:
	tiro.clear_points()
	
	# Adiciona os pontos (aumentei um pouco o comprimento de 30 para 50 para o feixe ficar mais estilizado)
	tiro.add_point(Vector2(0, 0))   # Ponta
	tiro.add_point(Vector2(0, -50))  # Cauda
	
	# Define a espessura da linha
	tiro.width = 5.0 # Aumente a largura para dar espaço de ver as bordas azuis!
	
	# Pontas retas para não deformar o UV do Shader nas extremidades
	tiro.begin_cap_mode = Line2D.LINE_CAP_NONE
	tiro.end_cap_mode = Line2D.LINE_CAP_NONE
	z_index = 10
	
	var multiplicador: float = float(lado_inicial)
	if lado_inicial == Lado.ALEATORIO:
		multiplicador = 1.0 if randf() > 0.5 else -1.0
	
	forca_curva *= multiplicador
	var angulo_final = angulo_inicial_graus * multiplicador
	
	direcao = Vector2.DOWN.rotated(deg_to_rad(angulo_final))


func _physics_process(delta: float) -> void:
	direcao = direcao.rotated(deg_to_rad(forca_curva * delta))
	
	position += direcao * velocidade * delta
	
	if position.y > 1590 or position.y < -50 or position.x < -50 or position.x > 770:
		queue_free()


func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("jogador"):
		# 1. Aplica o Dano no Jogador
		PlayerStats.receber_dano(dano_do_tiro)
		
		# 2. Acende a luz do impacto na lataria do Jogador
		_aplicar_brilho_no_jogador(area)
		
		# 3. Solta as faíscas
		criar_faisca()
		
		queue_free()


func _aplicar_brilho_no_jogador(jogador: Area2D) -> void:
	# Procura o nó CanvasGroup dentro do Jogador
	var canvas_group = jogador.get_node_or_null("CanvasGroup")
	
	if canvas_group:
		# Se tiver o script com a função de aplicar impacto
		if canvas_group.has_method("aplicar_impacto"):
			canvas_group.aplicar_impacto(global_position)
		else:
			# Caso a luz esteja direto no CanvasGroup sem o script dedicado
			var luz = canvas_group.get_node_or_null("PointLight2D") as PointLight2D
			if luz:
				luz.global_position = global_position
				var tween = jogador.create_tween()
				luz.energy = 2.5
				tween.tween_property(luz, "energy", 0.0, 0.12)


func criar_faisca() -> void:
	var faisca = FAISCA_CENA.instantiate()
	
	# Posiciona na colisão e define a direção para CIMA (o tiro vem de cima e rebate para cima)
	faisca.global_position = global_position
	faisca.definir_direcao(faisca.DirecaoImpacto.CIMA)
	
	get_tree().current_scene.add_child(faisca)
