extends Model
class_name EnemyMeleeModel

@export var anim_tree: AnimationTree
@export var damage_areas: Array[Area3D]
var bodies_in: Dictionary = {}

func _ready() -> void:
	for area in damage_areas:
		area.body_entered.connect(claw_body_entered.bind(area))
		area.body_exited.connect(claw_body_exited.bind(area))
		bodies_in[area] = []
		
func _process(delta: float) -> void:
	self.rotation.y = lerp_angle(self.rotation.y, target_rotation, 10.0 * delta)
	anim_tree.set("parameters/IdleRun/blend_position", direction.length())

func claw_body_entered(body: Node3D, area: Area3D) -> void:
	if body is Character:
		bodies_in[area].push_back(body)

func claw_body_exited(body: Node3D, area: Area3D) -> void:
	if body is Character:
		bodies_in[area].erase(body)

func shoot() -> void:
	if not self.is_taking_action:
		anim_tree["parameters/Shoot/request"] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE
		self.is_taking_action = true
	
