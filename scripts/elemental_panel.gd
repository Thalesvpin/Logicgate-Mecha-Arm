extends CollapsablePanel

@onready var crt_1: ColorRect = $PanelContainer/Control/PanelContainer2/Mask/CRT1
@onready var base_dmg_label: RichTextLabel = $PanelContainer/Control/PanelContainer2/Mask/SubViewportContainer/SubViewport/ContextPanelBG/Control/BaseDmgLabel
@onready var crit_chance_label: RichTextLabel = $PanelContainer/Control/PanelContainer2/Mask/SubViewportContainer/SubViewport/ContextPanelBG/Control/CritChanceLabel
@onready var crit_mult_label: RichTextLabel = $PanelContainer/Control/PanelContainer2/Mask/SubViewportContainer/SubViewport/ContextPanelBG/Control/CritMultLabel

func ready() -> void:
	is_elemental = true
	shader = crt_1.material as ShaderMaterial
	shader.set_shader_parameter('power_state', 0.0)

func _process(delta: float) -> void:
	update_contextual_panel()

func turn_on() -> void:
	if turn_on_delay > 0:
		await get_tree().create_timer(turn_on_delay).timeout
	var tween = create_tween()
	tween.tween_property(shader, 'shader_parameter/power_state', 1.0, turn_on_speed)

func update_contextual_panel() -> void:
	var p_base_dmg = Global.run_stats.player_stats[Stats.List.BASE_ATTACK_DAMAGE]
	var e_base_dmg = Global.implant_manager.extra_stats[Stats.List.BASE_ATTACK_DAMAGE]
	var e_base_dmg_mult = Global.implant_manager.extra_stats[Stats.List.BASE_ATTACK_DAMAGE_MULT]
	base_dmg_label.text = 'Dano Base ...... %d' % ((p_base_dmg + e_base_dmg) * e_base_dmg_mult)
	var p_crit_chance = Global.run_stats.player_stats[Stats.List.CRITIC_CHANCE]
	var e_crit_chance = Global.implant_manager.extra_stats[Stats.List.CRITIC_CHANCE]
	crit_chance_label.text = ('Chance ...... %.1f' % (p_crit_chance + e_crit_chance)).trim_suffix('.0') + '%'
	var p_crit_mult = Global.run_stats.player_stats[Stats.List.CRITIC_MULTIPLIER]
	var e_crit_mult = Global.implant_manager.extra_stats[Stats.List.CRITIC_MULTIPLIER]
	crit_mult_label.text = 'Multiplicador ..... x%.1f' % (p_crit_mult + e_crit_mult)
