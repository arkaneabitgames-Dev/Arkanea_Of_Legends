extends CharacterBody2D
class_name PlayerCore

# ===================== VARIÁVEIS =====================

var nickname: String = ""

@onready var nickname_label: Label = $AnimatedSprite2D/VBoxContainer/Nickname
@onready var inventario : Inventory = get_node("/root/inventory")

var player_level: int = 1
var player_exp: int = 0
var gold: int = 0
var stats: PlayerStats

var dead: bool = false
var attack_timer: float = 0.0
var enemies_in_range: Array = []
var is_attacking: bool = false

var respawn_position: Vector2 = Vector2.ZERO

var is_near_campfire: bool = false
var campfire_heal_amount: int = 5
var campfire_heal_interval: float = 1.0
var campfire_heal_timer: float = 0.0

# ===================== NÓS =====================

@onready var skills_anim: AnimatedSprite2D = $Skills
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hp_bar: ProgressBar = $AnimatedSprite2D/HP_Bar
@onready var level_label: Label = $AnimatedSprite2D/LevelLabel
@onready var attack_sound: AudioStreamPlayer2D = $SongEfects/AttackSong
@onready var healh_sound: AudioStreamPlayer2D = $SongEfects/HealSong
@onready var attack_area: Area2D = $AttackArea
@onready var detection_area: Area2D = $DetectionArea
@onready var helme: AnimatedSprite2D = $Helm
@onready var Arm: AnimatedSprite2D = $AttakArm

# ===================== SINAIS =====================

signal gold_atualizado(valor)
signal mostrar_mensagem(texto)
signal level_atualizado(novo_level: int)

# ===================== READY =====================

func _ready():

	add_to_group("Player")

	stats = PlayerStats.new()
	add_child(stats)

	attack_area.monitoring = true
	detection_area.monitoring = true

	sprite.frame_changed.connect(_on_frame_changed)
	detection_area.body_entered.connect(_on_enemy_entered)
	detection_area.body_exited.connect(_on_enemy_exited)
	sprite.animation_finished.connect(_on_attack_animation_finished)

	load_player_data()

# ===================== PROCESS =====================

func _process(delta):

	if dead:
		return

	_process_movement()
	_process_attack(delta)
	_process_campfire_heal(delta)
	_update_ui()

# ===================== MOVIMENTO =====================

func _process_movement():

	var dir := Vector2(
		Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
		Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	)

	var speed: float = stats.stats[30].valor
	velocity = dir.normalized() * speed
	move_and_slide()

	if is_attacking:
		if sprite.animation != "attack0":
			helme.visible = true
			helme.play("HelmAttack0")
			Arm.visible = true
			Arm.play("ArmoAttack0")
			sprite.play("attack0")
	else:
		if velocity.length() > 0:
			helme.stop()
			helme.visible = false
			Arm.stop()
			Arm.visible = false
			sprite.play("walk0")
			sprite.flip_h = velocity.x > 0
			helme.flip_h = velocity.x > 0
			Arm.flip_h = velocity.x > 0
		else:
			helme.stop()
			helme.visible = false
			Arm.stop()
			Arm.visible = false
			sprite.play("idle0")

# ===================== ATAQUE =====================

func _process_attack(delta):

	for i in range(enemies_in_range.size() - 1, -1, -1):
		var enemy = enemies_in_range[i]
		if not is_instance_valid(enemy) or enemy.dead:
			enemies_in_range.remove_at(i)

	if enemies_in_range.is_empty():
		is_attacking = false
		return

	attack_timer -= delta

	if attack_timer <= 0:

		var atk_speed: float = stats.stats[31].valor
		attack_timer = 1.0 / atk_speed

		is_attacking = true
		sprite.play("attack0")
		helme.play("HelmAttack0")
		Arm.play("ArmoAttack0")
		helme.visible = true
		Arm.visible = true

		var atk: int = stats.stats[20].valor

		for enemy in enemies_in_range:
			if is_instance_valid(enemy) and not enemy.dead:
				enemy.take_damage(atk)

func _on_frame_changed():
	if sprite.animation == "attack0" and sprite.frame == 3:
		attack_sound.play()

func _on_attack_animation_finished():
	if sprite.animation == "attack0":
		is_attacking = false

func _on_enemy_entered(body):
	if body.is_in_group("Enemy") and not body.dead:
		if not enemies_in_range.has(body):
			enemies_in_range.append(body)

func _on_enemy_exited(body):
	if body.is_in_group("Enemy"):
		enemies_in_range.erase(body)

# ===================== VIDA =====================

func take_damage(amount: int):

	if dead:
		return

	stats.stats[2].valor -= max(0, amount)

	if stats.stats[2].valor <= 0:
		_die()

func _die():

	dead = true
	is_attacking = false
	enemies_in_range.clear()
	sprite.play("death0")

	await get_tree().create_timer(2.0).timeout

	global_position = respawn_position
	stats.resetar_vitais()
	dead = false

	saveManager.auto_save()

# ===================== CURA =====================

func _process_campfire_heal(delta):

	var hp: int = stats.stats[2].valor
	var hp_max: int = stats.stats[1].valor

	if is_near_campfire and hp < hp_max:

		campfire_heal_timer += delta

		if campfire_heal_timer >= campfire_heal_interval:

			stats.stats[2].valor += campfire_heal_amount
			stats.stats[2].valor = min(stats.stats[2].valor, hp_max)
			campfire_heal_timer = 0.0

			saveManager.auto_save()

	else:
		campfire_heal_timer = 0.0

# ===================== EXP =====================

func add_exp(amount: int):

	player_exp += amount

	var needed := calcular_exp_para_nivel(player_level)

	if player_exp >= needed:
		player_exp -= needed
		player_level += 1
		emit_signal("level_atualizado", player_level)

	saveManager.auto_save()

func calcular_exp_para_nivel(level: int) -> int:

	var base := 90
	var extra := 40
	var acel_a := 50
	var acel_b := 28

	return int(base + extra * level + acel_a * pow(level, 1.2) + acel_b * pow(level, 1.5))

# ===================== GOLD =====================

func ganhar_gold(valor: int):

	gold += valor
	emit_signal("gold_atualizado", gold)

	saveManager.auto_save()

# ===================== NICKNAME =====================

func set_nickname(new_name: String):

	nickname = new_name

	if nickname_label:
		nickname_label.text = new_name
		nickname_label.visible = true

	saveManager.auto_save()

# ===================== SAVE PLAYER DATA =====================

func get_player_save_data() -> Dictionary:

	return {
		"position": global_position,
		"exp": player_exp,
		"level": player_level,
		"nickname": nickname,
		"gold": gold,
		"stats": stats.exportar_stats()
	}

func load_player_data():

	var data = saveManager.get_custom_data("player")

	if data == null:
		return

	if data.has("position"):
		global_position = data["position"]

	if data.has("exp"):
		player_exp = data["exp"]

	if data.has("level"):
		player_level = data["level"]

	if data.has("nickname"):
		nickname = data["nickname"]
		if nickname_label:
			nickname_label.text = nickname
			nickname_label.visible = true

	if data.has("gold"):
		gold = data["gold"]
		emit_signal("gold_atualizado", gold)

	if data.has("stats"):
		stats.importar_stats(data["stats"])
