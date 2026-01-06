extends Control

func _ready():

	hide()

func _input(event):
	if event.is_action_pressed("pausa"):
		toggle_pausa()

func toggle_pausa():
	var nuevo_estado = !get_tree().paused
	get_tree().paused = nuevo_estado
	
	if nuevo_estado:
		show()
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	else:
		hide()

		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _on_boton_continuar_pressed():
	toggle_pausa()

func _on_boton_salir_pressed():
	get_tree().quit()
