extends Control

@onready var fondo: TextureRect = $Fondo
@onready var texto_historia: Label = $PanelTexto/TextoHistoria
@onready var boton_continuar: Button = $BotonContinuar
@onready var boton_saltar: Button = $BotonSaltar

# Imágenes de la historia
var imagenes: Array[Texture2D] = []

# Textos que aparecerán en cada imagen
var historia: Array[String] = [
	"Un día Panchito quería comerse su pozole...",
	"Al momento de ponerle limón a su pozole, ¡su limón estaba seco! ¡No puede seeeer!",
	"Ahora Panchito tiene que ir a la tienda y enfrentarse a todos aquellos que no quieren que cumpla su objetivo."
]

var indice_actual: int = 0


func _ready() -> void:
	# Cargar las cuatro imágenes
	imagenes = [
		load("res://assets/pozolito.png"),
		load("res://assets/pozole 2.png"),
		load("res://assets/pozole 3.png"),
	]

	boton_continuar.pressed.connect(avanzar)
	boton_saltar.pressed.connect(saltar_cinematica)

	mostrar_escena()


func mostrar_escena() -> void:
	if indice_actual >= imagenes.size():
		iniciar_juego()
		return

	fondo.texture = imagenes[indice_actual]
	texto_historia.text = historia[indice_actual]

	if indice_actual == imagenes.size() - 1:
		boton_continuar.text = "Comenzar juego"
	else:
		boton_continuar.text = "Continuar"


func avanzar() -> void:
	indice_actual += 1
	mostrar_escena()


func saltar_cinematica() -> void:
	iniciar_juego()


func iniciar_juego() -> void:
	get_tree().change_scene_to_file("res://Level 1/level_1.tscn")
