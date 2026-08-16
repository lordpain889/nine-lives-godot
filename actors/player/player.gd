## Игрок-квадрат (greybox). Вся боёвка — FSM; урон — только сигналами.
## Кооп-закладка: ввод читает только владелец (multiplayer authority) — later.
class_name Player
extends CharacterBody2D

const RUN_SPEED := 140.0
const SIZE := Vector2(26, 26)

var last_move_dir := Vector2.DOWN
var stamina: StaminaComponent
var health: HealthComponent
var hurtbox: Hurtbox
var hitbox: Hitbox
var buffer: InputBuffer
var states: Dictionary = {}
var machine: StateMachine
var rect: ColorRect
var iframes_visual := false


func _ready() -> void:
	# ── визуал ──
	rect = ColorRect.new()
	rect.color = Color(0.72, 0.7, 0.78)
	rect.size = SIZE
	rect.position = -SIZE / 2.0
	add_child(rect)

	# ── коллизия тела ──
	var shape := CollisionShape2D.new()
	var rect_shape := RectangleShape2D.new()
	rect_shape.size = SIZE
	shape.shape = rect_shape
	add_child(shape)
	collision_layer = 2
	collision_mask = 1

	# ── компоненты ──
	stamina = StaminaComponent.new()
	stamina.max_stamina = 100.0
	add_child(stamina)

	health = HealthComponent.new()
	health.max_health = 100.0
	add_child(health)
	health.damaged.connect(_on_damaged)
	health.died.connect(_on_died)

	buffer = InputBuffer.new()
	add_child(buffer)

	# ── hurtbox (слой 3 — по нему бьют вражьи хитбоксы) ──
	hurtbox = Hurtbox.new()
	var hurt_shape := CollisionShape2D.new()
	var hurt_rect := RectangleShape2D.new()
	hurt_rect.size = SIZE
	hurt_shape.shape = hurt_rect
	hurtbox.add_child(hurt_shape)
	hurtbox.collision_layer = 3
	hurtbox.collision_mask = 0
	add_child(hurtbox)
	hurtbox.parried.connect(_on_parried)

	# ── hitbox (маска 5 — вражьи hurtbox-ы) ──
	hitbox = Hitbox.new()
	hitbox.owner_actor = self
	var hit_shape := CollisionShape2D.new()
	var hit_rect := RectangleShape2D.new()
	hit_rect.size = Vector2(30, 30)
	hit_shape.shape = hit_rect
	hitbox.add_child(hit_shape)
	hitbox.collision_layer = 0
	hitbox.collision_mask = 5
	add_child(hitbox)

	# ── FSM ──
	machine = StateMachine.new()
	add_child(machine)
	var state_scripts := {
		"Idle": preload("res://actors/player/states/idle.gd"),
		"Run": preload("res://actors/player/states/run.gd"),
		"Roll": preload("res://actors/player/states/roll.gd"),
		"AttackLight": preload("res://actors/player/states/attack_light.gd"),
		"AttackHeavy": preload("res://actors/player/states/attack_heavy.gd"),
		"Parry": preload("res://actors/player/states/parry.gd"),
		"Hitstun": preload("res://actors/player/states/hitstun.gd"),
		"Dead": preload("res://actors/player/states/dead.gd"),
	}
	for state_name: String in state_scripts:
		var node: State = state_scripts[state_name].new()
		node.name = state_name
		machine.add_child(node)
		states[state_name] = node
	machine.initial_state = states["Idle"]
	machine.setup(self)


func _physics_process(delta: float) -> void:
	machine.physics_update(delta)
	_update_visual()


func move_input() -> Vector2:
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if dir.length_squared() > 0.01:
		last_move_dir = dir.normalized()
	return dir


## Общая проверка действий из Idle/Run: буфер → прямой ввод
func try_actions() -> bool:
	var action := buffer.consume()
	if action == "":
		for a in ["attack_light", "attack_heavy", "roll", "parry"]:
			if Input.is_action_just_pressed(a):
				action = a
				break
	match action:
		"attack_light":
			machine.change(states["AttackLight"], {"combo": 1})
			return true
		"attack_heavy":
			machine.change(states["AttackHeavy"])
			return true
		"roll":
			machine.change(states["Roll"])
			return true
		"parry":
			machine.change(states["Parry"])
			return true
	return false


func aim_hitbox(distance: float) -> void:
	hitbox.position = last_move_dir * distance


func _on_damaged(amount: float, source_position: Vector2) -> void:
	Game.hitstop(0.06)
	flash(Color(1, 0.35, 0.35))
	var cam := get_viewport().get_camera_2d()
	Game.shake(cam, 5.0, 0.25)
	if machine.current != states["Dead"]:
		machine.change(states["Hitstun"], {"from": source_position, "amount": amount})


func _on_died() -> void:
	machine.change(states["Dead"])
	Game.player_died.emit()


func _on_parried(hitbox_in: Hitbox) -> void:
	# Успешное парирование: враг — в стаггер (riposte-окно)
	Game.hitstop(0.12)
	flash(Color(1.0, 0.95, 0.5))
	var attacker := hitbox_in.owner_actor
	if attacker and attacker.has_method("get_staggered"):
		attacker.get_staggered()


func flash(color: Color) -> void:
	rect.color = color
	var tween := create_tween()
	tween.tween_property(rect, "color", Color(0.72, 0.7, 0.78), 0.25)


func _update_visual() -> void:
	# i-frames — мигание (читаемость переката)
	if hurtbox.invincible:
		rect.modulate.a = 0.5 if int(Time.get_ticks_msec() / 60.0) % 2 == 0 else 0.9
	else:
		rect.modulate.a = 1.0
