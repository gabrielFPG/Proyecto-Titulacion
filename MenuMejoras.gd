# MenuMejoras.gd
extends CanvasLayer

var PASIVAS_DISPONIBLES = {
	"+25% Daño (Pasiva)": "aplicar_dano",
	"-5% Cooldown": "aplicar_cooldown",
	"+25 Vel. Movimiento": "aplicar_velocidad",
	"+2% Crítico": "aplicar_critico",
	"MEJORAR_DAGA_BASE": "mejorar_daga_veloz",
	"MEJORAR_LATIGO_BASE": "mejorar_latigo",
	"MEJORAR_ESCUDO_BASE": "mejorar_escudo", 
	"MEJORAR_FUEGO_BASE": "mejorar_fuego"
}

var opciones_actuales: Array = []

func _ready():
	get_node("PanelContainer/VBoxContainer/Opcion1").pressed.connect(func(): seleccionar_mejora(0))
	get_node("PanelContainer/VBoxContainer/Opcion2").pressed.connect(func(): seleccionar_mejora(1))
	get_node("PanelContainer/VBoxContainer/Opcion3").pressed.connect(func(): seleccionar_mejora(2))
	hide()
	
	for i in range(1, 4):
		var btn = get_node("PanelContainer/VBoxContainer/Opcion" + str(i))
		btn.mouse_entered.connect(func(): btn.modulate = Color(1.5, 1.5, 1.5)) 
		btn.mouse_exited.connect(func(): btn.modulate = Color.WHITE) 

# ------------------ LOGICA DE GENERACION ALEATORIA ------------------

func generar_opciones():
	opciones_actuales = []
	var num_opciones_restantes: int
	
	if estadisticasJuego.daga_evolucionada_desbloqueada:
		opciones_actuales.append("CUCHILLOS INFINITOS (EVOLUCION)")
		num_opciones_restantes = 2
	else:
		num_opciones_restantes = 3
	
	# Obtenemos todas las llaves del diccionario para elegir al azar
	var disponibles = PASIVAS_DISPONIBLES.keys()
	
	for i in range(num_opciones_restantes):
		if disponibles.size() > 0:
			var indice_aleatorio = randi_range(0, disponibles.size() - 1)
			var nombre_opcion = disponibles[indice_aleatorio]
			opciones_actuales.append(nombre_opcion)
			disponibles.remove_at(indice_aleatorio)
	
	# Reemplazo dinamico de los nombres con el nivel actual
	for i in range(opciones_actuales.size()):
		if opciones_actuales[i] == "MEJORAR_DAGA_BASE":
			opciones_actuales[i] = "Mejorar Daga Veloz (Nivel " + str(estadisticasJuego.nivel_daga_veloz + 1) + ")"
		elif opciones_actuales[i] == "MEJORAR_LATIGO_BASE":
			opciones_actuales[i] = "Mejorar Látigo (Nivel " + str(estadisticasJuego.nivel_latigo + 1) + ")"
		elif opciones_actuales[i] == "MEJORAR_ESCUDO_BASE":
			opciones_actuales[i] = "Mejorar Escudo (Nivel " + str(estadisticasJuego.nivel_escudo + 1) + ")"
		elif opciones_actuales[i] == "MEJORAR_FUEGO_BASE":
			opciones_actuales[i] = "Mejorar Fuego (Nivel " + str(estadisticasJuego.nivel_fuego + 1) + ")"

	# Actualizar visualmente los botones
	get_node("PanelContainer/VBoxContainer/Opcion1").text = opciones_actuales[0]
	get_node("PanelContainer/VBoxContainer/Opcion2").text = opciones_actuales[1]
	get_node("PanelContainer/VBoxContainer/Opcion3").text = opciones_actuales[2]

func mostrar_menu():
	generar_opciones()
	show()

func seleccionar_mejora(indice: int):
	var texto_elegido = opciones_actuales[indice]
	var nombre_funcion: String 
	
	# Identificar quq funcion llamar segun el texto del boton
	if texto_elegido.begins_with("Mejorar Daga Veloz"):
		nombre_funcion = PASIVAS_DISPONIBLES["MEJORAR_DAGA_BASE"]
	elif texto_elegido.begins_with("Mejorar Látigo"):
		nombre_funcion = PASIVAS_DISPONIBLES["MEJORAR_LATIGO_BASE"]
	elif texto_elegido.begins_with("Mejorar Escudo"):
		nombre_funcion = PASIVAS_DISPONIBLES["MEJORAR_ESCUDO_BASE"]
	elif texto_elegido.begins_with("Mejorar Fuego"):
		nombre_funcion = PASIVAS_DISPONIBLES["MEJORAR_FUEGO_BASE"]
	elif texto_elegido == "CUCHILLOS INFINITOS (EVOLUCIÓN)":
		nombre_funcion = "aplicar_evolucion_daga"
	else:
		nombre_funcion = PASIVAS_DISPONIBLES[texto_elegido]
	
	if has_method(nombre_funcion):
		call(nombre_funcion)
	
	ocultar_menu()

func ocultar_menu():
	hide()
	get_tree().paused = false

# ------------------ FUNCIONES DE APLICACIoN ------------------

func aplicar_dano():
	estadisticasJuego.modificador_dano += 0.25 
	
	# Evolucion (necesitas llegar a 5)
	estadisticasJuego.nivel_pasiva_dano += 1 
	
	print("Daño aumentado! Multiplicador actual: ", estadisticasJuego.modificador_dano)
	verificar_evolucion()

func mejorar_daga_veloz():
	if estadisticasJuego.nivel_daga_veloz < 8: 
		estadisticasJuego.nivel_daga_veloz += 1
		
		estadisticasJuego.modificador_dano += 0.5 
		
		print("Daga Nivel: ", estadisticasJuego.nivel_daga_veloz)
		print("Modificador Total: ", estadisticasJuego.modificador_dano)
	verificar_evolucion()

func mejorar_latigo():
	if estadisticasJuego.nivel_latigo < 8: 
		estadisticasJuego.nivel_latigo += 1

		estadisticasJuego.modificador_dano += 0.3 
		print("Latigo nivel: ", estadisticasJuego.nivel_latigo)

func mejorar_escudo():
	if estadisticasJuego.nivel_escudo < 8:
		estadisticasJuego.nivel_escudo += 1
		
		var jugador = get_tree().get_first_node_in_group("jugador")
		if jugador:
			jugador.crear_nuevo_escudo_orbital()
			
		print("Escudo mejorado. Ahora tienes mas proteccion.")

func mejorar_fuego():
	if estadisticasJuego.nivel_fuego < 8:
		estadisticasJuego.nivel_fuego += 1
		estadisticasJuego.modificador_dano += 0.2
		print("Fuego nivel: ", estadisticasJuego.nivel_fuego)

func aplicar_cooldown():
	estadisticasJuego.modificador_tiempo_recarga -= 0.5 

func aplicar_velocidad():
	estadisticasJuego.velocidad_movimiento += 25.0

func aplicar_critico():
	estadisticasJuego.probabilidad_critico += 0.2 

func verificar_evolucion():
	# requiere 5 niveles para evolucionar
	if estadisticasJuego.nivel_daga_veloz >= 8 and estadisticasJuego.nivel_pasiva_dano >= 5:
		if not estadisticasJuego.daga_evolucionada_desbloqueada:
			estadisticasJuego.daga_evolucionada_desbloqueada = true
			print("Evolucion Desbloqueada!")

func aplicar_evolucion_daga():
	estadisticasJuego.daga_evolucionada_desbloqueada = true
