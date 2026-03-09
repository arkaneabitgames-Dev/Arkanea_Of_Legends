extends ItemBase
class_name ItemPet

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

@export var tier : TierType = TierType.I
@export var level : int = 1
@export var locked : bool = false

@export var id_animation : int

# ==========================================================
# HATCH SYSTEM
# ==========================================================

@export var hatch_time : int = 60
@export var is_hatched : bool = false

# ==========================================================
# ARQUÉTIPO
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
	TierType.II: 1.4,
	TierType.III: 2.0
}

# ==========================================================
# STATS
# ==========================================================

var stat_values : Dictionary = {}

# ==========================================================
# GERAÇÃO
# ==========================================================

func generate():

	if unique_id == "" or unique_id == null:
		generate_unique_id()

	generate_stats()

func generate_stats():

	stat_values.clear()

	var multiplier = tier_multiplier[tier]

	_generate_stat(main_stat, main_min, main_max, multiplier)
	_generate_stat(secondary_stat_1, sec1_min, sec1_max, multiplier)
	_generate_stat(secondary_stat_2, sec2_min, sec2_max, multiplier)

func _generate_stat(stat_id:int, min_value:int, max_value:int, multiplier:float):

	var stat_type = statDatabase.get_stat_type(stat_id)

	if stat_type == statDatabase.StatValueType.INTEGER:
		stat_values[stat_id] = int(
			randi_range(min_value, max_value) * multiplier
		)
	else:
		var roll = randi_range(min_value, max_value) * multiplier
		stat_values[stat_id] = roll > (max_value * 0.6)

# ==========================================================
# POWER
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
			if value:
				total += int(10 * weight)

	return total

# ==========================================================
# HATCH
# ==========================================================

func start_hatch():
	is_hatched = false

func finish_hatch():
	is_hatched = true
