## Машина состояний: дети-ноды = состояния (см. гайд, этап 4.1).
## Соулс-комбат = жёсткие состояния с обязательствами (commitment).
class_name StateMachine
extends Node

signal state_changed(new_state: State)

@export var initial_state: State

var current: State


func setup(actor: Node2D) -> void:
	for child in get_children():
		if child is State:
			child.machine = self
			child.actor = actor
	change(initial_state)


func change(new_state: State, msg: Dictionary = {}) -> void:
	if current:
		current.exit()
	current = new_state
	current.enter(msg)
	state_changed.emit(new_state)


func physics_update(delta: float) -> void:
	if current:
		current.physics_update(delta)


func is_state(state_name: String) -> bool:
	return current != null and current.name == state_name
