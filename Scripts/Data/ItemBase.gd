extends Resource
class_name ItemBase

enum UpgradeMethod {
	CURRENCY,
	COMBAT_EXP,
	MATERIAL,
	NONE
}

@export var upgrade_method : UpgradeMethod = UpgradeMethod.NONE
# ==========================================================
# IDENTIFICAÇÃO GLOBAL
# ==========================================================

@export var nome : String
@export var creatorItem : String = ""   # usado no futuro para craft
@export var icon : Texture2D
@export var unique_id : String = ""

# ==========================================================
# UNIQUE ID SYSTEM
# ==========================================================

func generate_unique_id():

	# Evita sobrescrever se já existir
	if unique_id != "" and unique_id != null:
		return

	var chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
	unique_id = ""

	for i in range(12):
		unique_id += chars[randi() % chars.length()]
