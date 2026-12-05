extends PanelContainer

@onready var name_label: RichTextLabel = $MarginContainer/MarginContainer/VBoxContainer/Header/Name
@onready var consumable: RichTextLabel = $MarginContainer/MarginContainer/VBoxContainer/HBoxContainer2/Consumable
@onready var type: RichTextLabel = $MarginContainer/MarginContainer/VBoxContainer/HBoxContainer2/Type
@onready var context: RichTextLabel = $MarginContainer/MarginContainer/VBoxContainer/HBoxContainer/Context
@onready var power: RichTextLabel = $MarginContainer/MarginContainer/VBoxContainer/HBoxContainer/Power
@onready var description: RichTextLabel = $MarginContainer/MarginContainer/VBoxContainer/VBoxContainer/Description
@onready var description_corrupted: RichTextLabel = $MarginContainer/MarginContainer/VBoxContainer/VBoxContainer/DescriptionCorrupted
@onready var contextual_field: RichTextLabel = $MarginContainer/MarginContainer/VBoxContainer/VBoxContainer/ContextualField
@onready var contextual_field_corrupted: RichTextLabel = $MarginContainer/MarginContainer/VBoxContainer/VBoxContainer/ContextualFieldCorrupted



var _implant: Implant
var rarity_names: Array[String] = ['Comum', 'Raro', 'Ultra Raro', 'Lendário']

func _ready() -> void:
	apply()

func config(implant: Implant) -> void:
	_implant = implant

func apply() -> void:
	name_label.text = _implant.name
	description.text = '\t'+_implant.description
	type.text = 'TECH MOD' if _implant.type == Implant.Type.TECH_MOD else 'BIO HACK'
	context.text = 'Valor de venda: %d' % int(Implant.PRICES[_implant.rarity]*0.4)
	power.text = rarity_names[_implant.rarity]
	if _implant.corrupted:
		description_corrupted.show()
		description_corrupted.text = '\t'+_implant.description_corrupted
	
