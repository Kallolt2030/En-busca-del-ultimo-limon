
extends CharacterBody2D

const VELOCIDAD_BALA = 300.0
const TIEMPO_ENTRE_DISPAROS = 1.5
const ESCENA_BALA = preload("res://bala_enemiga.tscn")

var jugador: CharacterBody2D = null
var tiempo_disparo = 0.0


var vida: int = 50

@onready var punto_disparo: Marker2D = $PuntoDisparo
@onready var animaciones: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	var jugadores = get_tree().get_nodes_in_group("jugador")

	for nodo in jugadores:
		if nodo is CharacterBody2D:
			jugador = nodo
			break

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	velocity.x = 0
	move_and_slide()

	if jugador == null:
		return

	if not is_instance_valid(jugador):
		jugador = null
		return

	if jugador.estado_actual == jugador.Estado.MUERTO:
		return

	tiempo_disparo += delta

	if tiempo_disparo >= TIEMPO_ENTRE_DISPAROS:
		disparar()
		tiempo_disparo = 0.0

func disparar() -> void:
	var bala = ESCENA_BALA.instantiate()

	get_tree().current_scene.add_child(bala)

	bala.global_position = punto_disparo.global_position
	bala.direccion = (
		jugador.global_position - punto_disparo.global_position
	).normalized()

	print("¡Enemigo disparó!")


func recibir_dano(cantidad: int) -> void:
	vida = max(vida - cantidad, 0)

	print("Vida del enemigo: ", vida)

	if vida <= 0:
		print("¡Enemigo eliminado!")
		queue_free()
