extends Node2D

@export var grosor: float = 7.0
@export var color_rayo: Color = Color.RED

@onready var linea: Line2D = $Line2D

var activo: bool = true


func _ready() -> void:
	linea.clear_points()
	linea.add_point(Vector2.ZERO)
	linea.add_point(Vector2.ZERO)

	linea.width = grosor
	linea.default_color = color_rayo
	linea.antialiased = true


func configurar(origen: Vector2) -> void:
	global_position = origen


func actualizar(origen: Vector2, destino: Vector2) -> void:
	if not activo:
		return

	global_position = origen

	linea.set_point_position(0, Vector2.ZERO)
	linea.set_point_position(1, to_local(destino))


func desaparecer() -> void:
	if not activo:
		return

	activo = false
	queue_free()
