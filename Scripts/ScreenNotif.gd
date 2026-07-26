extends MarginContainer

@onready var label = $ColorRect/Notification
@onready var timer = $Timer

const noTimeVal:int = -1

func DisplayMessage(message:String, time:float = 1):
	label.text = message
	visible = true
	#Displays message forever if noTimeVal is passed
	if time != noTimeVal:
		timer.start(time)

func _on_timer_timeout():
	visible = false
