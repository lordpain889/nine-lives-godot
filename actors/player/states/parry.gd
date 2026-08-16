## Парирование: щедрое окно (0.05–0.22с), затем recovery-уязвимость.
## Успех обрабатывает Player._on_parried (враг → стаггер/riposte).
extends State

const COST := 10.0
const WINDOW_START := 0.05
const WINDOW_END := 0.22
const RECOVERY := 0.28

var player: Player
var t := 0.0


func enter(_msg: Dictionary = {}) -> void:
	player = actor as Player
	if not player.stamina.try_spend(COST):
		machine.change(player.states["Idle"])
		return
	t = 0.0
	player.velocity = Vector2.ZERO
	player.rect.color = Color(0.5, 0.75, 1.0)


func exit() -> void:
	player.hurtbox.parry_window = false
	player.rect.color = Color(0.72, 0.7, 0.78)


func physics_update(delta: float) -> void:
	t += delta
	player.hurtbox.parry_window = t > WINDOW_START and t < WINDOW_END
	if t >= WINDOW_END + RECOVERY:
		if not player.try_actions():
			machine.change(player.states["Idle"])
