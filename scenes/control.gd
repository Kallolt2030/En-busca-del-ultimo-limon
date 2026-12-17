
extends Control

@onready var fondo: ColorRect = $ColorRect
@onready var level1: Label = $Level1
@onready var level2: Label = $Level2
@onready var level3: Label = $Level3
@onready var level4: Label = $Level4

func mostrar_nivel(numero: int) -> void:
	level1.hide()
	level2.hide()
	level3.hide()
	level4.hide()

	match numero:
		1:
			level1.show()
		2:
			level2.show()
		3:
			level3.show()
		4:
			level4.show()
		_:
			hide()
			return

	show()
	fondo.modulate.a = 1.0
	modulate.a = 1.0
	get_tree().paused = true

	await get_tree().create_timer(1.5, true).timeout

	var animacion = create_tween()
	animacion.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	animacion.tween_property(self, "modulate:a", 0.0, 0.7)

	await animacion.finished

	hide()
	get_tree().paused = false
