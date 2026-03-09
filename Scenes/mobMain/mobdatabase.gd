extends Node
class_name MobDatabase

# ===================== ARMAZENAMENTO DE MOBS =====================
var mobs: Dictionary = {}  # id → dados do mob

# ===================== INICIALIZAÇÃO =====================
func _ready():
	registrar_mobs_iniciais()

# ===================== REGISTRO DE MOBS =====================

# Registra os mobs padrão no banco
func registrar_mobs_iniciais():
	add_mob(1001, {
		"nome": "Mellon",
		"hp_max": 50,
		"atk": 5,
		"exp_drop": 15,
		"gold_drop": randi_range(5,10),
		"respawn_time": 9.0,
		"drop_item": [
			{ "id_item": 2, "chance": 0.50 },  # Poção Fraca
			{ "id_item": 1, "chance": 1.00 }    # Rock Soul Mellon
		]
	})

# Adiciona um mob ao banco de dados
func add_mob(id: int, mob_data: Dictionary):
	mobs[id] = mob_data
	print("Mob registrado:", mob_data.get("nome", "Desconhecido"))

# ===================== CONSULTA DE MOBS =====================

# Retorna os dados de um mob por ID
func get_mob_data(id: int) -> Dictionary:
	return mobs.get(id, {})  # Retorna dicionário vazio se não encontrado
