extends Area2D
## Móvel onde o alien se esconde. Quem está dentro da área fica escondido.

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("jogador"):
		body.call("entrar_esconderijo")


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("jogador"):
		body.call("sair_esconderijo")
