extends Node3D
class_name Floaty

static func create(root: Node3D, pos: Vector3, text: String):
	var floaty = preload("res://scenes/misc/floating_number.tscn").instantiate()
	root.add_child(floaty)
	floaty.position  = pos
	floaty.get_node("VP/Label").text = text
	floaty.get_node("AnimationPlayer").play("Start")

	
static func create_dummy(root: Node3D, pos: Vector3):
	var floaty = preload("res://scenes/misc/floating_dummy.tscn").instantiate()
	root.add_child(floaty)
	floaty.position  = pos
	floaty.get_node("AnimationPlayer").play("Start")


static func create_blood_dummy(root: Node3D, pos: Vector3):
	var floaty = preload("res://scenes/misc/floating_blood.tscn").instantiate()
	root.add_child(floaty)
	floaty.position  = pos
	floaty.get_node("AnimationPlayer").play("Start")
