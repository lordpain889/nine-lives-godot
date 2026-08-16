## Лёгкая атака: комбо 1-2-3, commitment (отменить нельзя), фазы по таймеру.
extends State

const COST := 18.0
const DAMAGE := [12.0, 12.0, 18.0]
const WINDUP := 0.12
const ACTIVE := 0.10
const RECOVERY := 0.20

var player: Player
var t := 0.0
var combo := 1
var did_hit_phase := false


func enter(msg: Dictionary = {}) -> void:
	player = actor as Player
	combo = msg.get("combo", 1)
	if not player.stamina.try_spend(COST):
		machine.change(player.states["Idle"])
		return
	t = 0.0
	did_hit_phase = false
	player.velocity = Vector2.ZERO
	# шаг вперёд при ударе — вес
	player.velocity = player.last_move_dir * 40.0
	player.flash(Color(0.9, 0.9, 1.0))


func exit() -> void:
	player.hitbox.deactivate()


func physics_update(delta: float) -> void:
	t += delta
	player.move_and_slide()
	player.velocity = player.velocity.move_toward(Vector2.ZERO, 300.0 * delta)

	if not did_hit_phase and t >= WINDUP:
		did_hit_phase = true
		player.aim_hitbox(22.0)
		player.hitbox.activate(DAMAGE[combo - 1])
	if t >= WINDUP + ACTIVE:
		player.hitbox.deactivate()
	if t >= WINDUP + ACTIVE + RECOVERY:
		# комбо: буфер лёгкой атаки продолжает серию (до 3)
		if combo < 3 and player.buffer.peek() == "attack_light":
			player.buffer.consume()
			machine.change(player.states["AttackLight"], {"combo": combo + 1})
			return
		if not player.try_actions():
			machine.change(player.states["Idle"])
