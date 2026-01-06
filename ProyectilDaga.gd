# ProyectilDaga.gd
extends Area2D

#  Estadisticas propias de la DAGA
var dano_base: float = 10.0
var dano_total: float = 0.0
var velocidad_daga: float = 600.0
var direccion: Vector2 = Vector2.ZERO 

func _ready():
	# 1 Conectar la señal de colision
	body_entered.connect(_on_body_entered)
	
	# CALCULAR DAÑO TOTAL
	dano_total = dano_base * estadisticasJuego.modificador_dano
	
	# 2 Iniciar el temporizador para que la daga se autodestruya
	$Timer.wait_time = 2.0
	$Timer.timeout.connect(_on_timer_timeout)
	$Timer.start()


func _process(delta):
	# 3 Mover la daga constantemente
	position += direccion * velocidad_daga * delta

# 4 Función para rotar la imagen
func actualizar_rotacion():
	var angulo = direccion.angle()
	# Esto funciona para todas las direcciones arriba, abajo
	rotation = angulo
	
# 5 Cuando la daga choca con otro cuerpo
func _on_body_entered(body):
	if body.is_in_group("enemigo"):
		# 1 Calculamos daño base
		var dano_final = dano_base * estadisticasJuego.modificador_dano
		var es_critico = false
		
		# 2 Azar para el critico
		if randf() < estadisticasJuego.probabilidad_critico:
			dano_final *= 2
			es_critico = true
		
		# 3 Llamada unificada al enemigo
		body.recibir_dano(dano_final, es_critico)
		queue_free()

# 6 Cuando el temporizador se acaba
func _on_timer_timeout():
	queue_free()
