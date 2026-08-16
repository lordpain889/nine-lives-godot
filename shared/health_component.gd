## Здоровье. Весь урон — только через сигналы (кооп-закладка:
## авторитетный хост будет слушать damaged/died и рассылать RPC).
class_name HealthComponent
extends Node

signal changed(value: float, max_value: float)
signal damaged(amount: float, source_position: Vector2)
signal died

@export var max_health := 100.0

var value: float


func _ready() -> void:
	value = max_health
	changed.emit(value, max_health)


func take_damage(amount: float, source_position: Vector2) -> void:
	if value <= 0.0:
		return
	value = maxf(0.0, value - amount)
	changed.emit(value, max_health)
	damaged.emit(amount, source_position)
	if value <= 0.0:
		died.emit()


func heal(amount: float) -> void:
	value = minf(max_health, value + amount)
	changed.emit(value, max_health)


func refill() -> void:
	value = max_health
	changed.emit(value, max_health)
