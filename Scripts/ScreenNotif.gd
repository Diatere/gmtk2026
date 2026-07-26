extends MarginContainer

@onready var label = $ColorRect/Notification
@onready var timer = $Timer

var alphaGoal = 0
var fadeRate = baseRate

const noTimeVal:int = -1
const baseRate = 5
const slowRate = 1
const timeBuffer:float = 0.35

func _ready():
	modulate = Color(1,1,1,0)
	visible = true

func _process(delta):
	var alpha = modulate.a
	if alpha != alphaGoal:
		if alpha > alphaGoal:
			modulate.a = max(alpha - fadeRate*delta, alphaGoal)
		elif alpha  < alphaGoal:
			modulate.a = min(alpha  + fadeRate*delta, alphaGoal)

func DisplayMessage(message:String, time:float = 1, slowFade=false):
	label.text = message
	alphaGoal = 1
	if slowFade:
		fadeRate = slowRate
	else:
		fadeRate = baseRate
	#Displays message forever if noTimeVal is passed
	if time != noTimeVal:
		timer.start(time+timeBuffer)

func _on_timer_timeout():
	alphaGoal = 0
