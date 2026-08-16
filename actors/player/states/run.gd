extends State

var player: Player


func enter(_msg: Dictionary = {}) -> void:
	player = actor as Player


func physics_update(_delta: float) -> void:
	if player.try_actions():
		return
	var dir := player.move_input()
	if dir.length_squared() < 0.01:
		machine.change(player.states["Idle"])
		return
	player.velocity = dir * Player.RUN_SPEED
	player.move_and_slide()
