## Хитстан: короткий нокбек + неуязвимость после удара.
extends State

const STUN_TIME := 0.25
const IFRAMES_AFTER := 0.6
const KNOCKBACK := 160.0

var player: Player
var t := 0.0


func enter(msg: Dictionary = {}) -> void:
	player = actor as Player
	t = 0.0
	var from: Vector2 = msg.get("from", player.global_position + Vector2.DOWN)
	var dir := (player.global_position - from).normalized()
	if dir.length_squared() < 0.01:
		dir = Vector2.DOWN
	player.velocity = dir * KNOCKBACK
	player.hurtbox.invincible = true


func exit() -> void:
	# короткие i-frames после выхода — как в соулсах
	var hb := player.hurtbox
	player.get_tree().create_timer(IFRAMES_AFTER).timeout.connect(
		func() -> void: hb.invincible = false
	)


func physics_update(delta: float) -> void:
	t += delta
	player.move_and_slide()
	player.velocity = player.velocity.move_toward(Vector2.ZERO, 500.0 * delta)
	if t >= STUN_TIME:
		machine.change(player.states["Idle"])
