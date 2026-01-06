# AreaLatigo.gd
extends Area2D

# Variable que recibira la ultima direccion del jugador
var ultima_direccion: Vector2 = Vector2.RIGHT 

# Funcion llamada desde el jugador para rotar el latigo
func actualizar_rotacion():
	# Calcula el angulo de la direccion
	var angulo_rad = ultima_direccion.angle()
	# Asigna la rotación del nodo al angulo
	rotation = angulo_rad

# Estadisticas propias del arma
var dano_base: float = 15.0
var duracion: float = 0.25 # Lo que area de golpe durara 

func _ready():
	# 1 Aplicar el daño total al arma
	dano_base *= estadisticasJuego.modificador_dano
	
	# 2 Iniciar el temporizador para que el area de golpe desaparezca
	var timer = Timer.new()
	add_child(timer)
	# Conecta la señal 'timeout' para liberar el nodo de la memoria
	timer.timeout.connect(queue_free) 
	timer.start(duracion)

# Función que Godot llama cuando algo entra en el Area2D
func _on_body_entered(body):
	# Logica de deteccion: si el latigo golpea a un enemigo
	if body.is_in_group("enemigo"):
		body.recibir_dano(dano_base)

func _on_area_entered(area):
	# Si usas areas para los enemigos en lugar de cuerpos
	var entidad = area.get_parent() if area.get_parent().is_in_group("enemigo") else area
	
	if entidad.is_in_group("enemigo"):
		var dano_final = dano_base * estadisticasJuego.modificador_dano
		var es_critico = randf() < estadisticasJuego.probabilidad_critico
		
		if es_critico:
			dano_final *= 2
			
		entidad.recibir_dano(dano_final, es_critico)
