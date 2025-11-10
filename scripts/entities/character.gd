extends Movable
class_name Character

@export_category("Stats")
@export var max_hp := 10.0
@onready var hp := max_hp

@export_category("Rays")
@export var eye_ray: RayCast3D

func m() -> PlayerShootingModel:
	return self.model as PlayerShootingModel

func take_damage(damage: float) -> void:
	super.take_damage(damage)
	self.hp -= damage
	map.game.game_ui.set_hp(max(self.hp, 0))
	if self.hp <= 0:
		map.dead(self)

func _process(_delta: float) -> void:
	super._process(_delta)
	%Arrow.rotation.y = self.model.target_rotation

func _ready() -> void:
	map.players.push_back(self)
	m().action_completed.connect(request_shot)
	
func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	%CamArm.global_position.x = lerpf(%CamArm.global_position.x, global_position.x, 25.0*delta)
	%CamArm.global_position.z = lerpf(%CamArm.global_position.z, global_position.z, 25.0*delta)

func request_shot():
	var tra = m().weapon.nozzle.global_transform
	if eye_ray.is_colliding():
		tra = Math.calc_traectory(m().weapon, self.linear_velocity, eye_ray.get_collision_point())
		
	map.request_shot(tra, self.linear_velocity, self, m().weapon.data.bullet)

	var dir = ((self.global_position - controller.shoot_target) * Vector3(1.0,0.0,1.0)).normalized() +  + Vector3.UP * 0.2
	dir = dir * 5.0 * m().weapon.data.bullet.bullet_weight
	await get_tree().physics_frame
	await get_tree().physics_frame
	apply_central_impulse(dir)
	#%PCam.shake(0.2, 0.10)
