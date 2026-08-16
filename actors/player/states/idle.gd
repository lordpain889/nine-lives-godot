extends State

var player: Player


func enter(_msg: Dictionary = {}) -> void:
	player = actor as Player
	player.velocity = Vector2.ZERO


func physics_update(_delta: float) -> void:
	if player.try_actions():
		return
	if player.move_input().length_squared() > 0.01:
		machine.change(player.states["Run"])
