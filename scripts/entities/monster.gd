extends Movable
class_name Monster

# Why not, why not just make here? 
@export_category("Stats")
@export var max_hp := 5.0
@onready var hp := max_hp
@export var attack := 1.0
@export_range(1, 100, 1) var score := 10
@export_category("Movement")
@export var stop_at_front := 0.7
@export var stop_at_side := 0.8

@export_category("Monster type")
@export var is_range := false

#@export_category("Rays")
@onready var lf_ray : RayCast3D = $Rotator/LeftFrontRay
@onready var rf_ray : RayCast3D = $Rotator/RightFrontRay
@onready var lf_ray2 : RayCast3D = $Rotator/LeftFrontRay2
@onready var rf_ray2 : RayCast3D = $Rotator/RightFrontRay2
@onready var rotator : Node3D = $Rotator

var rays : Array[RayCast3D]

func m() -> EnemyMeleeModel:
	return self.model as EnemyMeleeModel

func r() -> EnemyRangeModel:
	return self.model as EnemyRangeModel

func take_damage(damage: float) -> void:
	super.take_damage(damage)
	self.hp -= damage
	if self.hp <= 0:
		map.dead(self)

func _ready() -> void:
	rays = []
	self.follow_direction = true
	if not is_range:
		m().action_completed.connect(check_melee)
	else:
		r().action_completed.connect(shooting)
	rays = [
		lf_ray,rf_ray,lf_ray2,rf_ray2
	]
	
func shooting():
	var res := Math.calc_traectory_raw(r().bullet.velocity, r().nozzle(), Vector3(), controller.shoot_target)
	map.request_shot(res, Vector3(), self.get_rid(), r().bullet)
	
	
func update_rays() -> void:
	for ray in rays:
		ray.force_raycast_update()

func check_melee():
	for area in self.m().bodies_in:
		for pl in self.m().bodies_in[area]:
			map.request_hit(area.global_position, pl, self.attack)
			var v : Vector3  = (pl.global_position - area.global_position)
			v.y = 0.5
			v = v.normalized() * 60.0
			(pl as RigidBody3D).apply_central_impulse(v)
