extends PanelContainer

@onready var name: RichTextLabel = $Name
@onready var boss_habilities: RichTextLabel = $BossHabilities
@onready var strenght: RichTextLabel = $Strenght
@onready var health: RichTextLabel = $Health
@onready var damage: RichTextLabel = $Damage
@onready var actions: RichTextLabel = $Actions

func config(enemy_config: EnemyConfig) -> void:
	
