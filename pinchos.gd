
extends StaticBody2D

const DANO: int = 30

@onready var area_dano: Area2D = $Daño

func _ready() -> void:
	area_dano.body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		if body.has_method("recibir_dano"):
			body.recibir_dano(DANO)
			print("¡Obstáculo! Panchito recibió 20 de daño")
