
extends Area2D

const VELOCIDAD = 300.0
const DANIO = 20

var direccion: Vector2 = Vector2.LEFT

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	global_position += direccion * VELOCIDAD * delta

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		if body.has_method("recibir_dano"):
			body.recibir_dano(DANIO)

		queue_free()
	elif body is TileMapLayer or body is StaticBody2D:
		queue_free()
