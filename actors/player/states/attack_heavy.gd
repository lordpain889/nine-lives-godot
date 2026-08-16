## Тяжёлая атака: долгий замах, большой урон. Полный commitment.
extends State

const COST := 35.0
const DAMAGE := 26.0
const WINDUP := 0.34
const ACTIVE := 0.12
const RECOVERY := 0.30

var player: Player
var t := 0.0
var did_hit_phase := false


func enter(_msg: Dictionary = {}) -> void:
	player = actor as Player
	if not player.stamina.try_spend(COST):
		machine.change(player.states["Idle"])
		return
	t = 0.0
	did_hit_phase = false
	player.velocity = Vector2.ZERO
	player.flash(Color(1.0, 0.8, 0.5))


func exit() -> void:
	player.hitbox.deactivate()


func physics_update(delta: float) -> void:
	t += delta
	if not did_hit_phase and t >= WINDUP:
		did_hit_phase = true
		player.velocity = player.last_move_dir * 90.0
		player.aim_hitbox(26.0)
		player.hitbox.activate(DAMAGE)
		Game.shake(player.get_viewport().get_camera_2d(), 2.5, 0.12)
	player.move_and_slide()
	player.velocity = player.velocity.move_toward(Vector2.ZERO, 400.0 * delta)
	if t >= WINDUP + ACTIVE:
		player.hitbox.deactivate()
	if t >= WINDUP + ACTIVE + RECOVERY:
		if not player.try_actions():
			machine.change(player.states["Idle"])
