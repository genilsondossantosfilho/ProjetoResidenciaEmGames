extends CanvasLayer
## Filhos esperados: ProgressBar "BarraSuspeita", Label "Mensagem" e a "TelaGameOver".

@onready var barra: ProgressBar = $BarraSuspeita
@onready var texto: Label = $Mensagem
@onready var tela_game_over: Control = $TelaGameOver
@onready var dica_game_over: Label = $TelaGameOver/Centro/Caixa/Dica

var _id_msg := 0
var _jogo


func _ready() -> void:
	texto.text = ""
	tela_game_over.visible = false
	await get_tree().process_frame
	_jogo = get_tree().get_first_node_in_group("jogo")
	if _jogo == null:
		push_warning("HUD: nenhum nó Jogo encontrado na fase.")
		return
	_jogo.suspeita_mudou.connect(_on_suspeita)
	_jogo.mensagem.connect(_mostrar)
	_jogo.fim_de_jogo.connect(_on_fim)


func _on_suspeita(valor: float, maximo: float) -> void:
	barra.max_value = maximo
	barra.value = valor


func _mostrar(msg: String, duracao := 2.5) -> void:
	_id_msg += 1
	var meu_id := _id_msg
	texto.text = msg
	await get_tree().create_timer(duracao).timeout
	if meu_id == _id_msg:
		texto.text = ""


func _on_fim(venceu: bool) -> void:
	_id_msg += 1
	if venceu:
		texto.text = "Fase concluída! Aperte Enter ou toque para jogar de novo."
	else:
		texto.text = ""
		_mostrar_game_over()


func _mostrar_game_over() -> void:
	tela_game_over.modulate.a = 0.0
	tela_game_over.visible = true
	dica_game_over.visible = false
	create_tween().tween_property(tela_game_over, "modulate:a", 1.0, 0.4)
	# A dica só aparece quando o jogo já aceita reiniciar.
	await get_tree().create_timer(_jogo.atraso_reinicio).timeout
	dica_game_over.visible = true
	var pisca := create_tween().set_loops()
	pisca.tween_property(dica_game_over, "modulate:a", 0.3, 0.6)
	pisca.tween_property(dica_game_over, "modulate:a", 1.0, 0.6)
