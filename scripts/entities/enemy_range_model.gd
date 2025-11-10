extends Model
class_name EnemyRangeModel

@export var bullet: BulletData
@export var anim_tree: AnimationTree
var bodies_in: Dictionary = {}

func nozzle() -> Transform3D:
	return %Nozzle.global_transform
		
func _process(delta: float) -> void:
	self.rotation.y = lerp_angle(self.rotation.y, target_rotation, 10.0 * delta)
	anim_tree.set("parameters/IdleRun/blend_position", direction.length())

func shoot() -> void:
	if not self.is_taking_action:
		anim_tree["parameters/Shoot/request"] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE
		self.is_taking_action = true
		$AudioStreamPlayer3D.play(0.0)
