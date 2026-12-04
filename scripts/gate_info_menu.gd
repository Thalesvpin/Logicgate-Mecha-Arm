extends PanelContainer

@onready var texture_rect: TextureRect = $Background/MarginContainer/VBoxContainer/VBoxContainer/TextureRect
@onready var title_label: RichTextLabel = $Background/MarginContainer/VBoxContainer/Title
@onready var explanation_label: RichTextLabel = $Background/MarginContainer/VBoxContainer/VBoxContainer/Explanation
const LOOK = preload("uid://nik70hvnk4im")

func _ready() -> void:
	Global.gate_info_menu = self

func config(gate: Gates.Type) -> void:
	var title = 'Ajuda da porta ' + Gates.Type.keys()[gate]
	var explanation
	var img
	match gate:
		Gates.Type.AND:
			img = LOOK
			explanation = 'Esta é uma porta do tipo AND. Ela entrega saída 1 somente quando todas as suas entradas são 1. Se qualquer entrada for 0, a saída será 0.'
		Gates.Type.OR:
			img = LOOK
			explanation = 'Esta é uma porta do tipo OR. Ela entrega saída 1 quando pelo menos uma de suas entradas é 1. Ela só produz 0 quando todas as entradas são 0.'
		Gates.Type.NOT:
			img = LOOK
			explanation = 'Esta é uma porta do tipo NOT. Ela possui uma única entrada e simplesmente inverte seu valor. Quando recebe 0, entrega 1 e vice versa. É a porta mais simples e serve para negar um sinal lógico.'
		Gates.Type.NAND:
			img = LOOK
			explanation = 'Esta é uma porta do tipo NAND. Ela funciona como uma combinação da porta AND e da porta NOT: Ela entrega saída 0 quando todas suas entradas são 1, caso contrário, entrega saída 1.'
		Gates.Type.NOR:
			img = LOOK
			explanation = 'A porta NOR é uma combinação das portas OR e NOT.'
		Gates.Type.XOR:
			img = LOOK
			explanation = 'Esta é uma porta do tipo XOR. Ela entrega saída 1 apenas quando somente uma de suas entradas é 1. Se nenhuma ou mais de uma entrada forem 1, a saída será 0.'
		Gates.Type.XNOR:
			img = LOOK
			explanation = 'A porta XNOR é uma combinação das portas XOR e NOT.'
	texture_rect.texture = img
	explanation_label.text = explanation
	title_label.text = title
	show()

func _on_close_btn_button_up() -> void:
	hide()
