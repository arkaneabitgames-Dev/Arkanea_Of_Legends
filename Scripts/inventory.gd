extends GridContainer
class_name Inventory

# ==========================================================
# ENUM CATEGORY
# ==========================================================

enum InventoryType {
	EQUIPAMENTOS,
	RUNAS_EVENTOS,
	PETS_MONTARIAS
}

@export var inventory_type : InventoryType

# ==========================================================
# VARIABLES
# ==========================================================

var slots : Array = []
var items : Array = []

# ==========================================================
# READY
# ==========================================================

func _ready():
	_initialize_slots()
	inventoryManager.register_inventory(inventory_type, self)
	SignalFull.request_remove_item.connect(_on_remove_item_request)
	print("Slots encontrados:", get_child_count())
	saveManager.register_inventory(self)

# ==========================================================
# SLOT SETUP
# ==========================================================

func _initialize_slots():

	slots.clear()
	items.resize(get_child_count())

	for i in range(get_child_count()):

		var slot = get_child(i)
		slots.append(slot)
		items[i] = null

		slot.request_swap.connect(_on_request_swap)
		slot.request_show_info.connect(_on_request_show_info)
		slot.request_use_item.connect(_on_request_use_item)

# ==========================================================
# ADD ITEM
# ==========================================================

func add_item(item_data: Resource) -> bool:

	if not _is_item_valid_for_this_inventory(item_data):
		return false

	for i in range(items.size()):
		if items[i] == null:
			items[i] = item_data
			slots[i].set_item(item_data)
			saveManager.auto_save()
			return true

	return false # inventário cheio

func _on_remove_item_request(item_data):

	var index = items.find(item_data)

	if index != -1:
		remove_item(index)
	saveManager.auto_save()

# ==========================================================
# VALIDATION BY CATEGORY
# ==========================================================

func _is_item_valid_for_this_inventory(item_data: Resource) -> bool:

	if item_data == null:
		return false

	# Score nunca entra no inventário
	if item_data is ScorePoint:
		return false

	match inventory_type:

		InventoryType.EQUIPAMENTOS:
			return item_data is ItemEquipment or item_data is ItemConsumable

		InventoryType.RUNAS_EVENTOS:
			return item_data is ItemRune

		InventoryType.PETS_MONTARIAS:
			return item_data is ItemPet or item_data is ItemMount

	return false

# ==========================================================
# SWAP
# ==========================================================

func _on_request_swap(slot_from, slot_to):

	var index_from = slots.find(slot_from)
	var index_to = slots.find(slot_to)

	if index_from == -1 or index_to == -1:
		return

	var temp = items[index_from]
	items[index_from] = items[index_to]
	items[index_to] = temp

	slots[index_from].set_item(items[index_from])
	slots[index_to].set_item(items[index_to])
	saveManager.auto_save()

# ==========================================================
# REMOVE ITEM
# ==========================================================

func remove_item(slot_index: int):

	if slot_index < 0 or slot_index >= items.size():
		return

	items[slot_index] = null
	slots[slot_index].clear_slot()
	saveManager.auto_save()

# ==========================================================
# SELL ITEM (GENÉRICO)
# ==========================================================

func sell_item(slot_index: int):

	if slot_index < 0 or slot_index >= items.size():
		return

	var item = items[slot_index]
	if not item:
		return

	# Equipamentos
	if item is ItemEquipment:
		var value = item.get_sell_value()
		gameState.add_currency(
			ScorePoint.ScoreType.GOLD,
			value
		)
	
	# Rune
	elif item is ItemRune:
		var value = item.get_power() * 2
		gameState.add_currency(
			ScorePoint.ScoreType.GOLD,
			value
		)

	# Pet / Mount (exemplo base)
	elif item is ItemPet or item is ItemMount:
		gameState.add_currency(
			ScorePoint.ScoreType.GOLD,
			item.get_power()
		)

	remove_item(slot_index)

# ==========================================================
# USE ITEM (Consumível)
# ==========================================================

func _on_request_use_item(item_data):

	if item_data is ItemConsumable:

		item_data.apply_effect()

		if item_data.amount <= 0:
			var index = items.find(item_data)
			if index != -1:
				remove_item(index)
		else:
			var index2 = items.find(item_data)
			if index2 != -1:
				slots[index2].set_item(item_data)

# ==========================================================
# INFO PANEL
# ==========================================================

func _on_request_show_info(item_data):
	SignalFull.show_item_info.emit(item_data)

# ==========================================================
# SAVE INVENTORY
# ==========================================================

# ==========================================================
# SAVE INVENTORY
# ==========================================================

func get_save_data() -> Array:

	var data := []

	for item in items:

		if item == null:
			data.append(null)
			continue

		var item_data := {}

		item_data["class"] = item.get_class()

		if item is ItemEquipment:
			item_data["tipo"] = item.tipo
			item_data["tier"] = item.tier
			item_data["level"] = item.level
			item_data["creator"] = item.creatorItem
			item_data["stats"] = item.stat_values

		elif item is ItemRune:
			item_data["tier"] = item.tier
			item_data["level"] = item.level
			item_data["stats"] = item.stat_value

		elif item is ItemPet or item is ItemMount:
			item_data["tier"] = item.tier
			item_data["level"] = item.level
			item_data["stats"] = item.stat_values

		elif item is ItemConsumable:
			item_data["amount"] = item.amount

		data.append(item_data)

	return data


func load_save_data(data:Array):

	for i in range(data.size()):

		if i >= items.size():
			break

		var entry = data[i]

		if entry == null:
			items[i] = null
			slots[i].clear_slot()
			continue

		var new_item = null

		match entry["class"]:

			"ItemEquipment":
				new_item = ItemEquipment.new()
				new_item.tipo = entry["tipo"]
				new_item.tier = entry["tier"]
				new_item.level = entry["level"]
				new_item.creatorItem = entry["creator"]
				new_item.stat_values = entry["stats"]

			"ItemRune":
				new_item = ItemRune.new()
				new_item.tier = entry["tier"]
				new_item.level = entry["level"]
				new_item.stat_value = entry["stats"]

			"ItemPet":
				new_item = ItemPet.new()
				new_item.tier = entry["tier"]
				new_item.level = entry["level"]
				new_item.stat_values = entry["stats"]

			"ItemMount":
				new_item = ItemMount.new()
				new_item.tier = entry["tier"]
				new_item.level = entry["level"]
				new_item.stat_values = entry["stats"]

			"ItemConsumable":
				new_item = ItemConsumable.new()
				new_item.amount = entry["amount"]

		if new_item != null:
			items[i] = new_item
			slots[i].set_item(new_item)
