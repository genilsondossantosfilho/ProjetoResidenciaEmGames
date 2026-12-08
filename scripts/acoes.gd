extends RefCounted
## Cria as ações de teclado se ainda não existirem no Mapa de Entrada.
## Assim o projeto roda sem configurar nada. Botões de toque podem usar os mesmos nomes.

static func garantir() -> void:
	_acao("esquerda", [KEY_A, KEY_LEFT])
	_acao("direita", [KEY_D, KEY_RIGHT])
	_acao("roubar", [KEY_E, KEY_SPACE])
	_acao("reiniciar", [KEY_ENTER, KEY_SPACE])


static func _acao(nome: StringName, teclas: Array) -> void:
	if InputMap.has_action(nome):
		return
	InputMap.add_action(nome)
	for tecla in teclas:
		var ev := InputEventKey.new()
		ev.physical_keycode = tecla
		InputMap.action_add_event(nome, ev)
