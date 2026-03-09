extends Node
class_name upgradeSystem

# ==========================================================
# MAIN ENTRY
# ==========================================================

func try_upgrade(item: ItemEquipment) -> bool:

	if item.level >= 10:
		return false

	match item.upgrade_method:

		ItemBase.UpgradeMethod.CURRENCY:
			return _upgrade_by_currency(item)

		ItemBase.UpgradeMethod.COMBAT_EXP:
			return _upgrade_by_exp(item)

		ItemBase.UpgradeMethod.MATERIAL:
			return _upgrade_by_material(item)

		ItemBase.UpgradeMethod.NONE:
			return false

	return false


# ==========================================================
# UPGRADE BY CURRENCY
# ==========================================================

func _upgrade_by_currency(item: ItemEquipment) -> bool:

	var cost = item.get_upgrade_cost()

	if gameState.remove_currency(item.upgrade_score_type, cost):
		item.level += 1
		saveManager.auto_save()
		return true

	return false


# ==========================================================
# UPGRADE BY COMBAT EXP
# ==========================================================

func _upgrade_by_exp(item: ItemEquipment) -> bool:

	if gameState.get_combat_exp() >= item.get_upgrade_cost():

		gameState.remove_combat_exp(item.get_upgrade_cost())
		item.level += 1
		saveManager.auto_save()
		return true

	return false


# ==========================================================
# UPGRADE BY MATERIAL
# ==========================================================

func _upgrade_by_material(item: ItemEquipment) -> bool:

	if inventoryManager.has_material("UpgradeStone"):

		inventoryManager.consume_material("UpgradeStone")
		item.level += 1
		saveManager.auto_save()
		return true

	return false
