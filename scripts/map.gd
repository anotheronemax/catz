extends Node3D
class_name Map

var game: Game

class ProtoBullet:
	var index: int
	var my_owner: RID
	var instance_rid: RID
	var physics_rid: RID
	#var velocity: Vector3
	var alive: bool = false
	func _init(i_rid: RID, p_rid: RID, own: RID, i: int):
		self.instance_rid = i_rid
		self.physics_rid = p_rid
		#self.velocity = v
		self.index = i
		self.my_owner = own
		alive = true
		
var space_rid : RID
var scenario_rid : RID
var bullet_mesh : Mesh # The mesh resource for the bullet
var bullet_shape : RID # The collision shape resource for the bullet

var pool: Dictionary[String, Array] = {}
var free_bullets: Dictionary[String, Array] = {}
var bullets_data: Dictionary[String, BulletData] = {}

var level := 0
var wave := 0
var complixity := 1.0
var score := 0
var monster_count := 0
var players: Array[Character]

func start():
	game = get_parent()
	space_rid = get_world_3d().space
	scenario_rid = get_world_3d().scenario
	
	bullet_mesh = SphereMesh.new()
	bullet_mesh.radius = 0.1
	bullet_mesh.height = 0.2
	bullet_shape = PhysicsServer3D.sphere_shape_create()
	PhysicsServer3D.shape_set_data(bullet_shape, 0.1)
	
	
	if OS.get_name() ==  "Web":
		for bullet in [
			preload("res://resources/weapons/bullets/big_bullet.tres"),
			preload("res://resources/weapons/bullets/small_bullet.tres"),
			preload("res://resources/weapons/bullets/big_mon_bullet.tres")
		]:
			pool[bullet.resource_path] = []
			free_bullets[bullet.resource_path] = []
			print("Bullet loaded successfully...")
			bullets_data[bullet.resource_path] = bullet
			if bullet.shape is SphereShape3D:
				print("Was shape_rid: ", bullet.shape_rid)
				bullet.shape_rid = PhysicsServer3D.sphere_shape_create()
				PhysicsServer3D.shape_set_data(bullet.shape_rid, bullet.shape.radius)
				
				print("Now shape_rid: ", bullet.shape_rid)
				print("Set radius to ", bullet.shape.radius)
	else:
		
		var path = "res://resources/weapons/bullets/" # Replace with the desired path within res://
		var dir = DirAccess.open(path)

		if dir:
			dir.list_dir_begin()
			var file_name = dir.get_next()
			while file_name != "":
				if not dir.current_is_dir():
					print("Loading: " + file_name)
				var bullet : BulletData = load(dir.get_current_dir() + file_name)
				
				if bullet:
					pool[bullet.resource_path] = []
					free_bullets[bullet.resource_path] = []
					bullets_data[bullet.resource_path] = bullet
					print("Bullet loaded successfully...")
					if bullet.shape is SphereShape3D:
						print("Was shape_rid: ", bullet.shape_rid)
						bullet.shape_rid = PhysicsServer3D.sphere_shape_create()
						PhysicsServer3D.shape_set_data(bullet.shape_rid, bullet.shape.radius)
						
						print("Now shape_rid: ", bullet.shape_rid)
						print("Set radius to ", bullet.shape.radius)
					
				file_name = dir.get_next()
			dir.list_dir_end()
		else:
			print("Could not open directory: " + path)
	
	for c in get_tree().get_nodes_in_group(&"danger_places"):
		c.somebody_dead.connect(dead)
	
	next_level()
	
func next_level():
	game.game_ui.set_wave(wave, level)
	for gate in LData.levels[level].monsters:
		var monster : Monster = LData.levels[level].monsters[gate].instantiate()
		monster.position = $Entrances.get_child(gate).position
		monster.position.y += 0.5
		monster.max_hp *= complixity
		monster.hp *= complixity
		monster.attack *= complixity
		add_child(monster)
		monster_count += 1
		
	level += 1
	if LData.levels.size() <= level:
		level = 0
		wave += 1
		complixity *= 1.5
	
func dead(body):
	if body is Character:
		# end game
		game.gameover()
	elif body is Monster:
		monster_count -= 1 
		score += body.score
		game.game_ui.set_score(score)
		body.queue_free()
		if monster_count <= 0:
			next_level()
	
func request_hit(pos: Vector3, whom: Movable, damage: float):
	Floaty.create_blood_dummy(self, pos)
	whom.take_damage(damage)
	
func request_shot(pos: Transform3D, additional_velocity: Vector3, b_owner: RID, bullet_data: BulletData):
	var velocity = (additional_velocity + pos.basis.z * bullet_data.velocity) * bullet_data.bullet_weight
	if free_bullets[bullet_data.resource_path].is_empty():
		var instance = RenderingServer.instance_create()
		RenderingServer.instance_set_base(instance, bullet_data.mesh)
		RenderingServer.instance_set_scenario(instance, scenario_rid)
		RenderingServer.instance_set_transform(instance, pos)
		var p_instance = PhysicsServer3D.body_create()
		PhysicsServer3D.body_add_shape(p_instance, bullet_data.shape_rid)
		PhysicsServer3D.body_set_enable_continuous_collision_detection(p_instance, true)
		PhysicsServer3D.body_set_param(p_instance, PhysicsServer3D.BODY_PARAM_MASS, bullet_data.bullet_weight)
		PhysicsServer3D.body_add_collision_exception(p_instance, b_owner)
		PhysicsServer3D.body_set_space(p_instance, space_rid)
		PhysicsServer3D.body_set_max_contacts_reported(p_instance, 3)
		PhysicsServer3D.body_set_state(p_instance, PhysicsServer3D.BODY_STATE_TRANSFORM, pos)
		PhysicsServer3D.body_apply_impulse(p_instance, velocity)
		pool[bullet_data.resource_path].append(ProtoBullet.new(instance, p_instance, b_owner, pool[bullet_data.resource_path].size()))
	else:
		var bullet = pool[bullet_data.resource_path][free_bullets[bullet_data.resource_path].pop_back()]
		# Visual
		RenderingServer.instance_set_visible(bullet.instance_rid, true)
		RenderingServer.instance_set_transform(bullet.instance_rid, pos)
		
		PhysicsServer3D.body_set_shape_disabled(bullet.physics_rid, 0, false)		
		PhysicsServer3D.body_set_state(bullet.physics_rid, PhysicsServer3D.BODY_STATE_ANGULAR_VELOCITY, Vector3())
		PhysicsServer3D.body_set_state(bullet.physics_rid, PhysicsServer3D.BODY_STATE_LINEAR_VELOCITY, Vector3())

		PhysicsServer3D.body_set_state(bullet.physics_rid, PhysicsServer3D.BODY_STATE_TRANSFORM, pos)
		PhysicsServer3D.body_apply_impulse(bullet.physics_rid, velocity)

		bullet.alive = true
	
func _physics_process(_delta: float) -> void:
	RenderingServer.global_shader_parameter_set("player_position", players[0].global_position)
	for type in pool:
		for bullet in pool[type]:
			if bullet.alive:			
				var bullet_transform = PhysicsServer3D.body_get_state(bullet.physics_rid, PhysicsServer3D.BODY_STATE_TRANSFORM)
				RenderingServer.instance_set_transform(bullet.instance_rid, bullet_transform)
				var state := PhysicsServer3D.body_get_direct_state(bullet.physics_rid)
				
				for contact_id in state.get_contact_count():
					if state.get_contact_impulse(contact_id).length_squared() >= 0.3:
						var pos = state.get_contact_collider_position(contact_id)
						if state.get_contact_collider_object(contact_id) is Movable:
							var data := bullets_data[type]
							if data.monster and state.get_contact_collider_object(contact_id) is Monster:
								Floaty.create_dummy(self, pos)
								continue
							Floaty.create(self, pos, str(data.damage))
							
							state.get_contact_collider_object(contact_id).take_damage(data.damage)
							
						else:
							Floaty.create_dummy(self, pos)
				if state.get_contact_count() > 0:
					disable_bullet_deffered(bullet, type)

func disable_bullet_deffered(bullet: ProtoBullet, type: String):
	bullet.alive = false
	RenderingServer.instance_set_visible(bullet.instance_rid, false)

	await get_tree().physics_frame
	await get_tree().physics_frame
	await get_tree().physics_frame	
		
	PhysicsServer3D.body_set_shape_disabled(bullet.physics_rid, 0, true)
	free_bullets[type].push_back(bullet.index)

func clean():
	for type in pool:
		for b in pool[type]:
			var bullet = b as ProtoBullet
			RenderingServer.free_rid(bullet.instance_rid)
			PhysicsServer3D.free_rid(bullet.physics_rid)
		pool[type].clear()
		free_bullets[type].clear()
