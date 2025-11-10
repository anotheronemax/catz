extends Control
class_name Menu

signal to_game

var http_request : HTTPRequest
var page = 0
const per_page = 10

func _ready() -> void:
	$Menu.show()
	$Scores.hide()

func _on_to_menu_pressed() -> void:
	$Menu.show()
	$Scores.hide()

func _on_start_pressed() -> void:
	to_game.emit()

func _on_highscores_pressed() -> void:
	$Menu.hide()
	$Scores.show()
	page = 0
	get_score(per_page, page)


func _on_about_pressed() -> void:
	pass # Replace with function body.

func get_score(limit: int, skip: int) -> void:	
	if not http_request:
		http_request = HTTPRequest.new()
		add_child(http_request)
		http_request.request_completed.connect(self.http_request_completed)

	http_request.cancel_request()
	
	var error = http_request.request(
		"https://sigillate-unhumanly-numbers.ngrok-free.dev/api/scores?limit=%d&skip=%d" % [limit, skip], 
		['accept: application/json', 'ngrok-skip-browser-warning: 69420'],
		HTTPClient.METHOD_GET,
	)
	if error != OK:
		push_error("An error occurred in the HTTP request. " )
		print("Error ", error)
	else:
		print("Request sent")
		
func http_request_completed(result: int, _response_code: int, _headers: PackedStringArray, body: PackedByteArray):
	if result != HTTPRequest.RESULT_SUCCESS:
		push_error("Scores can't be sent")

	print("Request complete")
		
	var json = JSON.new();
	var err = json.parse(body.get_string_from_utf8())
	if err == OK:
		if json.data.size() == 0:
			page -= 1
			%Page.text = "Page %d" % page
			return
		for c in %Scores.get_children():
			c.queue_free()
		for score in json.data:
			var label = ScoreLabel.create(score.rank, score.name, score.value)
			%Scores.add_child(label)
	else:
		print("Error ", err)
		print(body.get_string_from_utf8())
		push_error("Can't parse json")
func _on_prev_pressed() -> void:
	page -= 1
	if page < 0: page = 0
	get_score(per_page, per_page*page)
	%Page.text = "Page %d" % page
	
func _on_next_pressed() -> void:
	page += 1
	if page < 0: page = 0
	get_score(per_page, per_page*page)
	%Page.text = "Page %d" % page
