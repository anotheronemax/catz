extends Model
class_name PlayerShootingModel

@export var anim: AnimationPlayer
@export var anim_tree: AnimationTree
@export var weapon: Weapon
var weapons: Array[Weapon]
var weapon_selected := 0
var shoot_mode_tween : Tween

func _ready() -> void:
	weapons = []
	for w in $Skeleton3D/Hand/Handle.get_children():
		weapons.append(w)
	
func next_weapon(dir:= 1):
	weapon_selected = wrapi(weapon_selected + dir, 0, weapons.size())
	for w in $Skeleton3D/Hand/Handle.get_children():
		w.hide()
	weapon = weapons[weapon_selected]
	weapon.show()
	
func attack_anim() -> StringName:
	return weapon.data.weapon_anim

func _process(delta: float) -> void:
	self.rotation.y = lerp_angle(self.rotation.y, target_rotation, 10.0 * delta)
	anim_tree.set("parameters/Run/blend_position", direction)

func shoot() -> void:
	if not is_taking_action:
		is_taking_action = true
		anim_tree.set("parameters/Shot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)

func shoot_done() -> void:
	self.weapon.shoot()
	action_completed.emit()

func ready() -> void:
	is_taking_action = false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("shoot"):
		if shoot_mode_tween:
			shoot_mode_tween.kill()
		shoot_mode_tween = create_tween()
		shoot_mode_tween.tween_method(set_shoot_mode_blend, 0.0, 1.0, 0.2)
	elif event.is_action_released("shoot"):
		if shoot_mode_tween:
			shoot_mode_tween.kill()
		shoot_mode_tween = create_tween()
		shoot_mode_tween.tween_method(set_shoot_mode_blend, 1.0, 0.0, 0.2)

func set_shoot_mode_blend(p: float) -> void:
	anim_tree["parameters/ShootingMode/blend_amount"] = p
