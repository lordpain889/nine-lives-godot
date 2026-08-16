## Буфер ввода 0.2с (гайд 4.6): нажатие в конце анимации не теряется,
## а выполняется при выходе из состояния. Без него управление «деревянное».
class_name InputBuffer
extends Node

const BUFFER_TIME := 0.2

var _buffered_action := ""
var _buffered_at := -10.0


func _unhandled_input(event: InputEvent) -> void:
	for action in ["attack_light", "attack_heavy", "roll", "parry"]:
		if event.is_action_pressed(action):
			_buffered_action = action
			_buffered_at = Time.get_ticks_msec() / 1000.0


## Забрать буферизованное действие (одноразово), если оно ещё свежее
func consume() -> String:
	var now := Time.get_ticks_msec() / 1000.0
	if _buffered_action != "" and now - _buffered_at <= BUFFER_TIME:
		var action := _buffered_action
		_buffered_action = ""
		return action
	_buffered_action = ""
	return ""


func peek() -> String:
	var now := Time.get_ticks_msec() / 1000.0
	if _buffered_action != "" and now - _buffered_at <= BUFFER_TIME:
		return _buffered_action
	return ""
