extends CharacterBody2D
class_name Enemy

signal died(enemy)

# ===================== CONFIGURAÇÃO =====================
@export var mob_id: int = 1001

var hp: int
var target: Node = null
var dead: bool = false
var attack_timer: float = 0.0
var spawn_position: Vector2
var death_animation_finished: bool = false

# ===================== NÓS DA CENA =====================
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hp_bar: ProgressBar = $AnimatedSprite2D/HP_Bar
@onready var name_label: Label = $AnimatedSprite2D/EnemyName
@onready var detection_area: Area2D = $DetectionArea
@onready var attack_area: Area2D = $DetectorAtaque
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var mob_data: Dictionary

# ===================== INICIALIZAÇÃO =====================
func _ready():
	add_to_group("Enemy")
	mob_data = mobdatabase.get_mob_data(mob_id)
	aplicar_dados_do_mob()
	spawn_position = global_position
	attack_timer = 0.0

# Aplica os dados do mob (HP, nome, etc.)
func aplicar_dados_do_mob():
	if mob_data.is_empty():
		push_error("Mob ID inválido: " + str(mob_id))
		return

	hp = mob_data.hp_max
	hp_bar.max_value = mob_data.hp_max
	hp_bar.value = hp
	name_label.text = mob_data.nome

# ===================== LOOP DE FÍSICA =====================
func _physics_process(delta):
	if dead or not visible:
		return

	if target and target.is_inside_tree():
		var target_dead: bool = target.has_method("dead") and target.dead
		var target_anim: String = target.sprite.animation if target.has_method("sprite") else ""

		if not target_dead and target_anim != "death0":
			if attack_area.get_overlapping_bodies().has(target):
				_attack(delta)
			else:
				_chase_target(delta)
		else:
			target = null
			_patrol(delta)
	else:
		target = null
		_patrol(delta)

	_update_ui()

# ===================== COMPORTAMENTOS =====================

# Persegue o alvo
func _chase_target(_delta):
	if target == null:
		velocity = Vector2.ZERO
	else:
		var direction: Vector2 = (target.global_position - global_position).normalized()
		velocity = direction * 80.0

	move_and_slide()

	if velocity.length() > 0.0:
		if not dead:
			sprite.play("walk0")
		sprite.flip_h = velocity.x > 0.0
	else:
		if not dead:
			sprite.play("idle0")

# Ataca o alvo
func _attack(delta):
	if dead or sprite.animation == "death0":
		return

	velocity = Vector2.ZERO
	move_and_slide()

	attack_timer -= delta
	if attack_timer <= 0.0 and target:
		attack_timer = 1.0 / 0.8
		sprite.flip_h = target.global_position.x > global_position.x
		sprite.play("attack0")
		if target.has_method("take_damage"):
			target.take_damage(mob_data.atk)

# Patrulha aleatoriamente
func _patrol(_delta):
	if randi() % 200 < 2:
		velocity = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)).normalized() * 80.0

	move_and_slide()

	if velocity.length() > 0.0:
		if not dead:
			sprite.play("walk0")
		sprite.flip_h = velocity.x > 0.0
	else:
		if not dead:
			sprite.play("idle0")

# ===================== DANO E MORTE =====================

# Recebe dano
func take_damage(amount: int):
	if dead:
		return

	hp = max(0, hp - amount)
	_update_ui()

	if hp <= 0:
		_die()

# Executa morte e drop
func _die():
	if dead:
		return

	dead = true
	emit_signal("died", self)
	velocity = Vector2.ZERO
	set_physics_process(false)
	attack_area.monitoring = false
	detection_area.monitoring = false
	collision_shape.disabled = true
	hp = 0
	_update_ui()

	sprite.play("death0")
	death_animation_finished = false

	# Recompensas para o jogador
	if target and target.has_method("add_exp"):
		target.add_exp(mob_data.exp_drop)

	if target and target.has_method("ganhar_gold"):
		var gold_drop: int = mob_data.get("gold_drop", 0)
		target.ganhar_gold(gold_drop)

	# Drop de itens
	var drops: Array = mob_data.get("drop_item", [])
	for drop in drops:
		if drop.has("id_item") and drop.has("chance") and randf() < drop.chance:
			coletar_item_automaticamente(drop.id_item)

	await sprite.animation_finished
	_respawn()

# ===================== DROP AUTOMÁTICO =====================
func coletar_item_automaticamente(id_item: int):
	var item_data = itemManager.itens.get(id_item)
	if item_data == null:
		return


	var jogador := get_jogador()
	if jogador == null:
		return

	if jogador.has_method("receber_item"):
		jogador.receber_item(id_item)

# ===================== RESPAWN =====================
func _respawn():
	await get_tree().create_timer(mob_data.respawn_time).timeout

	hp = mob_data.hp_max
	dead = false
	death_animation_finished = false
	target = null
	velocity = Vector2.ZERO
	attack_timer = 0.0
	global_position = spawn_position + Vector2(randf_range(-4.0, 4.0), randf_range(-4.0, 4.0))

	visible = true
	set_physics_process(true)
	attack_area.monitoring = true
	detection_area.monitoring = true
	collision_shape.disabled = false

	sprite.play("idle0")
	sprite.flip_h = false
	hp_bar.max_value = mob_data.hp_max
	hp_bar.value = hp
	name_label.text = mob_data.nome

# ===================== UI =====================
func _update_ui():
	hp_bar.value = hp

# ===================== DETECÇÃO DE ÁREAS =====================
func _on_detection_body_entered(body):
	if dead:
		return
	if body.is_in_group("Player"):
		target = body

func _on_detection_body_exited(body):
	if dead:
		return
	if body == target:
		target = null

func _on_attack_body_entered(body):
	if dead:
		return
	if body.is_in_group("Player"):
		attack_timer = 0.0

func _on_attack_body_exited(body):
	if dead:
		return
	if body == target:
		sprite.play("idle0")

# ===================== UTILITÁRIO =====================
func get_jogador() -> Node:
	for body in get_tree().get_nodes_in_group("Player"):
		return body
	return null
