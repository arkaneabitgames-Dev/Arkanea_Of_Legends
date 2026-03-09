extends Control

# OnReadys
@export var bag_button : Button
@export var perfil_button : Button
@export var changedAtk_button : Button
@export var cooldown_bar : ProgressBar
@export var Timere : Timer
@export var cooldown_label : Label
@export var Menu_button : Button
@export var MenuPrincipal : PanelContainer
@export var MenuQuest : PanelContainer
@export var MissionButton : Button
@export var MenuShop: PanelContainer
@export var MenuConfig : PanelContainer
@export var ConfigButton : Button
@export var MenuBag : PanelContainer

const YIN_TEX  := preload("res://Assets/iconsInterfaces/ying.png")
const YANG_TEX := preload("res://Assets/iconsInterfaces/yang.png")
const COOLDOWN_SECONDS: float = 60.0

var _cooldown_left: float = 0.0
var _on_cooldown: bool = false

func _ready() -> void:
	# ícone inicial (opcional)
	changedAtk_button.icon = YIN_TEX
	changedAtk_button.pressed.connect(flip_button_changed_atk)
	Menu_button.pressed.connect(changed_MenuPrincipal)
	MissionButton.pressed.connect(OpenMenuQuest)
	ConfigButton.pressed.connect(OpenConfigMenu)
	bag_button.pressed.connect(OpenBag)
# Configuração do ProgressBar (desce de 60 → 0)
	cooldown_bar.min_value = 0.0
	cooldown_bar.max_value = COOLDOWN_SECONDS
	cooldown_bar.step = 0.0          # valores contínuos/suaves
	cooldown_bar.value = 0.0         # sem cooldown inicialmente
# Label: ficará vazia/“Pronto” quando não estiver em cooldown
	cooldown_label.text = ""
	set_process(true)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var mouse := get_viewport().get_mouse_position()
		if not _is_click_inside_any_panel_global(mouse):
			_hide_all_panels()
			accept_event()  # evita propagação a outros nós

func _is_click_inside_any_panel_global(global_pos: Vector2) -> bool:
	# Procura em toda a cena abaixo deste Control
	return _any_panel_contains_point(self, global_pos)

func _any_panel_contains_point(root: Node, global_pos: Vector2) -> bool:
	for n in root.get_children():
		var panel := n as PanelContainer
		if panel and panel.visible and panel.get_global_rect().has_point(global_pos):
			return true
		if n is Control and _any_panel_contains_point(n, global_pos):
			return true
	return false

func _hide_all_panels() -> void:
	_hide_panels_in(self)
	

func _hide_panels_in(root: Node) -> void:
	for n in root.get_children():
		var panel := n as PanelContainer
		if panel:
			panel.visible = false
		_hide_panels_in(n)



# Botão de Bag
func OpenBag():
	if MenuConfig.visible == true:
		MenuConfig.visible = false
	if MenuQuest.visible == true:
		MenuQuest.visible = false

	if MenuBag.visible == false:
		MenuBag.visible = true	
	else:
		MenuBag.visible = false

# Botão de Ying Yang
func flip_button_changed_atk() -> void:
	if _on_cooldown:
		return

	if changedAtk_button.icon == YIN_TEX:
		changedAtk_button.icon = YANG_TEX
	else:
		changedAtk_button.icon = YIN_TEX
	_start_cooldown(COOLDOWN_SECONDS)
	

func _start_cooldown(seconds: float) -> void:
	_on_cooldown = true
	_cooldown_left = seconds

	changedAtk_button.disabled = true       # impede novos cliques
	cooldown_bar.value = seconds             # começa no topo (60)
	cooldown_label.text = str(int(ceil(_cooldown_left)))  # mostra 60 inicialmente

func _process(delta: float) -> void:
	if not _on_cooldown:
		return

	# 3) Atualiza contagem regressiva e barra a cada frame
	_cooldown_left = max(_cooldown_left - delta, 0.0)

	# ProgressBar descendo até 0
	cooldown_bar.value = _cooldown_left

	# Label temporizando 60 → 1 (não mostra 0)
	var shown := int(ceil(_cooldown_left))
	if shown > 0:
		cooldown_label.text = str(shown)
	else:
		cooldown_label.text = ""

	# Quando chegar a 0, libera o botão
	if _cooldown_left <= 0.0 and _on_cooldown:
		_finish_cooldown()

func _finish_cooldown() -> void:
	_on_cooldown = false
	changedAtk_button.disabled = false
	# cooldown_bar já está em 0
	# cooldown_label já está "Pronto"

# Botão de Menu
func changed_MenuPrincipal():
	if MenuPrincipal.visible == false:
		MenuPrincipal.visible = true
		Menu_button.button_pressed = true
	else:
		MenuPrincipal.visible = false
		Menu_button.button_pressed = false
	
func OpenMenuQuest():
	if MenuConfig.visible == true:
		MenuConfig.visible = false
	if MenuBag.visible == true:
		MenuBag.visible = false	
		
	if MenuQuest.visible == false:
		MenuQuest.visible = true
	else:
		MenuQuest.visible = false

func OpenConfigMenu():
	if MenuQuest.visible == true:
		MenuQuest.visible = false
	if MenuBag.visible == true:
		MenuBag.visible = false	

	if MenuConfig.visible == false:
		MenuConfig.visible = true

	else:
		MenuConfig.visible = false
