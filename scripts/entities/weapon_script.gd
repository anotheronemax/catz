extends Node3D
class_name Weapon

@export var nozzle: Node3D
@export var boom: Node3D

@export var data: WeaponData

func shoot():
	boom.global_position = nozzle.global_position
	$AnimationPlayer.stop()
	$AnimationPlayer.play("Shoot")
	$AudioStreamPlayer3D.play(0.0)
	
func _ready() -> void:
	boom.hide()
