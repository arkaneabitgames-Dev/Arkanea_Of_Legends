extends Resource
class_name ItemRune

# ==========================================================
# ENUMS
# ==========================================================

enum TierType {
	I,
	II,
	III
}

# ==========================================================
# IDENTIDADE
# ==========================================================

@export var nome : String
@export var icon : Texture2D
@export_multiline var description : String

@export var tier : TierType = TierType.I
@export var level : int = 1
@export var locked : bool = false

# ==========================================================
# STAT PRINCIPAL
# ==========================================================

@export var effect_stat : statDatabase.Stats

@export var min_value : int = 0
@export var max_value : int = 0

var stat_value

# ==========================================================
# CHANCE DE QUEBRA
# ==========================================================

@export_range(0.0, 1.0, 0.01)
var break_min : float = 0.0

@export_range(0.0, 1.0, 0.01)
var break_max : float = 0.0

var break_base : float = 0.0

# ==========================================================
# MULTIPLIER POR TIER
# ==========================================================

var tier_multiplier := {
	TierType.I: 2.0,
	TierType.II: 4.5,
	TierType.III: 10.2
}

# ==========================================================
# ECONOMIA
# ==========================================================

@export var upgrade_currency : ScorePoint.ScoreType = ScorePoint.ScoreType.GOLD
@export var base_upgrade_cost : int = 50

# ==========================================================
# GERAÇÃO (Drop)
# ==========================================================

func generate():

	var multiplier : float = tier_multiplier[tier]

	# Gerar stat
	var stat_type = statDatabase.get_stat_type(effect_stat)

	if stat_type == statDatabase.StatValueType.INTEGER:
		stat_value = int(
			randi_range(min_value, max_value) * multiplier
		)
	else:
		var roll = randi_range(min_value, max_value) * multiplier
		stat_value = roll > (max_value * 0.6)

	# Gerar break base
	break_base = randf_range(break_min, break_max)

# ==========================================================
# BREAK REAL (Redução por Level)
# ==========================================================

func get_break_chance() -> float:

	# Level 1 → 0.0
	# Level 10 → 1.0
	var reduction_factor := float(level - 1) / 9.0

	# Redução máxima configurável (70% do valor base)
	var max_reduction := 0.7

	var reduction := break_base * max_reduction * reduction_factor

	return max(break_base - reduction, 0.0)

# ==========================================================
# RETORNO PARA UI
# ==========================================================

func get_stats() -> Array:

	var result := []

	var stat_type = statDatabase.get_stat_type(effect_stat)
	var final_value

	if stat_type == statDatabase.StatValueType.INTEGER:
		final_value = stat_value + (level - 1) * 2
	else:
		final_value = stat_value

	result.append({
		"id": effect_stat,
		"icon": statDatabase.get_stat_icon(effect_stat),
		"value": final_value
	})

	return result

# ==========================================================
# POWER
# ==========================================================

func get_power() -> int:

	var weight = statDatabase.get_stat_weight(effect_stat)
	var stat_type = statDatabase.get_stat_type(effect_stat)

	if stat_type == statDatabase.StatValueType.INTEGER:
		return int((stat_value + (level - 1) * 2) * weight)
	else:
		if stat_value:
			return int(10 * weight)

	return 0

# ==========================================================
# UPGRADE
# ==========================================================

func get_upgrade_cost() -> int:
	return base_upgrade_cost * (level * (tier + 1))

func upgrade() -> bool:

	if level >= 10:
		return false

	var cost = get_upgrade_cost()

	if gameState.remove_currency(upgrade_currency, cost):
		level += 1
		saveManager.auto_save()
		return true

	return false

# ==========================================================
# AUXILIARES
# ==========================================================

func get_tier_text() -> String:
	match tier:
		TierType.I: return "I"
		TierType.II: return "II"
		TierType.III: return "III"
	return ""
