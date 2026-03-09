extends Node
class_name GenerationItemEquipment

func create_random_equipment() -> ItemEquipment:

	var item := ItemEquipment.new()

	# =====================================
	# IDENTIDADE
	# =====================================

	item.nome = "Equipamento Antigo"

	item.tipo = randi_range(0, ItemEquipment.TipoEquipamento.size() - 1) as ItemEquipment.TipoEquipamento
	item.tier = randi_range(0, ItemEquipment.TierType.size() - 1) as ItemEquipment.TierType

	# =====================================
	# STATS (SEM REPETIR)
	# =====================================

	var available_stats = statDatabase.Stats.values()
	available_stats.shuffle()

	item.main_stat = available_stats[0]
	item.secondary_stat_1 = available_stats[1]
	item.secondary_stat_2 = available_stats[2]

	# =====================================
	# DEFINIR RANGE BASE
	# =====================================

	_set_ranges(item)

	item.generate()

	return item


# =====================================
# DEFINIÇÃO DE MIN / MAX POR STAT
# =====================================

func _set_ranges(item: ItemEquipment):

	# RANGE BASE PADRÃO
	item.main_min = 20
	item.main_max = 35

	item.sec1_min = 10
	item.sec1_max = 20

	item.sec2_min = 5
	item.sec2_max = 15

	# Ajustar conforme tipo
	_adjust_range(item, item.main_stat, true, 0)
	_adjust_range(item, item.secondary_stat_1, false, 1)
	_adjust_range(item, item.secondary_stat_2, false, 2)


# =====================================
# AJUSTE POR TIPO DE STAT
# =====================================

func _adjust_range(item: ItemEquipment, stat_id:int, is_main:bool, slot:int):

	var stat_type = statDatabase.get_stat_type(stat_id)

	# FLOAT = percentual (divide por 100 depois)
	if stat_type == statDatabase.StatValueType.FLOAT:

		if is_main:
			item.main_min = 15
			item.main_max = 30
		elif slot == 1:
			item.sec1_min = 5
			item.sec1_max = 15
		elif slot == 2:
			item.sec2_min = 3
			item.sec2_max = 10

	# INTEGER (HP / ATK)
	else:

		if is_main:
			item.main_min = 100
			item.main_max = 200
		elif slot == 1:
			item.sec1_min = 50
			item.sec1_max = 120
		elif slot == 2:
			item.sec2_min = 20
			item.sec2_max = 80
