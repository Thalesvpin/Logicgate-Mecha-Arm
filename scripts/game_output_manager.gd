extends IOBar

@onready var drag_area: Area2D = $DragArea
const GAME_OUTPUT = preload("uid://dpl15hcdqkpwb")

@export var terminals: int = 4
var output: int
var output_nodes: Array[Control]
var connections: Array = []

func ready() -> void:
	Global.output_manager = self
	#output_nodes = [final_output, final_output_2, final_output_3, final_output_4]
	if !Global.is_tutorial:
		set_outputs()

func process() -> void:
	pass

func set_outputs() -> void:
	reset_outputs()
	var terminal
	for i in range(terminals):
		terminal = GAME_OUTPUT.instantiate()
		output_nodes.append(terminal)
		add_child(terminal)
		if !Global.sandbox:
			await owner.ready
		Global.sandbox.new_wire_connect(terminal.area_2d)
	setup()

func reset_outputs() -> void:
	for child in get_children():
		if child is Area2D || child.name == 'Spacer':
			continue
		output_nodes.erase(child)
		remove_child(child)
		child.queue_free()

func get_output() -> Variant:
	var result := 0
	for child in children:
		result = result << 1 | int(child.output)
	return result

func submit(queue_idx: int) -> void:
	await get_tree().create_timer(Global.turn_manager.verify_output_delay).timeout
	output = get_output()
	print('output: ', output)
	Global.change_wires_color(Color('purple'))
	Global.circuit_editor.compare_output(output)
	await get_tree().create_timer(Global.turn_manager.verify_output_duration).timeout
	Global.reset_wires_color()
	EventBus.tick.emit()
	if queue_idx == 2:
		EventBus.turn_ended.emit('player')

func prevent_click(value: bool) -> void:
	drag_area.input_pickable = !value

func check_submit_requirements() -> bool:
	for output in output_nodes:
		if output.connections.size() == 0:
			return false
	return true

func _on_drag_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT && event.pressed:
				DragManager.drag_inputs_outputs(self)
				_get_offset()

func precalculate_output():
	var results := []
	var aux
	var execution_list_size = output_nodes[0].get_child(0).precalculate_output().size()
	for bit in execution_list_size:
		aux = 0
		for out in output_nodes:
			aux = aux << 1 | int(out.get_child(0).precalculate_output()[bit])
		results.append(aux)
	
	return results

func precalculate_preview() -> Array[String]:
	var sequence: Array = Global.circuit_editor.execution_sequence
	var gates: Array = get_parent().gate_layer.get_children()
	for gate in gates:
		if gate.has_method("reset_sim"):
			gate.reset_sim()
	var lines: Array[String] = []
	var settle_limit := maxi(gates.size(), 1) * 8
	for step in sequence.size():
		var dirty: Array = []
		var stable := false
		for _iter in settle_limit:
			var changed := false
			var this_round: Array = []
			for gate in gates:
				if gate.has_method("settle_sim") && gate.settle_sim(step):
					changed = true
					this_round.append(gate)
			if not changed:
				stable = true
				break
			dirty = this_round
		for gate in gates:
			if gate.has_method("mark_sim_short"):
				gate.mark_sim_short(!stable && gate in dirty)
		var digits: Array[String] = []
		for out in output_nodes:
			var pin = out.get_child(0)
			if out.connections.is_empty():
				if digits.size() > 0 && digits[digits.size()-1] == '-':
					digits.append(" ")
				digits.append("-")
			elif pin.is_sim_short():
				digits.append("x")
			else:
				digits.append(str(int(pin.sim_bit(step))))
		lines.append("".join(digits))
	return lines
