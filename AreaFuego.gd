extends Area2D

# --- VARIABLES DE BALANCEO ---
var dano_base: float = 5.0       
var tiempo_golpe: float = 1.0    

# --- VARIABLES DE CONTROL ---
var timer_golpe: float = -2.0    
var enemigos_dentro: Array = [] 

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)

func _physics_process(delta):
	timer_golpe += delta
	
	if timer_golpe >= tiempo_golpe:
		timer_golpe = 0.0 
		# LLAMADA A LA FUNCIÓN (Debe llamarse igual que abajo)
		aplicar_dano_circular()

# --- ESTA ES LA FUNCIÓN QUE TE FALTABA O TENÍA OTRO NOMBRE ---
func aplicar_dano_circular():
	for body in enemigos_dentro:
		if is_instance_valid(body) and body.is_in_group("enemigo"):
			var dano_final = dano_base * estadisticasJuego.modificador_dano
			var es_critico = false
			
			if randf() < estadisticasJuego.probabilidad_critico:
				dano_final *= 2
				es_critico = true
			
			body.recibir_dano(dano_final, es_critico)

# --- DETECCIÓN (Asegúrate de que estos nombres coincidan con tus conexiones) ---
func _on_body_entered(body):
	if body.is_in_group("enemigo") and not enemigos_dentro.has(body):
		enemigos_dentro.append(body)

func _on_body_exited(body):
	if enemigos_dentro.has(body):
		enemigos_dentro.erase(body)

func _on_area_entered(area):
	if area.is_in_group("enemigo") and not enemigos_dentro.has(area):
		enemigos_dentro.append(area)

func _on_area_exited(area):
	if enemigos_dentro.has(area):
		enemigos_dentro.erase(area)
