extends Control
class_name ItemInfoPanel

# ==========================================================
# REFERENCES
# ==========================================================

@export var label_name : Label
@export var label_tier : Label
@export var label_level : Label
@export var label_hash : Label
@export var label_power : Label
@export var stats_container : GridContainer
@export var label_creator : Label

@export var btn_upgrade : Button
@export var btn_use : Button
@export var btn_equip : Button
@export var btn_sell : Button
@export var btn_lock : Button
@export var btn_close : Button

@export var item_icon : TextureRect

# ==========================================================
# VARIABLES
# ==========================================================

var current_item : Resource
var template_stat_scene = preload("res://Scenes/TamplateStats.tscn")

# ==========================================================
# READY
# ==========================================================

func _ready():

	hide()

	btn_upgrade.pressed.connect(_on_upgrade)
	btn_use.pressed.connect(_on_use)
	btn_sell.pressed.connect(_on_sell)
	btn_lock.pressed.connect(_on_lock)
	btn_equip.pressed.connect(_on_equip)
	btn_close.pressed.connect(_on_close)

	SignalFull.show_item_info.connect(_open_panel)

# ==========================================================
# OPEN PANEL
# ==========================================================

func _open_panel(item_data: Resource):

	if item_data == null:
		return

	current_item = item_data
	visible = true

	_clear_stats()

	# ======================================================
	# ICON
	# ======================================================

	if item_icon and item_data is ItemBase:
		item_icon.texture = item_data.icon

	# ======================================================
	# NAME
	# ======================================================

	label_name.text = item_data.nome if item_data is ItemBase else ""

	# ======================================================
	# CREATOR
	# ======================================================

	if item_data is ItemBase and item_data.creatorItem != "":
		label_creator.visible = true
		label_creator.text = "Criado por: " + item_data.creatorItem
	else:
		label_creator.visible = false

	# ======================================================
	# HASH
	# ======================================================

	if item_data is ItemBase:
		label_hash.text = "ID: " + str(item_data.unique_id)

	# ======================================================
	# TIER
	# ======================================================

	if item_data.has_method("get_tier_text"):
		label_tier.text = "Tier: " + item_data.get_tier_text()
	else:
		label_tier.text = ""

	# ======================================================
	# LEVEL / AMOUNT
	# ======================================================

	if item_data is ItemConsumable:
		label_level.text = "Qtd: " + str(item_data.amount)
	elif "level" in item_data:
		label_level.text = "Level: " + str(item_data.level)
	else:
		label_level.text = ""

	# ======================================================
	# POWER
	# ======================================================

	if item_data.has_method("get_power"):
		label_power.text = "Power: " + str(item_data.get_power())
	else:
		label_power.text = ""

	# ======================================================
	# SELL BUTTON (ÍCONE DINÂMICO)
	# ======================================================

	if item_data.has_method("get_sell_data"):

		var sell_data = item_data.get_sell_data()
		btn_sell.text = str(sell_data["value"])

		# Puxa ícone correto do ScorePoint via GameState
		var icon_coin = gameState.get_score_icon(sell_data["type"])
		btn_sell.icon = icon_coin

	# ======================================================
	# UPGRADE BUTTON (ÍCONE DINÂMICO)
	# ======================================================

	if item_data.has_method("get_upgrade_cost"):

		var cost = item_data.get_upgrade_cost()

		if cost > 0:
			btn_upgrade.text = str(cost)

			if "upgrade_score_type" in item_data:
				var icon_up = gameState.get_score_icon(item_data.upgrade_score_type)
				btn_upgrade.icon = icon_up
		else:
			btn_upgrade.visible = false

	# ======================================================
	# STATS
	# ======================================================

	if item_data.has_method("get_stats"):

		for stat in item_data.get_stats():

			var stat_type = statDatabase.get_stat_type(stat["id"])
			var is_float = stat_type == statDatabase.StatValueType.FLOAT

			_create_stat(stat["id"], stat["icon"], stat["value"], is_float)

	_configure_buttons()

# ==========================================================
# CREATE STAT
# ==========================================================

func _create_stat(stat_id:int, icon_texture:Texture2D, value:float, is_percentage:bool):

	var stat_instance = template_stat_scene.instantiate()
	stats_container.add_child(stat_instance)

	stat_instance.setup(stat_id, icon_texture, value, is_percentage)

# ==========================================================
# CLEAR STATS
# ==========================================================

func _clear_stats():
	for child in stats_container.get_children():
		child.queue_free()

# ==========================================================
# BUTTON CONFIG
# ==========================================================

func _configure_buttons():

	btn_upgrade.visible = current_item.has_method("upgrade")
	btn_use.visible = current_item is ItemConsumable
	btn_equip.visible = current_item is ItemEquipment

# ==========================================================
# UPGRADE
# ==========================================================

func _on_upgrade():

	if current_item == null:
		return

	if "locked" in current_item and current_item.locked:
		return

	if current_item.has_method("upgrade"):
		if current_item.upgrade():
			_open_panel(current_item)

# ==========================================================
# USE
# ==========================================================

func _on_use():

	if current_item is ItemConsumable:

		current_item.apply_effect()

		if current_item.amount <= 0:
			hide()
		else:
			label_level.text = "Qtd: " + str(current_item.amount)

# ==========================================================
# SELL
# ==========================================================

func _on_sell():

	if current_item == null:
		return

	if "locked" in current_item and current_item.locked:
		return

	if current_item.has_method("get_sell_data"):

		var sell_data = current_item.get_sell_data()

		gameState.add_currency(
			sell_data["type"],
			sell_data["value"]
		)

		SignalFull.request_remove_item.emit(current_item)

	hide()

# ==========================================================
# LOCK
# ==========================================================

func _on_lock():

	if "locked" in current_item:
		current_item.locked = !current_item.locked
		btn_lock.text = "Desbloquear" if current_item.locked else "Bloquear"

# ==========================================================
# EQUIP
# ==========================================================

func _on_equip():

	if current_item == null:
		return

	SignalFull.equip_item.emit(current_item)
	hide()

# ==========================================================
# CLOSE
# ==========================================================

func _on_close():
	hide()
