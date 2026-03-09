extends Node
class_name CurrencyDisplayManager

# ==========================================================
# REFERENCES
# ==========================================================

@export var hud_container : VBoxContainer
@export var template_scene : PackedScene   # res://Scenes/TamplateStats.tscn

# Slots fixos já existentes na cena
@export var gold_node_path : NodePath
@export var gamecoin_node_path : NodePath

var gold_slot : TemplateStats
var gamecoin_slot : TemplateStats

# Slots dinâmicos criados em runtime
var dynamic_slots := {}

# ==========================================================
# READY
# ==========================================================

func _ready():

	gold_slot = get_node(gold_node_path)
	gamecoin_slot = get_node(gamecoin_node_path)

	gameState.currency_updated.connect(_on_currency_updated)

	_initialize_fixed()
	_initialize_dynamic_existing()


# ==========================================================
# INICIALIZA FIXOS
# ==========================================================

func _initialize_fixed():

	if gold_slot:
		gold_slot.setup(
			ScorePoint.ScoreType.GOLD,
			gold_slot.icon.texture,
			gameState.get_currency(ScorePoint.ScoreType.GOLD)
		)

	if gamecoin_slot:
		gamecoin_slot.setup(
			ScorePoint.ScoreType.GAME_COIN,
			gamecoin_slot.icon.texture,
			gameState.get_currency(ScorePoint.ScoreType.GAME_COIN)
		)


# ==========================================================
# INICIALIZA DINÂMICOS QUE JÁ TENHAM VALOR
# ==========================================================

func _initialize_dynamic_existing():

	for type in gameState.currencies.keys():

		if type == ScorePoint.ScoreType.GOLD:
			continue
		if type == ScorePoint.ScoreType.GAME_COIN:
			continue

		var value = gameState.get_currency(type)

		if value > 0:
			_create_dynamic(type, value)


# ==========================================================
# ATUALIZAÇÃO VIA SIGNAL
# ==========================================================

func _on_currency_updated(type:int, value:int):

	match type:

		ScorePoint.ScoreType.GOLD:
			if gold_slot:
				gold_slot.update_value(value)

		ScorePoint.ScoreType.GAME_COIN:
			if gamecoin_slot:
				gamecoin_slot.update_value(value)

		_:
			if value > 0:
				_create_dynamic(type, value)
			else:
				_remove_dynamic(type)


# ==========================================================
# CRIAR DINÂMICO
# ==========================================================

func _create_dynamic(type:int, value:int):

	if dynamic_slots.has(type):
		dynamic_slots[type].update_value(value)
		return

	var instance : TemplateStats = template_scene.instantiate()

	# Aqui você deve pegar o ícone do ScorePoint .tres correspondente
	var icon_texture = _get_icon_for_type(type)

	instance.setup(
		type,
		icon_texture,
		value
	)

	hud_container.add_child(instance)
	dynamic_slots[type] = instance


# ==========================================================
# REMOVER DINÂMICO
# ==========================================================

func _remove_dynamic(type:int):

	if dynamic_slots.has(type):
		dynamic_slots[type].queue_free()
		dynamic_slots.erase(type)


# ==========================================================
# BUSCAR ÍCONE DO SCOREPOINT (.tres)
# ==========================================================

func _get_icon_for_type(type:int) -> Texture2D:

	var path = "res://Assets/TRES/ScorePoints/"
	var files = DirAccess.get_files_at(path)

	for file in files:
		if file.ends_with(".tres"):
			var res = load(path + file)
			if res is ScorePoint and res.score_type == type:
				return res.icon

	return null
