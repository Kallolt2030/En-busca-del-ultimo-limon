
extends Control

@onready var fondo: ColorRect = $Fondo
@onready var limon: AnimatedSprite2D = $Limon
@onready var titulo: Label = $Titulo
@onready var mensaje: Label = $Mensaje
@onready var botones: VBoxContainer = $VBoxContainer
@onready var volver_jugar: Button = $VBoxContainer/VolverJugar
@onready var menu: Button = $VBoxContainer/Menu

# SONIDO DE VICTORIA
@onready var sonido_victoria: AudioStreamPlayer2D = $SonidoVictoria


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	# Iniciar canción de victoria.
	sonido_victoria.play()

	# Ocultar elementos antes de la presentación.
	titulo.modulate.a = 0.0
	mensaje.modulate.a = 0.0
	botones.modulate.a = 0.0

	botones.hide()

	# El limón comienza debajo de la pantalla.
	var ancho: float = get_viewport_rect().size.x
	var alto: float = get_viewport_rect().size.y

	limon.position = Vector2(ancho / 2.0, alto + 110.0)

	# Reproducir animación del limón.
	if limon.sprite_frames != null:
		if limon.sprite_frames.has_animation("default"):
			limon.play("default")
		else:
			limon.play()

	# Conectar botones.
	volver_jugar.pressed.connect(_on_volver_jugar_pressed)
	menu.pressed.connect(_on_menu_pressed)

	# Iniciar presentación.
	await presentar_victoria()


# ==========================================
# PRESENTACIÓN DE VICTORIA
# ==========================================

func presentar_victoria() -> void:
	var alto: float = get_viewport_rect().size.y

	# SUBIR LIMÓN.
	var subida := create_tween()
	subida.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	subida.set_trans(Tween.TRANS_BACK)
	subida.set_ease(Tween.EASE_OUT)

	subida.tween_property(
		limon,
		"position:y",
		alto * 0.25,
		5.0
	)

	await subida.finished

	# MOSTRAR TÍTULO.
	var texto := create_tween()
	texto.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)

	texto.tween_property(
		titulo,
		"modulate:a",
		1.0,
		0.8
	)

	await texto.finished

	# MOSTRAR MENSAJE.
	var segundo_texto := create_tween()
	segundo_texto.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)

	segundo_texto.tween_property(
		mensaje,
		"modulate:a",
		1.0,
		0.7
	)

	await segundo_texto.finished

	# MOSTRAR BOTONES.
	botones.show()

	var mostrar_botones := create_tween()
	mostrar_botones.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)

	mostrar_botones.tween_property(
		botones,
		"modulate:a",
		1.0,
		0.7
	)


# ==========================================
# VOLVER A JUGAR
# ==========================================

func _on_volver_jugar_pressed() -> void:

	sonido_victoria.stop()

	GameManager.vidas = 3
	GameManager.monedas = 0
	GameManager.nivel_actual = 0
	GameManager.nivel_desbloqueado = 0
	GameManager.cinematica_vista = true

	GameManager.guardar_progreso()
	GameManager.jugar_nivel(0)


# ==========================================
# MENU PRINCIPAL
# ==========================================

func _on_menu_pressed() -> void:

	print("Regresando al menú principal...")

	sonido_victoria.stop()

	get_tree().paused = false

	var error := get_tree().change_scene_to_file(
        "res://scenes/MainMenu.tscn"
	)

	if error != OK:
		push_error("Error al cargar el menú principal: " + str(error))
