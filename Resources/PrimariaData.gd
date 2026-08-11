class_name PrimariaData
extends Resource

@export var nome: String = ""

# Troque "@export var cena: PackedScene" por isto:
@export_file("*.tscn") var cena_habilidade: String = ""

@export var dano_base: float = 0.0
@export var cadencia_base: float = 0.0
@export var quantidade_saltos: int = 3
