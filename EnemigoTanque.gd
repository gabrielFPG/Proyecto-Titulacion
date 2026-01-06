extends "res://Enemigo.gd"

# --- NUEVAS VARIABLES PARA EL DAÑO ---
var dano_tanque: float = 20.0        #
var tiempo_entre_ataques: float = 1.0 #
var timer_ataque: float = 0.0

func _ready():
	add_to_group("Tanques") 
	super._ready() #
	
	# Estadísticas escaladas
	vida_maxima = 150.0 * estadisticasJuego.dificultad_actual 
	vida_actual = vida_maxima
	velocidad_movimiento = 35.0 

func _physics_process(delta):
	if is_instance_valid(jugador):
		# 1. Movimiento constante hacia el jugador
		var direccion = global_position.direction_to(jugador.global_position)
		velocity = direccion * velocidad_movimiento
		
		# move_and_slide() permite el movimiento suave
		move_and_slide()
		
		# 2. Giro del sprite
		$Sprite2D.flip_h = direccion.x < 0
		
		# 3. LÓGICA DE DAÑO POR PROXIMIDAD (Elimina la sensación de "pared")
		# En lugar de colisión física, medimos la distancia
		timer_ataque += delta
		if timer_ataque >= tiempo_entre_ataques:
			# Si la distancia es menor a 40 píxeles, el tanque golpea
			if global_position.distance_to(jugador.global_position) < 45.0:
				timer_ataque = 0.0
				if jugador.has_method("recibir_dano_jugador"):
					jugador.recibir_dano_jugador(dano_tanque)

func recibir_dano(cantidad: float, es_critico: bool = false):
	vida_actual -= cantidad
	var tween = create_tween()
	modulate = Color(5, 5, 5) 
	tween.tween_property(self, "modulate", Color.WHITE, 0.1) #
	
	mostrar_numero_dano(cantidad, es_critico)
	if vida_actual <= 0:
		morir()

func morir():
	var nueva_gema = EXP_GEMA_ESCENA.instantiate()
	nueva_gema.global_position = global_position
	nueva_gema.valor_exp = 50
	nueva_gema.modulate = Color(2.0, 0.0, 2.0, 1.0) 
	nueva_gema.scale = Vector2(1.2, 1.2) 
	get_parent().add_child(nueva_gema)
	queue_free() #

func mostrar_numero_dano(cantidad, es_critico):
	var lbl = Label.new()
	lbl.text = str(round(cantidad))
	lbl.z_index = 25 
	lbl.label_settings = LabelSettings.new()
	lbl.label_settings.outline_size = 5
	lbl.label_settings.outline_color = Color.BLACK
	
	if es_critico:
		lbl.text += "!!" 
		lbl.label_settings.font_size = 30 
		lbl.label_settings.font_color = Color.ORANGE_RED
	else:
		lbl.label_settings.font_size = 22
		lbl.label_settings.font_color = Color.DARK_VIOLET
	
	lbl.global_position = global_position + Vector2(randf_range(-25, 25), -60)
	get_tree().current_scene.add_child(lbl)
	get_tree().create_timer(0.7).timeout.connect(lbl.queue_free)
	
	var tw = create_tween()
	tw.tween_property(lbl, "position:y", lbl.position.y - 60, 0.6)
	tw.parallel().tween_property(lbl, "modulate:a", 0.0, 0.6)
