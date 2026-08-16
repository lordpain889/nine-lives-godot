## Hitbox — наносит урон. Включается состояниями атаки только на активных
## кадрах. Бьёт по Hurtbox через слои коллизий (гайд 4.3).
class_name Hitbox
extends Area2D

@export var damage := 10.0
## Атака, которую можно парировать (в окно парирования Hurtbox)
@export var parryable := true

var owner_actor: Node2D


func _ready() -> void:
	monitoring = false
	area_entered.connect(_on_area_entered)


func activate(new_damage: float = -1.0) -> void:
	if new_damage > 0.0:
		damage = new_damage
	monitoring = true


func deactivate() -> void:
	monitoring = false


func _on_area_entered(area: Area2D) -> void:
	if area is Hurtbox:
		area.receive_hit(self)
