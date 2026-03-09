# Control.gd
extends Control
class_name NicknameEditorUI

# ===================== NÓS DA INTERFACE =====================
# Arraste o nó LineEdit para esta variável no inspetor do Godot
@export var line_edit: LineEdit
# Arraste o nó TextureRect principal para esta variável
@export var nick_ui: TextureRect
# Arraste o nó do botão de confirmar para esta variável
@export var confirm_button: Button

# Referência ao SaveManager (garanta que ele seja um autoload/singleton)
@onready var saveManager = get_node("/root/saveManager")

func _ready():
	# Conecta o sinal do botão de confirmar à função correspondente
	if confirm_button:
		confirm_button.pressed.connect(_on_confirm_pressed)

	# Aguarda um pequeno tempo para garantir que SaveManager já carregou
	await get_tree().create_timer(0.1).timeout

	# Verifica se o nickname está vazio ao iniciar
	var nickname_salvo = saveManager.get_nickname().strip_edges()
	if nickname_salvo.is_empty():
		# Se não há nick, mostra a UI para criação
		nick_ui.visible = true
		line_edit.text = ""
		# Garante que o teclado apareça ao iniciar a cena pela primeira vez
		line_edit.grab_focus()
	else:
		# Se já tem nick, esconde a UI e atualiza o texto (mas não precisa focar)
		nick_ui.visible = false
		line_edit.text = nickname_salvo

# Esta função não é mais necessária, pois o LineEdit gerencia o toque por padrão.
# func _on_EditNick_gui_input(event: InputEvent):
# 	if event is InputEventScreenTouch and event.pressed:
# 		line_edit.editable = true
# 		line_edit.grab_focus()

# Quando o botão de confirmar é pressionado
func _on_confirm_pressed():
	var nickname = line_edit.text.strip_edges()
	
	if not nickname.is_empty():
		saveManager.set_nickname(nickname)

		# Tenta encontrar o jogador e atualizar seu nickname em tempo real
		var player = get_tree().get_first_node_in_group("Player")
		if is_instance_valid(player) and player.has_method("set_nickname"):
			player.set_nickname(nickname)

		# Esconde a interface de edição de nick
		nick_ui.visible = false
		# Libera o foco para o teclado virtual fechar
		line_edit.release_focus()
	else:
		# Opcional: Adicione um feedback visual para o usuário (ex: um label de erro)
		print("⚠️ Nickname não pode ser vazio.")
