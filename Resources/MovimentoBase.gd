extends Resource
class_name MovimentoBase

## Função genérica que cada tipo de movimento vai sobrescrever
func atualizar_movimento(inimigo: InimigoBasico, delta: float) -> void:
	pass
