extends Node3D
class_name Model

signal action_completed()

var speed :float = 0.0
var target_rotation := 0.0
var direction: Vector2
var is_taking_action:= false
@export var melee_radius : float = 1.0

func shoot() -> void:
	pass

func shoot_done() -> void:
	action_completed.emit()

func ready() -> void:
	is_taking_action = false
