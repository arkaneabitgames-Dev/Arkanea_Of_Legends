extends ItemBase
class_name ItemEquipment

# ==========================================================
# ENUMS
# ==========================================================

enum TipoEquipamento {
	ELMO,
	PEITORAL,
	ARMA,
	CAPA,
	BOTA
}

enum TierType {
	I,
	II,
	III
}

# ==========================================================
# IDENTIFICAÇÃO
# ==========================================================

@export var id_animation : int
@export var tipo : TipoEquipamento
@export var tier : TierType = TierType.I

# ==========================================================
# ECONOMIA
# ==========================================================

@export var sell_score_type : ScorePoint.ScoreType = ScorePoint.ScoreType.GOLD
@export var upgrade_score_type : ScorePoint.ScoreType = ScorePoint.ScoreType.GOLD
@export var base_upgrade_cost : int = 100

# ==========================================================
# PROGRESSÃO
# ==========================================================

@export var level : int = 1
@export var locked : bool = false

# ==========================================================
# ARQUÉTIPO (MIN / MAX)
# FLOAT usa escala ÷ 100 automaticamente
# ==========================================================

@export var main_stat : statDatabase.Stats
@export var secondary_stat_1 : statDatabase.Stats
@export var secondary_stat_2 : statDatabase.Stats

@export var main_min : int = 0
@export var main_max : int = 0

@export var sec1_min : int = 0
@export var sec1_max : int = 0

@export var sec2_min : int = 0
@export var sec2_max : int = 0

# ==========================================================
# TIER MULTIPLIER
# ==========================================================

var tier_multiplier := {
	TierType.I: 1.0,
	TierType.II: 1.5,
	TierType.III: 2.2
}

# ==========================================================
# STATS GERADOS
# ==========================================================

var stat_values := {}

# ==========================================================
# GERAÇÃO
# ==========================================================

func generate():
	if unique_id == "" or unique_id == null:
		generate_unique_id()
	generate_stats()
	saveManager.auto_save()

func generate_stats():

	stat_values.clear()

	var multiplier : float = tier_multiplier[tier]

	_generate_stat(main_stat, main_min, main_max, multiplier)
	_generate_stat(secondary_stat_1, sec1_min, sec1_max, multiplier)
	_generate_stat(secondary_stat_2, sec2_min, sec2_max, multiplier)

# ==========================================================
# CONVERSÃO AUTOMÁTICA INT / FLOAT
# ==========================================================

func _generate_stat(stat_id:int, min_value:int, max_value:int, multiplier:float):

	var stat_type = statDatabase.get_stat_type(stat_id)

	match stat_type:

		# INTEGER (HP / ATK)
		statDatabase.StatValueType.INTEGER:
			stat_values[stat_id] = int(
				randi_range(min_value, max_value) * multiplier
			)

		# FLOAT (DEF / CRIT / SPEED)
		statDatabase.StatValueType.FLOAT:

			var min_float = min_value / 100.0
			var max_float = max_value / 100.0

			var raw = randf_range(min_float, max_float) * multiplier
			stat_values[stat_id] = round(raw * 100.0) / 100.0

# ==========================================================
# RETORNO PARA UI
# ==========================================================

func get_stats():

	var result := []

	for stat_id in stat_values.keys():

		var stat_type = statDatabase.get_stat_type(stat_id)
		var raw_value = stat_values[stat_id]
		var final_value

		if stat_type == statDatabase.StatValueType.INTEGER:
			final_value = raw_value + (level - 1) * 2
		else:
			final_value = raw_value + ((level - 1) * 0.01)

		result.append({
			"id": stat_id,
			"icon": statDatabase.get_stat_icon(stat_id),
			"value": final_value
		})
		
	return result

# ==========================================================
# POWER SYSTEM
# ==========================================================

func get_power() -> int:

	var total := 0

	for stat_id in stat_values.keys():

		var weight = statDatabase.get_stat_weight(stat_id)
		var stat_type = statDatabase.get_stat_type(stat_id)
		var value = stat_values[stat_id]

		if stat_type == statDatabase.StatValueType.INTEGER:
			total += int((value + (level - 1) * 2) * weight)
		else:
			total += int(((value + (level - 1) * 0.01) * 100.0) * weight)

	return total

# ==========================================================
# UPGRADE
# ==========================================================

func get_upgrade_cost() -> int:
	saveManager.auto_save()
	return base_upgrade_cost * (level * (int(tier) + 1))

func upgrade() -> bool:

	if level >= 10:
		return false

	var cost = get_upgrade_cost()

	if gameState.remove_currency(upgrade_score_type, cost):
		level += 1
		saveManager.auto_save()
		return true
	saveManager.auto_save()
	return false

# ==========================================================
# SELL SYSTEM
# ==========================================================

func _get_base_value_by_type() -> int:

	match tipo:
		TipoEquipamento.ELMO: return 50
		TipoEquipamento.PEITORAL: return 60
		TipoEquipamento.ARMA: return 80
		TipoEquipamento.CAPA: return 45
		TipoEquipamento.BOTA: return 40

	return 50

func _get_level_percent_by_tier() -> float:

	match tier:
		TierType.I: return 0.05
		TierType.II: return 0.07
		TierType.III: return 0.10

	return 0.05

func get_sell_value() -> int:

	var base_value = _get_base_value_by_type()
	var tier_multi = int(tier) + 1
	var base = base_value * tier_multi

	var percent = _get_level_percent_by_tier()
	var bonus_multiplier = 1.0 + (percent * (level - 1))
	saveManager.auto_save()
	return int(base * bonus_multiplier)

func get_sell_data() -> Dictionary:
	return {
		"type": sell_score_type,
		"value": get_sell_value()
	}

# ==========================================================
# CRAFT
# ==========================================================

func craft_next_tier() -> bool:

	if level < 10:
		return false

	if tier == TierType.III:
		return false

	tier = (tier + 1) as TierType
	level = 1

	generate_stats()
	return true

# ==========================================================
# AUXILIARES
# ==========================================================

func get_tier_text() -> String:
	match tier:
		TierType.I: return "I"
		TierType.II: return "II"
		TierType.III: return "III"
	return ""

func get_tipo_text() -> String:
	match tipo:
		TipoEquipamento.ELMO: return "Elmo"
		TipoEquipamento.PEITORAL: return "Peitoral"
		TipoEquipamento.ARMA: return "Arma"
		TipoEquipamento.CAPA: return "Capa"
		TipoEquipamento.BOTA: return "Bota"
	return ""
