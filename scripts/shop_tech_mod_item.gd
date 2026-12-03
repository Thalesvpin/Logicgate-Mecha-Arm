extends PanelContainer

@onready var price_label: RichTextLabel = $MarginContainer/VBoxContainer/HBoxContainer/PriceContainer/MarginContainer/Price
@onready var price_container: PanelContainer = $MarginContainer/VBoxContainer/HBoxContainer/PriceContainer
@onready var buy_btn: Button = $MarginContainer/VBoxContainer/HBoxContainer/BuyBtn
@onready var implant_card: PanelContainer = $MarginContainer/VBoxContainer/ImplantCard
@onready var background: PanelContainer = $Control/Background

const TECHMOD_TEST = preload("uid://3gmr422layic")

var implant: Implant = TECHMOD_TEST
var price: int = 0
var rarity: Global.Rarity

func _ready() -> void:
	set_up()

func _process(delta: float) -> void:
	if Global.run_stats.player_stats[Stats.List.CURRENT_MONEY] < price:
		buy_btn.disable()
	elif Global.implant_manager.active_tech_mods.size() >= 5:
		buy_btn.disable()
	else:
		buy_btn.disable(false)

func set_up() -> void:
	show()
	set_implant()
	get_rarity()
	get_price()

func set_implant() -> void:
	implant_card.resource = implant
	implant_card.load_resource()
	implant_card.disable()
	set_outline_color(price_container)
	set_gradient_color('gradient_texture', Color(LivePalette.RARITY[Global.Rarity.keys()[implant.rarity]]))
	set_gradient_color('outline_gradient_texture', Color(LivePalette.RARITY[Global.Rarity.keys()[implant.rarity]]))

func set_gradient_color(parameter: String, color: Color) -> void:
	var mat = background.material.duplicate() as ShaderMaterial
	var tex = (mat.get_shader_parameter(parameter) as GradientTexture1D).duplicate() as GradientTexture1D
	var gradient := tex.gradient.duplicate() as Gradient
	gradient.colors = PackedColorArray([Color.BLACK, color])
	tex.gradient = gradient
	mat.set_shader_parameter(parameter, tex)
	background.material = mat

func set_outline_color(node: Node) -> void:
	#var style: StyleBoxFlat = node.get_theme_stylebox("panel").duplicate()
	#style.border_color = Color(LivePalette.RARITY[Global.Rarity.keys()[implant.rarity]])
	#node.add_theme_stylebox_override("panel", style)
	pass

func get_price() -> void:
	price = Implant.PRICES[rarity]
	price_label.text = '$%d' % price

func get_rarity() -> void:
	rarity = implant.rarity
	set_outline_color(self)
	set_outline_color(price_container)
	background.material = background.material.duplicate()
	background.material.set_shader_parameter('end_color', Color(LivePalette.RARITY[Global.Rarity.keys()[rarity]]))
	#get_theme_stylebox("panel").border_color = LivePalette.RARITY.BY_NAME[Global.Rarity.keys()[rarity]]
	#price_container.get_theme_stylebox("panel").border_color = LivePalette.RARITY.BY_NAME[Global.Rarity.keys()[rarity]]

func _on_buy_btn_button_up() -> void:
	if Global.implant_manager.active_tech_mods.size() >= 5:
		print('limite de tech mods atingido')
		return
	var curr_money = Global.run_stats.player_stats[Stats.List.CURRENT_MONEY]
	if curr_money >= price:
		var effect = AddMoneyEffect.new()
		effect.amount = -price
		effect.apply()
		#Global.implant_manager.add_tech_mod(implant)
		EventBus.tech_mod_added.emit(implant)
		buy_btn.disabled = true
		hide()
