extends AnimatedSprite2D  # ou Node2D, se o nó raiz for Node2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var luz = $PointLight2D

func _ready() -> void:
	luz.enabled = true
	luz.energy = 2.0
	# Conecta o sinal diretamente por código por segurança ou usa o await
	play("explosao") # Nome da sua animação de explosão
	animation_finished.connect(_on_animation_finished)

func _on_animation_finished() -> void:
	queue_free()
