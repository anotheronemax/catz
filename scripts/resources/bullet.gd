extends Resource
class_name BulletData

@export var velocity: float = 20.0
@export var mesh: Mesh
@export var shape: Shape3D
@export_range(0.2,50.0) var bullet_weight := 1.0
@export_range(1, 20, 1) var damage := 1
var shape_rid: RID
@export var monster:= false
