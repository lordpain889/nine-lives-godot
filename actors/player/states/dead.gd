extends State

var player: Player


func enter(_msg: Dictionary = {}) -> void:
	player = actor as Player
	player.velocity = Vector2.ZERO
	player.hurtbox.invincible = true
	var tween := player.create_tween()
	tween.tween_property(player.rect, "modulate", Color(0.4, 0.2, 0.25, 0.6), 0.8)
	tween.parallel().tween_property(player, "rotation_degrees", 90.0, 0.8)
