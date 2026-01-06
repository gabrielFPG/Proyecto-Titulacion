extends Node

const ENEMIGO_ESCENA = preload("res://Enemigo.tscn")
const TANQUE_ESCENA = preload("res://EnemigoTanque.tscn")

var spawn_cooldown: float = 2.0
var contador_enemigos: int = 0

@onready var jugador = get_tree().get_first_node_in_group("jugador") 


func _ready():
	# Configuracion del Timer para la generacion procedural 
	var timer = Timer.new()
	add_child(timer)
	timer.timeout.connect(_on_timer_timeout)
	timer.wait_time = spawn_cooldown
	timer.autostart = true
	timer.start()

func _on_timer_timeout():
	contador_enemigos += 1
	
	# 1 LOGICA DE HORDA: Cada 30 enemigos
	if contador_enemigos % 30 == 0:
		aparecer_horda()
	
	# 2 LoGICA DE TANQUE: Cada 10 enemigos, si no hay otro activo 
	elif contador_enemigos % 10 == 0:
		if get_tree().get_nodes_in_group("Tanques").size() == 0:
			spawn_enemigo(TANQUE_ESCENA)
		else:
			spawn_enemigo(ENEMIGO_ESCENA)
	
	# 3 ENEMIGO COMUN: Generacion estandar 
	else:
		spawn_enemigo(ENEMIGO_ESCENA)
	
func spawn_enemigo(escena_enemigo):
	if not is_instance_valid(jugador):
		return

	#  VALIDACION EXTRA DE SEGURIDAD PARA EL TANQUE
	if escena_enemigo == TANQUE_ESCENA:
		# Si ya hay un tanque
		if get_tree().get_nodes_in_group("Tanques").size() > 0:
			spawn_enemigo(ENEMIGO_ESCENA) 
			return

	var nuevo_enemigo = escena_enemigo.instantiate()
	nuevo_enemigo.global_position = calcular_posicion_spawn()
	get_parent().add_child(nuevo_enemigo)
	
	if escena_enemigo == TANQUE_ESCENA:
		mostrar_alerta_visual("ADVERTENCIA: TANQUE ACERCANDOSE!", Color.GOLD)

func calcular_posicion_spawn() -> Vector2:
	var centro_camara = jugador.global_position
	var radio_spawn = 700 
	var direccion_aleatoria = Vector2.from_angle(randf() * TAU).normalized()
	return centro_camara + (direccion_aleatoria * radio_spawn)

func mostrar_alerta_visual(mensaje: String, color_alerta: Color):
	var alerta = get_tree().current_scene.find_child("AvisoAlerta", true, false)
	if alerta:
		alerta.text = mensaje
		alerta.modulate = color_alerta
		alerta.show()
		
		# Animacion para llamar la atencion del jugador
		var tween = create_tween().set_loops(4)
		tween.tween_property(alerta, "modulate:a", 0.0, 0.2)
		tween.tween_property(alerta, "modulate:a", 1.0, 0.2)
		
		await get_tree().create_timer(2.0).timeout
		alerta.hide()

func aparecer_horda():
	# Alerta roja para la Horda
	mostrar_alerta_visual("ALERTA: SE ACERCA UNA HORDA!", Color.RED)
	
	# Espera estrategica para generar tension
	await get_tree().create_timer(1.5).timeout
	
	var cantidad_horda = 20 
	var radio = 550.0 
	
	for i in range(cantidad_horda):
		# Distribucion horda en circulo
		var angulo = (PI * 2 / cantidad_horda) * i
		var pos_relativa = Vector2(cos(angulo), sin(angulo)) * radio
		
		var enemigo_horda = ENEMIGO_ESCENA.instantiate()
		
		# debiles pero RAPIDOS
		enemigo_horda.global_position = jugador.global_position + pos_relativa
		get_parent().add_child(enemigo_horda)
