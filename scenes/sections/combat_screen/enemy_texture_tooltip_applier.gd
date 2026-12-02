extends TextureRect

const ENEMY_TOOLTIP = preload("uid://jta7nyk7ff3f")

var config
var stats

func _make_custom_tooltip(_for_text: String) -> Object:
	var _tooltip = ENEMY_TOOLTIP.instantiate()
	_tooltip.config(config, stats)
	return _tooltip
