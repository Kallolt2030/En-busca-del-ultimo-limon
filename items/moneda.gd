
extends Area2D

@onready var animacion: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	
	# Reproducir la animación de la moneda
	animacion.play("default")

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		if body.has_method("recoger_moneda"):
			body.recoger_moneda()

		queue_free()
