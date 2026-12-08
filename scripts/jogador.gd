extends CharacterBody2D
## O alien. Anda para os lados, copia a aparência do alvo e se esconde.

const Acoes := preload("res://scripts/acoes.gd")

signal disfarce_roubado
signal disfarce_acabou
signal mensagem(texto: String)

# Valores já ajustados para a tela 1584x672 deste projeto.
@export var velocidade := 230.0
@export var distancia_roubo := 155.0
## 0 = a aparência copiada dura para sempre.
@export var tempo_disfarce := 0.0
## Aparência do alvo (arraste alvo1.png aqui) e escala dela.
@export var textura_disfarce: Texture2D
@export var escala_disfarce := Vector2(0.1, 0.1)
## Marque se a arte original olha para a ESQUERDA.
@export var arte_olha_para_esquerda := false

var disfarcado := false
var escondido := false

var _esconderijos := 0
var _tempo_restante := 0.0
var _parado := false
var _tex_original: Texture2D
var _escala_original := Vector2.ONE
var _pes_y := 0.0

@onready var anim: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")
@onready var visual: Sprite2D = get_node_or_null("visual")


func _ready() -> void:
	Acoes.garantir()
	add_to_group("jogador")
	if visual and visual.texture:
		_tex_original = visual.texture
		_escala_original = visual.scale
		_pes_y = visual.position.y + visual.texture.get_height() * visual.scale.y * 0.5


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if _parado:
		velocity.x = 0.0
		move_and_slide()
		return

	var dir := Input.get_axis("esquerda", "direita")
	velocity.x = dir * velocidade
	move_and_slide()

	if Input.is_action_just_pressed("roubar"):
		_tentar_roubar()

	if disfarcado and tempo_disfarce > 0.0:
		_tempo_restante -= delta
		if _tempo_restante <= 0.0:
			disfarcado = false
			_aplicar_aparencia(false)
			disfarce_acabou.emit()

	_atualizar_visual(dir)


func _tentar_roubar() -> void:
	if disfarcado:
		mensagem.emit("Você já copiou a aparência do alvo!")
		return
	var proximo = null
	for alvo in get_tree().get_nodes_in_group("alvo"):
		if global_position.distance_to(alvo.global_position) <= distancia_roubo:
			proximo = alvo
			break
	if proximo == null:
		mensagem.emit("Chegue mais perto do alvo")
		return
	if not proximo.pode_ser_roubado():
		mensagem.emit("O alvo está olhando! Espere ele se distrair")
		return
	proximo.ser_roubado()
	disfarcado = true
	_tempo_restante = tempo_disfarce
	_aplicar_aparencia(true)
	disfarce_roubado.emit()
	mensagem.emit("Aparência copiada! Agora atravesse a saída sem levantar suspeitas")


func entrar_esconderijo() -> void:
	_esconderijos += 1
	escondido = true


func sair_esconderijo() -> void:
	_esconderijos = maxi(_esconderijos - 1, 0)
	escondido = _esconderijos > 0


func parar() -> void:
	_parado = true


## Troca o desenho do alien pelo do alvo (mantendo os pés no mesmo lugar).
func _aplicar_aparencia(disfarce: bool) -> void:
	if visual == null or _tex_original == null:
		return
	var tex := _tex_original
	var esc := _escala_original
	if disfarce and textura_disfarce != null:
		tex = textura_disfarce
		esc = escala_disfarce
	visual.texture = tex
	visual.scale = esc
	visual.position.y = _pes_y - tex.get_height() * esc.y * 0.5


## Animações esperadas se usarem AnimatedSprite2D:
## idle, walk, idle_alvo, walk_alvo (disfarçado). Se não existirem, nada quebra.
func _atualizar_visual(dir: float) -> void:
	modulate.a = 0.8 if escondido else 1.0
	if dir != 0.0:
		var esquerda := dir < 0.0
		var flip := esquerda != arte_olha_para_esquerda
		if visual:
			visual.flip_h = flip
		if anim:
			anim.flip_h = flip
	if anim == null or anim.sprite_frames == null:
		return
	var nome := ("walk" if dir != 0.0 else "idle") + ("_alvo" if disfarcado else "")
	if anim.sprite_frames.has_animation(nome) and anim.animation != nome:
		anim.play(nome)
