extends PanelContainer
class_name Pack

@onready var price_label: RichTextLabel = $MarginContainer/VBoxContainer/PanelContainer2/Price
@onready var title: RichTextLabel = $MarginContainer/VBoxContainer/PanelContainer/Title
@onready var name_label: RichTextLabel = $MarginContainer/VBoxContainer/Name
@onready var background: PanelContainer = $Background
@onready var icon_holder: PanelContainer = $MarginContainer/VBoxContainer/IconHolder
@onready var buy_btn: Button = $MarginContainer/VBoxContainer/BuyBtn
const PACK_BACKGROUND_TEMPLATE = "uid://baptggk6ejtp7"
const PACK_ICON_TEMPLATE = "uid://0ysjvolv0vqk"
@export var packs_price: Dictionary[Type, int]
@export var implants_amount: Dictionary[Type, int]
@export var choices_amount: Dictionary[Type, int]
@export var pack_title: Dictionary[Type, String]
@export var pack_name: Dictionary[Type, String]
@export var pack_name_tooltip: Dictionary[Type, String]
@export var pack_icon: Dictionary[Type, PackedScene]
@export var pack_background: Dictionary[Type, PackedScene]
const PACK_TOOLTIP = preload("uid://bdt2hwoeoc70r")

enum Type {MINI_MIX, BIG_MIX, CORRUPTED_MIX, MINI_TM, BIG_TM, MINI_BH, BIG_BH}

var price: int
var items_amount: int = 3
var _choices_amount: int = 1
var drawn: Array[Implant]
var type: Type
var bg_shader: ShaderMaterial
var pack_info: Dictionary[String, Variant]
var loaded: bool = false

func _ready() -> void:
	loaded = true

func _process(delta: float) -> void:
	if !loaded || !buy_btn:
		return
	if Global.run_stats.player_stats[Stats.List.CURRENT_MONEY] < price:
		buy_btn.disable()
	else:
		buy_btn.disable(false)

func reset_items() -> void:
	drawn.clear()
	for child in background.get_children():
		child.queue_free()
	for child in icon_holder.get_children():
		child.queue_free()

func randomize_pack() -> void:
	reset_items()
	var chance = Global.random.next() % 100
	if chance < 15:
		type = Type.MINI_MIX
	elif chance < 30:
		type = Type.MINI_TM
	elif chance < 45:
		type = Type.MINI_BH
	elif chance < 57:
		type = Type.BIG_MIX
	elif chance < 69:
		type = Type.BIG_TM
	elif chance < 81:
		type = Type.BIG_BH
	else:
		type = Type.CORRUPTED_MIX
	
	price = packs_price[type]
	items_amount = implants_amount[type]
	_choices_amount = choices_amount[type]
	title.text = pack_title[type]
	name_label.text = pack_name[type]
	price_label.text = '$%d' % price
	background.add_child(pack_background[type].instantiate())
	var bg_color_rect = background.get_child(0) as ColorRect
	bg_color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_holder.add_child(pack_icon[type].instantiate())
	pack_info = {
		'title': pack_title[type],
		'name': pack_name[type],
		'price': price,
		'options': items_amount,
		'choices': _choices_amount,
		'type': type
	}
	randomize_options()

func randomize_options() -> void:
	if [Type.MINI_MIX, Type.BIG_MIX].has(type):
		for i in range(items_amount):
			drawn.append(Global.get_random_implant(drawn))
	if [Type.MINI_TM, Type.BIG_TM].has(type):
		for i in range(items_amount):
			drawn.append(Global.get_random_implant(drawn, Implant.Type.TECH_MOD))
	if [Type.MINI_BH, Type.BIG_BH].has(type):
		for i in range(items_amount):
			drawn.append(Global.get_random_implant(drawn, Implant.Type.BIO_HACK))
	if [Type.CORRUPTED_MIX].has(type):
		for i in range(items_amount):
			drawn.append(Global.get_random_corrupted_implant(drawn))

func _make_custom_tooltip(for_text: String) -> Object:
	var _tooltip = PACK_TOOLTIP.instantiate()
	_tooltip.config(pack_info)
	return _tooltip

func _on_buy_btn_button_up() -> void:
	if Global.run_stats.player_stats[Stats.List.CURRENT_MONEY] >= price:
		var effect = AddMoneyEffect.new()
		effect.amount = -price
		effect.apply()
		owner.chose_pack(self)
