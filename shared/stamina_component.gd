## Стамина с задержкой регена после траты — ключевой соулс-нюанс (гайд 4.2).
class_name StaminaComponent
extends Node

signal changed(value: float, max_value: float)

@export var max_stamina := 100.0
@export var regen_per_sec := 35.0
@export var regen_delay := 0.8

var value: float
var _delay := 0.0


func _ready() -> void:
	value = max_stamina


func try_spend(cost: float) -> bool:
	if value < cost:
		return false
	value -= cost
	_delay = regen_delay
	changed.emit(value, max_stamina)
	return true


func _process(delta: float) -> void:
	if _delay > 0.0:
		_delay -= delta
		return
	if value < max_stamina:
		value = minf(value + regen_per_sec * delta, max_stamina)
		changed.emit(value, max_stamina)
