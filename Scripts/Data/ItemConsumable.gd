extends Resource
class_name ItemConsumable

# ==========================================================
# ENUMS
# ==========================================================

enum ConsumableType {
	POTION,
	FOOD
}

# ==========================================================
# IDENTIFICAÇÃO
# ==========================================================

@export var nome : String
@export var icon : Texture2D
@export var tipo : ConsumableType = ConsumableType.POTION

# ==========================================================
# STACK
# ==========================================================

@export var amount : int = 1
@export var max_amount : int = 99

# ==========================================================
# EFEITO
# ==========================================================

@export var effect_stat : statDatabase.Stats
@export var value : int = 10
@export var duration : int = 5 # segundos

# ==========================================================
# DROP
# ==========================================================

@export var chance_drop : float = 1.0

# ==========================================================
# CONTROLE INTERNO
# ==========================================================

var is_active := false

# ==========================================================
# USO
# ==========================================================

func is_consumable() -> bool:
	return true

func can_use() -> bool:
	return amount > 0

func apply_effect():

	if not can_use():
		return

	amount -= 1

	_apply_to_character()

# ==========================================================
# APLICAÇÃO NO PERSONAGEM
# ==========================================================

func _apply_to_character():

	var stat_type = statDatabase.get_stat_type(effect_stat)

	if stat_type == statDatabase.StatValueType.INTEGER:

		gameState.apply_temp_stat(effect_stat, value, duration)

	else:
		# BOOLEAN ativa por duração
		gameState.apply_temp_bool(effect_stat, duration)

# ==========================================================
# UI HELPERS
# ==========================================================

func get_tipo_text() -> String:
	match tipo:
		ConsumableType.POTION: return "Potion"
		ConsumableType.FOOD: return "Food"
	return ""

func get_stack_text() -> String:
	return str(amount)
