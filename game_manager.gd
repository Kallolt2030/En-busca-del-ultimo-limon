
extends Node

const ARCHIVO_GUARDADO: String = "user://progreso.save"
const ESCENA_TRANSICION: String = "res://scenes/niveles123_texto.tscn"
const ESCENA_CINEMATICA: String = "res://scenes/cinematica.tscn"
const ESCENA_VICTORIA: String = "res://scenes/victory.tscn"
const ESCENA_GAME_OVER: String = "res://scenes/GameOver.tscn"

var niveles: Array[String] = [
	"res://Level 1/level_1.tscn",
	"res://level2/level_2.tscn",
	"res://Level 3/level_3.tscn",
	"res://Level 4/level_4.tscn"
]

var nivel_actual: int = 0
var nivel_desbloqueado: int = 0

var vidas: int = 3
var monedas: int = 0

var cinematica_vista: bool = false

var transicion: CanvasLayer

var nivel_completado: bool = false
var procesando_perdida: bool = false


func _ready() -> void:
	cargar_progreso()


# ==========================================
# CARGAR PROGRESO
# ==========================================

func cargar_progreso() -> void:
	if not FileAccess.file_exists(ARCHIVO_GUARDADO):
		return

	var archivo = FileAccess.open(ARCHIVO_GUARDADO, FileAccess.READ)

	if archivo:
		var datos = archivo.get_var()
		archivo.close()

		nivel_actual = clampi(
			datos.get("nivel_actual", 0),
			0,
			niveles.size() - 1
		)

		nivel_desbloqueado = clampi(
			datos.get("nivel_desbloqueado", 0),
			0,
			niveles.size() - 1
		)

		vidas = datos.get("vidas", 3)
		monedas = datos.get("monedas", 0)
		cinematica_vista = datos.get("cinematica_vista", false)
# ==========================================
# GUARDAR PROGRESO
# ==========================================

func guardar_progreso() -> void:
	var datos = {
		"nivel_actual": nivel_actual,
		"nivel_desbloqueado": nivel_desbloqueado,
		"vidas": vidas,
		"monedas": monedas,
		"cinematica_vista": cinematica_vista
	}

	var archivo = FileAccess.open(ARCHIVO_GUARDADO, FileAccess.WRITE)

	if archivo:
		archivo.store_var(datos)
		archivo.close()

# ==========================================
# INICIAR JUEGO
# ==========================================


func iniciar_juego() -> void:
	# Quitar cualquier pausa anterior.
	get_tree().paused = false

	# Reiniciar el progreso de la partida nueva.
	nivel_actual = 0
	vidas = 3
	monedas = 0
	nivel_completado = false
	procesando_perdida = false

	# Marcar que la cinemática debe reproducirse otra vez.
	cinematica_vista = false

	# Guardar el nuevo estado.
	guardar_progreso()

	# Reproducir la cinemática antes del nivel 1.
	var error := get_tree().change_scene_to_file(
		ESCENA_CINEMATICA
	)

	if error != OK:
		push_error(
			"No se pudo cargar la cinemática: "
			+ ESCENA_CINEMATICA
		)



# ==========================================
# TERMINAR CINEMATICA
# ==========================================

func terminar_cinematica() -> void:
	cinematica_vista = true
	guardar_progreso()
	jugar_nivel(0)


# ==========================================
# CAMBIAR DE NIVEL
# ==========================================

func jugar_nivel(indice: int) -> void:
	if indice < 0 or indice >= niveles.size():
		push_error("Índice de nivel inválido.")
		return

	get_tree().paused = false

	nivel_actual = indice
	guardar_progreso()
	nivel_completado = false
	procesando_perdida = false

	var error := get_tree().change_scene_to_file(
		niveles[nivel_actual]
	)

	if error != OK:
		push_error(
			"No se pudo cargar el nivel: " + niveles[nivel_actual]
		)
		return

	await get_tree().scene_changed

	mostrar_transicion()


# ==========================================
# REINICIAR NIVEL ACTUAL
# ==========================================

func reiniciar_nivel() -> void:
	if nivel_actual < 0 or nivel_actual >= niveles.size():
		return

	get_tree().paused = false

	var error := get_tree().reload_current_scene()

	if error != OK:
		push_error("No se pudo reiniciar el nivel actual.")
		return

	await get_tree().scene_changed

	mostrar_transicion()


# ==========================================
# TRANSICION
# ==========================================

func mostrar_transicion() -> void:
	if not ResourceLoader.exists(ESCENA_TRANSICION):
		push_error("No se encontró la escena de transición.")
		return

	var recurso := load(ESCENA_TRANSICION)

	if recurso == null:
		return

	transicion = recurso.instantiate() as CanvasLayer

	if transicion == null:
		push_error("La raíz de la transición debe ser CanvasLayer.")
		return

	transicion.process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().root.add_child(transicion)

	var control := transicion.get_node_or_null("Control")

	if control == null:
		push_error("No se encontró Control en la transición.")
		transicion.queue_free()
		return

	control.call("mostrar_nivel", nivel_actual + 1)


# ==========================================
# COMPLETAR NIVEL
# ==========================================

func completar_nivel() -> void:
	if nivel_completado:
		return

	nivel_completado = true

	# Evita cambiar escenas dentro del callback de física.
	call_deferred("_procesar_completar_nivel")


func _procesar_completar_nivel() -> void:
	nivel_desbloqueado = maxi(
		nivel_desbloqueado,
		nivel_actual + 1
	)

	nivel_desbloqueado = mini(
		nivel_desbloqueado,
		niveles.size() - 1
	)

	guardar_progreso()

	if nivel_actual + 1 < niveles.size():
		await jugar_nivel(nivel_actual + 1)
	else:
		print("¡Último nivel completado!")
		print("Cargando: ", ESCENA_VICTORIA)

		get_tree().paused = false

		if not ResourceLoader.exists(ESCENA_VICTORIA):
			push_error("No existe la escena: " + ESCENA_VICTORIA)
			return

		var error := get_tree().change_scene_to_file(ESCENA_VICTORIA)

		if error != OK:
			push_error("Error al cargar la pantalla de victoria: " + str(error))

# ==========================================
# PERDER VIDA
# ==========================================

func perder_vida() -> void:
	if procesando_perdida:
		return

	procesando_perdida = true
	call_deferred("_procesar_perdida")


func _procesar_perdida() -> void:
	vidas = maxi(vidas - 1, 0)
	guardar_progreso()

	get_tree().paused = false

	if vidas > 0:
		await reiniciar_nivel()
	else:
		var error := get_tree().change_scene_to_file(
			ESCENA_GAME_OVER
		)

		if error != OK:
			push_error("No se pudo cargar GameOver.")

	procesando_perdida = false


# ==========================================
# SUMAR MONEDAS
# ==========================================

func sumar_moneda(cantidad: int = 1) -> void:
	monedas = maxi(monedas + cantidad, 0)
	guardar_progreso()
