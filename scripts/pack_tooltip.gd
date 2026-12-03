extends PanelContainer

@onready var name_label: RichTextLabel = $MarginContainer/MarginContainer/VBoxContainer/HBoxContainer/Name
@onready var price: RichTextLabel = $MarginContainer/MarginContainer/VBoxContainer/HBoxContainer/Price
@onready var options: RichTextLabel = $MarginContainer/MarginContainer/VBoxContainer/Options
@onready var choices: RichTextLabel = $MarginContainer/MarginContainer/VBoxContainer/Choices
@onready var content: RichTextLabel = $MarginContainer/MarginContainer/VBoxContainer/Content
@onready var extra_tags: RichTextLabel = $MarginContainer/MarginContainer/VBoxContainer/ExtraTags



var pack: Dictionary[String, Variant]
var type: Pack.Type
var title: String

func _ready() -> void:
	apply()

func config(_pack: Dictionary[String, Variant]) -> void:
	pack = _pack

func apply() -> void:
	name_label.text = pack['name']
	price.text = '$%d' % pack['price']
	options.text = 'Opções: %d' % pack['options']
	choices.text = 'Escolhas: %d' % pack['choices']
	type = pack['type']
	title = pack['title']
	extra_tags.text = 'CORROMPIDO' if type == Pack.Type.CORRUPTED_MIX else ''
	
	var text = ''
	if type == Pack.Type.MINI_MIX || type == Pack.Type.BIG_MIX:
		text = 'TECH MODS, BIO HACKS'
	elif type == Pack.Type.MINI_TM || type == Pack.Type.BIG_TM:
		text = 'TECH MODS'
	elif type == Pack.Type.MINI_BH || type == Pack.Type.BIG_BH:
		text = 'BIO HACKS'
	elif type == Pack.Type.CORRUPTED_MIX:
		text = 'TECH MODS, BIO HACKS, CORROMPIDOS'
	content.text = text
