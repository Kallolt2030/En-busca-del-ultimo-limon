extends CanvasLayer

@export_file("*.tscn") var escena_menu: String

@onready var continuar: Button = $Control/PanelContainer/VBoxContainer/Continuar
@onready var reiniciar: Button = $Control/PanelContainer/VBoxContainer/Reiniciar
@onready var menu_principal: Button = $Control/PanelContainer/VBoxContainer/MenuPrincipal

var pausado: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	hide()

	continuar.pressed.connect(_on_continuar_pressed)
	reiniciar.pressed.connect(_on_reiniciar_pressed)
	menu_principal.pressed.connect(_on_menu_principal_pressed)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pausar"):
		if pausado:
			reanudar_juego()
		else:
			pausar_juego()

		get_viewport().set_input_as_handled()


func pausar_juego() -> void:
	pausado = true
	show()
	get_tree().paused = true


func reanudar_juego() -> void:
	pausado = false
	get_tree().paused = false
	hide()


func _on_continuar_pressed() -> void:
	reanudar_juego()


func _on_reiniciar_pressed() -> void:
	pausado = false
	get_tree().paused = false

	GameManager.reiniciar_nivel()


func _on_menu_principal_pressed() -> void:
	if escena_menu.is_empty():
		push_error("Asigna la escena del menú principal en el Inspector.")
		return

	pausado = false
	get_tree().paused = false

	var error := get_tree().change_scene_to_file(escena_menu)

	if error != OK:
		push_error("No se pudo cargar el menú principal.")
