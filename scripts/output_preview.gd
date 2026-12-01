extends PanelContainer

@onready var execution_label_1: RichTextLabel = $VBoxContainer/PanelContainer2/VBoxContainer/ExecutionContainer1/PanelContainer/ExecutionLabel1
@onready var execution_label_2: RichTextLabel = $VBoxContainer/PanelContainer2/VBoxContainer/ExecutionContainer2/PanelContainer/ExecutionLabel2
@onready var execution_label_3: RichTextLabel = $VBoxContainer/PanelContainer2/VBoxContainer/ExecutionContainer3/PanelContainer/ExecutionLabel3



var labels: Array
var cursor_offset: Vector2
var last_position: Vector2
var was_pressed := false
func _ready() -> void:
	labels = [execution_label_1, execution_label_2, execution_label_3]
	last_position = position

func _process(delta: float) -> void:
	handle_drag()
	update()

func update() -> void:
	var lines: Array[String] = Global.circuit_editor.sandbox.game_output_manager.precalculate_preview()
	if lines.is_empty():
		for label in labels:
			label.text = "- - - -"
		return
	for i in range(mini(labels.size(), lines.size())):
		labels[i].text = lines[i]

func _get_offset() -> void:
	cursor_offset = get_global_mouse_position() - global_position

func handle_drag() -> void:
	if DragManager.am_i_dragged(self):
		global_position = get_global_mouse_position() - cursor_offset
		var is_pressed = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
		if was_pressed && !is_pressed:
			DragManager.drop_output_preview()
			last_position = position
		was_pressed = is_pressed

func _on_drag_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT && event.pressed:
			DragManager.drag_output_preview(self)
			_get_offset()
