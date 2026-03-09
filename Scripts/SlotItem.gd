extends Control
class_name SlotItem

# ==========================================================
# CONFIG
# ==========================================================

@export var hold_time_drag: float = 0.5
@export var hold_time_info: float = 0.3
@export var scale_on_drag: float = 1.1

# ==========================================================
# REFERENCES
# ==========================================================

@export var sprite_icon: TextureRect
@export var label_tier: Label
@export var label_level_amount: Label
@export var rarity : ColorRect

# ==========================================================
# DATA
# ==========================================================

var item_data: Resource = null

var is_dragging := false
var is_pressed := false

var hold_timer := 0.0
var click_timer := 0.0
var click_count := 0

# ==========================================================
# SIGNALS
# ==========================================================

signal request_swap(slot_from, slot_to)
signal request_show_info(item_data)
signal request_use_item(item_data)

# ==========================================================
# READY
# ==========================================================

func _ready():
	clear_slot()

# ==========================================================
# INPUT
# ==========================================================

func _input(event):

	if item_data == null:
		return

	# TOUCH START
	if event is InputEventScreenTouch:

		if event.pressed:

			if get_global_rect().has_point(event.position):
				is_pressed = true
				hold_timer = 0.0

				click_count += 1
				click_timer = 0.0

		else:
			if is_dragging:
				_end_drag()

			is_pressed = false


func _process(delta):

	if item_data == null:
		return

	# HOLD DRAG
	if is_pressed and not is_dragging:

		hold_timer += delta

		if hold_timer >= hold_time_drag:
			_start_drag()

	# CLICK TIMER
	if click_count > 0:

		click_timer += delta

		if click_timer >= hold_time_info:

			if click_count == 1:
				request_show_info.emit(item_data)

			elif click_count >= 2 and item_data is ItemConsumable:
				request_use_item.emit(item_data)

			click_count = 0
			click_timer = 0.0

# ==========================================================
# DRAG SYSTEM
# ==========================================================

func _start_drag():

	is_dragging = true
	z_index = 100
	scale = Vector2(scale_on_drag, scale_on_drag)
	modulate = Color(1,1,1,0.6)


func _end_drag():

	is_dragging = false
	z_index = 0
	scale = Vector2.ONE
	modulate = Color(1,1,1,1)

	var target = _get_slot_under_point(get_global_mouse_position())

	if target and target != self:
		request_swap.emit(self, target)


func _get_slot_under_point(point: Vector2):

	var parent_container = get_parent()

	for child in parent_container.get_children():
		if child is SlotItem and child.get_global_rect().has_point(point):
			return child

	return null

# ==========================================================
# ITEM VISUAL
# ==========================================================

func set_item(data: Resource):

	item_data = data

	if data == null:
		clear_slot()
		return

	sprite_icon.texture = data.icon

	if data is ItemEquipment:

		label_tier.text = data.get_tier_text()
		label_tier.visible = true

		label_level_amount.text = str(data.level)
		label_level_amount.visible = true

		_apply_tier_color(data.tier)

	elif data is ItemConsumable:

		label_tier.visible = false
		label_level_amount.text = str(data.amount)
		label_level_amount.visible = true

		rarity.color = Color(1,1,1,0)

	else:
		label_tier.visible = false
		label_level_amount.visible = false


func clear_slot():

	item_data = null

	sprite_icon.texture = null

	label_tier.text = ""
	label_level_amount.text = ""

	label_tier.visible = false
	label_level_amount.visible = false

	rarity.color = Color(1,1,1,0)

# ==========================================================
# TIER COLOR
# ==========================================================

func _apply_tier_color(tier_value:int):

	match tier_value:

		ItemEquipment.TierType.I:
			rarity.color = Color(1,1,1,1)

		ItemEquipment.TierType.II:
			rarity.color = Color(0.2,1,0.2,1)

		ItemEquipment.TierType.III:
			rarity.color = Color(1,0.8,0.2,1)
