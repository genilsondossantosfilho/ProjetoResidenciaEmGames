extends CharacterBody2D
## O tripulante-alvo. Patrulha, de vez em quando se distrai e enxerga só à sua frente.

signal foi_roubado

enum Estado { PATRULHA, DISTRAIDO, VIRANDO }

# Valores ajustados para a tela 1584x672 deste projeto.
@export var velocidade := 110.0
## Limites da patrulha em coordenadas globais (eixo X): o mapa inteiro (tela de 1584 px).
## O alvo não colide com nada, então passa por trás do esconderijo.
@export var x_min := 90.0
@export var x_max := 1494.0
@export var alcance_visao := 350.0
@export var altura_visao := 150.0
@export var tempo_ate_distrair := Vector2(4.0, 8.0)
@export var duracao_distracao := Vector2(3.0, 6.0)
## Mecânica nova: chance por segundo de parar e olhar para trás. 0 = desligado.
@export_range(0.0, 1.0) var chance_virar := 0.0
@export var duracao_virada := 1.0
@export var mostrar_visao := true
## Marque se a arte original olha para a ESQUERDA.
@export var arte_olha_para_esquerda := false

var estado := Estado.PATRULHA
var direcao := 1
var ve_jogador := false

var _timer := 0.0
var _jogador: Node2D

@onready var anim: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")
@onready var visual: Sprite2D = get_node_or_null("visual")


func _ready() -> void:
	add_to_group("alvo")
	_timer = randf_range(tempo_ate_distrair.x, tempo_ate_distrair.y)


func _physics_process(delta: float) -> void:
	if _jogador == null:
		_jogador = get_tree().get_first_node_in_group("jogador")

	_timer -= delta
	match estado:
		Estado.PATRULHA:
			velocity = Vector2(direcao * velocidade, 0.0)
			move_and_slide()
			if global_position.x >= x_max and direcao > 0:
				direcao = -1
			elif global_position.x <= x_min and direcao < 0:
				direcao = 1
			if _timer <= 0.0:
				_mudar_estado(Estado.DISTRAIDO, randf_range(duracao_distracao.x, duracao_distracao.y))
			elif chance_virar > 0.0 and randf() < chance_virar * delta:
				_mudar_estado(Estado.VIRANDO, duracao_virada)
		Estado.DISTRAIDO:
			velocity = Vector2.ZERO
			if _timer <= 0.0:
				_mudar_estado(Estado.PATRULHA, randf_range(tempo_ate_distrair.x, tempo_ate_distrair.y))
		Estado.VIRANDO:
			velocity = Vector2.ZERO
			if _timer <= 0.0:
				_mudar_estado(Estado.PATRULHA, randf_range(tempo_ate_distrair.x, tempo_ate_distrair.y))

	_atualizar_visao()
	_atualizar_visual()
	if mostrar_visao:
		queue_redraw()


func pode_ser_roubado() -> bool:
	return estado == Estado.DISTRAIDO


func ser_roubado() -> void:
	foi_roubado.emit()


func _mudar_estado(novo: Estado, tempo: float) -> void:
	estado = novo
	_timer = tempo


func _direcao_olhar() -> int:
	return -direcao if estado == Estado.VIRANDO else direcao


func _atualizar_visao() -> void:
	ve_jogador = false
	if estado == Estado.DISTRAIDO or _jogador == null:
		return
	if _jogador.escondido or _jogador.disfarcado:
		return
	var d := _jogador.global_position - global_position
	if signf(d.x) == float(_direcao_olhar()) and absf(d.x) <= alcance_visao and absf(d.y) <= altura_visao:
		ve_jogador = true


## Animações esperadas se usarem AnimatedSprite2D: walk, distraido, olhando (opcionais).
func _atualizar_visual() -> void:
	var flip := (_direcao_olhar() < 0) != arte_olha_para_esquerda
	if visual:
		visual.flip_h = flip
	if anim == null or anim.sprite_frames == null:
		return
	anim.flip_h = flip
	var nome := "walk"
	if estado == Estado.DISTRAIDO:
		nome = "distraido"
	elif estado == Estado.VIRANDO:
		nome = "olhando"
	if anim.sprite_frames.has_animation(nome) and anim.animation != nome:
		anim.play(nome)


func _draw() -> void:
	if not mostrar_visao or estado == Estado.DISTRAIDO:
		return
	var f := float(_direcao_olhar())
	var cor := Color(1.0, 0.2, 0.2, 0.30 if ve_jogador else 0.12)
	draw_colored_polygon(PackedVector2Array([
		Vector2.ZERO,
		Vector2(f * alcance_visao, -altura_visao),
		Vector2(f * alcance_visao, altura_visao),
	]), cor)
