extends Resource
class_name InimigoData

@export_group("Visual")
@export var nome: String = "Inimigo"
@export var sprite_texture: Texture2D

@export_group("Atributos")
@export var vida_maxima: int = 7
@export var dano_contato: int = 1
@export var quantidade_xp: int = 1
@export var min_orbes_xp: int = 2
@export var max_orbes_xp: int = 4

@export_group("Movimentação")
@export var padrao_movimento: MovimentoBase

@export_group("Ataque")
@export var cena_tiro: PackedScene
@export var cadencia_base: float = 1.0
@export var dano_tiro: int = 1
