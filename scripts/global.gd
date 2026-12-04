extends Node

const TCC_ICON_RARITY_COMMON = preload("uid://kub74t2rwwrn")
const TCC_ICON_RARITY_CORRUPTED = preload("uid://cmge5yrejrvvy")
const TCC_ICON_RARITY_LEGENDARY = preload("uid://44dmfdhgq5e8")
const TCC_ICON_RARITY_RARE = preload("uid://bi0undpkibnf1")
const TCC_ICON_RARITY_ULTRA_RARE = preload("uid://qy32kqp5gywt")



#radial menu textures
const SELL = preload("uid://dvxmvtj7hrqrw")
const CLEAR_CONNECTIONS = preload("uid://jjqybhx6ejot")
const INFO = preload("uid://3dcqftonh2pd")
const CANCEL = preload("uid://dmewb6qo64t7g")

#region SELF ASSIGNED VARIABLES
var game_board
var circuit_editor
var sandbox
var gates_selector
var input_manager
var output_manager
var combat_screen
var run_stats
var player_stats_bar
var heavy_attack_panel
var implant_manager
var tech_mods_container
var bio_hacks_container
var combat_money_panel
var shop_money_panel
var turn_manager
var shop
var actions_panel_sandbox
var telemetry_bar
var pause_menu: PanelContainer
var gate_info_menu
#endregion

#control variables
var sell_gate: bool = false
var _seed: int = 0
var random = PcgRandom.new()
var execution_sequence: Array[int]
enum Rarity {COMMON, RARE, ULTRA_RARE, LEGENDARY}
var commom_rarity: int = 40
var rare_rarity: int = 30
var ultra_rare_rarity: int = 20
var legendary_rarity: int = 10
var action_duration: float = 1.0
var is_tutorial: bool = false
var is_main_menu: bool = true
var show_hint: bool = false
var can_submit: bool = false
#signal _null

#region IMPLANT LISTS
var all_commom_corrupted: Array[Implant] = []
var all_rare_corrupted: Array[Implant] = []
var all_ultra_rare_corrupted: Array[Implant] = []
var all_legendary_corrupted: Array[Implant] = []
var all_commom: Array[Implant] = []
var all_rare: Array[Implant] = []
var all_ultra_rare: Array[Implant] = []
var all_legendary: Array[Implant] = []
var tm_commom: Array[Implant] = []
var tm_rare: Array[Implant] = []
var tm_ultra_rare: Array[Implant] = []
var tm_legendary: Array[Implant] = []
var bh_commom: Array[Implant] = []
var bh_rare: Array[Implant] = []
var bh_ultra_rare: Array[Implant] = []
var bh_legendary: Array[Implant] = []
#endregion
#region ENEMY LISTS
var boss_enemies: Array[EnemyConfig]
var minion_enemies: Array[EnemyConfig]
var weak_enemies: Array[EnemyConfig]
var medium_enemies: Array[EnemyConfig]
var strong_enemies: Array[EnemyConfig]
#endregion

#radial menu presets
#display order: ↑ → ↓ ←
var gate_options = [
	{
		'texture': INFO, 
		'title': 'Informações', 
		'id': 'idx_1'
	},
	{
		'texture': CLEAR_CONNECTIONS, 
		'title': 'Limpar Conexões', 
		'id': 'idx_0'
	},
	{
		'texture': CANCEL, 
		'title': 'Cancelar', 
		'id': 'idx_3'
	},
	{
		'texture': SELL, 
		'title': 'Vender porta', 
		'id': 'idx_2'
	},
]
var gate_tutorial_options = [
	{
		'texture': CLEAR_CONNECTIONS, 
		'title': 'Limpar Conexões', 
		'id': 'idx_0'
	},
	{
		'texture': CANCEL, 
		'title': 'Cancelar', 
		'id': 'idx_3'
	},
]
var inventory_options = [
	{
		'texture': INFO, 
		'title': 'Informações', 
		'id': 'idx_1'
	},
	{
		'texture': CLEAR_CONNECTIONS, 
		'title': 'Limpar Conexões', 
		'id': 'idx_0'
	},
	{
		'texture': CANCEL, 
		'title': 'Cancelar', 
		'id': 'idx_3'
	},
	{
		'texture': SELL, 
		'title': 'Vender portas', 
		'id': 'idx_2'
	},
]
var implant_options = [
	#{
		#'texture': INFO,
		#'title': 'Ajuda',
		#'id': 'idx_0'
	#},
	{
		'texture': SELL,
		'title': 'Vender',
		'id': 'idx_1'
	},
	{
		'texture': CANCEL,
		'title': 'Cancelar',
		'id': 'idx_2'
	},
]
var shop_implant_options = [
	{
		'texture': INFO,
		'title': 'Ajuda',
		'id': 'idx_0'
	},
	{
		'texture': CANCEL,
		'title': 'Cancelar',
		'id': 'idx_2'
	},
]
var rarity_textures: Dictionary[Rarity, Texture2D] = {
	Rarity.COMMON: TCC_ICON_RARITY_COMMON,
	Rarity.RARE: TCC_ICON_RARITY_RARE,
	Rarity.ULTRA_RARE: TCC_ICON_RARITY_ULTRA_RARE,
	Rarity.LEGENDARY: TCC_ICON_RARITY_LEGENDARY,
}
var enemies_path: String = "res://resources/enemies/"
#var action_attack: Dictionary = new_action(0, true, _null)
#var action_heal_shield: Dictionary = new_action(0, true, _null)
#var action_self_damage: Dictionary = new_action(0, true, _null)
#var action_charge_charged_attack: Dictionary = new_action(0, true, _null)
#var action_charged_attack: Dictionary = new_action(0, true, _null)
#var action_heal_life: Dictionary = new_action(0, true, _null)
###Duplicate to edit (no signal linked yet)
#var all_actions: Dictionary = {
	#'attack': action_attack,
	#'heal_shield': action_heal_shield,
	#'self_damage': action_self_damage,
	#'charge_charged_attack': action_charge_charged_attack,
	#'charged_attack': action_charged_attack,
	#'heal_life': action_heal_life,
#}

#func new_action(id: int, active: bool, _signal: Signal) -> Dictionary:
	#var template: Dictionary = {
		#'id': id,
		#'active': active,
		#'signal': _signal,
	#}
	#return template

func _ready() -> void:
	load_implants()
	load_enemies()
	EventBus.toggle_hint_name.connect(func(v): show_hint = v)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed('esc'):
		open_pause_menu()
	
	if event.is_action_pressed('full_screen'):
		var mode = DisplayServer.window_get_mode()
		if mode == DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func _process(delta: float) -> void:
	if circuit_editor:
		can_submit = circuit_editor.sandbox.check_submit_requirements()

func pause_game(value: bool = true) -> void:
	if !Global.is_tutorial && !is_main_menu:
		if value:
			Global.game_board.v_split.process_mode = Node.PROCESS_MODE_DISABLED
		else:
			Global.game_board.v_split.process_mode = Node.PROCESS_MODE_INHERIT

func open_pause_menu() -> void:
	if !is_main_menu:
		if pause_menu.visible:
			pause_menu.close()
		else:
			pause_menu.open()
		pause_game(!pause_menu.visible)
	

func open_info_screen(value: bool = true) -> void:
	game_board.open_info_screen(value)

func dec_to_bin(decimal: int) -> int:
	var result := 0
	var place := 1
	var bit := 0
	
	while decimal > 0:
		bit = decimal & 1
		result += bit * place
		place *= 10
		decimal >>= 1
	
	return result

##bits_size is the max number of bits each number may have aka the random max range
##[br]
##bits_size = 4 -> range(0, 15) inclusive
func unique_random_list(list_size: int, bits_size: int) -> Array[int]:
	var prev: Array[int] = []
	var num
	while prev.size() < list_size:
		num = random.next() % (2**bits_size)
		if num not in prev:
			prev.append(num)
	return prev

func rand_binary(size: int) -> int:
	var num = random.next()
	var result = Global.dec_to_bin(num%(2**size))
	return result

func set_new_seed():
	_seed = randi()
	random.set_seed(_seed)
	Global.telemetry_bar.set_seed(Global._seed)

func change_wires_color(color: Color) -> void:
	for child in circuit_editor.wire_layer.get_children():
		if child.get_child(0).get_class() == 'Line2D':
			child.change_color(color)

func reset_wires_color() -> void:
	for child in circuit_editor.wire_layer.get_children():
		if child.get_child(0).get_class() == 'Line2D':
			child.default_color()

func load_implants() -> void:
	var tech_mods_path: String = "res://resources/implants/techmods/"
	var bio_hacks_path: String = "res://resources/implants/biohacks/"
	
	sort(tech_mods_path)
	sort(bio_hacks_path)

func sort(path: String) -> void:
	sort_rarity(path)
	sort_type()

func sort_rarity(path: String) -> void:
	var dir := DirAccess.open(path)
	
	if dir == null:
		return
	dir.list_dir_begin()
	
	var file := (dir.get_next())
	var implant
	while file != "":
		var resource_file := file.trim_suffix(".remap")
		if !dir.current_is_dir() && resource_file.ends_with(".tres"):
			implant = load(path.path_join(resource_file))
			if implant is Implant:
				if implant.corrupted:
					match implant.rarity:
						Rarity.COMMON:
							all_commom_corrupted.append(implant)
						Rarity.RARE:
							all_rare_corrupted.append(implant)
						Rarity.ULTRA_RARE:
							all_ultra_rare_corrupted.append(implant)
						Rarity.LEGENDARY:
							all_legendary_corrupted.append(implant)
				else:
					match implant.rarity:
						Rarity.COMMON:
							all_commom.append(implant)
						Rarity.RARE:
							all_rare.append(implant)
						Rarity.ULTRA_RARE:
							all_ultra_rare.append(implant)
						Rarity.LEGENDARY:
							all_legendary.append(implant)
		file = dir.get_next()
	dir.list_dir_end()

##Do not call before sort_rarity()
func sort_type() -> void:
	for implant in all_commom:
		match implant.type:
			Implant.Type.TECH_MOD:
				tm_commom.append(implant)
			Implant.Type.BIO_HACK:
				bh_commom.append(implant)
	for implant in all_rare:
		match implant.type:
			Implant.Type.TECH_MOD:
				tm_rare.append(implant)
			Implant.Type.BIO_HACK:
				bh_rare.append(implant)
	for implant in all_ultra_rare:
		match implant.type:
			Implant.Type.TECH_MOD:
				tm_ultra_rare.append(implant)
			Implant.Type.BIO_HACK:
				bh_ultra_rare.append(implant)
	for implant in all_legendary:
		match implant.type:
			Implant.Type.TECH_MOD:
				tm_legendary.append(implant)
			Implant.Type.BIO_HACK:
				bh_legendary.append(implant)

##label.text must be valid
func number_shift_animation(label: Variant, final_val: int, duration: float = 0.8) -> void:
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_method(func(v): label.text = str(v), int(label.text), final_val, duration)

##exclude is an array of implants to be ignored from the pool
func get_random_implant(exclude: Array = [], type: Implant.Type = -1, attempts: int = 0) -> Implant:
	var list: Array[Implant]
	var chance
	var result
	
	chance = Global.random.next() % 100
	if chance < commom_rarity:
		list = all_commom if type == -1 else tm_commom if type == Implant.Type.TECH_MOD else bh_commom
	elif chance < commom_rarity + rare_rarity:
		list = all_rare if type == -1 else tm_rare if type == Implant.Type.TECH_MOD else bh_rare
	elif chance < 100 - legendary_rarity:
		list = all_ultra_rare if type == -1 else tm_ultra_rare if type == Implant.Type.TECH_MOD else bh_ultra_rare
	else:
		list = all_legendary if type == -1 else tm_legendary if type == Implant.Type.TECH_MOD else bh_legendary
	
	if list.is_empty():
		if attempts > 20:
			return null
		return get_random_implant(exclude, type, attempts + 1)
	chance  = Global.random.next() % list.size()
	if exclude.has(list[chance]):
		if attempts > 10:
			return result
		result = get_random_implant(exclude, type, attempts+1)
	else:
		result = list[chance]
	
	
	return result

func get_random_corrupted_implant(exclude: Array = [], attempt: int = 0) -> Implant:
	var list: Array[Implant]
	var chance
	var result
	
	while list.size() == 0:
		chance = Global.random.next() % 100
		if chance < commom_rarity:
			list = all_commom_corrupted
			if list.size() == 0:
				print('n tem corrompido comum')
		elif chance < commom_rarity + rare_rarity:
			list = all_rare_corrupted
			if list.size() == 0:
				print('n tem corrompido raro')
		elif chance < 100 - legendary_rarity:
			list = all_ultra_rare_corrupted
			if list.size() == 0:
				print('n tem corrompido ultra raro')
		else:
			list = all_legendary_corrupted
			if list.size() == 0:
				print('n tem corrompido legendario')
	
	chance  = Global.random.next() % list.size()
	if exclude.has(list[chance]) && attempt < 10:
		result = get_random_corrupted_implant(exclude, attempt+1)
	else:
		result = list[chance]
		print('lista selecionada: ', list, '\nchance: ', chance)
	return result

func load_enemies() -> void:
	var dir := DirAccess.open(enemies_path)
	if dir == null:
		return
	dir.list_dir_begin()
	
	var file := (dir.get_next())
	var enemy
	while file != "":
		var resource_file := file.trim_suffix(".remap")
		if !dir.current_is_dir() && resource_file.ends_with(".tres"):
			enemy = load(enemies_path.path_join(resource_file))
			if !enemy.is_boss:
				minion_enemies.append(enemy)
				match enemy.status_preset:
					Enemy.Strength.WEAK:
						weak_enemies.append(enemy)
					Enemy.Strength.MEDIUM:
						medium_enemies.append(enemy)
					Enemy.Strength.STRONG:
						strong_enemies.append(enemy)
			else:
				boss_enemies.append(enemy)
		file = dir.get_next()
	dir.list_dir_end()
