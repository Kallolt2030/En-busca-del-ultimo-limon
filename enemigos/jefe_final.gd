
extends CharacterBody2D

# ==========================================
# VIDA Y COMBATE
# ==========================================

@export var vida_maxima: int = 300
@export var velocidad: float = 100.0
@export var aceleracion: float = 180.0
@export var danio_rayo: int = 10

# ==========================================
# VUELO Y PATRULLAJE
# ==========================================

@export var radio_patrullaje_x: float = 300.0
@export var radio_patrullaje_y: float = 120.0
@export var tiempo_cambio_destino: float = 2.5
@export var suavidad: float = 2.0

# ==========================================
# ATAQUES
# ==========================================

@export var duracion_rayo: float = 1.5
@export var intervalo_danio: float = 4.0
@export var alcance_rayo: float = 500.0
@export var tiempo_entre_ataques: float = 2.5

# ==========================================
# ESCENA DEL RAYO
# ==========================================

const ESCENA_RAYO = preload("res://rayo_jefe.tscn")

var vida: int = 300
var jugador: Node2D = null

var muerto: bool = false
var atacando: bool = false

var centro_patrullaje: Vector2
var posicion_objetivo: Vector2
var tiempo_destino: float = 0.0

var tiempo_ataque: float = 0.0
var tiempo_danio: float = 0.0

var rayo_izquierdo: Node2D = null
var rayo_derecho: Node2D = null

var rng := RandomNumberGenerator.new()

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var timer_ataque: Timer = $TimerAtaque
@onready var ojo_izquierdo: Marker2D = $OjoIzquierdo
@onready var ojo_derecho: Marker2D = $OjoDerecho
@onready var barra_vida: ProgressBar = $CanvasLayer/ProgressBar


func _ready() -> void:
	vida = vida_maxima

	add_to_group("enemigos")
	rng.randomize()

	barra_vida.min_value = 0
	barra_vida.max_value = vida_maxima
	barra_vida.value = vida

	actualizar_interfaz_vida()

	sprite.play("normal")

	centro_patrullaje = global_position
	elegir_nuevo_destino()

	timer_ataque.wait_time = tiempo_entre_ataques
	timer_ataque.timeout.connect(_atacar)
	timer_ataque.start()

	jugador = get_tree().get_first_node_in_group("jugador")

	print("Jefa final preparada. Vida: ", vida)


# ==========================================
# MOVIMIENTO Y VUELO
# ==========================================

func _physics_process(delta: float) -> void:
	if muerto:
		return

	if jugador == null or not is_instance_valid(jugador):
		jugador = get_tree().get_first_node_in_group("jugador")

	if atacando:
		velocity = velocity.move_toward(
			Vector2.ZERO,
			aceleracion * delta
		)

		move_and_slide()
		actualizar_rayos_y_danio(delta)
		return

	patrullar(delta)
	move_and_slide()

	if abs(velocity.x) > 5.0:
		sprite.flip_h = velocity.x < 0.0


# ==========================================
# PATRULLAJE
# ==========================================

func patrullar(delta: float) -> void:
	tiempo_destino -= delta

	if tiempo_destino <= 0.0 or global_position.distance_to(posicion_objetivo) < 25.0:
		elegir_nuevo_destino()

	var direccion: Vector2 = posicion_objetivo - global_position

	if direccion.length() > 1.0:
		var distancia: float = direccion.length()
		var velocidad_objetivo: float = min(velocidad, distancia * suavidad)
		var movimiento: Vector2 = direccion.normalized() * velocidad_objetivo

		velocity = velocity.move_toward(
			movimiento,
			aceleracion * delta
		)
	else:
		velocity = velocity.move_toward(
			Vector2.ZERO,
			aceleracion * delta
		)


# ==========================================
# ELEGIR DESTINO
# ==========================================

func elegir_nuevo_destino() -> void:
	if muerto:
		return

	var desplazamiento_x: float = rng.randf_range(
		-radio_patrullaje_x,
		radio_patrullaje_x
	)

	var desplazamiento_y: float = rng.randf_range(
		-radio_patrullaje_y,
		radio_patrullaje_y
	)

	posicion_objetivo = centro_patrullaje + Vector2(
		desplazamiento_x,
		desplazamiento_y
	)

	tiempo_destino = tiempo_cambio_destino


# ==========================================
# INICIAR ATAQUE
# ==========================================

func _atacar() -> void:
	if muerto or atacando:
		return

	if jugador == null or not is_instance_valid(jugador):
		return

	atacando = true

	tiempo_ataque = duracion_rayo
	tiempo_danio = 0.0

	rayo_izquierdo = ESCENA_RAYO.instantiate()
	get_tree().current_scene.add_child(rayo_izquierdo)
	rayo_izquierdo.configurar(ojo_izquierdo.global_position)

	rayo_derecho = ESCENA_RAYO.instantiate()
	get_tree().current_scene.add_child(rayo_derecho)
	rayo_derecho.configurar(ojo_derecho.global_position)

	print("¡La jefa está atacando!")


# ==========================================
# ACTUALIZAR RAYOS Y DAÑO
# ==========================================

func actualizar_rayos_y_danio(delta: float) -> void:
	tiempo_ataque -= delta
	tiempo_danio -= delta

	actualizar_rayo(ojo_izquierdo, rayo_izquierdo)
	actualizar_rayo(ojo_derecho, rayo_derecho)

	if tiempo_danio <= 0.0:
		tiempo_danio = intervalo_danio
		comprobar_danio()

	if tiempo_ataque <= 0.0:
		finalizar_ataque()


# ==========================================
# ACTUALIZAR POSICIÓN DE LOS RAYOS
# ==========================================

func actualizar_rayo(ojo: Marker2D, rayo: Node2D) -> void:
	if not is_instance_valid(rayo):
		return

	if jugador == null or not is_instance_valid(jugador):
		return

	var espacio = get_world_2d().direct_space_state

	var direccion: Vector2 = (
		jugador.global_position - ojo.global_position
	).normalized()

	var destino: Vector2 = ojo.global_position + direccion * alcance_rayo

	var consulta = PhysicsRayQueryParameters2D.create(
		ojo.global_position,
		destino
	)

	consulta.exclude = [get_rid()]
	consulta.collide_with_areas = false

	var resultado: Dictionary = espacio.intersect_ray(consulta)

	if not resultado.is_empty():
		destino = resultado.position

	rayo.actualizar(ojo.global_position, destino)


# ==========================================
# COMPROBAR DAÑO A PANCHITO
# ==========================================

func comprobar_danio() -> void:
	if muerto:
		return

	if jugador == null or not is_instance_valid(jugador):
		return

	var recibio_danio: bool = false

	if rayo_alcanza_jugador(ojo_izquierdo):
		recibio_danio = true

	if rayo_alcanza_jugador(ojo_derecho):
		recibio_danio = true

	if recibio_danio:
		if jugador.has_method("recibir_dano"):
			jugador.recibir_dano(danio_rayo)
			print("¡La jefa golpeó a Panchito!")


func rayo_alcanza_jugador(ojo: Marker2D) -> bool:
	if jugador == null or not is_instance_valid(jugador):
		return false

	var espacio = get_world_2d().direct_space_state

	var direccion: Vector2 = (
		jugador.global_position - ojo.global_position
	).normalized()

	var consulta = PhysicsRayQueryParameters2D.create(
		ojo.global_position,
		ojo.global_position + direccion * alcance_rayo
	)

	consulta.exclude = [get_rid()]
	consulta.collide_with_areas = false

	var resultado: Dictionary = espacio.intersect_ray(consulta)

	if not resultado.is_empty():
		return resultado.collider == jugador

	return false


# ==========================================
# FINALIZAR ATAQUE
# ==========================================

func finalizar_ataque() -> void:
	atacando = false

	if is_instance_valid(rayo_izquierdo):
		rayo_izquierdo.desaparecer()

	if is_instance_valid(rayo_derecho):
		rayo_derecho.desaparecer()

	rayo_izquierdo = null
	rayo_derecho = null

	# Si está muerta, no debe volver a patrullar.
	if muerto:
		return

	elegir_nuevo_destino()
	print("La jefa continúa volando.")


# ==========================================
# RECIBIR DAÑO DEL JUGADOR
# ==========================================

func recibir_dano(cantidad: int) -> void:
	if muerto:
		return

	var danio_real: int = maxi(
		1,
		int(ceil(cantidad * 0.25))
	)

	vida = maxi(vida - danio_real, 0)

	actualizar_interfaz_vida()

	print("Vida de la jefa: ", vida, " / ", vida_maxima)
	print("Daño recibido: ", danio_real)

	if vida <= 0:
		morir()


func recibir_danio(cantidad: int) -> void:
	recibir_dano(cantidad)


# ==========================================
# ACTUALIZAR BARRA DE VIDA
# ==========================================

func actualizar_interfaz_vida() -> void:
	barra_vida.value = vida


# ==========================================
# MUERTE DE LA JEFA
# ==========================================


func morir() -> void:
	if muerto:
		return

	# Evitar que vuelva a atacar o moverse.
	muerto = true
	atacando = false

	print("¡Jefa final derrotada!")

	timer_ataque.stop()

	velocity = Vector2.ZERO

	# ELIMINAR LOS RAYOS ACTIVOS
	if is_instance_valid(rayo_izquierdo):
		rayo_izquierdo.desaparecer()

	if is_instance_valid(rayo_derecho):
		rayo_derecho.desaparecer()

	rayo_izquierdo = null
	rayo_derecho = null

	# DESACTIVAR COLISIONES
	$CollisionShape2D.set_deferred("disabled", true)
	$AreaGolpe/CollisionShape2D.set_deferred("disabled", true)


	# ANIMACIÓN DE MUERTE
	sprite.play("muerte")

	print("¡Victoria! Panchito derrotó a la jefa.")

	await sprite.animation_finished

	print("Animación de muerte terminada.")
	print("Cargando pantalla de victoria...")

	GameManager.completar_nivel()

	queue_free()
