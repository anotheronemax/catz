extends Controller
class_name AiController

var angle_correction := 0.0

func m() -> EnemyMeleeModel:
	return self.parent.model as EnemyMeleeModel

func p() -> Monster:
	return self.parent as Monster

func process_world(world: Map):
	if self.p().is_range:
		process_range(world)
	else:
		process_melee(world)

func process_range(world: Map):
	if not parent.model.is_taking_action:
		var targeted_player := world.players[0].global_position
		target = targeted_player
		shoot_target = targeted_player
		if targeted_player.distance_squared_to(parent.global_position) <= parent.range_radius*parent.range_radius:
			direction = (targeted_player - parent.global_position).normalized()			
			var vec2 = Vector2(direction.x, direction.z)
			direction = Vector3()
			self.parent.model.target_rotation = -vec2.angle() + PI/2.0
			parent.model.shoot()
		else:
			var wanted_direction = (targeted_player - parent.global_position).normalized()
			wanted_direction = wanted_direction.rotated(Vector3.UP, angle_correction)

			var vec2 = Vector2(wanted_direction.x, wanted_direction.z)
			p().rotator.rotation.y =  -vec2.angle() + PI/2.0
			p().update_rays()

			if not p().lf_ray.is_colliding() and not p().rf_ray.is_colliding():
				angle_correction += 0.2
				parent.speed_mod = p().stop_at_front
			elif not p().lf_ray.is_colliding() or not p().lf_ray2.is_colliding():
				angle_correction -= 0.1
				parent.speed_mod = p().stop_at_side
			elif not p().rf_ray.is_colliding() or not p().rf_ray2.is_colliding():
				angle_correction += 0.1
				parent.speed_mod = p().stop_at_side
			else:
				angle_correction = 0.0
				parent.speed_mod = 1.0
				direction = wanted_direction
				
	elif parent.model.is_taking_action:
		var tmp_dir = (shoot_target - parent.global_position).normalized()
		var vec2 = Vector2(tmp_dir.x, tmp_dir.z)
		self.parent.model.target_rotation = -vec2.angle() + PI/2.0
	
func process_melee(world: Map):
	if not parent.model.is_taking_action:
		var targeted_player := world.players[0].global_position
		target = targeted_player
		shoot_target = targeted_player
		if targeted_player.distance_squared_to(parent.global_position) <= parent.melee_radius*parent.melee_radius:
			direction = (targeted_player - parent.global_position).normalized()			
			var vec2 = Vector2(direction.x, direction.z)
			direction = Vector3()
			self.parent.model.target_rotation = -vec2.angle() + PI/2.0
			parent.model.shoot()
		else:
			var wanted_direction = (targeted_player - parent.global_position).normalized()
			wanted_direction = wanted_direction.rotated(Vector3.UP, angle_correction)
				
				
			var vec2 = Vector2(wanted_direction.x, wanted_direction.z)
			p().rotator.rotation.y =  -vec2.angle() + PI/2.0
			p().update_rays()

			if not p().lf_ray.is_colliding() and not p().rf_ray.is_colliding():
				angle_correction += 0.2
				parent.speed_mod = p().stop_at_front
			elif not p().lf_ray.is_colliding() or not p().lf_ray2.is_colliding():
				angle_correction -= 0.1
				parent.speed_mod = p().stop_at_side
			elif not p().rf_ray.is_colliding() or not p().rf_ray2.is_colliding():
				angle_correction += 0.1
				parent.speed_mod = p().stop_at_side
			else:
				angle_correction = 0.0
				parent.speed_mod = 1.0
				direction = wanted_direction
	elif parent.model.is_taking_action:
		var tmp_dir = (shoot_target - parent.global_position).normalized()
		var vec2 = Vector2(tmp_dir.x, tmp_dir.z)
		self.parent.model.target_rotation = -vec2.angle() + PI/2.0



func update_shoot_target():
	self.shoot_target = self.target
	
