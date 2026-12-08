extends Area2D
## Porta de saída (objetivo da fase).

signal chegou(com_disfarce: bool)


func _ready() -> void:
	add_to_group("porta")
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("jogador"):
		chegou.emit(body.get("disfarcado") == true)


func _physics_process(_delta: float) -> void:
	# Cobre o caso de copiar a aparência já em cima da porta.
	for b in get_overlapping_bodies():
		if b.is_in_group("jogador") and b.get("disfarcado") == true:
			chegou.emit(true)
