extends Control
class_name ScoreLabel

static func create(rank: int, p_name: String, score: int) -> ScoreLabel:
	var label : ScoreLabel = preload("res://scenes/ui/score.tscn").instantiate()
	label.get_child(0).text = str(rank)
	label.get_child(1).text = p_name
	label.get_child(2).text = str(score)
	return label
