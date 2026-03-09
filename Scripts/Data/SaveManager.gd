extends Node
class_name SaveManager

var save_path := "user://savegame.save"

var inventories : Array = []

# Anti spam save
var save_requested := false
var save_timer := 0.0
var save_delay := 0.5

# ==========================================================
# READY
# ==========================================================

func _process(delta):

	if save_requested:
		save_timer += delta
		if save_timer >= save_delay:
			_perform_save()
			save_timer = 0.0
			save_requested = false

# ==========================================================
# REGISTER INVENTORIES
# ==========================================================

func register_inventory(inv):
	if not inventories.has(inv):
		inventories.append(inv)

# ==========================================================
# AUTO SAVE (INTELIGENTE)
# ==========================================================

func auto_save():
	save_requested = true

func _perform_save():

	if inventories.is_empty():
		return

	var data = gameState.get_full_save_data(inventories)

	var file = FileAccess.open(save_path, FileAccess.WRITE)

	if file:
		file.store_var(data)
		file.close()
		print("AutoSave realizado")
	else:
		print("Erro ao salvar")

# ==========================================================
# LOAD GAME
# ==========================================================

func load_game():

	if not FileAccess.file_exists(save_path):
		print("Nenhum save encontrado.")
		return

	if inventories.is_empty():
		print("Inventários ainda não registrados. Aguardando...")
		await get_tree().process_frame

	var file = FileAccess.open(save_path, FileAccess.READ)

	if not file:
		print("Erro ao abrir save.")
		return

	var data = file.get_var()
	file.close()

	gameState.load_full_save_data(data, inventories)

	print("Save carregado com sucesso.")
