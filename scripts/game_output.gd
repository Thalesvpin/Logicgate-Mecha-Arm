extends Area2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var input: Label = $"../PanelContainer/Input"

signal new_wire(pin)
signal unplug_wire

var type: String = "input"
var connected_gate
var connected_wires: Array
var is_active: bool = false

func _input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton:
		get_viewport().set_input_as_handled()
		if event.button_index == MOUSE_BUTTON_LEFT && event.pressed:
			if connected_gate != null:
				for wire in connected_wires:
					if wire.point_b == self:
						unplug_wire.emit()
			else:
				new_wire.emit(self)

func _process(delta: float) -> void:
	if connected_gate:
		if connected_gate.get("shorted") == true:
			owner.output = false
			input.text = "x"
			return
		owner.output = connected_gate.is_active
		input.text = str(int(connected_gate.is_active))
		return
	owner.output = false
	input.text = '0'
	

func _on_mouse_entered() -> void:
	sprite.scale = Vector2(0.02,0.02)
	if Global.is_tutorial:
		get_parent().get_parent().prevent_click(true)
	else:
		owner.get_parent().prevent_click(true)
	Global.circuit_editor.hovered_pin = self

func _on_mouse_exited() -> void:
	sprite.scale = Vector2(0.007,0.007)
	if Global.is_tutorial:
		get_parent().get_parent().prevent_click(false)
	else:
		owner.get_parent().prevent_click(false)
	if Global.circuit_editor.hovered_pin == self:
		Global.circuit_editor.hovered_pin = null

func get_bit_from_execution_sequence(execution_number: int, bit_idx: int) -> bool:
	var bin = Global.dec_to_bin(execution_number)
	return bool(int(('%04d' % bin).substr(bit_idx,1)))

func precalculate_output():
	if connected_gate == null || connected_gate.owner == null:
		return []
	if connected_gate.owner.owner != null && connected_gate.owner.owner.name.to_lower() == "gameinputmanager":
		var sequence = Global.circuit_editor.execution_sequence
		#print('sequence: ', sequence)
		var sequence_bits = []
		for ex in sequence:
			#sequence_bits.append(get_bit_from_execution_sequence(ex, connected_gate.owner.get_index()))
			var bit_idx = connected_gate.owner.owner.children.find(connected_gate.owner)
			sequence_bits.append(get_bit_from_execution_sequence(ex, bit_idx))
		#print('retornei: ', sequence_bits)
		return sequence_bits
	elif connected_gate.owner.has_method("precalculate_output"):
		return connected_gate.owner.precalculate_output()
	return []

func sim_bit(step: int) -> bool:
	if connected_gate == null or connected_gate.owner == null:
		return false
	var src_root = connected_gate.owner
	var manager = src_root.get_parent() if src_root != null else null
	if manager != null and manager.name.to_lower() == "gameinputmanager":
		var bit_idx = manager.children.find(src_root)
		return get_bit_from_execution_sequence(Global.circuit_editor.execution_sequence[step], bit_idx)
	if src_root != null and src_root.has_method("get_sim_value"):
		return src_root.get_sim_value()
	return connected_gate.is_active

func is_sim_short() -> bool:
	if connected_gate == null or connected_gate.owner == null:
		return false
	return connected_gate.owner.get("sim_shorted") == true
