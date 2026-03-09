extends Control
class_name TemplateStats

# ==========================================================
# REFERENCES
# ==========================================================

@export var icon: TextureRect
@export var value_label: Label

# ==========================================================
# VARIABLES
# ==========================================================

var data_id : int = -1
var base_value : float = 0.0
var current_value : float = 0.0
var is_percentage : bool = false

# ==========================================================
# SETUP
# ==========================================================

func setup(_data_id:int, _icon:Texture2D, _value:float, _is_percentage:bool=false):

	data_id = _data_id
	base_value = _value
	current_value = _value
	is_percentage = _is_percentage 

	if icon and _icon:
		icon.texture = _icon

	_update_label()

# ==========================================================
# VALUE MANIPULATION
# ==========================================================

func update_value(new_value:float):
	current_value = new_value
	_update_label()
	saveManager.auto_save()

func add_value(amount:float):
	current_value += amount
	_update_label()
	saveManager.auto_save()

func subtract_value(amount:float):
	current_value -= amount
	_update_label()
	saveManager.auto_save()

func reset_to_base():
	current_value = base_value
	_update_label()
	saveManager.auto_save()

# ==========================================================
# LABEL UPDATE
# ==========================================================

func _update_label():

	if not value_label:
		return

	if is_percentage:
		# Mantém 2 casas decimais sem virar 0
		var formatted = round(current_value * 100.0) / 100.0
		value_label.text = "+" + str(formatted)
		saveManager.auto_save()
	else:
		value_label.text = "+" + str(int(current_value))
		saveManager.auto_save()

# ==========================================================
# GETTERS
# ==========================================================

func get_data_id() -> int:
	return data_id

func get_value() -> float:
	return current_value

func get_base_value() -> float:
	return base_value

func is_percent() -> bool:
	return is_percentage
