extends Node
class_name GameState

# ==========================================================
# SIGNALS
# ==========================================================

signal currency_updated(score_type:int, new_value:int)
signal power_changed(new_value)
signal build_changed(current_build)

# ==========================================================
# CURRENCY SYSTEM (GENÉRICO)
# ==========================================================

var currencies := {
	ScorePoint.ScoreType.GOLD: 0,
	ScorePoint.ScoreType.DIAMOND: 0,
	ScorePoint.ScoreType.GAME_COIN: 0,
	ScorePoint.ScoreType.EVENT_COIN: 0,
	ScorePoint.ScoreType.CLAN_TROPHY: 0,
	ScorePoint.ScoreType.KILLER_COUNT: 0
}

func add_currency(type:int, value:int):
	currencies[type] += value
	currency_updated.emit(type, currencies[type])
	saveManager.auto_save()

func remove_currency(type:int, value:int) -> bool:

	if currencies[type] < value:
		return false

	currencies[type] -= value
	currency_updated.emit(type, currencies[type])
	saveManager.auto_save()
	return true

func set_currency(type:int, value:int):
	currencies[type] = value
	currency_updated.emit(type, currencies[type])
	saveManager.auto_save()

func get_currency(type:int) -> int:
	return currencies.get(type, 0)

# ==========================================================
# BUILD SYSTEM
# ==========================================================

enum BuildType {
	YING,
	YANG
}

var current_build : BuildType = BuildType.YING
var can_switch_build := true
var build_cooldown := 60.0
var build_timer := 0.0

func _process(delta):

	if not can_switch_build:
		build_timer += delta
		if build_timer >= build_cooldown:
			build_timer = 0.0
			can_switch_build = true

func switch_build():

	if not can_switch_build:
		return false

	can_switch_build = false

	current_build = (
		BuildType.YANG
		if current_build == BuildType.YING
		else BuildType.YING
	)

	build_changed.emit(current_build)
	saveManager.auto_save()
	return true

func get_current_build_name() -> String:
	return "Ying" if current_build == BuildType.YING else "Yang"

# ==========================================================
# POWER SYSTEM
# ==========================================================

var total_power : int = 0

func update_power(new_power: int):
	total_power = new_power
	power_changed.emit(total_power)
	saveManager.auto_save()

func add_power(value: int):
	total_power += value
	power_changed.emit(total_power)
	saveManager.auto_save()

func get_power() -> int:
	return total_power

# ==========================================================
# SAVE / LOAD DATA SNAPSHOT
# ==========================================================

func get_full_save_data(inventory_nodes:Array) -> Dictionary:

	var inventories_data := {}

	for inv in inventory_nodes:
		inventories_data[inv.inventory_type] = inv.get_save_data()

	return {
		"currencies": currencies,
		"build": current_build,
		"power": total_power,
		"inventories": inventories_data
	}

func load_full_save_data(data:Dictionary, inventory_nodes:Array):

	if data.has("currencies"):
		currencies = data["currencies"]

	if data.has("build"):
		current_build = data["build"]

	if data.has("power"):
		total_power = data["power"]

	if data.has("inventories"):

		for inv in inventory_nodes:
			if data["inventories"].has(inv.inventory_type):
				inv.load_save_data(data["inventories"][inv.inventory_type])

	# Reemite sinais para atualizar UI
	for type in currencies.keys():
		currency_updated.emit(type, currencies[type])

	build_changed.emit(current_build)
	power_changed.emit(total_power)

# ==========================================================
# SCORE ICON CACHE
# ==========================================================

var score_icon_cache := {}

func _ready():
	_cache_score_icons()

func _cache_score_icons():

	var path = "res://Assets/TRES/ScorePoints/"
	var files = DirAccess.get_files_at(path)

	for file in files:
		if file.ends_with(".tres"):

			var res = load(path + file)

			if res is ScorePoint:
				score_icon_cache[res.score_type] = res.icon

func get_score_icon(score_type:int) -> Texture2D:
	return score_icon_cache.get(score_type, null)
