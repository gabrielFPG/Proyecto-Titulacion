# ExpGema.gd
extends Area2D

var valor_exp: int = 1 
var jugador_referencia = null
var siendo_atraida: bool = false
var velocidad_atraccion: float = 100.0 

func _ready():

	body_entered.connect(_on_body_entered)

func _physics_process(delta):
	# iman
	if siendo_atraida == true:
		if is_instance_valid(jugador_referencia):
			# Calculamos la direccion hacia el jugador
			var objetivo = jugador_referencia.global_position
			var direccion = (objetivo - global_position).normalized()
			
			# Mover la gema fisicamente
			global_position += direccion * velocidad_atraccion * delta
			
			# plusss la velocidad para que no se escape
			velocidad_atraccion += 100 * delta

func _on_body_entered(body):
	if body.is_in_group("jugador"):
		if body.has_method("ganar_experiencia"):
			body.ganar_experiencia(valor_exp)
			queue_free()

# Esta funcion sera llamada por el Jugador
func empezar_atraccion(jugador):
	jugador_referencia = jugador
	siendo_atraida = true
