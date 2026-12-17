
extends CharacterBody2D

const SPEED = 100.0
const DISTANCIA_PERSEGUIR = 180.0
const DISTANCIA_DETENERSE = 0

var jugador: CharacterBody2D = null
var mirando_derecha = true

var vida: int = 50



@onready var animations = $AnimatedSprite2D


func _ready() -> void:
	var jugadores = get_tree().get_nodes_in_group("jugador")

	for nodo in jugadores:
		if nodo is CharacterBody2D:
			jugador = nodo
			break

func _physics_process(delta: float) -> void:

	# Aplicar gravedad
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Si no encuentra al jugador, quedarse quieto
	if jugador == null:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)
		actualizar_animacion()
		move_and_slide()
		return

	# Calcular distancia al jugador
	var distancia = global_position.distance_to(
		jugador.global_position
	)

	# Obtener dirección horizontal hacia el jugador
	var direccion = sign(
		jugador.global_position.x - global_position.x
	)

	# Perseguir al jugador dentro del rango
	if distancia <= DISTANCIA_PERSEGUIR and distancia > DISTANCIA_DETENERSE:

		velocity.x = direccion * SPEED
		girar(direccion)

	# Detenerse al estar cerca
	elif distancia <= DISTANCIA_DETENERSE:

		velocity.x = move_toward(velocity.x, 0.0, SPEED)

	# Si está demasiado lejos, quedarse quieto
	else:

		velocity.x = move_toward(velocity.x, 0.0, SPEED)

	# Actualizar animación y movimiento
	actualizar_animacion()
	move_and_slide()


func girar(direccion: float) -> void:

	if direccion > 0 and not mirando_derecha:

		scale.x = abs(scale.x)
		mirando_derecha = true

	elif direccion < 0 and mirando_derecha:

		scale.x = -abs(scale.x)
		mirando_derecha = false


func actualizar_animacion() -> void:

	if abs(velocity.x) > 1.0:
		animations.play("caminando")
	else:
		animations.play("default")
		
		
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		body.recibir_dano(20)


func recibir_dano(cantidad: int) -> void:
	vida -= cantidad
	print("Vida del enemigo: ", vida)

	if vida <= 0:
		queue_free()
