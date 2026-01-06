# Enemigo.gd
extends CharacterBody2D
const EXP_GEMA_ESCENA = preload("res://ExpGema.tscn")

# Estadisticas
var vida_maxima: float = 20.0
var vida_actual: float = 20.0
var velocidad_movimiento: float = 40.0 # Debe ser menor a la del jugador

# Referencia al Jugador
@onready var jugador = get_tree().get_first_node_in_group("jugador") 

func _ready():
	# Consultamos la dificultad del momento en que nace
	var multi = estadisticasJuego.dificultad_actual
	
	# Escalamos la vida base por la dificultad
	vida_maxima = 20.0 * multi
	vida_actual = vida_maxima
	
	# Tambien puedes escalar su velocidad un poco
	velocidad_movimiento = 40.0 + (multi * 5)

func _physics_process(delta):
	if is_instance_valid(jugador):
		var distancia = global_position.distance_to(jugador.global_position)
		
		#  Si esta a menos de 30 pixeles, deja de empujar hacia el centro
		if distancia > 30:
			var direccion = global_position.direction_to(jugador.global_position)
			velocity = direccion * velocidad_movimiento
		else:
			# Si esta muy cerca, se detiene o se mueve muy lento para no bloquear
			velocity = Vector2.ZERO
		
		move_and_slide()
		
		var direccion = global_position.direction_to(jugador.global_position)
		velocity = direccion * velocidad_movimiento

		
		if direccion.x < 0:
			$Sprite2D.flip_h = true
		elif direccion.x > 0:
			$Sprite2D.flip_h = false

# Si el enemigo toca el CUERPO del jugador
func _on_body_entered(body):
	if body.is_in_group("jugador"):
		if body.has_method("recibir_dano"):
			body.recibir_dano(10)
			$TimerAtaque.start()

# Si el enemigo toca el area del escudo
func _on_area_entered(area):
	if area.is_in_group("escudo"):

		print("Ataque bloqueado!")
# Funcion para recibir daño 
func recibir_dano(cantidad: float, es_critico: bool = false):
	vida_actual -= cantidad
	
	# Efecto visual de destello blanco
	var tween = create_tween()
	modulate = Color(10, 10, 10) 
	tween.tween_property(self, "modulate", Color.WHITE, 0.1) 
	
	# Pasamos la información al label
	mostrar_numero_dano(cantidad, es_critico) 
	
	if vida_actual <= 0:
		morir()

func morir():
	var nueva_gema = EXP_GEMA_ESCENA.instantiate()
	nueva_gema.global_position = global_position
	
	# Le asignamos un valor base un poco mas alto que 1
	nueva_gema.valor_exp = 20
	
	get_parent().add_child(nueva_gema)
	queue_free()
	
func _on_area_ataque_body_stay(body):
	if body.is_in_group("jugador"):
		if body.has_method("recibir_dano"):
			body.recibir_dano(10) 
			print("golpe al jugador!!!!!!!!!!!")

func _on_timer_ataque_timeout():
	var cuerpos = $AreaAtaque.get_overlapping_bodies()
	
	for cuerpo in cuerpos:
		if cuerpo.is_in_group("jugador"):
			cuerpo.recibir_dano(10)
			print("IMPACTO DETECTADO!")

func mostrar_numero_dano(cantidad, es_critico):
	var lbl = Label.new()
	# Redondeamos a numeros enteros para mayor claridad
	lbl.text = str(round(cantidad)) 
	
	lbl.z_index = 25
	lbl.label_settings = LabelSettings.new()
	lbl.label_settings.outline_size = 4
	lbl.label_settings.outline_color = Color.BLACK

	# --- LOGICA DE CRITICO ---
	if es_critico:
		lbl.text += "!" 
		lbl.label_settings.font_size = 26 
		lbl.label_settings.font_color = Color.ORANGE
	else:
		lbl.label_settings.font_size = 18
		lbl.label_settings.font_color = Color.YELLOW
	
	# Posicionamiento y animacion
	lbl.global_position = global_position + Vector2(randf_range(-15, 15), -30)
	get_tree().current_scene.add_child(lbl)
	get_tree().create_timer(0.6).timeout.connect(lbl.queue_free)
	
	var tw = create_tween()
	tw.tween_property(lbl, "position:y", lbl.position.y - 50, 0.5)
	tw.parallel().tween_property(lbl, "modulate:a", 0.0, 0.5)
