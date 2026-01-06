# jugador.gd
extends CharacterBody2D

# 1 Escenas de Armas
const DAGA_ESCENA = preload("res://ProyectilDaga.tscn")
const LATIGO_ESCENA = preload("res://AreaLatigo.tscn")
const FUEGO_ESCENA = preload("res://AreaFuego.tscn")
const ESCUDO_ESCENA = preload("res://AreaEscudo.tscn")

# Al principio del script, junto a las otras variables
var nivel: int = 1
var experiencia_actual: float = 0.0
var experiencia_requerida: float = 100.0

# 2 Variables de Combate y Vida
var vida_max: int = 100
var vida_actual: int = 100
var puede_recibir_dano: bool = true

# 3 Cooldowns de Armas
var cooldown_daga: float = 1.5 	
var cooldown_latigo: float = 1.1
var cooldown_escudo: float = 10.0

var timer_daga: float = 0.0
var timer_latigo: float = 0.0
var timer_escudo: float = 0.0

var ultima_direccion: Vector2 = Vector2.RIGHT
var anillo_instanciado: bool = false

# 4. Nodos
@onready var timer_inmunidad = $TimerInmunidad
@onready var barra_vida = $ProgressBar
@onready var barra_exp = get_tree().current_scene.find_child("BarraExperiencia", true, false)
@onready var etiqueta_nivel = get_tree().current_scene.find_child("EtiquetaNivel", true, false)

func _ready():
	vida_max = estadisticasJuego.vida_maxima
	vida_actual = estadisticasJuego.vida_actual
	
	if is_instance_valid(barra_vida):
		barra_vida.max_value = vida_max
		barra_vida.value = vida_actual
	
	# Centrar jugador
	var tamano_viewport = get_viewport_rect().size
	global_position = tamano_viewport / 2
	
	# Inicializar barra de EXP
	if is_instance_valid(barra_exp):
		barra_exp.max_value = estadisticasJuego.experiencia_necesaria
		barra_exp.value = estadisticasJuego.experiencia_actual

func _physics_process(delta):
	_manejar_armas(delta)
	
	var direccion = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	# LA MIRA
	if direccion.x < 0:
		$Sprite2D.flip_h = true  # izq
	elif direccion.x > 0:
		$Sprite2D.flip_h = false # der
	
	if direccion != Vector2.ZERO:
		ultima_direccion = direccion.normalized()
		
	# Usamos la velocidad de tus estadisticas globales
	velocity = direccion * estadisticasJuego.velocidad_movimiento
	move_and_slide()

# --- SISTEMA DE DAÑO Y MUERTE ---
func recibir_dano(cantidad: int):
	if not puede_recibir_dano:
		return
	
	# 1 ESCUDO
	# Buscar escudos
	var lista_escudos = get_tree().get_nodes_in_group("escudos_jugador")
	
	if lista_escudos.size() > 0:
		# Si hay al menos uno, lo usamos como protección
		var escudo_a_eliminar = lista_escudos[0]
		escudo_a_eliminar.queue_free()
		
		# Feedback visual de "Bloqueo"
		_efecto_bloqueo()
		

		puede_recibir_dano = false
		timer_inmunidad.start(0.5) # Inmunidad
		
		print("¡Impacto repelido por el escudo! Quedan: ", lista_escudos.size() - 1)
		return 

	# 2 DAÑO REAL (Si no hay escudos)
	vida_actual -= cantidad
	if is_instance_valid(barra_vida):
		barra_vida.value = vida_actual
	
	# Efecto de daño rojo
	modulate = Color.RED
	puede_recibir_dano = false
	timer_inmunidad.start() # Inmunidad normal
	
	if vida_actual <= 0:
		morir()

func _efecto_bloqueo():
	# Un destello para indicar que el escudo funciona
	var tw = create_tween()
	tw.tween_property(self, "modulate", Color.CYAN, 0.1)
	tw.tween_property(self, "modulate", Color.WHITE, 0.1)

func morir():
	print("¡El jugador ha muerto!")
	# Pantalla de Game Over
	get_tree().change_scene_to_file("res://EscenaGameOver.tscn")

func _on_timer_inmunidad_timeout():
	puede_recibir_dano = true
	modulate = Color.WHITE 

# --- SISTEMA DE ARMAS Y EXPERIENCIA ---

func _manejar_armas(delta):
	# 1 Daga 
	timer_daga += delta
	var cooldown_final_daga = (cooldown_daga - (estadisticasJuego.nivel_daga_veloz * 0.03)) * estadisticasJuego.modificador_tiempo_recarga
	if timer_daga >= max(0.1, cooldown_final_daga):
		_disparar_proyectil(DAGA_ESCENA, ultima_direccion)
		timer_daga = 0.0

	# 2 Latigo Solo si el nivel es > 0
	if estadisticasJuego.nivel_latigo > 0:
		timer_latigo += delta
		if timer_latigo >= cooldown_latigo:
			_disparar_latigo(LATIGO_ESCENA)
			timer_latigo = 0.0
	
	# 3 Escudo Solo si el nivel es > 0
	if estadisticasJuego.nivel_escudo > 0:
		timer_escudo += delta
		if timer_escudo >= cooldown_escudo:
			_disparar_escudo_rotatorio(ESCUDO_ESCENA)
			timer_escudo = 0.0

	# 4 Fuego Solo si el nivel es > 0
	if estadisticasJuego.nivel_fuego > 0 and not anillo_instanciado:
		var anillo = FUEGO_ESCENA.instantiate()
		add_child(anillo)
		anillo_instanciado = true

func _disparar_proyectil(arma_escena, direccion):
	var nuevo = arma_escena.instantiate()
	nuevo.global_position = global_position
	nuevo.direccion = direccion
	if nuevo.has_method("actualizar_rotacion"): nuevo.actualizar_rotacion()
	get_parent().add_child(nuevo)

func _disparar_latigo(arma_escena):
	var latigo = arma_escena.instantiate()
	latigo.global_position = global_position + (ultima_direccion * 50)
	if latigo.has_method("actualizar_rotacion"):
		latigo.ultima_direccion = ultima_direccion
		latigo.actualizar_rotacion()
	get_parent().add_child(latigo)

func _disparar_escudo_rotatorio(arma_escena):
	for i in range(4):
		var angulo = deg_to_rad(float(i) * 90.0)
		var escudo = arma_escena.instantiate()
		add_child(escudo)
		if escudo.has_method("inicializar_posicion_hijo"):
			escudo.inicializar_posicion_hijo(angulo)

func ganar_experiencia(cantidad: int):
	estadisticasJuego.experiencia_actual += cantidad
	
	# barra exp
	if estadisticasJuego.experiencia_actual >= estadisticasJuego.experiencia_necesaria:
		subir_de_nivel()
	
	actualizar_interfaz_exp()

func subir_de_nivel():
	estadisticasJuego.nivel += 1
	# Restamos la experiencia requerida para que el sobrante pase al siguiente nivel
	estadisticasJuego.experiencia_actual -= estadisticasJuego.experiencia_necesaria
	
	# Aumentamos la dificultad para el proximo nivel
	estadisticasJuego.experiencia_necesaria = int(estadisticasJuego.experiencia_necesaria * 1.5)
	
	# Actualizamos el texto del nivel
	if etiqueta_nivel:
		etiqueta_nivel.text = "LV " + str(estadisticasJuego.nivel)
	
	# --- Logica de Pausa y Menu ---
	get_tree().paused = true
	var menu = get_tree().get_first_node_in_group("menu_mejoras")
	if is_instance_valid(menu): 
		menu.mostrar_menu()

func actualizar_interfaz_exp():
	if is_instance_valid(barra_exp):
		# Actualizamos el maximo por si cambio al subir de nivel
		barra_exp.max_value = estadisticasJuego.experiencia_necesaria
		
		# Animacion de la barra
		var tween = create_tween()
		tween.tween_property(barra_exp, "value", estadisticasJuego.experiencia_actual, 0.2).set_trans(Tween.TRANS_SINE)

func _on_area_iman_area_entered(area: Area2D) -> void:
	if area.is_in_group("gemas") or area.has_method("empezar_atraccion"):
		area.empezar_atraccion(self)


func crear_nuevo_escudo_orbital():
	var ruta = "res://Escudo.tscn"
	var escena = load(ruta)
	
	if escena:
		var instancia = escena.instantiate()
		add_child(instancia)
		
		# no se amontonen
		var angulo_azar = randf_range(0, 2 * PI)
		instancia.inicializar_posicion_hijo(angulo_azar)
		

func reiniciar_todo():
	# 1 Limpiamos los datos 
	estadisticasJuego.resetear_partida()
	
	# 2 Reseteamos la barra visualmente antes de recargar
	var barra_exp = get_node("../CanvasLayer/BarraExperiencia") 
	if barra_exp:
		barra_exp.value = 0
	
	# 3 Recargamos el nivel
	get_tree().paused = false 
	get_tree().reload_current_scene()
