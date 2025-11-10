extends Node

class_name Controller

var direction: Vector3 = Vector3.ZERO
var jumped := false
var target := Vector3()
var shoot_target := target
var shoot := false

@onready var parent: Movable = get_parent()


func clear() -> void:
	jumped = false
	shoot = false
	
func process_world(_world: Map):
	pass
