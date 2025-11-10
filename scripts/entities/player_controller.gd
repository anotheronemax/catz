extends Controller
class_name PlayerController

const RAY_LENGTH = 1000.0
var prevent_weapon_change:=false

func process_world(world: Map):
	if self.shoot:
		parent.model.shoot()
		update_shoot_target()

	check_mouse(world)

func check_mouse(world: Map):
	var camera = get_viewport().get_camera_3d() 
	var mouse = get_viewport().get_mouse_position()
	var ray_origin: Vector3 = camera.project_ray_origin(mouse)
	var ray_normal: Vector3 = camera.project_ray_normal(mouse)
	var ray_end: Vector3 = ray_origin + ray_normal * RAY_LENGTH
	
	# Perform the raycast using the physics space state
	var space_state: PhysicsDirectSpaceState3D = world.get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	query.collision_mask = 4
	var result: Dictionary = space_state.intersect_ray(query)
	
	if result:
		target = result.position
		
func _input(event: InputEvent) -> void:
	self.direction = Vector3.ZERO
	var dir2d = Input.get_vector(
		"strife_left", "strife_right",
		"forward", "backward"
	)
	
	self.direction.x = dir2d.x
	self.direction.z = dir2d.y

	#if event.is_action_pressed("jump"):
		##self.direction.y = 4.0
		#self.jumped = true
	
	if event.is_action_pressed("shoot"):
		self.shoot = true
		#var mesh = MeshInstance3D.new()
		#mesh.mesh = SphereMesh.new()
		#get_parent().get_parent().add_child(mesh)
		#mesh.global_position = self.shoot_target
	elif event.is_action_released("shoot"):
		self.shoot = false
		
	self.direction = self.direction.normalized()

	if not prevent_weapon_change and event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			parent.model.next_weapon()		
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			parent.model.next_weapon(-1)
		prevent_weapon_change = true		
		get_tree().create_timer(0.2).timeout.connect(clear_prevent)
		
func clear_prevent():
	prevent_weapon_change = false
		
func update_shoot_target():
	self.shoot_target = self.target
	
