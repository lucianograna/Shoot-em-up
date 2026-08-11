class_name RaioEletrico
extends Node2D

const CENA_FAISCA = preload("res://Scenes/FaiscasEletricas.tscn")

# --- EXPORTS & CONFIGURAÇÕES ---
@export_group("Configurações do Raio")
@export var velocidade_textura: float = 2.0
@export var fps_animacao_raio: float = 15.0 # Taxa de quadros travada para o raio (Pixel Art)
@export var tamanho_pixel_snap: float = 2.0 # Tamanho do "pixel" para travar os vértices

@export_group("Largura dos Efeitos")
@export var largura_base_line: float = 12.0
@export var largura_base_rebarbas: float = 4.0

# --- VARIÁVEIS DE ESTADO ---
var saltos_maximos: int = 3
var dano_base: float = 0.0
var cadeia_de_alvos: Array = []
var inimigos_atingidos: Array = []
var origem_atual: Vector2
var progresso_textura: float = 0.0
var jogador_alvo: Node2D = null
var _encerrado: bool = false # Evita encerramento duplo
var _inicializado: bool = false # Trava de segurança para esperar os dados do Resource

# Controle de taxa de atualização de quadros para a deformação do raio
var acumulador_fps_raio: float = 0.0

# Armazena os pares de pontos das rebarbas geradas no frame atual
var pontos_rebarbas_atuais: PackedVector2Array = []

# --- CACHE DE NÓS ---
@onready var line: Line2D = $Line2D
@onready var line_rebarbas: Line2D = $Line2D/Line2D_Rebarbas
@onready var particulas = $ParticulaRastro
@onready var timer_saltos: Timer = $Timer


# ==========================================
# CICLO DE VIDA & INICIALIZAÇÃO
# ==========================================

func _ready() -> void:
	if Engine.is_editor_hint():
		return

	_buscar_jogador()
	origem_atual = global_position
	
	await get_tree().process_frame
	
	# Se nenhuma classe chamou inicializar() externamente, roda com os valores padrão
	if is_inside_tree() and not _encerrado and not _inicializado:
		ajustar_trajetoria_raio()


func inicializar(posicao_inicial: Vector2, dados = null) -> void:
	_inicializado = true
	global_position = posicao_inicial
	origem_atual = posicao_inicial
	
	if dados:
		if "quantidade_saltos" in dados:
			saltos_maximos = dados.quantidade_saltos
		if "dano_base" in dados:
			dano_base = dados.dano_base

	if is_inside_tree() and not _encerrado:
		ajustar_trajetoria_raio()


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return

	_seguir_jogador()
	_atualizar_shader_textura(delta)
	
	# Trava a atualização da forma do raio a um FPS baixo (estilo Pixel Art)
	acumulador_fps_raio += delta
	var intervalo_frame = 1.0 / fps_animacao_raio
	if acumulador_fps_raio >= intervalo_frame:
		acumulador_fps_raio = fmod(acumulador_fps_raio, intervalo_frame)
		_gerar_pontos_raio()
		_atualizar_efeitos_visuais()
		
	queue_redraw()


func _draw() -> void:
	if Engine.is_editor_hint():
		return

	# Fallback visual caso o Line2D de rebarbas não esteja configurado
	if not is_instance_valid(line_rebarbas) and pontos_rebarbas_atuais.size() >= 2:
		for i in range(0, pontos_rebarbas_atuais.size() - 1, 2):
			var p_inicio = pontos_rebarbas_atuais[i]
			var p_fim = pontos_rebarbas_atuais[i + 1]
			draw_line(p_inicio, p_fim, Color(0.2, 0.6, 1.0, 0.8), largura_base_rebarbas)


# ==========================================
# FUNÇÕES DE PIXEL ART & ALINHAMENTO
# ==========================================

func _snappear_ponto(ponto: Vector2) -> Vector2:
	return ponto.snapped(Vector2(tamanho_pixel_snap, tamanho_pixel_snap))


# ==========================================
# LÓGICA DE MOVIMENTO E ALVOS
# ==========================================

func _buscar_jogador() -> void:
	if not is_inside_tree():
		return
		
	var jogadores = get_tree().get_nodes_in_group("jogador")
	if not jogadores.is_empty():
		jogador_alvo = jogadores[0]


func _seguir_jogador() -> void:
	if is_instance_valid(jogador_alvo) and not jogador_alvo.is_queued_for_deletion():
		global_position = _snappear_ponto(jogador_alvo.global_position + Vector2(0, -42))


func ajustar_trajetoria_raio() -> void:
	if _encerrado:
		return

	if saltos_maximos <= 0 or not is_inside_tree():
		_encerrar_e_aplicar_dano()
		return

	cadeia_de_alvos = cadeia_de_alvos.filter(func(a): return is_instance_valid(a) and not a.is_queued_for_deletion())
	inimigos_atingidos = inimigos_atingidos.filter(func(a): return is_instance_valid(a) and not a.is_queued_for_deletion())

	var inimigos = get_tree().get_nodes_in_group("inimigo")
	var inimigos_vivos = inimigos.filter(func(i): return is_instance_valid(i) and not i.is_queued_for_deletion())

	if inimigos_vivos.is_empty():
		_encerrar_e_aplicar_dano()
		return

	var ponto_referencia: Vector2 = global_position if cadeia_de_alvos.is_empty() else cadeia_de_alvos.back().global_position

	var inimigo_escolhido: Node2D = null
	var menor_distancia: float = INF

	for inimigo in inimigos_vivos:
		if not inimigo in inimigos_atingidos:
			var dist = ponto_referencia.distance_to(inimigo.global_position)
			if dist < menor_distancia:
				menor_distancia = dist
				inimigo_escolhido = inimigo

	if not is_instance_valid(inimigo_escolhido):
		menor_distancia = INF
		for inimigo in inimigos_vivos:
			var dist = ponto_referencia.distance_to(inimigo.global_position)
			if dist < menor_distancia:
				menor_distancia = dist
				inimigo_escolhido = inimigo

	if not is_instance_valid(inimigo_escolhido):
		_encerrar_e_aplicar_dano()
		return

	cadeia_de_alvos.append(inimigo_escolhido)
	inimigos_atingidos.append(inimigo_escolhido)
	origem_atual = inimigo_escolhido.global_position
	
	aplicar_brilho_em_todos_inimigos(1.0)
	
	saltos_maximos -= 1

	if saltos_maximos <= 0:
		_encerrar_e_aplicar_dano()
	else:
		if is_instance_valid(timer_saltos) and timer_saltos.is_stopped():
			timer_saltos.start()


func _on_timer_timeout() -> void:
	if _encerrado:
		return

	if saltos_maximos > 0:
		ajustar_trajetoria_raio()
	else:
		_encerrar_e_aplicar_dano()


func _encerrar_e_aplicar_dano() -> void:
	if _encerrado:
		return
		
	_encerrado = true

	if is_instance_valid(timer_saltos) and not timer_saltos.is_stopped():
		timer_saltos.stop()

	await get_tree().create_timer(1.0).timeout
	
	if not is_inside_tree():
		return

	_aplicar_dano_em_lote()
	queue_free()


func _aplicar_dano_em_lote() -> void:
	for inimigo in inimigos_atingidos:
		if is_instance_valid(inimigo) and not inimigo.is_queued_for_deletion():
			if inimigo.has_method("receber_dano"):
				inimigo.receber_dano(dano_base)


# ==========================================
# MONTAGEM DOS PONTOS VISUAIS E RAMIFICAÇÕES
# ==========================================

func _gerar_pontos_raio() -> void:
	var nova_linha: PackedVector2Array = [_snappear_ponto(Vector2.ZERO)]
	pontos_rebarbas_atuais.clear()
	
	var ponto_anterior = Vector2.ZERO
	
	for alvo in cadeia_de_alvos:
		if not is_instance_valid(alvo) or alvo.is_queued_for_deletion():
			continue
			
		var ponto_alvo = _snappear_ponto(to_local(alvo.global_position))
		var direcao = ponto_anterior.direction_to(ponto_alvo)
		var distancia_total = ponto_anterior.distance_to(ponto_alvo)
		
		var segmentos = clamp(int(distancia_total / 20.0), 2, 50)
		var tamanho_segmento = distancia_total / segmentos
		var fator_escala = clamp(distancia_total / 200.0, 0.2, 1.0)
		
		for i in range(1, segmentos):
			var ponto_base = ponto_anterior + (direcao * (tamanho_segmento * i))
			var perpendicular = Vector2(-direcao.y, direcao.x)
			var desvio_lateral = randf_range(-15.0, 15.0) * fator_escala
			
			var ponto_com_zigue_zague = _snappear_ponto(ponto_base + (perpendicular * desvio_lateral))
			
			nova_linha.append(ponto_com_zigue_zague)
			_tentar_spawnar_faisca(ponto_com_zigue_zague)
			
			# Geração direta das ramificações/rebarbas como braços do raio
			_gerar_rebarba_no_vertice(ponto_com_zigue_zague, perpendicular, fator_escala)
		
		nova_linha.append(ponto_alvo)
		_gerar_espiral_impacto(ponto_alvo, nova_linha)
		
		ponto_anterior = ponto_alvo
			
	if line:
		line.points = nova_linha

	if line_rebarbas:
		line_rebarbas.points = pontos_rebarbas_atuais


func _gerar_rebarba_no_vertice(ponto_base: Vector2, perpendicular: Vector2, fator_escala: float) -> void:
	# 15% de chance de ramificar em direção a um inimigo secundário
	if randf() < 0.15:
		var outro_inimigo = _buscar_inimigo_secundario_proximo(ponto_base)
		if is_instance_valid(outro_inimigo) and not outro_inimigo.is_queued_for_deletion():
			var ponto_alvo_secundario = _snappear_ponto(to_local(outro_inimigo.global_position))
			pontos_rebarbas_atuais.append(ponto_base)
			pontos_rebarbas_atuais.append(ponto_alvo_secundario)
			return

	# 40% de chance de gerar um braço lateral de volume
	if randf() < 0.40:
		var lado = 1.0 if randf() > 0.5 else -1.0
		var direcao_rebarba = (perpendicular * lado) + Vector2(randf_range(-0.3, 0.3), randf_range(-0.3, 0.3))
		var comprimento_rebarba = randf_range(8.0, 22.0) * fator_escala
		var ponto_final = _snappear_ponto(ponto_base + (direcao_rebarba.normalized() * comprimento_rebarba))
		
		pontos_rebarbas_atuais.append(ponto_base)
		pontos_rebarbas_atuais.append(ponto_final)


func _gerar_espiral_impacto(ponto_alvo: Vector2, nova_linha: PackedVector2Array) -> void:
	var raio_nave = 18.0
	var voltas_embolo = 4
	
	for j in range(voltas_embolo):
		var angulo = (float(j) / float(voltas_embolo)) * TAU + randf_range(-0.4, 0.4)
		var desvio_raio = raio_nave + randf_range(-6.0, 6.0)
		var ponto_embolo = ponto_alvo + Vector2(cos(angulo), sin(angulo)) * desvio_raio
		
		nova_linha.append(_snappear_ponto(ponto_embolo))


func _tentar_spawnar_faisca(posicao_local: Vector2) -> void:
	if randf() < 0.02 and is_inside_tree():
		var faisca = CENA_FAISCA.instantiate()
		var cena_atual = get_tree().current_scene
		if is_instance_valid(cena_atual):
			cena_atual.add_child(faisca)
			
			var posicao_mundo = _snappear_ponto(global_transform * posicao_local)
			if faisca.has_method("configurar_e_disparar"):
				faisca.configurar_e_disparar(posicao_mundo)
			else:
				faisca.global_position = posicao_mundo


# ==========================================
# EFEITOS VISUAIS E ILUMINAÇÃO
# ==========================================

func _atualizar_shader_textura(delta: float) -> void:
	progresso_textura += velocidade_textura * delta
	
	if line and line.material is ShaderMaterial:
		line.material.set_shader_parameter("velocidade_offset", progresso_textura)
	
	if line_rebarbas and line_rebarbas.material is ShaderMaterial:
		line_rebarbas.material.set_shader_parameter("velocidade_offset", progresso_textura)


func _atualizar_efeitos_visuais() -> void:
	var variacao_largura = randf_range(1.0, 1.2)
	var opacidade_flicker = randf_range(0.85, 1.0)
	
	if line:
		line.width = largura_base_line * variacao_largura
		line.modulate.a = opacidade_flicker
		
	if line_rebarbas:
		line_rebarbas.width = largura_base_rebarbas * variacao_largura
		line_rebarbas.modulate.a = opacidade_flicker


func aplicar_brilho_em_todos_inimigos(duracao_flash: float = 10.0) -> void:
	for inimigo in cadeia_de_alvos:
		if is_instance_valid(inimigo) and not inimigo.is_queued_for_deletion():
			_gerenciar_luz_alvo(inimigo, duracao_flash, Vector2.ZERO)
			
	if is_instance_valid(jogador_alvo) and not jogador_alvo.is_queued_for_deletion():	
		_gerenciar_luz_alvo(jogador_alvo, duracao_flash, Vector2(0, -20))


func _gerenciar_luz_alvo(alvo: Node, duracao_flash: float, offset: Vector2) -> void:
	if not is_instance_valid(alvo) or alvo.is_queued_for_deletion():
		return

	var canvas_group = alvo.get_node_or_null("CanvasGroup")
	if not canvas_group:
		return

	var posicao_com_offset = _snappear_ponto(alvo.global_position + offset)

	if canvas_group.has_method("aplicar_impacto"):
		canvas_group.aplicar_impacto(posicao_com_offset, duracao_flash)
		return

	var luz = canvas_group.get_node_or_null("PointLight2D") as PointLight2D
	if not luz:
		return

	if luz.has_meta("tween_ativo"):
		var antigo_tween = luz.get_meta("tween_ativo") as Tween
		if is_instance_valid(antigo_tween):
			antigo_tween.kill()

	luz.global_position = posicao_com_offset
	luz.enabled = true
	luz.energy = 4.0
	
	var tween = alvo.create_tween()
	luz.set_meta("tween_ativo", tween)
	
	tween.tween_property(luz, "energy", 0.0, duracao_flash)
	tween.tween_callback(func():
		if is_instance_valid(luz):
			luz.enabled = false
	)


func _buscar_inimigo_secundario_proximo(ponto_local_origem: Vector2) -> Node2D:
	if not is_inside_tree():
		return null
		
	var posicao_mundo = global_transform * ponto_local_origem
	var inimigos = get_tree().get_nodes_in_group("inimigo")
	
	# Raio de busca mais contido para evitar que a rebarba atravesse a tela
	var distancia_maxima = 110.0 
	var inimigo_mais_proximo: Node2D = null
	var menor_distancia: float = distancia_maxima
	
	for inimigo in inimigos:
		if is_instance_valid(inimigo) and not inimigo.is_queued_for_deletion():
			# Evita ramificar para alvos que já fazem parte do raio principal
			if inimigo in cadeia_de_alvos:
				continue
				
			var dist = posicao_mundo.distance_to(inimigo.global_position)
			if dist < menor_distancia:
				menor_distancia = dist
				inimigo_mais_proximo = inimigo
				
	return inimigo_mais_proximo
