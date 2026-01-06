# estadisticasJuego.gd
extends Node

# --- Inventario y Niveles ---
var nivel_daga_veloz: int = 1 
var nivel_latigo: int = 0
var nivel_escudo: int = 0
var nivel_fuego: int = 0
var nivel_pasiva_dano: int = 0
var daga_evolucionada_desbloqueada: bool = false

# --- Variables de Mundo y Dificultad ---
var nivel: int = 1
var experiencia_actual: float = 0.0
var experiencia_necesaria: float = 100.0
var dificultad_actual: float = 1.0
var tiempo_total: float = 0.0 

# --- Modificadores Globales ---
var modificador_dano: float = 1.0 
var modificador_tiempo_recarga: float = 1.0 
var velocidad_movimiento: float = 165.0 
var probabilidad_critico: float = 0.0
var vida_maxima: int = 100
var vida_actual: int = 100

func resetear_partida():
	nivel = 1
	experiencia_actual = 0.0
	experiencia_necesaria = 100.0
	tiempo_total = 0.0
	modificador_dano = 1.0
	modificador_tiempo_recarga = 1.0
	probabilidad_critico = 0.0
	velocidad_movimiento = 150.0
	nivel_daga_veloz = 1
	nivel_latigo = 0
	nivel_escudo = 0
	nivel_fuego = 0
	nivel_pasiva_dano = 0
	daga_evolucionada_desbloqueada = false
