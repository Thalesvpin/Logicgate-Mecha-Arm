extends Node

@onready var run_stats: Node = $"../RunStats"

var selected_enemy = null
var right_enemy_container
var center_enemy_container
var left_enemy_container

func _ready() -> void:
	right_enemy_container = Global.combat_screen.right_enemy_container
	center_enemy_container = Global.combat_screen.center_enemy_container
	left_enemy_container = Global.combat_screen.left_enemy_container
	setup_signals()

func setup_signals() -> void:
	EventBus.attacked.connect(attack)
	EventBus.heavy_attack_used.connect(heavy_attack)
	EventBus.charged_heavy_attack.connect(charge_attack)
	EventBus.self_damage.connect(self_dmg)
	EventBus.healed.connect(heal)
	EventBus.repaired_shield.connect(repair_shield)
	EventBus.damage_taken.connect(take_damage)


func attack() -> void:
	print('Light Attack')
	await delay(Global.turn_manager.confirm_output_delay)
	Global.actions_panel_sandbox.light_up_attack()
	await delay(Global.turn_manager.execute_action_delay)
	var effect = DealDamageEffect.new()
	effect.amount = 0
	effect.apply()
	pass

func heavy_attack() -> void:
	print('Heavy Attack')
	await delay(Global.turn_manager.confirm_output_delay)
	Global.actions_panel_sandbox.light_up_heavy_attack()
	await delay(Global.turn_manager.execute_action_delay)
	var effect = HeavyAttackEffect.new()
	effect.apply()

func charge_attack() -> void:
	print('Heavy Attack Charged')
	await delay(Global.turn_manager.confirm_output_delay)
	Global.actions_panel_sandbox.light_up_charge_heavy_attack()
	await delay(Global.turn_manager.execute_action_delay)
	var effect = ChargeHeavyAttackEffect.new()
	effect.apply()

func self_dmg(value: int = 0) -> void:
	print('Self Damage ')
	await delay(Global.turn_manager.confirm_output_delay)
	Global.actions_panel_sandbox.light_up_self_damage()
	await delay(Global.turn_manager.execute_action_delay)
	var effect = SelfDamageEffect.new()
	if value == 0:
		var base_dmg = Global.run_stats.player_stats[Stats.List.BASE_ATTACK_DAMAGE]
		var self_dmg_percent = Global.run_stats.player_stats[Stats.List.SELF_DAMAGE]
		effect.amount = base_dmg * self_dmg_percent/100
	else:
		
		effect.amount = value
	effect.apply()

func heal() -> void:
	print('Heal')
	await delay(Global.turn_manager.confirm_output_delay)
	Global.actions_panel_sandbox.light_up_heal()
	await delay(Global.turn_manager.execute_action_delay)
	var effect = HealEffect.new()
	effect.amount = 0
	effect.apply()

func repair_shield() -> void:
	print('Repair Shield')
	await delay(Global.turn_manager.confirm_output_delay)
	Global.actions_panel_sandbox.light_up_shield_regen()
	await delay(Global.turn_manager.execute_action_delay)
	var effect = RepairShieldEffect.new()
	effect.amount = Global.run_stats.player_stats[Stats.List.BASE_SHIELD_REPAIR]
	effect.apply()
	pass

func take_damage(context) -> void:
	print('Take Damage')
	
	var effect = TakeDamageEffect.new()
	effect.amount = context["damage"]
	effect.apply(context)

func delay(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout
