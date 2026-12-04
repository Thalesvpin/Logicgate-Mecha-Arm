extends Control

@onready var seed_container: HBoxContainer = $SubViewportContainer/SubViewport/VBoxContainer/SeedContainer
@onready var line_edit: LineEdit = $SubViewportContainer/SubViewport/VBoxContainer/SeedContainer/LineEdit

#const GAME_BOARD = preload("uid://btv7b87fvwj4y")

const TUTORIAL = "uid://ebj85qn4ud0i"


const GAME_BOARD2 = "uid://btv7b87fvwj4y"

func _ready() -> void:
	ResourceLoader.load_threaded_request(GAME_BOARD2)
	pass

func _on_button_pressed() -> void:
	#get_tree().change_scene_to_packed(GAME_BOARD)
	var game: PackedScene = ResourceLoader.load_threaded_get(GAME_BOARD2)
	Global.is_main_menu = false
	if Global._seed == 0:
		Global._seed = randi()
		Global.random.set_seed(Global._seed)
	get_tree().change_scene_to_packed(game)

func _on_add_seed_pressed() -> void:
	seed_container.show()

func _on_submit_seed_pressed() -> void:
	if line_edit.text != '':
		if is_only_numbers(line_edit.text):
			Global._seed = int(line_edit.text)
		else:
			Global._seed = line_edit.text.sha256_text().hex_to_int()
		Global.random.set_seed(Global._seed)
	seed_container.hide()

func is_only_numbers(text: String) -> bool:
	var regex = RegEx.new()
	regex.compile(r"^\d+$")
	return regex.search(text) != null

func _on_tutorial_button_up() -> void:
	Global.is_tutorial = true
	Global.is_main_menu = false
	get_tree().change_scene_to_file(TUTORIAL)

func _on_tutorial_combat_button_up() -> void:
	pass # Replace with function body.

func _on_quit_game_button_up() -> void:
	get_tree().quit()
