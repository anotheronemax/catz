extends Control
class_name GameUI

signal score_submitted(n)

func set_score(i: int) -> void:
	$Score.text = str(i)
	
func set_hp(hp: float):
	for n in $Hearts.get_child_count():
		$Hearts.get_child(n).visible = n < ceil(hp)
		
func show_game_over():
	$Gameover.show()
	
func set_wave(major: int, menor: int):
	$Wave.text = "Wave %d.%d" % [major, menor]
	$AnimationPlayer.play("NewWave")
	
func _on_submit_pressed() -> void:
	$Gameover.hide()
	var n = %Name.text if not %Name.text.is_empty() else "Dr. Cat"
	score_submitted.emit(n)
