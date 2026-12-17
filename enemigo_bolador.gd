
extends CharacterBody2D

const VELOCIDAD: float = 100.0
const DISTANCIA_DETECTAR: float = 350.0
const INTERVALO_DISPARO: float = 1.5
const ALTURA_VUELO: float = 45.0

const PROYECTIL = preload("res://bala_enemiga.tscn")

var jugador: CharacterBody2D = null
var vida: int = 50
var tiempo_disparo: float = 0.0
var posicion_inicial_y: float
var mirando_derecha: bool = false

@onready var animaciones: AnimatedSprite2D = $AnimatedSprite2D
@onready var punto_disparo: Marker2D = $PuntoDisparo

func _ready() -> void:
	posicion_inicial_y = global_position.y

	for nodo in get_tree().get_nodes_in_group("jugador"):
		if nodo is CharacterBody2D:
			jugador = nodo
			break


func _physics_process(delta: float) -> void:
	if not is_instance_valid(jugador):
		return

	# Comprobar distancia hasta Panchito.
	var distancia = global_position.distance_to(
		jugador.global_position
	)

	if distancia <= DISTANCIA_DETECTAR:
		# Perseguir al jugador por el aire.
		var direccion = (
			jugador.global_position - global_position
		).normalized()

		# Acercarse sin dejar de flotar.
		global_position.x += direccion.x * VELOCIDAD * delta
		global_position.y = posicion_inicial_y + sin(
			float(Time.get_ticks_msec()) / 350.0
		) * ALTURA_VUELO

		# Girar hacia Panchito.
		if direccion.x != 0:
			mirando_derecha = direccion.x > 0
			animaciones.flip_h = mirando_derecha

		# Disparar periódicamente.
		tiempo_disparo += delta

		if tiempo_disparo >= INTERVALO_DISPARO:
			tiempo_disparo = 0.0
			disparar()
	else:
		# Si Panchito está lejos, permanece flotando.
		global_position.y = posicion_inicial_y + sin(
			float(Time.get_ticks_msec()) / 350.0
		) * ALTURA_VUELO

	animaciones.play("volando")

func disparar() -> void:
	if not is_instance_valid(jugador):
		return

	var proyectil = PROYECTIL.instantiate()

	get_tree().current_scene.add_child(proyectil)

	proyectil.global_position = punto_disparo.global_position

	proyectil.direccion = (
		jugador.global_position - proyectil.global_position
	).normalized()

func recibir_dano(cantidad: int) -> void:
	vida -= cantidad
	print("Vida del enemigo volador: ", vida)

	if vida <= 0:
		queue_free()
