extends Object
class_name Math

static func to_vec2(vec3: Vector3) -> Vector2:
	return Vector2(vec3.x, vec3.z)



static func calc_traectory(weapon: Weapon, base_velocity: Vector3, target: Vector3) -> Transform3D:
	var bullet_speed := weapon.data.bullet.velocity
	return calc_traectory_raw(bullet_speed, weapon.global_transform, base_velocity, target)

static func calc_traectory_raw(
	bullet_speed: float, 
	nozzle: Transform3D, 
	base_velocity: Vector3, 
	target: Vector3
) -> Transform3D:
	var launch_pos = nozzle.origin
	var height = launch_pos.y-0.3
	target.y = 0
	launch_pos.y = 0
	var distance = launch_pos.distance_to(target)

	# correct aprox launch pos	
	launch_pos += base_velocity * distance / bullet_speed

	var target_v_angle = - PI/2 - to_vec2(launch_pos-target).angle()
	var gravity = ProjectSettings.get("physics/3d/default_gravity")
	var angle_needed = -calculate_launch_angle(bullet_speed, distance, -height, gravity)*1.02
	
	var bas = Basis.from_euler(Vector3(angle_needed, target_v_angle, 0))
	var tra = nozzle
	tra.basis = bas
	return tra 
	
static func calculate_launch_angle(initial_velocity: float, distance: float, height: float, gravity=9.8) -> float:
	# Coefficients for the quadratic equation A*tan(theta)^2 + B*tan(theta) + C = 0
	var a = (gravity * distance*distance) / (2 * initial_velocity*initial_velocity)
	var b = -distance
	var c = a + height
	# Calculate the discriminant
	var discriminant = b**2 - 4 * a * c

	if discriminant < 0:
		return deg_to_rad(45.0)
	# Calculate the two possible values for tan(theta)
	var tan_theta_1 = (-b + sqrt(discriminant)) / (2 * a)
	var tan_theta_2 = (-b - sqrt(discriminant)) / (2 * a)
	# Convert the results from radians to degrees
	var angle_1 = atan(tan_theta_1)
	var angle_2 = atan(tan_theta_2)
	# Return the angles
	return min(angle_1, angle_2)
