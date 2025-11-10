extends Node3D

signal somebody_dead(who)

var bodies_in : Array[Movable] = []

func _process(_delta: float) -> void:
	for b in bodies_in:
		# later make it HP based
		somebody_dead.emit(b)
		bodies_in.erase(b)

func check_death(body: Node3D) -> void:
	if body is Movable:
		bodies_in.append(body)
