extends Node
class_name InventoryManager

# ==========================================================
# STORAGE
# ==========================================================

var inventories : Dictionary = {}

# ==========================================================
# REGISTER INVENTORY
# ==========================================================

func register_inventory(type:int, inventory_ref:Inventory):

	if inventories.has(type):
		push_warning("Inventory já registrado para esse tipo.")
	
	inventories[type] = inventory_ref


# ==========================================================
# ADD ITEM
# ==========================================================

func add_item(item: Resource) -> bool:

	if item == null:
		return false

	# ScorePoint nunca vai para inventário
	if item is ScorePoint:
		push_warning("ScorePoint não deve ir para Inventory.")
		return false

	if inventories.is_empty():
		push_warning("Nenhum inventário registrado!")
		return false

	var found_valid_inventory := false

	for inv in inventories.values():

		if inv._is_item_valid_for_this_inventory(item):

			found_valid_inventory = true

			if inv.add_item(item):
				return true
			else:
				print("Inventário válido, mas cheio.")

	if not found_valid_inventory:
		print("Nenhum inventário aceitou o item.")
	saveManager.auto_save()
	return false


# ==========================================================
# GET INVENTORY BY TYPE
# ==========================================================

func get_inventory(type:int) -> Inventory:

	if inventories.has(type):
		return inventories[type]
	saveManager.auto_save()
	return null


# ==========================================================
# REMOVE ITEM GLOBAL (opcional)
# ==========================================================

func remove_item_from_any_inventory(item:Resource) -> bool:

	for inv in inventories.values():

		var index = inv.items.find(item)

		if index != -1:
			inv.remove_item(index)
			return true
	saveManager.auto_save()
	return false
