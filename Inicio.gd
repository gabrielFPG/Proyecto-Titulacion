extends Control

func _on_btn_jugar_pressed():
	
	estadisticasJuego.resetear_partida() 
	
	get_tree().change_scene_to_file("res://Mundo.tscn")

func _on_btn_salir_pressed():
	get_tree().quit()
