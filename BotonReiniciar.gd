extends Button

func _ready():
	self.pressed.connect(_on_pressed)

func _on_pressed():
	# 1 Quitamos la pausa
	get_tree().paused = false
	
	# 2 Reseteamos todas las variables 
	estadisticasJuego.resetear_partida() 
	
	# 3 Cargamos la escena principal del juego
	get_tree().change_scene_to_file("res://Mundo.tscn")
