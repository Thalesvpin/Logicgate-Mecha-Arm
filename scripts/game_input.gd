extends Area2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var input: Label = $"../PanelContainer/Input"

signal new_wire(pin)

var type: String = "output"
var connected_gate: Array
var connected_wires: Array
var is_active: bool = false
var is_tutorial: bool = false

func _ready() -> void:
	is_tutorial = Global.is_tutorial

func _input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton:
		get_viewport().set_input_as_handled()
		if event.button_index == MOUSE_BUTTON_LEFT && event.pressed:
			new_wire.emit(self)

func set_active(value: bool):
	is_active = value
	input.text = str(int(is_active))

func _on_mouse_entered() -> void:
	sprite.scale = Vector2(0.02,0.02)
	if is_tutorial:
		get_parent().get_parent().prevent_click(true)
	else:
		Global.input_manager.prevent_click(true)
	Global.circuit_editor.hovered_pin = self

func _on_mouse_exited() -> void:
	sprite.scale = Vector2(0.007,0.007)
	if is_tutorial:
		get_parent().get_parent().prevent_click(false)
	else:
		Global.input_manager.prevent_click(false)
	Global.circuit_editor.hovered_pin = self
	if Global.circuit_editor.hovered_pin == self:
		Global.circuit_editor.hovered_pin = null

func _on_texture_button_button_up() -> void:
	set_active(!is_active)
