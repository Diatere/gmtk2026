extends MarginContainer

@onready var label = $ColorRect/Notification
@onready var timer = $Timer

func DisplayMessage(message:String, time:float = 1):
	label.text = message
	visible = true
	timer.start(time)

func _on_timer_timeout():
	visible = false
