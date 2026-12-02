extends PanelContainer

@onready var name_label: RichTextLabel = $Name
@onready var boss_habilities: RichTextLabel = $BossHabilities
@onready var strenght: RichTextLabel = $Strenght
@onready var health: RichTextLabel = $Health
@onready var damage: RichTextLabel = $Damage
@onready var actions: RichTextLabel = $Actions
var _config: EnemyConfig
var stats: Dictionary[Stats.List, Variant]

func _ready() -> void:
	apply()

func config(enemy_config: EnemyConfig, _stats: Dictionary[Stats.List, Variant]) -> void:
	_config = enemy_config
	stats = _stats

func apply() -> void:
	var text := ''
	name_label.text = _config._name
	health.text = 'Vida: %d/%d' % [int(stats[Stats.List.CURRENT_HEALTH]), int(stats[Stats.List.MAX_HEALTH])]
	damage.text = 'Dano: %d' % int(stats[Stats.List.BASE_ATTACK_DAMAGE])
	
	match _config.status_preset:
		Enemy.Strength.WEAK:
			text = 'Fraco'
		Enemy.Strength.MEDIUM:
			text = 'Médio'
		Enemy.Strength.STRONG:
			text = 'Forte'
	if _config.is_boss:
		text = 'Boss'
	strenght.text = text
	
	text = 'Ações: '
	for action in _config.actions_list:
		match action:
			Enemy.Actions.ATTACK:
				text += 'Ataque'
			Enemy.Actions.SELF_DAMAGE:
				text += 'Dano Próprio'
			Enemy.Actions.HEAL:
				text += 'Cura'
			Enemy.Actions.REPAIR_SHIELD:
				text += 'Reparar Escudo'
		text += ' / '
	actions.text = text.trim_suffix(' / ')
	var actions_per_turn: int
