extends Node
class_name Game
var loading:  Control
var map: Map 
var game_ui: GameUI
var menu: Menu
var http_request: HTTPRequest
@onready var music : AudioStreamPlayer = $AudioStreamPlayer
var last_result = {}

func _ready() -> void:
	loading = preload("res://scenes/ui/loading.tscn").instantiate()
	game_ui = preload("res://scenes/ui/game_ui.tscn").instantiate()
	menu = preload("res://scenes/ui/menu.tscn").instantiate()
	add_child(loading)
	add_child(game_ui)
	add_child(menu)
	game_ui.hide()
	menu.to_game.connect(reload_map)
	music.play()
	
func reload_map() -> void:
	if map:
		map.queue_free()
	
	map = preload("res://scenes/jam.tscn").instantiate()
	add_child(map)
	game_ui.show()
	game_ui.set_hp(map.players[0].hp)
	game_ui.set_score(0)
	menu.hide()
	loading.hide()
	map.start()
	DisplayServer.cursor_set_custom_image(preload("res://raw/textures/target.png"), DisplayServer.CURSOR_ARROW, Vector2(32,32))
	
	
func gameover():
	DisplayServer.cursor_set_custom_image(null, DisplayServer.CURSOR_ARROW)
	map.process_mode = Node.PROCESS_MODE_DISABLED
	
	game_ui.show_game_over()
	var n = await game_ui.score_submitted
	submit_score(map.score, n)
	map.clean()
	map.queue_free()
	game_ui.hide()
	loading.show()
	await http_request.request_completed
	menu.show()
	menu._on_highscores_pressed()
	
func submit_score(score: int, player_name: String) -> void:
	if not is_instance_valid(http_request):
		http_request = HTTPRequest.new()
		add_child(http_request)
		http_request.request_completed.connect(self.http_request_completed)
	else:
		http_request.cancel_request()
		
	print("Sending scores..")
	var body = JSON.stringify({ "name": player_name, "value": score })
	var error = http_request.request(
		"https://sigillate-unhumanly-numbers.ngrok-free.dev/api/scores", 
		['accept: application/json', 'Content-Type: application/json', 'ngrok-skip-browser-warning: 69420'], 
		HTTPClient.METHOD_POST, 
		body
	)
	if error == OK:
		print("Request sent")
	else:
		print("Err ", error)

func http_request_completed(result: int, _response_code: int, _headers: PackedStringArray, body: PackedByteArray):
	if result != HTTPRequest.RESULT_SUCCESS:
		push_error("Scores can't be sent")
	else:
		last_result = JSON.parse_string(body.get_string_from_utf8())
		print(last_result.rank)
	http_request.cancel_request()
	http_request.queue_free()
