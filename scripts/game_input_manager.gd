extends IOBar

@onready var drag_area: Area2D = $DragArea

var inputs: Array
@export var terminals: int = 4
const GAME_INPUT = preload("uid://blg1fesb54byg")

func ready() -> void:
	Global.input_manager = self
	#EventBus.submit_circuit.connect(submit)
	EventBus.pulse.connect(submit)
	#inputs = [game_input, game_input_2, game_input_3, game_input_4]
	if !Global.is_tutorial:
		set_inputs()

func process() -> void:
	pass

func set_inputs() -> void:
	reset_inputs()
	var terminal
	for i in range(terminals):
		terminal = GAME_INPUT.instantiate()
		add_child(terminal)
		inputs.append(terminal)
		if !Global.sandbox:
			await owner.ready
		Global.sandbox.new_wire_connect(terminal.area_2d)
	setup()

func reset_inputs() -> void:
	for child in get_children():
		if child is Area2D || child.name == 'Spacer':
			continue
		inputs.erase(child)
		remove_child(child)
		child.queue_free()
	

func submit(queue_idx: int) -> void:
	await get_tree().create_timer(Global.turn_manager.input_bar_value_insertion_delay).timeout
	var value: int = Global.dec_to_bin(Global.circuit_editor.execution_sequence[queue_idx])
	var str = '%04d' % value
	var aux
	
	for child in children:
		child.set_value(false)
	
	for i in children.size():
		#await get_tree().create_timer(0.8).timeout
		aux = int(str[i])
		children[i].set_value(bool(aux))
	
	Global.output_manager.submit(queue_idx)

func prevent_click(value: bool):
	drag_area.input_pickable = !value

func check_submit_requirements() -> bool:
	for input in inputs:
		if input.connections.size() == 0:
			return false
	return true

func _on_drag_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT && event.pressed:
				DragManager.drag_inputs_outputs(self)
				_get_offset()
