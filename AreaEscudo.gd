# AreaEscudo.gd
extends Area2D

var offset_radio: float = 80.0 # Distancia de la orbita desde el centro del jugador.

# Variables de rotacion 
var velocidad_rotacion: float = PI 

func _ready():
	# Importante para que el jugador los encuentre
	add_to_group("escudos_jugador")

func _physics_process(delta):
	
	# 1 Obtenemos nuestra posición actual
	var vector_a_rotar = position
	
	# 2 Rotamos el vector por la velocidad de rotación
	vector_a_rotar = vector_a_rotar.rotated(velocidad_rotacion * delta)
	
	# 3 Asignamos la nueva posicion local rotada
	position = vector_a_rotar
	
	# 4 Rotacion visual (gira sobre sí mismo)
	rotation += 1.0 * delta

# Usamos 'position' local, ya que es hijo del jugador
func inicializar_posicion_hijo(angulo_rotacion: float):
	
	# 1 Calcular el desplazamiento inicial
	var desplazamiento = Vector2(offset_radio, 0).rotated(angulo_rotacion)
	
	# 2 Asignar la posicion LOCAL
	position = desplazamiento
	
	# 3. Rotacion visual inicial
	rotation = angulo_rotacion


# Colisión con cuerpos escudo
func _on_body_entered(body):
	if body.is_in_group("enemigo"):
		# 1 El escudo detecta al enemigo.
		# 2 Se elimina a sí mismo
		queue_free() 
		

# Colision con areas
func _on_area_entered(area):
	if area.is_in_group("enemigo"):
		queue_free()
