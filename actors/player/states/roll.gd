## Перекат с i-frames: неуязвимость НЕ с первого кадра (гайд 4.1).
extends State

const ROLL_SPEED := 260.0
const ROLL_TIME := 0.38
const IFRAME_START := 0.05
const IFRAME_END := 0.28
const COST := 25.0

var player: Player
var t := 0.0
var dir := Vector2.ZERO


func enter(_msg: Dictionary = {}) -> void:
	player = actor as Player
	if not player.stamina.try_spend(COST):
		machine.change(player.states["Idle"])
		return
	t = 0.0
	dir = player.last_move_dir


func exit() -> void:
	player.hurtbox.invincible = false


func physics_update(delta: float) -> void:
	t += delta
	player.hurtbox.invincible = t > IFRAME_START and t < IFRAME_END
	player.velocity = dir * ROLL_SPEED * (1.0 - t / ROLL_TIME)
	player.move_and_slide()
	if t >= ROLL_TIME:
		# буфер: атака, нажатая в конце переката, выходит сразу
		if not player.try_actions():
			machine.change(player.states["Idle"])
