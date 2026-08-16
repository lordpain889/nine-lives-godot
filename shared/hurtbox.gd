## Hurtbox — получает удары. i-frames и окно парирования живут здесь:
## гость в коопе проверяет свои i-frames локально (гайд 10.4).
class_name Hurtbox
extends Area2D

signal hit_received(hitbox: Hitbox)
signal parried(hitbox: Hitbox)

var invincible := false
var parry_window := false


func receive_hit(hitbox: Hitbox) -> void:
	if invincible:
		return
	if parry_window and hitbox.parryable:
		parried.emit(hitbox)
		return
	hit_received.emit(hitbox)
