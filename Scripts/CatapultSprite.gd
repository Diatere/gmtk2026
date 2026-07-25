extends Sprite2D

@onready var timer = $Timer
@onready var normalSprite = $"../Sprite2D"

func _on_turret_fired():
	visible = true
	normalSprite.visible = false
	timer.start()

func _on_timer_timeout():
	visible = false
	normalSprite.visible = true
