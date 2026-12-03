extends Control
@onready var circuit_editor: PanelContainer = $SubViewportContainer/SubViewport/Control/CircuitEditor
@onready var gate_logic_label: RichTextLabel = $SubViewportContainer/SubViewport/Control/GateLogicPanel/GateLogicLabel
@onready var connection_instruction_label: RichTextLabel = $SubViewportContainer/SubViewport/Control/ObjectivePanel/VBoxContainer/ConnectionInstructionLabel
@onready var wall: Control = $SubViewportContainer/SubViewport/Control/CircuitEditor/Wall
@onready var teeth_h_box_container: HBoxContainer = $SubViewportContainer/SubViewport/Control/CircuitEditor/Wall/MainWallPanel/TeethPanel/TeethHBoxContainer
@onready var finish: PanelContainer = $SubViewportContainer/SubViewport/Control/Finish
@onready var objective_panel: PanelContainer = $SubViewportContainer/SubViewport/Control/ObjectivePanel
@onready var instruction_panel: PanelContainer = $SubViewportContainer/SubViewport/Control/InstructionPanel
@onready var objective_label: RichTextLabel = $SubViewportContainer/SubViewport/Control/ObjectivePanel/ObjectiveLabel
@onready var instruction_extra_center: RichTextLabel = $SubViewportContainer/SubViewport/Control/InstructionPanel/VBoxContainer/InstructionExtraCenter
@onready var main_instruction_label: RichTextLabel = $SubViewportContainer/SubViewport/Control/InstructionPanel/VBoxContainer/HBoxContainer/MainInstructionHolder/MainInstructionLabel
@onready var main_image: TextureRect = $SubViewportContainer/SubViewport/Control/InstructionPanel/VBoxContainer/HBoxContainer/MainInstructionHolder/MainImage
@onready var right_instruction_holder: VBoxContainer = $SubViewportContainer/SubViewport/Control/InstructionPanel/VBoxContainer/HBoxContainer/RightInstructionHolder
@onready var right_instruction_label: RichTextLabel = $SubViewportContainer/SubViewport/Control/InstructionPanel/VBoxContainer/HBoxContainer/RightInstructionHolder/RightInstructionLabel
@onready var right_image: TextureRect = $SubViewportContainer/SubViewport/Control/InstructionPanel/VBoxContainer/HBoxContainer/RightInstructionHolder/RightImage
@onready var preview_btn: Button = $SubViewportContainer/SubViewport/Control/ObjectivePanel/Preview
const AND_GATE = preload("uid://vyyk4mr2crhe")
const NAND_GATE = preload("uid://bvb54vh0q6ukq")
const NOR_GATE = preload("uid://b7xt4eo5rn4tt")
const NOT_GATE = preload("uid://ltgxfgk3ysyf")
const OR_GATE = preload("uid://5kcau6t2fh6b")
const XNOR_GATE = preload("uid://d2v4gydixspon")
const XOR_GATE = preload("uid://b44ep74kw45m4")
const ENEMYSTATUSBAR_FRAME_DEFEAT_PLACEHOLDER = preload("uid://bf7n142bmudlv")

@export var nand_texture: Texture2D
@export var nor_texture: Texture2D
@export var xnor_texture: Texture2D
@export var between_steps_delay: float = 0.8
@export var wall_anim_duration: float = 0.8
var current_step: int = -1
var tween
@export var main_explanation: Dictionary[int, String] = {
	0: 'Vamos começar com o básico! Essa é sua bancada para montar circuitos. Nela, podemos ver a Barra de Inputs à esquerda e a Barra de Outputs à direita.[br]Para submeter um circuito, todos os terminais da Barra de Inputs e da Barra de Outputs devem ter alguma conexão.',
	1: 'Todas as portas loógicas em um circuito precisam de pelo menos 2 entradas e 1 saida conectadas para serem válidas. Quando uma porta lógica fica válida, ela acende.[center][br]Esta é uma porta do tipo AND. Ela entrega saída 1 somente quando todas as suas entradas são 1. Se qualquer entrada for 0, a saída será 0.',
	2: 'Esta é uma porta do tipo OR. Ela entrega saída 1 quando pelo menos uma de suas entradas é 1. Ela só produz 0 quando todas as entradas são 0.',
	3: 'Esta é uma porta do tipo XOR. Ela entrega saída 1 apenas quando somente uma de suas entradas é 1. Se nenhuma ou mais de uma entrada forem 1, a saída será 0.',
	4: 'Esta é uma porta do tipo NOT. Ela possui uma única entrada e simplesmente inverte seu valor. Quando recebe 0, entrega 1 e vice versa. É a porta mais simples e serve para negar um sinal lógico.',
	5: 'Todas as portas presente na bancada precisam ser utilizadas para submeter um circuito. Lembre-se de verificar as Barras de Input e Output e o indicador de validade de cada porta lógica.',
	6: 'Utilizando seus conhecimentos adquiridos até agora, monete o circuito abaixo. Fique livre para reorganizar a posição de todos os elementos como desejar.',
	7: 'Esta é uma porta do tipo NAND. Ela funciona como uma combinação da porta AND e da porta NOT: Ela entrega saída 0 quando todas suas entradas são 1, caso contrário, entrega saída 1.',
	8: 'A porta NOR é uma combinação das portas OR e NOT.',
	
	
	#10: 'Uma porta lógica possui terminais de input (entradas) à esquerda e um terminal de output (saída) à direita.[br]Conecte os terminais da Barra de Inputs (bloco da esquerda) nos inputs da porta lógica e o output no terminal da Barra de Output (bloco da direita) para criar um circuito.',
}
@export var objective_texts: Dictionary[int, String] = {
	#-1: 'Configure o circuito utilizando a porta lógica e todos os inputs.[br]Faça o output resultante ser 1 para prosseguir.',
	0: 'Para conectar os inputs com os outputs, clique e segure em um dos terminais para pega-lo e arraste até o output desejado para criar uma conexão. Conecte todos os inputs e outputs para prosseguir.',
	1: 'Configure o circuito utilizando a porta lógica e todos os inputs.[br]Faça o output resultante ser 1 para prosseguir.',
	2: 'Configure o circuito utilizando a porta lógica e todos os inputs da Barra de Inputs.[br]Faça o output resultante ser 0 para prosseguir.',
	3: 'Faça o output resultante ser 1 para prosseguir.',
	4: 'Faça o output resultante ser 10 para prosseguir.',
	5: 'Faça o output resultante ser 10 para prosseguir.',
	6: 'Faça o output resultante ser 11 para prosseguir.',
	7: 'Faça o output resultante ser 1 para prosseguir.',
	8: 'Faça o output resultante ser 101 para prosseguir.',
}
@export var expected_output_per_step: Array[int] = [-1, 1, 0, 1, 2, 2, 3, 1, 5]
@export var input_terminals_per_step: Array[int] = [2, 2, 2, 2, 1, 3, 4, 2, 4]
@export var output_terminals_per_step: Array[int] = [2, 1, 1, 1, 2, 2, 2, 1, 3]

func _ready() -> void:
	circuit_editor.lock_zoom(true)
	next_step()
	objective_label.text = objective_texts[current_step]

func next_step() -> void:
	right_instruction_holder.hide()
	instruction_extra_center.hide()
	right_image.hide()
	main_image.hide()
	var gate
	current_step += 1
	if current_step == 7:
		main_image.show()
		main_image.texture = nand_texture
	if current_step == 8:
		main_image.show()
		instruction_extra_center.show()
		right_instruction_holder.show()
		main_image.texture = nor_texture
		right_image.texture = xnor_texture
	if current_step >= 9:
		end_gate_tutorial()
		return
	main_instruction_label.text = main_explanation[current_step]
	objective_label.text = objective_texts[current_step]
	if current_step >= 1:
		preview_btn.show()
	else:
		preview_btn.hide()
	
	circuit_editor.clear_sandbox()
	Global.sandbox.set_io_bars(input_terminals_per_step[current_step], output_terminals_per_step[current_step])
	match current_step:
		0:
			pass
		1:
			circuit_editor.gate_layer.add_child(AND_GATE.instantiate())
		2:
			circuit_editor.gate_layer.add_child(OR_GATE.instantiate())
		3:
			circuit_editor.gate_layer.add_child(XOR_GATE.instantiate())
		4:
			circuit_editor.gate_layer.add_child(NOT_GATE.instantiate())
		5:
			gate = OR_GATE.instantiate()
			circuit_editor.gate_layer.add_child(gate)
			gate.position = Vector2(80, 100)
			gate = AND_GATE.instantiate()
			circuit_editor.gate_layer.add_child(gate)
			gate.position = Vector2(-30, -50)
		6:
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
		7:
			circuit_editor.gate_layer.add_child(NAND_GATE.instantiate())
		8:
			gate = NAND_GATE.instantiate()
			circuit_editor.gate_layer.add_child(gate)
			gate.position = Vector2(-50, -80)
			gate = NOR_GATE.instantiate()
			circuit_editor.gate_layer.add_child(gate)
			gate.position = Vector2(160, 70)
			gate = XNOR_GATE.instantiate()
			circuit_editor.gate_layer.add_child(gate)
			gate.position = Vector2(-110, 130)

func previews_step() -> void:
	current_step -= 2
	next_step()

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
	circuit_editor.clear_sandbox()
	finish.show()
	objective_panel.hide()
	instruction_panel.hide()

func _on_generic_button_button_up() -> void:
	if Global.circuit_editor.sandbox.check_submit_requirements():
		if current_step == 0 || circuit_editor.sandbox.game_output_manager.get_output() == expected_output_per_step[current_step]:
			await enable_wall()
			next_step()
			await get_tree().create_timer(between_steps_delay).timeout
			enable_wall(false)

func _on_preview_button_up() -> void:
	await enable_wall()
	previews_step()
	await get_tree().create_timer(between_steps_delay).timeout
	enable_wall(false)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed('G'):
		await enable_wall()
		next_step()
		await get_tree().create_timer(between_steps_delay).timeout
		enable_wall(false)
