extends Panel

func _ready():
	$Timer.timeout.connect(_on_tutorial_terminado)

func _on_tutorial_terminado():
	# Tween para que desaparezca suavemente
	var tween = create_tween()
	
	# Cambia la transparencia
	tween.tween_property(self, "modulate:a", 0.0, 1.0)
	
	# Cuando termine de hacerse invisible lo quita
	tween.finished.connect(queue_free)
