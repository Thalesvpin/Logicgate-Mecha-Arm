extends PanelContainer

const MAIN_MENU = "uid://gjnsre4vgni8"

func _ready() -> void:
	Global.pause_menu = self

func open() -> void:
	show()

func close() -> void:
	Global.pause_game(false)
	hide()

func copy_seed() -> void:
	DisplayServer.clipboard_set(str(Global._seed))

func _on_continue_btn_button_up() -> void:
	close()

func _on_copy_seed_button_up() -> void:
	copy_seed()

func _on_main_menu_button_up() -> void:
	Global.is_main_menu = true
	Global.is_tutorial = false
	copy_seed() #debug
	get_tree().change_scene_to_file(MAIN_MENU)

func _on_quit_game_button_up() -> void:
	copy_seed() #debug
	get_tree().quit()
