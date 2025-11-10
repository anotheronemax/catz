extends RigidBody3D

class_name Movable

@export var floor_ray : RayCast3D
@export var controller: Controller

@export var speed: float = 20.0
var speed_mod = 1.0
@export var jump_strength: float = 200.0
@export var fall_force: float = 400.0

@export var model: Model
@export var melee_radius : float = 1.0
@export var range_radius : float = 20.0

var is_on_floor := false
var follow_direction := false 
var hit_normal := Vector3()
# Just keep link to map for now
@onready var map : Map = get_parent()

func _process(_delta: float) -> void:
	self.controller.process_world(self.get_parent_node_3d())

func _physics_process(_delta: float) -> void:
	# on floor
	if floor_ray.is_colliding():
		var pos = floor_ray.get_collision_point()
		is_on_floor = abs(pos.y - global_position.y) <= 0.2
	
	self.model.speed = self.linear_velocity.length()
	
	if follow_direction:
		if not self.controller.direction.is_zero_approx():
			var vec2 = Vector2(self.controller.direction.x, self.controller.direction.z)
			self.model.target_rotation = -vec2.angle() + PI/2.0
		self.model.direction = Math.to_vec2(controller.direction)
	elif not follow_direction:
		self.model.target_rotation = -Math.to_vec2(controller.target - self.global_position).rotated(-PI/2.0).angle()
		
		self.model.direction = lerp(self.model.direction, Math.to_vec2(self.controller.direction).rotated(self.model.target_rotation), 0.5)
		#print(self.model.target_rotation, "-", controller.target, ":", self.global_position)
		
func take_damage(_damage: float) -> void:
	pass		

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	# Apply movement force
	var desired_velocity = controller.direction * speed * speed_mod
	var current_velocity = state.linear_velocity
	var velocity_change = desired_velocity - current_velocity
	var force_to_apply = velocity_change * mass * 5.0 # Adjust multiplier for desired responsiveness

	# Apply jump impulse
	if controller.jumped and is_on_floor:
		state.apply_central_impulse(Vector3.UP * jump_strength)
		controller.jumped = false # Reset jump flag
	
	if not floor_ray.is_colliding() or (
			 abs(self.global_position.y - floor_ray.get_collision_point().y) > 0.5
	):
		force_to_apply.y -= fall_force

		# Better looking falling
	hit_normal = Vector3()
	for c in state.get_contact_count():
		if state.get_contact_local_normal(c).dot(Vector3.UP) < 0.5:
			hit_normal = state.get_contact_local_normal(c)
			
			if not hit_normal.is_zero_approx():
				var y = force_to_apply.y
				var correction = hit_normal
				var p1 = Vector3(correction.z, 0, -correction.x).normalized()
				var p2 = Vector3(-correction.z, 0, correction.x).normalized()
				if p1.dot(controller.direction) > p2.dot(controller.direction):
					force_to_apply = p1 * speed * mass * 5.0
				else:
					force_to_apply = p2 * speed * mass * 5.0
				force_to_apply.y = y

	state.apply_central_force(force_to_apply)
	
	state.linear_velocity.x *= 0.95
	state.linear_velocity.z *= 0.95
