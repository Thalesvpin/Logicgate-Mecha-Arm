extends Control
@onready var circuit_editor: PanelContainer = $SubViewportContainer/SubViewport/Control/CircuitEditor
@onready var gate_logic_label: RichTextLabel = $SubViewportContainer/SubViewport/Control/GateLogicPanel/GateLogicLabel
@onready var objective_label: RichTextLabel = $SubViewportContainer/SubViewport/Control/ObjectivePanel/VBoxContainer/ObjectiveLabel
@onready var connection_instruction_label: RichTextLabel = $SubViewportContainer/SubViewport/Control/ObjectivePanel/VBoxContainer/ConnectionInstructionLabel
@onready var wall: Control = $SubViewportContainer/SubViewport/Control/CircuitEditor/Wall
@onready var teeth_h_box_container: HBoxContainer = $SubViewportContainer/SubViewport/Control/CircuitEditor/Wall/MainWallPanel/TeethPanel/TeethHBoxContainer
@onready var finish: PanelContainer = $SubViewportContainer/SubViewport/Control/Finish
@onready var objective_panel: PanelContainer = $SubViewportContainer/SubViewport/Control/ObjectivePanel
@onready var gate_logic_panel: PanelContainer = $SubViewportContainer/SubViewport/Control/GateLogicPanel

const AND_GATE = preload("uid://vyyk4mr2crhe")
const NAND_GATE = preload("uid://bvb54vh0q6ukq")
const NOR_GATE = preload("uid://b7xt4eo5rn4tt")
const NOT_GATE = preload("uid://ltgxfgk3ysyf")
const OR_GATE = preload("uid://5kcau6t2fh6b")
const XNOR_GATE = preload("uid://d2v4gydixspon")
const XOR_GATE = preload("uid://b44ep74kw45m4")

@export var wall_anim_duration: float = 0.8
var current_step: int = -1
var tween
@export var top_explanation: Dictionary[int, String] = {
	0: 'Vamos começar com o básico! Essa é sua bancada para montar circuitos. Nela, podemos ver a Barra de Inputs à esquerda e a Barra de Outputs à direita.[br]',
	1: 'Uma porta lógica possui terminais de input (entradas) à esquerda e um terminal de output (saída) à direita.[br]Conecte os terminais da Barra de Inputs (bloco da esquerda) nos inputs da porta lógica e o output no terminal da Barra de Output (bloco da direita) para criar um circuito.',
	2: '',
	3: '',
	4: '',
	5: '',
	6: '',
	7: '',
}
@export var objective_texts: Dictionary[int, String] = {
	0: 'Configure o circuito utilizando a porta lógica e todos os inputs.[br]Faça o output resultante ser 1 para prosseguir.',
	1: 'Faça o output ser 0 para seguir',
	2: 'Faça o output ser 1 para seguir',
	3: 'Faça o output ser 10 para seguir',
	4: 'Faça o output ser 10 para seguir',
	5: 'Faça o output ser 11 para seguir',
	6: 'Faça o output ser 1 para seguir',
	7: 'Faça o output ser 101 para seguir',
	-1: 'Concecte os terminais para seguir',
}
@export var bottom_explanation: Dictionary[int, String] = {
	0: 'Esta é uma porta do tipo AND. Ela entrega saída 1 somente quando todas as suas entradas são 1. Se qualquer entrada for 0, a saída será 0.',
	1: 'Esta é uma porta do tipo OR. Ela entrega saída 1 quando pelo menos uma de suas entradas é 1. Ela só produz 0 quando todas as entradas são 0.',
	2: 'Esta é uma porta do tipo XOR. Ela entrega saída 1 apenas quando somente uma de suas entradas é 1. Se nenhuma ou mais de uma entrada forem 1, a saída será 0',
	3: 'Esta é uma porta do tipo NOT. Ela possui uma única entrada e simplesmente inverte seu valor: Ela entrega saída 1 É a porta mais simples e serve para negar um sinal lógico.',
	4: '',
	5: '',
	6: '',
	7: '',
}

@export var expected_output_per_step: Array[int] = [1, 0, 1, 2, 2, 3, 1, 5]
@export var input_terminals_per_step: Array[int] = [2, 2, 2, 1, 3, 4, 2, 4]
@export var output_terminals_per_step: Array[int] = [1, 1, 1, 2, 2, 2, 1, 3]

func _ready() -> void:
	circuit_editor.lock_zoom(true)
	next_step()
	gate_logic_label.text = bottom_explanation[current_step]
	objective_label.text = objective_texts[current_step]
	pass

func next_step() -> void:
	var gate
	current_step += 1
	if current_step >= 8:
		end_gate_tutorial()
		return
	gate_logic_label.text = bottom_explanation[current_step]
	objective_label.text = objective_texts[current_step]
	circuit_editor.clear_sandbox()
	Global.sandbox.set_io_bars(input_terminals_per_step[current_step], output_terminals_per_step[current_step])
	match current_step:
		0:
			circuit_editor.gate_layer.add_child(AND_GATE.instantiate())
		1:
			circuit_editor.gate_layer.add_child(OR_GATE.instantiate())
		2:
			circuit_editor.gate_layer.add_child(XOR_GATE.instantiate())
		3:
			circuit_editor.gate_layer.add_child(NOT_GATE.instantiate())
		4:
			gate = OR_GATE.instantiate()
			circuit_editor.gate_layer.add_child(gate)
			gate.position = Vector2(80, 100)
			gate = AND_GATE.instantiate()
			circuit_editor.gate_layer.add_child(gate)
			gate.position = Vector2(-30, -50)
		5:
			gate = OR_GATE.instantiate()
			circuit_editor.gate_layer.add_child(gate)
			gate.position = Vector2(80, 100)
			gate = AND_GATE.instantiate()
			circuit_editor.gate_layer.add_child(gate)
			gate.position = Vector2(-100, -50)
			gate = XOR_GATE.instantiate()
			circuit_editor.gate_layer.add_child(gate)
			gate.position = Vector2(-170, 130)
			gate = NOT_GATE.instantiate()
			circuit_editor.gate_layer.add_child(gate)
			gate.position = Vector2(110, -30)
		6:
			circuit_editor.gate_layer.add_child(NAND_GATE.instantiate())
		7:
			gate = NAND_GATE.instantiate()
			circuit_editor.gate_layer.add_child(gate)
			gate.position = Vector2(-50, -80)
			gate = NOR_GATE.instantiate()
			circuit_editor.gate_layer.add_child(gate)
			gate.position = Vector2(160, 70)
			gate = XNOR_GATE.instantiate()
			circuit_editor.gate_layer.add_child(gate)
			gate.position = Vector2(-110, 130)

func enable_wall(value: bool = true):
	var target
	if value:
		target = 0
	else:
		target = wall.get_viewport_rect().size.y + teeth_h_box_container.size.y
	tween = create_tween()
	tween.tween_property(wall, 'offset_transform_position:y', target, wall_anim_duration)
	await tween.finished

func end_gate_tutorial() -> void:
	finish.show()
	objective_panel.hide()
	gate_logic_panel.hide()

func _on_generic_button_button_up() -> void:
	if Global.circuit_editor.sandbox.check_submit_requirements():
		if circuit_editor.sandbox.game_output_manager.get_output() == expected_output_per_step[current_step]:
			await enable_wall()
			next_step()
			await get_tree().create_timer(1).timeout
			enable_wall(false)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed('G'):
		await enable_wall()
		next_step()
		await get_tree().create_timer(1).timeout
		enable_wall(false)
