
extends CharacterBody2D

const SPEED: float = 150.0
const JUMP_VELOCITY: float = -280.0
const VIDA_MAXIMA: int = 100
const MONEDAS_POR_VIDA: int = 50

const ESCENA_BALA = preload("res://bala.tscn")

@onready var punto_disparo: Marker2D = $PuntoDisparo
@onready var label_vidas = $CanvasLayer/LabelVidas
@onready var label_monedas = $CanvasLayer/LabelMonedas
@onready var animations = $Sprite2D
@onready var barra_vida = $CanvasLayer/ProgressBar
@onready var mensaje_game_over = $CanvasLayer/Label
@onready var menu_game_over: VBoxContainer = $CanvasLayer/VBoxContainer

# SONIDOS
@onready var sonido_caminar: AudioStreamPlayer2D = $SonidoCaminar
@onready var sonido_salto: AudioStreamPlayer2D = $SonidoSalto
@onready var sonido_disparo: AudioStreamPlayer2D = $SonidoDisparo
@onready var sonido_moneda: AudioStreamPlayer2D = $SonidoMoneda
@onready var sonido_muerte_enemigo: AudioStreamPlayer2D = $SonidoMuerteEnemigo
@onready var sonido_dano: AudioStreamPlayer2D = $SonidoDano
@onready var sonido_victoria: AudioStreamPlayer2D = $SonidoVictoria
@onready var sonido_vida: AudioStreamPlayer2D = $SonidoVida
@onready var sonido_muerte: AudioStreamPlayer2D = $SonidoMuerte

var is_face_righ: bool = true

var vida: int = VIDA_MAXIMA
var vidas: int = 3
var monedas: int = 0

var recibiendo_dano: bool = false
var posicion_inicial: Vector2

enum Estado {
	QUIETO,
	MOVIMIENTO,
	MUERTO,
	DISPARANDO,
	DISPARANDO_ARRIBA,
	DISPARANDO_ABAJO
}

var estado_actual = Estado.QUIETO


func _ready() -> void:
	posicion_inicial = global_position

	add_to_group("jugador")

	vidas = GameManager.vidas
	monedas = GameManager.monedas

	vida = VIDA_MAXIMA

	barra_vida.max_value = VIDA_MAXIMA
	barra_vida.value = vida

	mensaje_game_over.hide()
	menu_game_over.hide()

	actualizar_vidas()
	actualizar_monedas()


func _physics_process(delta: float) -> void:
	if estado_actual == Estado.MUERTO:
		detener_sonido_caminar()
		velocity = Vector2.ZERO
		move_and_slide()
		return

	jump(delta)
	move_x()
	flip()
	update_state()
	update_animation()
	controlar_sonido_caminar()

	move_and_slide()


# ==========================================
# ACTUALIZAR ESTADO
# ==========================================

func update_state() -> void:
	if estado_actual == Estado.MUERTO:
		return

	if Input.is_action_pressed("disparar"):
		if Input.is_action_pressed("disparar_arriba"):
			estado_actual = Estado.DISPARANDO_ARRIBA
		elif Input.is_action_pressed("disparar_abajo"):
			estado_actual = Estado.DISPARANDO_ABAJO
		else:
			estado_actual = Estado.DISPARANDO
		return

	if velocity.x != 0:
		estado_actual = Estado.MOVIMIENTO
	else:
		estado_actual = Estado.QUIETO


# ==========================================
# ANIMACIONES
# ==========================================

func update_animation() -> void:
	if estado_actual == Estado.MUERTO:
		if animations.animation != "muerte":
			animations.play("muerte")
		return

	match estado_actual:
		Estado.QUIETO:
			animations.play("quieto")
		Estado.MOVIMIENTO:
			animations.play("caminar")
		Estado.DISPARANDO:
			animations.play("disparar")
		Estado.DISPARANDO_ARRIBA:
			animations.play("disparar arriba")
		Estado.DISPARANDO_ABAJO:
			animations.play("disparar abajo")


# ==========================================
# SONIDO DE CAMINAR
# ==========================================

func controlar_sonido_caminar() -> void:
	if estado_actual == Estado.MOVIMIENTO and is_on_floor():
		if not sonido_caminar.playing:
			sonido_caminar.play()
	else:
		detener_sonido_caminar()


func detener_sonido_caminar() -> void:
	if sonido_caminar.playing:
		sonido_caminar.stop()


# ==========================================
# MOVIMIENTO
# ==========================================

func move_x() -> void:
	var direction := Input.get_axis("move_left", "move_right")

	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)


# ==========================================
# GIRAR
# ==========================================

func flip() -> void:
	if (is_face_righ and velocity.x < 0) or \
	(not is_face_righ and velocity.x > 0):
		scale.x *= -1
		is_face_righ = not is_face_righ


# ==========================================
# SALTO
# ==========================================

func jump(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

		detener_sonido_caminar()

		sonido_salto.stop()
		sonido_salto.play()


# ==========================================
# DIRECCIÓN DEL DISPARO
# ==========================================

func obtener_direction() -> Vector2:
	if Input.is_action_pressed("disparar_arriba"):
		return Vector2.UP

	if Input.is_action_pressed("disparar_abajo"):
		return Vector2.DOWN

	if Input.is_action_pressed("move_left"):
		return Vector2.LEFT

	if Input.is_action_pressed("move_right"):
		return Vector2.RIGHT

	return Vector2.RIGHT if is_face_righ else Vector2.LEFT


func _process(_delta: float) -> void:
	if estado_actual == Estado.MUERTO:
		return

	if Input.is_action_just_pressed("disparar"):
		disparar_bala()


# ==========================================
# DISPARAR
# ==========================================

func disparar_bala() -> void:
	var bala = ESCENA_BALA.instantiate()
	get_tree().current_scene.add_child(bala)

	var direccion = obtener_direction()

	bala.global_position = punto_disparo.global_position
	bala.direccion = direccion

	if direccion.x < 0:
		bala.rotation = PI
	elif direccion.y < 0:
		bala.rotation = -PI / 2
	elif direccion.y > 0:
		bala.rotation = PI / 2
	else:
		bala.rotation = 0

	sonido_disparo.stop()
	sonido_disparo.play()


# ==========================================
# RECIBIR DAÑO
# ==========================================

func recibir_dano(cantidad: int) -> void:
	if estado_actual == Estado.MUERTO or recibiendo_dano:
		return

	vida = max(vida - cantidad, 0)
	barra_vida.value = vida

	sonido_dano.play()

	print("Vida de Panchito: ", vida)

	if vida <= 0:
		recibiendo_dano = true
		perder_vida()


func recibir_danio(cantidad: int) -> void:
	recibir_dano(cantidad)


# ==========================================
# MORIR Y REAPARECER
# ==========================================

func perder_vida() -> void:
	if estado_actual == Estado.MUERTO:
		return

	detener_sonido_caminar()

	vidas -= 1
	actualizar_vidas()

	velocity = Vector2.ZERO

	if vidas <= 0:
		estado_actual = Estado.MUERTO

		sonido_dano.stop()
		sonido_muerte.play()

		if animations.sprite_frames.has_animation("muerte"):
			animations.play("muerte")
			await animations.animation_finished

		if not is_inside_tree():
			return

		mensaje_game_over.text = "GAME OVER"
		mensaje_game_over.show()
		menu_game_over.show()
		return

	global_position = posicion_inicial
	velocity = Vector2.ZERO
	vida = VIDA_MAXIMA
	barra_vida.value = vida
	estado_actual = Estado.QUIETO
	recibiendo_dano = false


# ==========================================
# ACTUALIZAR INTERFAZ
# ==========================================

func actualizar_vidas() -> void:
	label_vidas.text = "Vidas: " + str(vidas)


func actualizar_monedas() -> void:
	label_monedas.text = "Monedas: " + str(monedas) + "/50"


# ==========================================
# RECOGER MONEDAS
# ==========================================

func recoger_moneda() -> void:
	monedas += 1

	sonido_moneda.play()

	if monedas >= MONEDAS_POR_VIDA:
		monedas -= MONEDAS_POR_VIDA
		vidas += 1

		sonido_vida.play()

		print("¡Vida extra! Vidas: ", vidas)

	GameManager.vidas = vidas
	GameManager.monedas = monedas
	GameManager.guardar_progreso()

	actualizar_vidas()
	actualizar_monedas()

	print("Monedas acumuladas: ", monedas)


# ==========================================
# RECOGER VIDA
# ==========================================

func recoger_vida(cantidad: float = 50.0) -> void:
	if estado_actual == Estado.MUERTO:
		return

	if vida < VIDA_MAXIMA:
		vida = min(vida + int(cantidad), VIDA_MAXIMA)
		barra_vida.value = vida

		sonido_vida.play()

		print("Panchito recuperó vida: ", vida)
	else:
		vidas += 1

		sonido_vida.play()

		GameManager.vidas = vidas
		GameManager.guardar_progreso()

		actualizar_vidas()

		print("¡Vida extra! Vidas: ", vidas)


# ==========================================
# VICTORIA
# ==========================================

func reproducir_victoria() -> void:
	detener_sonido_caminar()
	sonido_victoria.play()


# ==========================================
# GAME OVER
# ==========================================

func _on_reintentar_button_pressed() -> void:
	GameManager.vidas = 3
	GameManager.guardar_progreso()
	get_tree().reload_current_scene()


func _on_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
