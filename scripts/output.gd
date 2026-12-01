extends Area2D

var sprite: Sprite2D
var collision: CollisionShape2D
var type: String = "output"
var is_active: bool = false
var shorted: bool = false
var connections: Array = []
signal new_wire(pin)

func _ready() -> void:
	for child in get_children():
		if child is Sprite2D:
			sprite = child
		if child is CollisionShape2D:
			collision = child

func _input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT && event.pressed:
			new_wire.emit(self)

func set_active(value: bool) -> void:
	is_active = value

func _on_mouse_entered() -> void:
	sprite.scale = Vector2(0.02,0.02)
	Global.circuit_editor.hovered_pin = self

func _on_mouse_exited() -> void:
	sprite.scale = Vector2(0.007,0.007)
	if Global.circuit_editor.hovered_pin == self:
		Global.circuit_editor.hovered_pin = null
