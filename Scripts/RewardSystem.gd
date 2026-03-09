extends Node
class_name RewardSystem

# ==========================================================
# ENUM DE CATEGORIA
# ==========================================================

enum RewardCategory {
	EQUIPMENT,
	EVENT,
	MOUNT,
	PET,
	POTION,
	RUNE,
	SCORE
}

# ==========================================================
# PATHS
# ==========================================================

const PATHS := {
	RewardCategory.EQUIPMENT: "res://Assets/TRES/Equipment/",
	RewardCategory.EVENT: "res://Assets/TRES/Event/",
	RewardCategory.MOUNT: "res://Assets/TRES/Mount/",
	RewardCategory.PET: "res://Assets/TRES/Pet/",
	RewardCategory.POTION: "res://Assets/TRES/Potion/",
	RewardCategory.RUNE: "res://Assets/TRES/Rune/",
	RewardCategory.SCORE: "res://Assets/TRES/ScorePoints/"
}

# ==========================================================
# REWARD ALEATÓRIO POR CATEGORIA
# ==========================================================

func give_random(category:int, quantity:int = 1, tier:int = 0):

	if not PATHS.has(category):
		push_warning("Categoria inválida no RewardSystem.")
		return

	var path = PATHS[category]

	if not DirAccess.dir_exists_absolute(path):
		push_warning("Path não existe: " + path)
		return

	var files = DirAccess.get_files_at(path)
	var valid_files := []

	for file in files:
		if file.ends_with(".tres"):
			valid_files.append(file)

	if valid_files.is_empty():
		push_warning("Nenhum .tres encontrado em: " + path)
		return

	for i in range(quantity):

		var chosen = valid_files.pick_random()
		var full_path = path + chosen

		_give_specific(full_path, tier)
		

# ==========================================================
# REWARD ESPECÍFICO
# ==========================================================

func give_specific(full_path:String, tier:int = 0):
	_give_specific(full_path, tier)


# ==========================================================
# INTERNO
# ==========================================================

func _give_specific(full_path:String, tier:int):

	var template = load(full_path)

	if template == null:
		push_warning("Falha ao carregar: " + full_path)
		return

	var item = template.duplicate(true)

	# ------------------------------------------------------
	# EQUIPMENT
	# ------------------------------------------------------
	if item is ItemEquipment:
		item.tier = tier
		item.generate()
		inventoryManager.add_item(item)
		return

	# ------------------------------------------------------
	# RUNE
	# ------------------------------------------------------
	if item is ItemRune:
		item.generate()
		inventoryManager.add_item(item)
		return

	# ------------------------------------------------------
	# PET
	# ------------------------------------------------------
	if item is ItemPet:
		item.generate()
		inventoryManager.add_item(item)
		return

	# ------------------------------------------------------
	# MOUNT
	# ------------------------------------------------------
	if item is ItemMount:
		item.generate()
		inventoryManager.add_item(item)
		return

	# ------------------------------------------------------
	# CONSUMABLE
	# ------------------------------------------------------
	if item is ItemConsumable:
		inventoryManager.add_item(item)
		return

	# ------------------------------------------------------
	# SCORE
	# ------------------------------------------------------
	if item is ScorePoint:
		item.apply()
		return

	# ------------------------------------------------------
	# FALLBACK
	# ------------------------------------------------------
	inventoryManager.add_item(item)
