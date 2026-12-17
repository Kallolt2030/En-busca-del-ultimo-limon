
extends Control

@onready var jugar_button: Button = $VBoxContainer/JugarButton
@onready var continuar_button: Button = $VBoxContainer/ContinuarButton
@onready var salir_button: Button = $VBoxContainer/SalirButton


func _ready() -> void:
	jugar_button.pressed.connect(_on_jugar_button_pressed)
	continuar_button.pressed.connect(_on_continuar_button_pressed)
	salir_button.pressed.connect(_on_salir_button_pressed)

	continuar_button.disabled = (
		GameManager.nivel_desbloqueado == 0
	)


# JUGAR: muestra la cinemática si todavía no se ha visto.
func _on_jugar_button_pressed() -> void:
	GameManager.iniciar_juego()


# CONTINUAR: carga el último nivel desbloqueado.
func _on_continuar_button_pressed() -> void:
	GameManager.jugar_nivel(GameManager.nivel_actual)


# SALIR: cierra el juego.
func _on_salir_button_pressed() -> void:
	get_tree().quit()
