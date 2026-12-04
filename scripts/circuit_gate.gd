extends Area2D

@export var type: Gates.Type
const gate_scene := preload("uid://vyyk4mr2crhe")
@onready var v_box_container: VBoxContainer = $VBoxContainer
@onready var output: Area2D = $Output
const RADIAL_MENU = preload("uid://iopwhmejcr8b")
##Not ideal, but circuit_gate can only be created as a Sandbox's grandchild
@onready var sandbox: Node2D = $"./../.."
@onready var outline_sprite: Sprite2D = $Outline
@onready var fill_sprite: Sprite2D = $Fill
const INPUT_TERMINAL = preload("uid://dp56i4t15i1de")
@export var input_terminals: int = 4

##Stores the last dropped position inside sandbox
var last_position: Vector2
##Inputs and output array
var connectors: Array[Node2D]
##Gate's internal input nodes
var input_nodes: Array[Node2D]
##Signals beign inputed in top-down order
var input_values: Array[bool]
var connected_wires: Array
var was_pressed: bool = false
var cursor_offset: Vector2
var original_scale: Vector2 = Vector2.ZERO
var gate_hover: bool = false
var terminal_hover: bool = false
var hint_labels: Array[RichTextLabel]
var loop_cache: Array[bool] = []
var sim_value: bool = false
var sim_shorted: bool = false
var live_value: bool = false
var new_wire_connected: bool = false

func _ready() -> void:
	add_terminals()
	EventBus.gate_added_to_sandbox.emit(type)
	EventBus.toggle_hint_name.connect(toggle_hint)
	set_hint_labels()
	toggle_hint(Global.show_hint)

func _process(delta):
	handle_drag()
	if check_submit_requirements():
		outline_sprite.hide() 
		fill_sprite.show()
	else:
		outline_sprite.show() 
		fill_sprite.hide()
	
	#if terminal_hover:
		#Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
	#elif gate_hover:
		#Input.set_default_cursor_shape(Input.CURSOR_DRAG)
	#else:
		#Input.set_default_cursor_shape(Input.CURSOR_ARROW)

func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT && event.pressed :
			if is_topmost_gate_at(get_global_mouse_position()):
				get_viewport().set_input_as_handled()
				cursor_offset = get_global_mouse_position() - global_position
				DragManager.drag_gate(self)
				DragManager.original_node.global_position = get_tree().current_scene.get_global_mouse_position() - cursor_offset
	
	if event.is_pressed() and event.button_index == MOUSE_BUTTON_RIGHT:
		open_radial_menu()

func _enter_tree() -> void:
	call_deferred("hook_new_wires")

func hook_new_wires() -> void:
	if new_wire_connected || connectors.is_empty():
		return
	if get_parent() == null || get_parent().name != "GateLayer":
		return
	for connector in connectors:
		if !connector.new_wire.is_connected(sandbox.trace_line):
			connector.new_wire.connect(sandbox.trace_line)
	new_wire_connected = true

func toggle_hint(value: bool = false) -> void:
	for label in hint_labels:
		label.visible = value

func set_hint_labels() -> void:
	for child in outline_sprite.get_children():
		if child is RichTextLabel:
			hint_labels.append(child)
	for child in fill_sprite.get_children():
		if child is RichTextLabel:
			hint_labels.append(child)

func open_radial_menu() -> void:
	var radial_menu = RADIAL_MENU.instantiate()
	radial_menu.set_items(Global.gate_options if !Global.is_tutorial else Global.gate_tutorial_options)
	radial_menu.set_center_ring_text(Gates.Type.keys()[type])
	radial_menu.item_selected.connect(handle_radial_menu_selection)
	get_tree().current_scene.add_child(radial_menu)
	var m = get_tree().current_scene.get_global_mouse_position()
	radial_menu.open_menu(m)
	get_viewport().set_input_as_handled()

##Leave value empty to reset the scale to it's default
func scale_gate(value: Vector2 = Vector2.ZERO):
	if original_scale == Vector2.ZERO:
		original_scale = scale
		scale *= value
	elif value != Vector2.ZERO:
		scale = original_scale * value
	else:
		scale = original_scale
		original_scale = Vector2.ZERO

func handle_drag() -> void:
	if DragManager.am_i_dragged(self):
		DragManager.original_node.global_position = get_tree().current_scene.get_global_mouse_position() - cursor_offset
		var is_pressed = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
		if was_pressed && !is_pressed:
			DragManager.drop_gate(sandbox.cursor_in)
		was_pressed = is_pressed

func is_topmost_gate_at(point: Vector2) -> bool:
	var params := PhysicsPointQueryParameters2D.new()
	params.position = point
	params.collide_with_areas = true
	params.collide_with_bodies = false
	var hits := get_world_2d().direct_space_state.intersect_point(params)
	var top_gate: Area2D = null
	var top_rank := -1
	for hit in hits:
		var area := hit.collider as Area2D
		if area == null || area == Global.circuit_editor.circuit_camera.area_2d:
			continue
		var rank := draw_rank(area)
		if rank > top_rank:
			top_rank = rank
			top_gate = area
	return top_gate == self

func draw_rank(node: Node2D) -> int:
	var parent := node.get_parent()
	var sibling_idx := parent.get_children().find(node) if parent else 0
	return node.z_index * 100000 + sibling_idx

func add_terminals() -> void:
	var terminal
	for i in range(input_terminals):
		terminal = INPUT_TERMINAL.instantiate()
		v_box_container.add_child(terminal)
		connectors.append(terminal.get_child(0))
		if type == Gates.Type.NOT:
			break
	input_nodes = connectors.duplicate()
	connectors.append(output)

#func map_terminals():
	#for child in v_box_container.get_children():
		#if child.name == "Spacing":
			#continue
		#connectors.append(child.get_child(0))
	#input_nodes = connectors.duplicate()
	#connectors.append(output)

func get_bit_from_execution_sequence(execution_number: int, bit_idx: int) -> bool:
	var bin = Global.dec_to_bin(execution_number)
	return bool(int(('%04d' % bin).substr(bit_idx, 1)))

func precalculate_output(stack: Array = []) -> Array[bool]:
	if stack.is_empty():
		stack = []
	if self in stack:
		if loop_cache.is_empty():
			return idle_sequence()
		return loop_cache.duplicate()
	stack.append(self)
	var inputs: Array = []
	for inp in input_nodes:
		if inp.connected_gate != null:
			if inp.connected_gate.owner.owner && inp.connected_gate.owner.owner.name.to_lower() == "gameinputmanager":
				var sequence = Global.circuit_editor.execution_sequence
				var bit_idx = inp.connected_gate.owner.owner.children.find(inp.connected_gate.owner)
				var sequence_bits: Array[bool] = []
				for ex in sequence:
					sequence_bits.append(get_bit_from_execution_sequence(ex, bit_idx))
				inputs.append(sequence_bits)
			else:
				inputs.append(inp.connected_gate.owner.precalculate_output(stack))
	stack.erase(self)
	if inputs.is_empty():
		var idle := idle_sequence()
		loop_cache = idle.duplicate()
		return idle
	var result: Array[bool] = []
	for bit in inputs[0].size():
		var parcial_result: Array = []
		for i in inputs:
			parcial_result.append(i[bit])
		result.append(apply_gate_logic(parcial_result))
	loop_cache = result.duplicate()
	return result

func idle_sequence() -> Array[bool]:
	var result: Array[bool] = []
	result.resize(Global.circuit_editor.execution_sequence.size())
	result.fill(false)
	return result

func reset_sim() -> void:
	sim_value = false
	sim_shorted = false

func get_sim_value() -> bool:
	return sim_value

func mark_sim_short(value: bool) -> void:
	sim_shorted = value

func sync_live() -> void:
	live_value = output.is_active

func get_live_value() -> bool:
	return live_value

func step_live() -> bool:
	var next := _eval_live()
	var changed := next != live_value
	live_value = next
	return changed

func apply_live(shorted: bool) -> void:
	output.shorted = shorted
	if not shorted:
		output.set_active(live_value)

func _eval_live() -> bool:
	var values: Array = []
	for inp in input_nodes:
		if inp.connected_gate == null:
			continue
		var src: Node = inp.connected_gate
		if src.owner != null and src.owner.has_method("get_live_value"):
			values.append(src.owner.get_live_value())
		else:
			values.append(src.is_active)
	return apply_gate_logic(values)

func settle_sim(step: int) -> bool:
	var next := _eval_sim(step)
	var changed := next != sim_value
	sim_value = next
	return changed

func _eval_sim(step: int) -> bool:
	var values: Array = []
	var sequence: Array = Global.circuit_editor.execution_sequence
	for inp in input_nodes:
		if inp.connected_gate == null:
			continue
		var src: Node = inp.connected_gate
		var src_root := src.owner
		var manager := src_root.get_parent() if src_root != null else null
		if manager != null && manager.name.to_lower() == "gameinputmanager":
			var bit_idx = manager.children.find(src_root)
			values.append(get_bit_from_execution_sequence(sequence[step], bit_idx))
		elif src_root != null && src_root.has_method("get_sim_value"):
			values.append(src_root.get_sim_value())
		else:
			values.append(src.is_active)
	return apply_gate_logic(values)

func calculate_output() -> bool:
	input_values = []
	for inp in input_nodes:
		if inp.connected_gate != null:
			input_values.append(inp.connected_gate.is_active)
	return apply_gate_logic(input_values)

func apply_gate_logic(_input_values: Array) -> bool:
	match type:
		Gates.Type.AND:
			if !_input_values:
				return false
			for i in _input_values:
				if !i:
					return false
			return true
		Gates.Type.OR:
			for i in _input_values:
				if i:
					return true
			return false
		Gates.Type.NOT:
			if !_input_values:
				return true
			return !_input_values[0]
		Gates.Type.NAND:
			if !_input_values:
				return true
			for i in _input_values:
				if !i:
					return true
			return false
		Gates.Type.NOR:
			for i in _input_values:
				if i:
					return false
			return true
		Gates.Type.XOR:
			var count = 0
			for i in _input_values:
				if i:
					count += 1
			
			if count > 1 || count == 0:
				return false
			return true
		Gates.Type.XNOR:
			var count = 0
			for i in _input_values:
				if i:
					count += 1
			
			if count == 1:
				return false
			return true
	
	return false

func disconnect_wires() -> void:
	while connected_wires.size() != 0:
		connected_wires[0].self_delete()

func delete_gate() -> void:
	disconnect_wires()
	EventBus.gate_removed_from_sandbox.emit(type)
	queue_free()

func handle_radial_menu_selection(id: String, position: Vector2):
	match id:
		'idx_0':	#Clear wiring
			disconnect_wires()
		'idx_1':	#Info/Help
			Global.gate_info_menu.config(type)
		'idx_2':	#Sell gate
			delete_gate()
		'idx_3':	#Cancel
			pass

func disconnect_wire(wire: Node2D):
	connected_wires.erase(wire)

func check_submit_requirements() -> bool:
	var sum = 0
	for input in input_nodes:
		if input.connected_gate != null:
			sum += 1
	if output.connections.size() == 0:
		return false
	if type == Gates.Type.NOT:
		return sum == 1
	else:
		return sum >= 2
