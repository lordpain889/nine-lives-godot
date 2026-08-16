## Враг-квадрат: FSM по гайду 5.1 —
## Patrol → Notice → Chase → Windup → Attack → Recovery → (Stagger) → Dead.
## Замах ≥0.45с с яркой вспышкой = «тяжело, но честно».
class_name DummyEnemy
extends CharacterBody2D

const SIZE := Vector2(28, 28)
const SPEED := 70.0
const ATTACK_RANGE := 42.0
const NOTICE_RANGE := 130.0
const DAMAGE := 15.0
const WINDUP_TIME := 0.45
const ATTACK_TIME := 0.16
const RECOVERY_TIME := 0.55
const STAGGER_TIME := 1.2
const BASE_COLOR := Color(0.55, 0.3, 0.32)

enum S { PATROL, NOTICE, CHASE, WINDUP, ATTACK, RECOVERY, STAGGER, DEAD }

var state: int = S.PATROL
var t := 0.0
var player: Player
var health: HealthComponent
var hurtbox: Hurtbox
var hitbox: Hitbox
var rect: ColorRect
var attack_dir := Vector2.ZERO
var staggered_riposte := false


func _ready() -> void:
	rect = ColorRect.new()
	rect.color = BASE_COLOR
	rect.size = SIZE
	rect.position = -SIZE / 2.0
	add_child(rect)

	var shape := CollisionShape2D.new()
	var rshape := RectangleShape2D.new()
	rshape.size = SIZE
	shape.shape = rshape
	add_child(shape)
	collision_layer = 4
	collision_mask = 1

	health = HealthComponent.new()
	health.max_health = 60.0
	add_child(health)
	health.damaged.connect(_on_damaged)
	health.died.connect(_on_died)

	# hurtbox: слой 5 (игрок бьёт по нему)
	hurtbox = Hurtbox.new()
	var hshape := CollisionShape2D.new()
	var hrect := RectangleShape2D.new()
	hrect.size = SIZE
	hshape.shape = hrect
	hurtbox.add_child(hshape)
	hurtbox.collision_layer = 5
	hurtbox.collision_mask = 0
	add_child(hurtbox)
	hurtbox.hit_received.connect(_on_hit_received)

	# hitbox: бьёт по hurtbox игрока (слой 3)
	hitbox = Hitbox.new()
	hitbox.owner_actor = self
	hitbox.damage = DAMAGE
	var atkshape := CollisionShape2D.new()
	var atkrect := RectangleShape2D.new()
	atkrect.size = Vector2(34, 34)
	atkshape.shape = atkrect
	hitbox.add_child(atkshape)
	hitbox.collision_layer = 0
	hitbox.collision_mask = 3
	add_child(hitbox)


func setup(target: Player) -> void:
	player = target


func _physics_process(delta: float) -> void:
	if state == S.DEAD or player == null:
		return
	t += delta
	var dist := global_position.distance_to(player.global_position)
	var player_alive: bool = player.health.value > 0.0

	match state:
		S.PATROL:
			velocity = Vector2.ZERO
			if player_alive and dist < NOTICE_RANGE:
				_change(S.NOTICE)
		S.NOTICE:
			# «!» — пауза узнавания, окно для первого удара игрока
			rect.color = Color(0.85, 0.75, 0.3)
			if t >= 0.3:
				_change(S.CHASE)
		S.CHASE:
			if not player_alive:
				_change(S.PATROL)
				return
			if dist < ATTACK_RANGE:
				_change(S.WINDUP)
				return
			velocity = (player.global_position - global_position).normalized() * SPEED
			move_and_slide()
		S.WINDUP:
			# телеграф: приседает и наливается красным
			velocity = Vector2.ZERO
			var k := t / WINDUP_TIME
			rect.color = BASE_COLOR.lerp(Color(1.0, 0.15, 0.1), k)
			rect.scale = Vector2(1.0 + 0.15 * k, 1.0 - 0.2 * k)
			if t >= WINDUP_TIME:
				attack_dir = (player.global_position - global_position).normalized()
				_change(S.ATTACK)
		S.ATTACK:
			if t == delta: # первый тик атаки
				pass
			velocity = attack_dir * SPEED * 3.4
			move_and_slide()
			if not hitbox.monitoring:
				hitbox.position = attack_dir * 24.0
				hitbox.activate(DAMAGE)
			if t >= ATTACK_TIME:
				hitbox.deactivate()
				_change(S.RECOVERY)
		S.RECOVERY:
			# уязвимость после атаки — окно игрока
			velocity = Vector2.ZERO
			rect.color = BASE_COLOR.lerp(Color(0.4, 0.45, 0.6), 0.5)
			if t >= RECOVERY_TIME:
				_change(S.CHASE)
		S.STAGGER:
			velocity = Vector2.ZERO
			rect.color = Color(0.3, 0.8, 0.5)
			rect.rotation_degrees = sin(t * 30.0) * 8.0
			if t >= STAGGER_TIME:
				staggered_riposte = false
				rect.rotation_degrees = 0.0
				_change(S.CHASE)


func _change(new_state: int) -> void:
	t = 0.0
	state = new_state
	if new_state != S.WINDUP:
		rect.scale = Vector2.ONE
	if new_state == S.CHASE or new_state == S.PATROL:
		rect.color = BASE_COLOR
	if new_state != S.ATTACK:
		hitbox.deactivate()


## Вызывается игроком при успешном парировании
func get_staggered() -> void:
	staggered_riposte = true
	hitbox.deactivate()
	_change(S.STAGGER)


func _on_hit_received(hb: Hitbox) -> void:
	# riposte: удар по застаггеренному — крит ×2
	var dmg := hb.damage * (2.0 if staggered_riposte else 1.0)
	health.take_damage(dmg, hb.owner_actor.global_position if hb.owner_actor else global_position)


func _on_damaged(_amount: float, source_position: Vector2) -> void:
	Game.hitstop(0.05)
	# белый флеш
	var old := rect.color
	rect.color = Color.WHITE
	var tween := create_tween()
	tween.tween_property(rect, "color", old, 0.15)
	# лёгкий нокбек
	var dir := (global_position - source_position).normalized()
	global_position += dir * 6.0
	# прерывание замаха при уроне в стаггер не уходим — соулс-честность:
	# враг доводит атаку, если уже в WINDUP/ATTACK


func _on_died() -> void:
	state = S.DEAD
	hitbox.deactivate()
	hurtbox.set_deferred("monitorable", false)
	Game.enemy_died.emit(self)
	var tween := create_tween()
	tween.tween_property(rect, "modulate:a", 0.0, 0.6)
	tween.parallel().tween_property(self, "rotation_degrees", 75.0, 0.6)
	tween.tween_callback(queue_free)
