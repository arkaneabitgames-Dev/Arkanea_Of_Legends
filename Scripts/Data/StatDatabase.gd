extends Node
class_name StatDatabase

# ==========================================================
# ENUM DOS STATS
# ==========================================================

enum Stats {
	HP,
	ATK,
	DEF,
	CRIT,
	SPEED
}

# ==========================================================
# TIPOS DE VALOR
# ==========================================================

enum StatValueType {
	INTEGER,
	FLOAT
}

# ==========================================================
# BASE DE DADOS DOS STATS
# ==========================================================

var stat_data := {

	Stats.HP: {
		"name": "HP",
		"icon": preload("res://Assets/iconsInterfaces/IconStats/fc659.png"),
		"weight": 1.0,
		"type": StatValueType.INTEGER
	},

	Stats.ATK: {
		"name": "ATK",
		"icon": preload("res://Assets/iconsInterfaces/IconStats/fc672.png"),
		"weight": 1.2,
		"type": StatValueType.INTEGER
	},

	Stats.DEF: {
		"name": "DEF",
		"icon": preload("res://Assets/iconsInterfaces/IconStats/fc665.png"),
		"weight": 1.1,
		"type": StatValueType.FLOAT
	},

	Stats.CRIT: {
		"name": "CRIT",
		"icon": preload("res://Assets/iconsInterfaces/IconStats/fc668.png"),
		"weight": 1.5,
		"type": StatValueType.FLOAT
	},

	Stats.SPEED: {
		"name": "SPEED",
		"icon": preload("res://Assets/iconsInterfaces/IconStats/fc667.png"),
		"weight": 1.3,
		"type": StatValueType.FLOAT
	}
}

# ==========================================================
# GETTERS
# ==========================================================

func get_stat_icon(stat_id:int) -> Texture2D:
	return stat_data.get(stat_id, {}).get("icon", null)

func get_stat_weight(stat_id:int) -> float:
	return stat_data.get(stat_id, {}).get("weight", 1.0)

func get_stat_type(stat_id:int) -> int:
	return stat_data.get(stat_id, {}).get("type", StatValueType.INTEGER)

func get_stat_name(stat_id:int) -> String:
	return stat_data.get(stat_id, {}).get("name", "Unknown")

# ==========================================================
# FORMATADOR GLOBAL (PROFISSIONAL)
# ==========================================================

func format_value(stat_id:int, value) -> String:

	var stat_type = get_stat_type(stat_id)

	match stat_type:

		StatValueType.INTEGER:
			return "+" + str(value)

		StatValueType.FLOAT:
			return "+" + str(snapped(value, 0.1))

	return str(value)
