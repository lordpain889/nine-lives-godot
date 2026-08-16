## Базовое состояние FSM. Дочерние ноды StateMachine наследуют этот класс.
class_name State
extends Node

var machine: StateMachine
var actor: Node2D


func enter(_msg: Dictionary = {}) -> void:
	pass


func exit() -> void:
	pass


func physics_update(_delta: float) -> void:
	pass
