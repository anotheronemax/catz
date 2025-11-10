extends Node
class_name LData

class LevelData:
	var monsters: Dictionary[int, PackedScene]
	func _init(m: Dictionary[int, PackedScene]):
		self.monsters = m

static var levels :Array[LevelData]= [
	LevelData.new({
		5: preload("res://scenes/characters/monsters/yellow_and_small.tscn"),
	}),
	LevelData.new({
		0: preload("res://scenes/characters/monsters/yellow_and_small.tscn"),
		4: preload("res://scenes/characters/monsters/yellow_and_small.tscn"),
	}),
	LevelData.new({
		0: preload("res://scenes/characters/monsters/yellow_and_small.tscn"),
		3: preload("res://scenes/characters/monsters/green_and_big.tscn"),
		4: preload("res://scenes/characters/monsters/yellow_and_small.tscn"),
	}),
	LevelData.new({
		0: preload("res://scenes/characters/monsters/green_and_big.tscn"),
		2: preload("res://scenes/characters/monsters/yellow_and_small.tscn"),
		4: preload("res://scenes/characters/monsters/rosa.tscn"),
		5: preload("res://scenes/characters/monsters/green_and_big.tscn"),
		6: preload("res://scenes/characters/monsters/yellow_and_small.tscn"),
	}),
	LevelData.new({
		2: preload("res://scenes/characters/monsters/yellow_and_small.tscn"),
		4: preload("res://scenes/characters/monsters/yellow_and_small.tscn"),
		1: preload("res://scenes/characters/monsters/yellow_and_small.tscn"),
		0: preload("res://scenes/characters/monsters/rosa.tscn"),
		3: preload("res://scenes/characters/monsters/green_and_big.tscn"),
		7: preload("res://scenes/characters/monsters/green_and_big.tscn"),
		6: preload("res://scenes/characters/monsters/green_and_big.tscn")
	}),
	LevelData.new({
		0: preload("res://scenes/characters/monsters/green_and_big.tscn"),
		2: preload("res://scenes/characters/monsters/rosa.tscn"),
		4: preload("res://scenes/characters/monsters/green_and_big.tscn"),
		6: preload("res://scenes/characters/monsters/green_and_big.tscn"),
		1: preload("res://scenes/characters/monsters/yellow_and_small.tscn"),
		3: preload("res://scenes/characters/monsters/rosa.tscn"),
		5: preload("res://scenes/characters/monsters/yellow_and_small.tscn"),
		7: preload("res://scenes/characters/monsters/yellow_and_small.tscn"),
	}),
]
