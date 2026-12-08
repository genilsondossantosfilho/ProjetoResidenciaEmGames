extends Node
## Controla suspeita, vitória, derrota e reinício. Um nó com este script na fase.

const Acoes := preload("res://scripts/acoes.gd")

signal suspeita_mudou(valor: float, maximo: float)
signal mensagem(texto: String)
signal fim_de_jogo(venceu: bool)

@export var suspeita_maxima := 100.0
## Quanto maior, mais rápido o alvo te detecta (65 = ~1,5 s; antes era 40 = 2,5 s).
@export var subida_por_seg := 65.0
@export var queda_por_seg := 25.0
@export var atraso_reinicio := 1.0

var suspeita := 0.0
var terminou := false

var _tempo_fim := 0.0


func _ready() -> void:
	Acoes.garantir()
	add_to_group("jogo")
	await get_tree().process_frame
	for porta in get_tree().get_nodes_in_group("porta"):
		porta.chegou.connect(_on_porta_chegou)
	var j = get_tree().get_first_node_in_group("jogador")
	if j:
		j.mensagem.connect(func(t: String): mensagem.emit(t))
		j.disfarce_roubado.connect(func(): suspeita = 0.0)


func _physics_process(delta: float) -> void:
	if terminou:
		_tempo_fim += delta
		return

	var visto := false
	for c in get_tree().get_nodes_in_group("alvo"):
		if c.get("ve_jogador") == true:
			visto = true
			break

	suspeita += (subida_por_seg if visto else -queda_por_seg) * delta
	suspeita = clampf(suspeita, 0.0, suspeita_maxima)
	suspeita_mudou.emit(suspeita, suspeita_maxima)
	if suspeita >= suspeita_maxima:
		_terminar(false)


func _on_porta_chegou(com_disfarce: bool) -> void:
	if terminou:
		return
	if com_disfarce:
		_terminar(true)
	else:
		mensagem.emit("Você precisa da aparência do alvo para passar pela saída")


func _terminar(venceu: bool) -> void:
	terminou = true
	_tempo_fim = 0.0
	var j = get_tree().get_first_node_in_group("jogador")
	if j:
		j.parar()
	if not venceu:
		# Congela o alvo na hora em que ele te pega.
		for a in get_tree().get_nodes_in_group("alvo"):
			a.set_physics_process(false)
	fim_de_jogo.emit(venceu)


func _unhandled_input(event: InputEvent) -> void:
	if not terminou or _tempo_fim < atraso_reinicio:
		return
	var toque: bool = event is InputEventScreenTouch and event.pressed
	var clique: bool = event is InputEventMouseButton and event.pressed
	if event.is_action_pressed("reiniciar") or toque or clique:
		get_tree().reload_current_scene()
