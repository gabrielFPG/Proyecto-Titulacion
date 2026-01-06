extends Label

var tiempo_transcurrido: float = 0.0

func _process(delta):
	if not get_tree().paused:
		tiempo_transcurrido += delta
		
		var minutos: int = int(tiempo_transcurrido) / 60
		var segundos: int = int(tiempo_transcurrido) % 60
		
		# Formatear Timepo
		text = "%02d:%02d" % [minutos, segundos]
